import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';
import '../../core/domain/engines/muscle_mastery_engine.dart';
import '../../core/domain/entities/mastery_entities.dart';
import '../../core/domain/entities/preferences_entities.dart';

/// Pure Dart per-muscle mastery calculation engine (`Lvl 1–50`).
final muscleMasteryEngineProvider = Provider<MuscleMasteryEngine>(
  (ref) => const MuscleMasteryEngine(),
);

/// Mastery stats (`Lvl 1–50`) for all 11 canonical major muscle groups.
final muscleGroupMasteryProvider =
    Provider<Map<String, MuscleMasteryStats>>((ref) {
  final engine = ref.watch(muscleMasteryEngineProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
  final prefs =
      ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;

  return engine.computeMuscleGroupMastery(
    sessions: sessions,
    exercises: exercises,
    countingMode: prefs.volumeCountingMode,
  );
});

/// Mastery stats (`Lvl 1–50`) for all 28 canonical sub-muscles.
final subMuscleMasteryProvider =
    Provider<Map<String, MuscleMasteryStats>>((ref) {
  final engine = ref.watch(muscleMasteryEngineProvider);
  final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
  final exercises = ref.watch(exercisesProvider).valueOrNull ?? const [];
  final prefs =
      ref.watch(userPreferencesProvider).valueOrNull ?? UserPreferences.defaults;

  return engine.computeSubMuscleMastery(
    sessions: sessions,
    exercises: exercises,
    countingMode: prefs.volumeCountingMode,
  );
});

/// Currently spotlighted/isolated muscle group ID on the Body Map stage, or
/// `null` when showing the full body.
final isolatedMuscleGroupProvider = StateProvider<String?>((ref) => null);

/// Whether floating 3D/2D blind-spot marker beacons are shown over zero-set
/// sub-muscles.
final showBlindSpotMarkersProvider = StateProvider<bool>((ref) => true);

/// Active athletic silhouette preset persisted inside [UserPreferences].
final physiquePresetProvider = Provider<PhysiquePreset>((ref) {
  final prefs = ref.watch(userPreferencesProvider).valueOrNull;
  return prefs?.physiquePreset ?? PhysiquePreset.male;
});
