import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers/app_providers.dart';
import '../../app/providers/phase3_providers.dart';
import '../../core/domain/engines/readiness_and_cardio_engine.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/cardio_entities.dart';
import '../../core/domain/entities/health_sync_entities.dart';

const _uuid = Uuid();

/// Pure domain engine provider for readiness scoring, weekly cardio rollups,
/// cardio/step XP calculation, and pace formatting.
final readinessAndCardioEngineProvider = Provider<ReadinessAndCardioEngine>(
  (ref) => const ReadinessAndCardioEngine(),
);

/// Most recent health readiness snapshot ordered by `(date, syncedAt)`.
final latestHealthSnapshotProvider = Provider<HealthReadinessSnapshot?>((ref) {
  final snapshots = ref.watch(healthSnapshotsProvider).valueOrNull ?? const [];
  if (snapshots.isEmpty) return null;
  final sorted = [...snapshots]..sort((a, b) {
      final dateCmp = b.date.toUtc().compareTo(a.date.toUtc());
      if (dateCmp != 0) return dateCmp;
      return b.syncedAt.toUtc().compareTo(a.syncedAt.toUtc());
    });
  return sorted.first;
});

/// Reactive daily readiness score reusable by `CardioScreen`, `HealthHubScreen`,
/// and `TodayScreen`.
final dailyReadinessProvider = Provider<DailyReadinessScore>((ref) {
  final engine = ref.watch(readinessAndCardioEngineProvider);
  final subStats = ref.watch(subMuscleStatsProvider);
  final snapshots = ref.watch(healthSnapshotsProvider).valueOrNull ?? const [];
  final cardioSessions =
      ref.watch(cardioSessionsProvider).valueOrNull ?? const [];

  return engine.computeDailyReadiness(
    subMuscleStats: subStats,
    snapshots: snapshots,
    cardioSessions: cardioSessions,
  );
});

/// Reactive rolling 7-day cardio & today's step summary reusable across screens.
final weeklyCardioSummaryProvider = Provider<WeeklyCardioSummary>((ref) {
  final engine = ref.watch(readinessAndCardioEngineProvider);
  final sessions = ref.watch(cardioSessionsProvider).valueOrNull ?? const [];
  final activities = ref.watch(dailyActivitiesProvider).valueOrNull ?? const [];

  return engine.computeWeeklyCardioSummary(
    sessions: sessions,
    activities: activities,
  );
});

/// Coordinator handling cardio session persistence, step updates with
/// deduplicated daily XP, manual readiness check-ins, and platform sync.
final cardioActionsProvider = Provider<CardioActions>((ref) {
  return CardioActions(ref);
});

class CardioActions {
  const CardioActions(this._ref);

  final Ref _ref;

  /// Logs a cardio session using canonical SI units (`km`, `seconds`, `kcal`,
  /// `bpm`) and awards `XpEventType.cardioSession` XP. Returns awarded XP.
  Future<int> logCardioSession({
    required CardioModality modality,
    required CardioZone zone,
    required int durationSeconds,
    double? distanceKm,
    double? caloriesKcal,
    int? avgHeartRateBpm,
    String? notes,
    DateTime? startedAt,
  }) async {
    final now = (startedAt ?? DateTime.now()).toUtc();
    final session = CardioSession(
      id: _uuid.v4(),
      startedAt: now,
      durationSeconds: durationSeconds,
      modality: modality,
      zone: zone,
      distanceKm: (distanceKm != null && distanceKm > 0) ? distanceKm : null,
      caloriesKcal:
          (caloriesKcal != null && caloriesKcal > 0) ? caloriesKcal : null,
      avgHeartRateBpm: (avgHeartRateBpm != null && avgHeartRateBpm > 0)
          ? avgHeartRateBpm
          : null,
      notes: (notes != null && notes.trim().isNotEmpty) ? notes.trim() : null,
    );

    await _ref.read(cardioRepositoryProvider).upsertCardioSession(session);

    final engine = _ref.read(readinessAndCardioEngineProvider);
    final streakWeeks = _ref.read(streakWeeksProvider);
    final xp = engine.calculateCardioXp(session, streakWeeks: streakWeeks);

    if (xp > 0) {
      await _ref.read(gamificationRepositoryProvider).addXpEvent(
            XpEvent(
              id: 'cardio_xp_${session.id}',
              type: XpEventType.cardioSession,
              amount: xp,
              description:
                  'Logged ${zone.shortLabel} ${modality.displayName} (${(durationSeconds / 60).round()}m)',
              createdAt: now,
            ),
          );
    }

    return xp;
  }

  /// Deletes a cardio session by [id].
  Future<void> deleteCardioSession(String id) async {
    await _ref.read(cardioRepositoryProvider).deleteCardioSession(id);
  }

