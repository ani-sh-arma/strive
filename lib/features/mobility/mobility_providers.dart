import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers/app_providers.dart';
import '../../app/providers/phase4_providers.dart';
import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/engines/mobility_engine.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/mobility_entities.dart';

const _uuid = Uuid();

/// Pure domain engine provider for warm-up protocols, ramp-up sets, and
/// joint-prep safety advisories.
final mobilityEngineProvider = Provider<MobilityEngine>(
  (ref) => const MobilityEngine(),
);

/// Selected target muscle groups shaping the live warm-up protocol.
final selectedWarmupGroupsProvider = StateProvider<Set<String>>(
  (ref) => {
    AnatomyIds.shoulders,
    AnatomyIds.back,
    AnatomyIds.quads,
  },
);

/// Canonical working weight (`kg`) for the progressive ramp-up calculator.
final rampUpWorkingWeightKgProvider = StateProvider<double>((ref) => 80.0);

/// Whether to include the `88% × 1` heavy potentiation single when `>= 60 kg`.
final rampUpHeavyCompoundProvider = StateProvider<bool>((ref) => true);

/// Personalized warm-up & prehab protocol fusing selected muscle groups,
/// active structural imbalances, recent joint check-ins, and ramp-up sets.
final personalizedWarmupProtocolProvider = Provider<WarmupProtocol>((ref) {
  final engine = ref.watch(mobilityEngineProvider);
  final targetGroups = ref.watch(selectedWarmupGroupsProvider);
  final alerts = ref.watch(imbalanceAlertsProvider);
  final checkIns = ref.watch(jointPainCheckInsProvider).valueOrNull ?? const [];
  final workingWeightKg = ref.watch(rampUpWorkingWeightKgProvider);
  final isHeavyCompound = ref.watch(rampUpHeavyCompoundProvider);

  return engine.generateWarmupProtocol(
    targetMuscleGroupIds: targetGroups,
    imbalanceAlerts: alerts,
    recentJointCheckIns: checkIns,
    primaryWorkingWeightKg: workingWeightKg > 0 ? workingWeightKg : null,
    isHeavyCompound: isHeavyCompound,
  );
});

/// Set of mobility drill IDs completed on today's UTC calendar day.
final completedDrillsTodayProvider = Provider<Set<String>>((ref) {
  final completions =
      ref.watch(mobilityDrillCompletionsProvider).valueOrNull ?? const [];
  final todayKey = MobilityEngine.utcDayKey(DateTime.now().toUtc());
  return {
    for (final c in completions)
      if (MobilityEngine.utcDayKey(c.completedAt) == todayKey) c.drillId,
  };
});

/// Coordinator persisting drill completions, awarding deduplicated daily XP,
/// and managing joint pain check-ins.
final mobilityActionsProvider = Provider<MobilityActions>(
  (ref) => MobilityActions(ref),
);

class MobilityActions {
  MobilityActions(this._ref);

  final Ref _ref;
  final Set<String> _inFlightXpIds = <String>{};

  /// Records completion of [drill] and awards deduplicated once-per-day-per-
  /// drill [XpEventType.mobilitySession] XP. Returns XP newly awarded.
  ///
  /// Serialized per `(drillId, day)` to prevent concurrent double-taps from
  /// writing duplicate completion records or double-awarding XP.
  Future<int> completeDrill(
    MobilityDrill drill, {
    DateTime? now,
  }) async {
    final timestamp = (now ?? DateTime.now()).toUtc();
    final xpId = MobilityEngine.mobilityDrillXpEventId(drill.id, timestamp);
    if (!_inFlightXpIds.add(xpId)) return 0;

    try {
      final completion = MobilityDrillCompletion(
        id: _uuid.v4(),
        drillId: drill.id,
        completedAt: timestamp,
      );

      await _ref
          .read(mobilityRepositoryProvider)
          .recordDrillCompletion(completion);

      final gamificationRepo = _ref.read(gamificationRepositoryProvider);
      final existingEvents = await gamificationRepo.getXpEvents();
      final alreadyAwarded = existingEvents.any((e) => e.id == xpId);
      if (alreadyAwarded) return 0;

      await gamificationRepo.addXpEvent(
        XpEvent(
          id: xpId,
          type: XpEventType.mobilitySession,
          amount: MobilityEngine.mobilityDrillXp,
          description: 'Completed ${drill.name}',
          createdAt: timestamp,
        ),
      );
      return MobilityEngine.mobilityDrillXp;
    } finally {
      _inFlightXpIds.remove(xpId);
    }
  }

  /// Logs a new joint discomfort or stiffness check-in.
  Future<JointPainCheckIn> logJointCheckIn({
    required JointArea joint,
    required int severity,
    String? notes,
    DateTime? loggedAt,
  }) async {
    final safeSeverity = severity.clamp(1, 5);
    final trimmedNotes = notes?.trim();
    final checkIn = JointPainCheckIn(
      id: _uuid.v4(),
      loggedAt: (loggedAt ?? DateTime.now()).toUtc(),
      joint: joint,
      severity: safeSeverity,
      notes: (trimmedNotes != null && trimmedNotes.isNotEmpty)
          ? trimmedNotes
          : null,
    );

    await _ref.read(mobilityRepositoryProvider).upsertJointCheckIn(checkIn);
    return checkIn;
  }

  /// Deletes a joint check-in by [id].
  Future<void> deleteJointCheckIn(String id) async {
    await _ref.read(mobilityRepositoryProvider).deleteJointCheckIn(id);
  }
}
