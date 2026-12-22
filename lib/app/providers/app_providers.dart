import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/domain/anatomy_ids.dart';
import '../../core/domain/engines/imbalance_analyzer.dart';
import '../../core/domain/engines/muscle_audit_engine.dart';
import '../../core/domain/engines/muscle_volume_engine.dart';
import '../../core/domain/engines/recovery_engine.dart';
import '../../core/domain/engines/xp_rank_engine.dart';
import '../../core/domain/entities/analytics_entities.dart';
import '../../core/domain/entities/anatomy_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';
import '../../core/domain/entities/workout_entities.dart';
import '../../core/repositories/anatomy_repository.dart';
import '../../core/repositories/backup_repository.dart';
import '../../core/repositories/gamification_repository.dart';
import '../../core/repositories/preferences_repository.dart';
import '../../core/repositories/workout_repository.dart';

const _uuid = Uuid();

// -----------------------------------------------------------------------------
// Abstract Repository Providers (overridden at root in main.dart)
// -----------------------------------------------------------------------------
final anatomyRepositoryProvider = Provider<AnatomyRepository>((ref) {
  throw UnimplementedError(
    'anatomyRepositoryProvider must be overridden inside ProviderScope.',
  );
});

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  throw UnimplementedError(
    'workoutRepositoryProvider must be overridden inside ProviderScope.',
  );
});

final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) {
  throw UnimplementedError(
    'preferencesRepositoryProvider must be overridden inside ProviderScope.',
  );
});

final gamificationRepositoryProvider = Provider<GamificationRepository>((ref) {
  throw UnimplementedError(
    'gamificationRepositoryProvider must be overridden inside ProviderScope.',
  );
});

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  throw UnimplementedError(
    'backupRepositoryProvider must be overridden inside ProviderScope.',
  );
});

// -----------------------------------------------------------------------------
// Pure Domain Engine Providers
// -----------------------------------------------------------------------------
final recoveryEngineProvider = Provider<RecoveryEngine>(
  (ref) => const RecoveryEngine(),
);

final muscleVolumeEngineProvider = Provider<MuscleVolumeEngine>(
  (ref) => MuscleVolumeEngine(
    recoveryEngine: ref.watch(recoveryEngineProvider),
  ),
);

final imbalanceAnalyzerProvider = Provider<ImbalanceAnalyzer>(
  (ref) => const ImbalanceAnalyzer(),
);

final muscleAuditEngineProvider = Provider<MuscleAuditEngine>(
  (ref) => const MuscleAuditEngine(),
);

final xpRankEngineProvider = Provider<XpRankEngine>(
  (ref) => const XpRankEngine(),
);

// -----------------------------------------------------------------------------
// Reactive Data Stream Providers
// -----------------------------------------------------------------------------
final muscleGroupsProvider = StreamProvider<List<MuscleGroup>>((ref) {
  return ref.watch(anatomyRepositoryProvider).watchMuscleGroups();
});

final subMusclesProvider = Provider<AsyncValue<List<SubMuscle>>>((ref) {
  return ref.watch(muscleGroupsProvider).whenData(
        (groups) => [for (final g in groups) ...g.subMuscles],
      );
});

final exercisesProvider = StreamProvider<List<Exercise>>((ref) {
  return ref.watch(anatomyRepositoryProvider).watchExercises();
});

final sessionsProvider = StreamProvider<List<WorkoutSession>>((ref) {
  return ref.watch(workoutRepositoryProvider).watchSessions();
});

final routinesProvider = StreamProvider<List<WorkoutRoutine>>((ref) {
  return ref.watch(workoutRepositoryProvider).watchRoutines();
});

final userPreferencesProvider = StreamProvider<UserPreferences>((ref) {
  return ref.watch(preferencesRepositoryProvider).watchPreferences();
});

final totalXpProvider = StreamProvider<int>((ref) {
  return ref.watch(gamificationRepositoryProvider).watchTotalXp();
});

final xpEventsProvider = StreamProvider<List<XpEvent>>((ref) {
  return ref.watch(gamificationRepositoryProvider).watchXpEvents();
});

// -----------------------------------------------------------------------------
// Filter / Display Mode UI State Providers
// -----------------------------------------------------------------------------
final selectedTimeWindowProvider = StateProvider<HeatmapTimeWindow>((ref) {
  final prefs = ref.watch(userPreferencesProvider).valueOrNull;
  return prefs?.defaultTimeWindow ?? HeatmapTimeWindow.thisWeek;
});