  /// Saves today's (or [date]'s) step count and awards deduplicated
  /// once-per-day `XpEventType.stepGoal` (`+25 XP`) when `steps >= stepGoal`.
  ///
  /// Returns `true` if the daily step-goal XP bonus was newly awarded.
  Future<bool> saveDailySteps({
    required int steps,
    int? stepGoal,
    double? activeCaloriesKcal,
    DateTime? date,
    String source = 'manual',
  }) async {
    final targetDate = ReadinessAndCardioEngine.utcMidnight(
      date ?? DateTime.now(),
    );
    final dayKey = ReadinessAndCardioEngine.utcDayKey(targetDate);
    final activities =
        _ref.read(dailyActivitiesProvider).valueOrNull ?? const [];

    DailyActivitySummary? existing;
    for (final a in activities) {
      if (a.dayKey == dayKey) {
        existing = a;
        break;
      }
    }

    final resolvedGoal = (stepGoal != null && stepGoal > 0)
        ? stepGoal
        : (existing?.stepGoal ?? ReadinessAndCardioEngine.defaultStepGoal);
    final safeSteps = steps < 0 ? 0 : steps;
    final resolvedCalories =
        activeCaloriesKcal ?? existing?.activeCaloriesKcal ?? 0.0;

    final summary = DailyActivitySummary(
      dayKey: dayKey,
      date: targetDate,
      steps: safeSteps,
      activeCaloriesKcal: resolvedCalories < 0 ? 0.0 : resolvedCalories,
      stepGoal: resolvedGoal,
      source: source,
    );

    await _ref.read(cardioRepositoryProvider).upsertDailyActivity(summary);

    if (safeSteps < resolvedGoal) return false;

    final gamificationRepo = _ref.read(gamificationRepositoryProvider);
    final xpId = 'step_goal_$dayKey';
    final existingEvents = await gamificationRepo.getXpEvents();
    final alreadyAwarded = existingEvents.any(
      (e) =>
          e.id == xpId ||
          (e.type == XpEventType.stepGoal &&
              ReadinessAndCardioEngine.utcDayKey(e.createdAt) == dayKey),
    );
    if (alreadyAwarded) return false;

    await gamificationRepo.addXpEvent(
      XpEvent(
        id: xpId,
        type: XpEventType.stepGoal,
        amount: ReadinessAndCardioEngine.dailyStepGoalXp,
        description: 'Daily step goal reached ($dayKey)',
        createdAt: targetDate,
      ),
    );
    return true;
  }

  /// Convenience helper adding [deltaSteps] to today's step total.
  Future<bool> addQuickSteps(int deltaSteps, {DateTime? date}) async {
    final targetDate = ReadinessAndCardioEngine.utcMidnight(
      date ?? DateTime.now(),
    );
    final dayKey = ReadinessAndCardioEngine.utcDayKey(targetDate);
    final activities =
        _ref.read(dailyActivitiesProvider).valueOrNull ?? const [];

    DailyActivitySummary? existing;
    for (final a in activities) {
      if (a.dayKey == dayKey) {
        existing = a;
        break;
      }
    }

    final nextSteps = (existing?.steps ?? 0) + deltaSteps;
    return saveDailySteps(
      steps: nextSteps,
      stepGoal: existing?.stepGoal,
      activeCaloriesKcal: existing?.activeCaloriesKcal,
      date: targetDate,
    );
  }

  /// Saves a manual readiness check-in snapshot (`hours`, `ms`, `bpm`) and,
  /// when [steps] is supplied, updates daily activity and checks step-goal XP.
  Future<({HealthReadinessSnapshot snapshot, bool stepGoalXpAwarded})>
      saveManualCheckIn({
    double? sleepHours,
    double? hrvRmssdMs,
    int? restingHeartRateBpm,
    int? steps,
    int? stepGoal,
    double? activeEnergyKcal,
    DateTime? date,
  }) async {
    final nowUtc = DateTime.now().toUtc();
    final targetDate = ReadinessAndCardioEngine.utcMidnight(date ?? nowUtc);
    final dayKey = ReadinessAndCardioEngine.utcDayKey(targetDate);

    final snapshot = HealthReadinessSnapshot(
      id: 'manual_$dayKey',
      date: targetDate,
      sleep: (sleepHours != null && sleepHours > 0)
          ? SleepSummary(totalHours: sleepHours)
          : null,
      hrv: (hrvRmssdMs != null && hrvRmssdMs > 0)
          ? HrvReading(rmssdMs: hrvRmssdMs, recordedAt: nowUtc)
          : null,
      restingHeartRateBpm:
          (restingHeartRateBpm != null && restingHeartRateBpm > 0)
              ? restingHeartRateBpm
              : null,
      steps: (steps != null && steps >= 0) ? steps : null,
      activeEnergyKcal: (activeEnergyKcal != null && activeEnergyKcal >= 0)
          ? activeEnergyKcal
          : null,
      source: HealthPlatform.manualOnly,
      syncedAt: nowUtc,
    );

    await _ref.read(healthSyncServiceProvider).saveManualSnapshot(snapshot);

    var stepXpAwarded = false;
    if (steps != null) {
      stepXpAwarded = await saveDailySteps(
        steps: steps,
        stepGoal: stepGoal,
        activeCaloriesKcal: activeEnergyKcal,
        date: targetDate,
        source: 'manual',
      );
    }

    return (snapshot: snapshot, stepGoalXpAwarded: stepXpAwarded);
  }

  /// Requests platform health permissions and pulls the latest readiness snapshot.
  Future<
      ({
        bool granted,
        HealthSyncStatus status,
        HealthReadinessSnapshot? snapshot,
      })> syncPlatformMetrics({DateTime? date}) async {
    final service = _ref.read(healthSyncServiceProvider);
    final granted = await service.requestPermissions();
    final snapshot = await service.pullLatestMetrics(date: date);
    final status = await service.getStatus();
    return (granted: granted, status: status, snapshot: snapshot);
  }
}