final selectedHeatmapModeProvider = StateProvider<HeatmapDisplayMode>((ref) {
  final prefs = ref.watch(userPreferencesProvider).valueOrNull;
  return prefs?.defaultDisplayMode ?? HeatmapDisplayMode.volume;
});

// -----------------------------------------------------------------------------
// Derived Analytics Providers
// -----------------------------------------------------------------------------
final subMuscleStatsProvider = Provider<Map<String, SubMuscleStats>>((ref) {
  final engine = ref.watch(muscleVolumeEngineProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
  final subMuscles = ref.watch(subMusclesProvider).valueOrNull ?? const [];
  final prefs =
      ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;
  final window = ref.watch(selectedTimeWindowProvider);

  return engine.computeSubMuscleStats(
    sessions: sessions,
    exercises: exercises,
    subMuscles: subMuscles,
    window: window,
    countingMode: prefs.volumeCountingMode,
    defaultWeeklySetTarget: prefs.defaultWeeklySetTarget,
  );
});

final muscleGroupStatsProvider = Provider<List<MuscleGroupStats>>((ref) {
  final engine = ref.watch(muscleVolumeEngineProvider);
  final subStats = ref.watch(subMuscleStatsProvider);
  return engine.computeMuscleGroupStats(subMuscleStats: subStats);
});

final imbalanceAlertsProvider = Provider<List<ImbalanceAlert>>((ref) {
  final analyzer = ref.watch(imbalanceAnalyzerProvider);
  final subStats = ref.watch(subMuscleStatsProvider);
  return analyzer.analyze(subStats);
});

final auditGapsProvider = Provider<List<AuditGapItem>>((ref) {
  final engine = ref.watch(muscleAuditEngineProvider);
  final routines = ref.watch(routinesProvider).valueOrNull ?? const [];
  final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
  final subMuscles = ref.watch(subMusclesProvider).valueOrNull ?? const [];
  final prefs =
      ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;

  return engine.auditRoutines(
    routines: routines,
    exercises: exercises,
    subMuscles: subMuscles,
    countingMode: prefs.volumeCountingMode,
    defaultWeeklyMinSets:
        (prefs.defaultWeeklySetTarget * 0.6).round().clamp(1, 20),
  );
});

final coverageScoreProvider = Provider<int>((ref) {
  final engine = ref.watch(muscleAuditEngineProvider);
  final routines = ref.watch(routinesProvider).valueOrNull ?? const [];
  final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
  final subMuscles = ref.watch(subMusclesProvider).valueOrNull ?? const [];
  final prefs =
      ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;

  return engine.computeCoverageScore(
    routines: routines,
    exercises: exercises,
    subMuscles: subMuscles,
    countingMode: prefs.volumeCountingMode,
  );
});

/// Weekly live coverage score (0–100) based on actual logged volume in the
/// selected time window.
final liveBalanceScoreProvider = Provider<int>((ref) {
  final subStats = ref.watch(subMuscleStatsProvider);
  if (subStats.isEmpty) return 0;
  var earned = 0.0;
  final total = AnatomyIds.allSubMuscles.length.toDouble();
  for (final id in AnatomyIds.allSubMuscles) {
    final s = subStats[id];
    if (s == null) continue;
    switch (s.status) {
      case VolumeStatus.optimal:
        earned += 1.0;
      case VolumeStatus.high:
        earned += 0.85;
      case VolumeStatus.low:
        final ratio = s.targetWeeklySets > 0
            ? s.effectiveWeeklySets / s.targetWeeklySets
            : 0.4;
        earned += ratio.clamp(0.15, 0.8);
      case VolumeStatus.zero:
        break;
    }
  }
  return ((earned / total) * 100.0).round().clamp(0, 100);
});

final streakWeeksProvider = Provider<int>((ref) {
  final engine = ref.watch(xpRankEngineProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  return engine.computeStreakWeeks(sessions);
});

final rankProgressProvider = Provider<RankProgress>((ref) {
  final engine = ref.watch(xpRankEngineProvider);
  final totalXp = ref.watch(totalXpProvider).valueOrNull ?? 0;
  final streakWeeks = ref.watch(streakWeeksProvider);
  return engine.computeRankProgress(
    totalXp: totalXp,
    streakWeeks: streakWeeks,
  );
});

final activeWorkoutSessionProvider = Provider<WorkoutSession?>((ref) {
  final live = ref.watch(activeWorkoutControllerProvider).session;
  if (live != null) return live;
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  for (final s in sessions) {
    if (s.isActive) return s;
  }
  return null;
});

/// Helper lookup returning exercises targeting a given sub-muscle ID.
final exercisesForSubMuscleProvider =
    Provider<List<Exercise> Function(String)>((ref) {
  final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
  return (String subMuscleId) {
    final matches = <({Exercise ex, double score})>[];
    for (final ex in exercises) {
      for (final mw in ex.muscleWeights) {
        if (mw.subMuscleId == subMuscleId) {
          matches.add((
            ex: ex,
            score: mw.weightFactor + (mw.role == MuscleRole.primary ? 1.0 : 0.0),
          ));
          break;
        }
      }
    }
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches.map((m) => m.ex).toList(growable: false);
  };
});

// -----------------------------------------------------------------------------
// Active Workout Controller & State
// -----------------------------------------------------------------------------
class WorkoutFinishSummary {
  const WorkoutFinishSummary({
    required this.sessionName,
    required this.duration,
    required this.completedSets,
    required this.totalReps,
    required this.totalVolumeKg,
    required this.xpEarned,
    required this.zeroGapBonusAwarded,
    required this.musclesHitCount,
    required this.newlyClosedBlindSpots,
  });

  final String sessionName;
  final Duration duration;
  final int completedSets;
  final int totalReps;
  final double totalVolumeKg;
  final int xpEarned;
  final bool zeroGapBonusAwarded;
  final int musclesHitCount;
  final int newlyClosedBlindSpots;
}

class ActiveWorkoutState {
  const ActiveWorkoutState({
    this.session,
    this.exerciseOrder = const [],
    this.previousSetsByExercise = const {},
    this.sessionXpEarned = 0,
    this.awardedSetIds = const {},
    this.elapsedSeconds = 0,
    this.restRemainingSeconds = 0,
    this.restDurationSeconds = 90,
    this.restActive = false,
    this.initialZeroSubMuscleIds = const {},
    this.isBusy = false,
  });

  final WorkoutSession? session;
  final List<String> exerciseOrder;
  final Map<String, List<LoggedSet>> previousSetsByExercise;
  final int sessionXpEarned;
  final Set<String> awardedSetIds;
  final int elapsedSeconds;
  final int restRemainingSeconds;
  final int restDurationSeconds;
  final bool restActive;
  final Set<String> initialZeroSubMuscleIds;
  final bool isBusy;

  bool get hasActiveSession => session != null;

  int get completedSetsCount =>
      session?.sets.where((s) => s.countsTowardVolume).length ?? 0;

  int get totalCompletedReps => session?.sets
          .where((s) => s.isCompleted)
          .fold<int>(0, (sum, s) => sum + s.reps) ??
      0;

  double get totalVolumeKg => session?.totalVolumeLoadKg ?? 0.0;

  List<LoggedSet> setsForExercise(String exerciseId) {
    final sets = session?.sets
            .where((s) => s.exerciseId == exerciseId)
            .toList(growable: false) ??
        const <LoggedSet>[];
    final sorted = [...sets]..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return sorted;
  }

  ActiveWorkoutState copyWith({
    WorkoutSession? session,
    bool clearSession = false,
    List<String>? exerciseOrder,
    Map<String, List<LoggedSet>>? previousSetsByExercise,
    int? sessionXpEarned,
    Set<String>? awardedSetIds,
    int? elapsedSeconds,
    int? restRemainingSeconds,
    int? restDurationSeconds,
    bool? restActive,
    Set<String>? initialZeroSubMuscleIds,
    bool? isBusy,
  }) {
    return ActiveWorkoutState(
      session: clearSession ? null : (session ?? this.session),
      exerciseOrder: exerciseOrder ?? this.exerciseOrder,
      previousSetsByExercise:
          previousSetsByExercise ?? this.previousSetsByExercise,
      sessionXpEarned: sessionXpEarned ?? this.sessionXpEarned,
      awardedSetIds: awardedSetIds ?? this.awardedSetIds,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      restRemainingSeconds: restRemainingSeconds ?? this.restRemainingSeconds,
      restDurationSeconds: restDurationSeconds ?? this.restDurationSeconds,
      restActive: restActive ?? this.restActive,
      initialZeroSubMuscleIds:
          initialZeroSubMuscleIds ?? this.initialZeroSubMuscleIds,
      isBusy: isBusy ?? this.isBusy,
    );
  }
}

final activeWorkoutControllerProvider =
    NotifierProvider<ActiveWorkoutController, ActiveWorkoutState>(
  ActiveWorkoutController.new,
);

class ActiveWorkoutController extends Notifier<ActiveWorkoutState> {
  Timer? _elapsedTimer;
  Timer? _restTimer;

  WorkoutRepository get _workoutRepo => ref.read(workoutRepositoryProvider);
  GamificationRepository get _gamificationRepo =>
      ref.read(gamificationRepositoryProvider);
  XpRankEngine get _xpEngine => ref.read(xpRankEngineProvider);

  @override
  ActiveWorkoutState build() {
    ref.onDispose(() {
      _elapsedTimer?.cancel();
      _restTimer?.cancel();
    });
    final defaultRest =
        ref.read(userPreferencesProvider).valueOrNull?.defaultRestSeconds ?? 90;
    return ActiveWorkoutState(restDurationSeconds: defaultRest);
  }

  Future<void> startEmptyWorkout({String name = 'Quick Workout'}) async {
    await _startSessionInternal(name: name);
  }

  Future<void> startFromRoutine(WorkoutRoutine routine) async {
    await _startSessionInternal(
      name: routine.name,
      routineId: routine.id,
      routineExercises: routine.exercises,
    );
  }

  Future<void> startWithExercise(
    Exercise exercise, {
    String? sessionName,
    int initialSets = 3,
  }) async {
    if (state.session == null) {
      await _startSessionInternal(
        name: sessionName ?? '${exercise.name} Session',
      );
    }
    await addExercise(exercise, initialSets: initialSets);
  }

  Future<void> resumeSession(WorkoutSession session) async {
    final orderedIds = <String>[];
    for (final s in session.sets) {
      if (!orderedIds.contains(s.exerciseId)) {
        orderedIds.add(s.exerciseId);
      }
    }

    final prevMap = <String, List<LoggedSet>>{};
    for (final exId in orderedIds) {
      prevMap[exId] = await _workoutRepo.getLastLoggedSetsForExercise(exId);
    }

    final zeroIds = _currentZeroSubMuscleIds();
    final elapsed = DateTime.now().difference(session.startedAt).inSeconds;
    final defaultRest =
        ref.read(userPreferencesProvider).valueOrNull?.defaultRestSeconds ?? 90;

    state = ActiveWorkoutState(
      session: session,
      exerciseOrder: orderedIds,
      previousSetsByExercise: prevMap,
      awardedSetIds: {
        for (final s in session.sets)
          if (s.countsTowardVolume) s.id,
      },
      elapsedSeconds: elapsed < 0 ? 0 : elapsed,
      restDurationSeconds: defaultRest,
      initialZeroSubMuscleIds: zeroIds,
    );
    _ensureElapsedTimer();
  }

  Future<void> _startSessionInternal({
    required String name,
    String? routineId,
    List<RoutineExercise> routineExercises = const [],
  }) async {
    final zeroIds = _currentZeroSubMuscleIds();
    final defaultRest =
        ref.read(userPreferencesProvider).valueOrNull?.defaultRestSeconds ?? 90;

    final session = await _workoutRepo.startSession(
      name: name,
      routineId: routineId,
      startedAt: DateTime.now(),
    );

    final exercises = ref.read(exercisesProvider).valueOrNull ?? const [];
    final exerciseMap = {for (final e in exercises) e.id: e};

    final orderedIds = <String>[];
    final prevMap = <String, List<LoggedSet>>{};
    final createdSets = <LoggedSet>[];

    final sortedRoutine = [...routineExercises]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    for (final re in sortedRoutine) {
      if (!orderedIds.contains(re.exerciseId)) {
        orderedIds.add(re.exerciseId);
      }
      final prev =
          await _workoutRepo.getLastLoggedSetsForExercise(re.exerciseId);
      prevMap[re.exerciseId] = prev;
      final ex = exerciseMap[re.exerciseId];
      final setCount = re.targetSets.clamp(1, 10);

      for (var i = 0; i < setCount; i++) {
        final prevSet = i < prev.length ? prev[i] : (prev.isNotEmpty ? prev.last : null);
        final logged = LoggedSet(
          id: _uuid.v4(),
          sessionId: session.id,
          exerciseId: re.exerciseId,
          orderIndex: i,
          setType: SetType.working,
          weightKg: prevSet?.weightKg ?? 0.0,
          reps: prevSet?.reps ?? re.targetRepsMin,
          rpe: re.targetRpe,
          isPerArm: prevSet?.isPerArm ?? (ex?.isUnilateral ?? false),
        );
        createdSets.add(logged);
        await _workoutRepo.upsertSet(logged);
      }
    }

    state = ActiveWorkoutState(
      session: session.copyWith(sets: createdSets),
      exerciseOrder: orderedIds,
      previousSetsByExercise: prevMap,
      sessionXpEarned: 0,
      awardedSetIds: const {},
      elapsedSeconds: 0,
      restDurationSeconds: defaultRest,
      restActive: false,
      restRemainingSeconds: 0,
      initialZeroSubMuscleIds: zeroIds,
    );
    _ensureElapsedTimer();
  }

  void renameSession(String newName) {
    final s = state.session;
    if (s == null || newName.trim().isEmpty) return;
    state = state.copyWith(session: s.copyWith(name: newName.trim()));
  }

  Future<void> addExercise(
    Exercise exercise, {
    int initialSets = 3,
  }) async {
    final s = state.session;
    if (s == null) return;

    final prev = await _workoutRepo.getLastLoggedSetsForExercise(exercise.id);
    final updatedOrder = state.exerciseOrder.contains(exercise.id)
        ? state.exerciseOrder
        : [...state.exerciseOrder, exercise.id];
    final updatedPrev = {
      ...state.previousSetsByExercise,
      exercise.id: prev,
    };

    final existingForEx = state.setsForExercise(exercise.id);
    var nextIndex = existingForEx.length;
    final newSets = <LoggedSet>[];

    if (existingForEx.isEmpty) {
      for (var i = 0; i < initialSets; i++) {
        final prevSet =
            i < prev.length ? prev[i] : (prev.isNotEmpty ? prev.last : null);
        final logged = LoggedSet(
          id: _uuid.v4(),
          sessionId: s.id,
          exerciseId: exercise.id,
          orderIndex: nextIndex++,
          setType: SetType.working,
          weightKg: prevSet?.weightKg ?? 0.0,
          reps: prevSet?.reps ?? 10,
          isPerArm: prevSet?.isPerArm ?? exercise.isUnilateral,
        );
        newSets.add(logged);
        await _workoutRepo.upsertSet(logged);
      }
    }

    state = state.copyWith(
      session: s.copyWith(sets: [...s.sets, ...newSets]),
      exerciseOrder: updatedOrder,
      previousSetsByExercise: updatedPrev,
    );
  }

  Future<void> removeExercise(String exerciseId) async {
    final s = state.session;
    if (s == null) return;

    final toRemove = s.sets.where((set) => set.exerciseId == exerciseId).toList();
    for (final set in toRemove) {
      await _workoutRepo.deleteSet(set.id);
    }

    final remaining = s.sets.where((set) => set.exerciseId != exerciseId).toList();
    final updatedOrder =
        state.exerciseOrder.where((id) => id != exerciseId).toList();

    state = state.copyWith(
      session: s.copyWith(sets: remaining),
      exerciseOrder: updatedOrder,
    );
  }

  Future<void> addSet(String exerciseId) async {
    final s = state.session;
    if (s == null) return;

    final current = state.setsForExercise(exerciseId);
    final prev = state.previousSetsByExercise[exerciseId] ?? const [];
    final template =
        current.isNotEmpty ? current.last : (prev.isNotEmpty ? prev.last : null);

    final newSet = LoggedSet(
      id: _uuid.v4(),
      sessionId: s.id,
      exerciseId: exerciseId,
      orderIndex: current.length,
      setType: SetType.working,
      weightKg: template?.weightKg ?? 0.0,
      reps: template?.reps ?? 10,
      rpe: template?.rpe,
      isPerArm: template?.isPerArm ?? false,
    );

    await _workoutRepo.upsertSet(newSet);
    state = state.copyWith(
      session: s.copyWith(sets: [...s.sets, newSet]),
    );
  }

  Future<void> deleteSet(String setId) async {
    final s = state.session;
    if (s == null) return;

    await _workoutRepo.deleteSet(setId);
    final updated = s.sets.where((set) => set.id != setId).toList();
    state = state.copyWith(session: s.copyWith(sets: updated));
  }

  Future<void> updateSet(LoggedSet updatedSet) async {
    final s = state.session;
    if (s == null) return;

    await _workoutRepo.upsertSet(updatedSet);
    final updatedSets = [
      for (final item in s.sets) item.id == updatedSet.id ? updatedSet : item,
    ];
    state = state.copyWith(session: s.copyWith(sets: updatedSets));
  }

  Future<void> toggleExercisePerArm(String exerciseId, bool isPerArm) async {
    final s = state.session;
    if (s == null) return;

    final updatedSets = <LoggedSet>[];
    for (final set in s.sets) {
      if (set.exerciseId == exerciseId) {
        final modified = set.copyWith(isPerArm: isPerArm);
        await _workoutRepo.upsertSet(modified);
        updatedSets.add(modified);
      } else {
        updatedSets.add(set);
      }
    }
    state = state.copyWith(session: s.copyWith(sets: updatedSets));
  }

  Future<int> toggleSetCompleted(LoggedSet set) async {
    final s = state.session;
    if (s == null) return 0;

    final nextCompleted = !set.isCompleted;
    final updated = set.copyWith(
      isCompleted: nextCompleted,
      completedAt: nextCompleted ? DateTime.now() : null,
      clearCompletedAt: !nextCompleted,
    );

    await _workoutRepo.upsertSet(updated);
    final updatedSets = [
      for (final item in s.sets) item.id == set.id ? updated : item,
    ];

    var gainedXp = 0;
    final awarded = {...state.awardedSetIds};

    if (nextCompleted &&
        updated.countsTowardVolume &&
        !awarded.contains(updated.id)) {
      final streak = ref.read(streakWeeksProvider);
      gainedXp = _xpEngine.calculateSetXp(updated, streakWeeks: streak);
      if (gainedXp > 0) {
        awarded.add(updated.id);
        await _gamificationRepo.addXpEvent(
          XpEvent(
            id: _uuid.v4(),
            type: XpEventType.workingSet,
            amount: gainedXp,
            description: 'Completed ${updated.setType.name} set',
            createdAt: DateTime.now(),
            sessionId: s.id,
          ),
        );
      }
      startRestTimer();
      unawaited(HapticFeedback.lightImpact());
    }

    state = state.copyWith(
      session: s.copyWith(sets: updatedSets),
      sessionXpEarned: state.sessionXpEarned + gainedXp,
      awardedSetIds: awarded,
    );
    return gainedXp;
  }

  Future<int> completeAllSetsForExercise(String exerciseId) async {
    final sets = state.setsForExercise(exerciseId);
    var totalXp = 0;
    for (final set in sets) {
      if (!set.isCompleted) {
        totalXp += await toggleSetCompleted(set);
      }
    }
    return totalXp;
  }

  void setRestDuration(int seconds) {
    final safe = seconds.clamp(15, 600);
    state = state.copyWith(
      restDurationSeconds: safe,
      restRemainingSeconds: state.restActive ? safe : 0,
    );
  }

  void startRestTimer([int? durationSeconds]) {
    _restTimer?.cancel();
    final target = (durationSeconds ?? state.restDurationSeconds).clamp(15, 600);
    state = state.copyWith(
      restDurationSeconds: target,
      restRemainingSeconds: target,
      restActive: true,
    );
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = state.restRemainingSeconds - 1;
      if (remaining <= 0) {
        timer.cancel();
        state = state.copyWith(restRemainingSeconds: 0, restActive: false);
        unawaited(HapticFeedback.mediumImpact());
      } else {
        state = state.copyWith(restRemainingSeconds: remaining);
      }
    });
  }

  void adjustRestTimer(int deltaSeconds) {
    if (!state.restActive && deltaSeconds > 0) {
      startRestTimer(state.restDurationSeconds + deltaSeconds);
      return;
    }
    final next = state.restRemainingSeconds + deltaSeconds;
    if (next <= 0) {
      stopRestTimer();
    } else {
      state = state.copyWith(restRemainingSeconds: next.clamp(1, 600));
    }
  }

  void stopRestTimer() {
    _restTimer?.cancel();
    state = state.copyWith(restRemainingSeconds: 0, restActive: false);
  }

  Future<WorkoutFinishSummary?> finishWorkout() async {
    final s = state.session;
    if (s == null) return null;

    state = state.copyWith(isBusy: true);
    _elapsedTimer?.cancel();
    _restTimer?.cancel();

    final endedAt = DateTime.now();
    final finished = await _workoutRepo.finishSession(s.id, endedAt: endedAt);

    final streak = ref.read(streakWeeksProvider);
    var bonusXp = 0;

    if (finished.completedWorkingSetCount > 0) {
      final completionXp = (XpRankEngine.baseWorkoutCompleteXp *
              (1.0 + _xpEngine.streakBoostPercent(streak) / 100.0))
          .round();
      bonusXp += completionXp;
      await _gamificationRepo.addXpEvent(
        XpEvent(
          id: _uuid.v4(),
          type: XpEventType.workoutCompleted,
          amount: completionXp,
          description: 'Finished ${finished.name}',
          createdAt: endedAt,
          sessionId: finished.id,
        ),
      );
    }

    // Check which muscles were hit during this session and whether all 28
    // sub-muscles now have weekly volume (zero-gap bonus).
    final exercises = ref.read(exercisesProvider).valueOrNull ?? const [];
    final exerciseMap = {for (final e in exercises) e.id: e};
    final hitSubMuscles = <String>{};
    final hitGroups = <String>{};
    for (final set in finished.sets) {
      if (!set.countsTowardVolume) continue;
      final ex = exerciseMap[set.exerciseId];
      if (ex == null) continue;
      for (final mw in ex.muscleWeights) {
        hitSubMuscles.add(mw.subMuscleId);
        final group = AnatomyIds.subMuscleToGroup[mw.subMuscleId];
        if (group != null) hitGroups.add(group);
      }
    }

    final closedBlindSpots =
        state.initialZeroSubMuscleIds.intersection(hitSubMuscles).length;

    final currentZeroIds = _currentZeroSubMuscleIds();
    final remainingZerosAfter = currentZeroIds.difference(hitSubMuscles);
    var awardedZeroGap = false;
    if (finished.completedWorkingSetCount > 0 &&
        state.initialZeroSubMuscleIds.isNotEmpty &&
        remainingZerosAfter.isEmpty) {
      final zeroGapXp = _xpEngine.calculateZeroGapBonus(streakWeeks: streak);
      bonusXp += zeroGapXp;
      awardedZeroGap = true;
      await _gamificationRepo.addXpEvent(
        XpEvent(
          id: _uuid.v4(),
          type: XpEventType.zeroGapBonus,
          amount: zeroGapXp,
          description: 'Zero-gap weekly anatomy bonus',
          createdAt: endedAt,
          sessionId: finished.id,
        ),
      );
    }

    final summary = WorkoutFinishSummary(
      sessionName: finished.name,
      duration: Duration(seconds: state.elapsedSeconds),
      completedSets: finished.completedWorkingSetCount,
      totalReps: finished.sets
          .where((set) => set.isCompleted)
          .fold<int>(0, (sum, set) => sum + set.reps),
      totalVolumeKg: finished.totalVolumeLoadKg,
      xpEarned: state.sessionXpEarned + bonusXp,
      zeroGapBonusAwarded: awardedZeroGap,
      musclesHitCount: hitGroups.length,
      newlyClosedBlindSpots: closedBlindSpots,
    );

    final defaultRest =
        ref.read(userPreferencesProvider).valueOrNull?.defaultRestSeconds ?? 90;
    state = ActiveWorkoutState(restDurationSeconds: defaultRest);
    return summary;
  }

  Future<void> discardWorkout() async {
    final s = state.session;
    _elapsedTimer?.cancel();
    _restTimer?.cancel();
    if (s != null) {
      await _workoutRepo.deleteSession(s.id);
    }
    final defaultRest =
        ref.read(userPreferencesProvider).valueOrNull?.defaultRestSeconds ?? 90;
    state = ActiveWorkoutState(restDurationSeconds: defaultRest);
  }

  Set<String> _currentZeroSubMuscleIds() {
    final stats = ref.read(subMuscleStatsProvider);
    return {
      for (final entry in stats.entries)
        if (entry.value.status == VolumeStatus.zero) entry.key,
    };
  }

  void _ensureElapsedTimer() {
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final s = state.session;
      if (s == null) return;
      final secs = DateTime.now().difference(s.startedAt).inSeconds;
      state = state.copyWith(elapsedSeconds: secs < 0 ? 0 : secs);
    });
  }
}
