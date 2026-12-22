# STRIVE — Phase 2 Continuation Handoff Blueprint

> **Purpose:** Self-contained, agent-ready engineering blueprint for implementing **Phase 2** (and preparing **Phases 3–4**) of **STRIVE** with zero missing context. Any orchestrator or parallel subagent should be able to execute its assigned workstream directly from this document.
>
> **Companion Spec:** [docs.md](docs.md) (Master Product & Architecture Spec)

---

## 1. Project Ground Truth & Quick Commands

| Property | Value |
|---|---|
| **Display Brand Name** | **STRIVE** (`AppBrand.name` in `lib/app/app_brand.dart`) |
| **Tagline** | *"Train every muscle. Master every metric."* (`AppBrand.tagline`) |
| **Backup App ID** | `'strive'` (`AppBrand.backupAppId`; JSON import remains backward-compatible with legacy `'myoforge'` payloads) |
| **Repository Path** | `/home/anish/main/projects/myoforge` *(directory name intentionally preserved)* |
| **Dart Package Name** | `myoforge` (`package:myoforge/...` imports intentionally preserved) |
| **Android Label / iOS Display Name** | `STRIVE` (`android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist`) |
| **Branding Asset Folder** | `assets/branding/` (declared in `pubspec.yaml`; ready for STRIVE icon assets) |
| **Local Storage Names (Do Not Rename)** | SQLite: `myoforge.sqlite` · SharedPreferences key: `myoforge.user_preferences.v1` *(preserved to avoid orphaning existing on-device data)* |
| **Toolchain** | Flutter `3.47.7` (stable) · Dart `3.13.5` · Riverpod `^2.6.1` · GoRouter `^14.8.1` · Drift `^2.26.0` · `fl_chart` `^0.70.2` · `webview_flutter` `^4.10.0` |
| **Target Platforms** | Android (`minSdk = 23`), iOS (`15.0+` via SwiftPM, compatible with `14.0+`) |

### Phase 1 Verified Baseline Metrics
- **Muscle Groups:** `11` canonical groups (`AnatomyIds.allGroups`)
- **Sub-Muscles:** `28` canonical sub-muscles (`AnatomyIds.allSubMuscles`)
- **Curated Exercises:** `129` seeded exercises (`lib/core/data/seeds/exercise_seed_data.dart`, ≥ 3 primary exercises per sub-muscle)
- **Starter Routines:** `3` (`Balanced Full Body`, `Upper / Lower Split`, `Push / Pull / Legs`)
- **Offline 3D Viewer:** `assets/body3d/body_viewer.html` (**514.4 KB** self-contained HTML/WebGL bundle)
- **Drift Schema Version:** `1` (9 tables)
- **Test Baseline:** `37` passing tests (unit, data layer, BodyMap widget, and 3 E2E widget integration tests at `390×844` viewport) — re-verify after every workstream.
- **Static Analysis:** `flutter analyze` = **0 issues**

### Quick Verification & Build Commands
```bash
# Install Dart/Flutter dependencies
flutter pub get

# Static analysis gate (MUST be 0 issues)
flutter analyze

# Full unit, widget, and E2E test suite
flutter test

# Regenerate Drift database code after ANY edit to tables.dart or app_database.dart
dart run build_runner build --delete-conflicting-outputs

# Rebuild offline 3D Three.js viewer -> assets/body3d/body_viewer.html
cd body3d_src && npm install && node build.mjs
```

---

## 2. Non-Negotiable Architecture Invariants

Every Phase 2–4 change **MUST** preserve all 5 invariants below:

1. **Strict Modular Storage Boundary:**
   - `lib/core/domain/**`, `lib/core/repositories/**`, `lib/app/providers/**`, and `lib/features/**` **MUST NEVER** import `drift`, `sqlite3`, `shared_preferences`, or anything from `lib/core/data/**`.
   - **Only `lib/main.dart`** imports `DataLayerBundle` to wire concrete repositories into `ProviderScope` overrides (plus test harnesses).
   - Pure Dart brand constants live in `lib/app/app_brand.dart` (zero Flutter imports) and are referenced by `main.dart`, UI headers, settings copy, and `JsonBackupRepository`.
   - Pure domain engines (`lib/core/domain/engines/**`) must remain deterministic pure Dart and accept an optional `DateTime? now` parameter so tests never flake.

2. **Canonical SI Metric Persistence:**
   - Persist **all** measurements in SI metric units (`kg`, `km`, `cm`, `kcal`).
   - `LoggedSet.weightKg` is always kilograms (`double`).
   - Convert and format **strictly at the UI boundary** via `UnitConverter` (`lib/core/domain/engines/unit_converter.dart`) driven by `UserPreferences`.

3. **11-Group / 28-Sub-Muscle Canonical ID Parity:**
   - Exact IDs in `AnatomyIds` (`lib/core/domain/anatomy_ids.dart`) must match **1-to-1** across:
     - `lib/core/data/seeds/anatomy_seed_data.dart`
     - `lib/core/data/seeds/exercise_seed_data.dart`
     - `body3d_src/src/anatomy.js` (mesh `userData.subMuscleId` keys)
     - `lib/features/body_map/body_heatmap_2d_widget.dart`

4. **OLED Dark Athletic Design System & Selective Gradient Policy:**
   - Root canvas `#05070B` (`AppColors.oledBackground`), cards `#0C1018` (`surfaceBase`) / `#131924` (`surfaceElevated`) with crisp 1px `#222B3B` (`borderSubtle`) borders.
   - Reserve `AppGradients` (`obsidianHero`, `kineticEmerald`, `moltenAmber`, `rankObsidian`, `surfaceSheen`) strictly for focal CTAs, hero/rank banners, XP bars, streak badges, and 3D stage rim sheen. **Never** put gradients on routine list cards, exercise rows, settings tiles, or bottom navigation backgrounds.
   - Use sentence case across headers/buttons/tabs and apply `AppTypography.tabularFeatures` (`FontFeature.tabularFigures()`) on every numeric readout (weights, reps, sets, timers, RPE, percentages, e1RM, XP).

5. **Atomic Commits & Verification Bar:**
   - Subagents leave clean working-tree edits (orchestrator creates atomic commits unless explicitly instructed otherwise).
   - Required gate before handoff: `flutter analyze` = **0 issues**, all existing + new tests pass, widget tests verified at **`390×844`** mobile viewport with zero overflow exceptions.

---

## 3. Exact Phase 1 Codebase Map & Extension Points

### Key Existing Files
| Layer | File | Primary Responsibility & Phase 2 Extension Point |
|---|---|---|
| **Brand** | `lib/app/app_brand.dart` | `AppBrand.name`, `AppBrand.tagline`, `AppBrand.backupAppId` |
| **Composition Root** | `lib/main.dart` | Opens `DataLayerBundle.openLocal()`, overrides all 5 repo providers, mounts `StriveApp` |
| **Routing** | `lib/app/router.dart` | GoRouter 5-tab `StatefulShellRoute` (`/today`, `/body-map`, `/train`, `/audit`, `/profile`) + pushed routes (`/workout/active`, `/routines/builder`, `/exercises`, `/settings`) |
| **State / DI** | `lib/app/providers/app_providers.dart` | Repo providers, engine providers, stream providers, derived analytics, `ActiveWorkoutController` + `ActiveWorkoutState` |
| **Theme** | `lib/app/theme/{app_colors,app_theme,app_typography}.dart` | `AppColors`, `AppGradients`, `AppTheme.dark`, `AppTypography` |
| **Anatomy IDs** | `lib/core/domain/anatomy_ids.dart` | Canonical 11 group IDs, 28 sub-muscle IDs, display names, lookup maps |
| **Entities** | `lib/core/domain/entities/{anatomy,workout,analytics,preferences}_entities.dart` | Immutable value objects with `copyWith`, `==`/`hashCode`, JSON helpers |
| **Pure Engines** | `lib/core/domain/engines/` | `MuscleVolumeEngine`, `RecoveryEngine`, `ImbalanceAnalyzer`, `MuscleAuditEngine`, `XpRankEngine`, `UnitConverter` |
| **Repo Contracts** | `lib/core/repositories/` | `AnatomyRepository`, `WorkoutRepository`, `PreferencesRepository`, `GamificationRepository`, `BackupRepository` |
| **Drift DB & Tables** | `lib/core/data/database/{app_database.dart,tables.dart,app_database.g.dart}` | `schemaVersion = 1`, `PRAGMA foreign_keys = ON`, `watchTables(...)` reactive helper |
| **Repo Adapters** | `lib/core/data/repositories/` | `DriftAnatomyRepository`, `DriftWorkoutRepository`, `DriftGamificationRepository`, `SharedPrefsPreferencesRepository`, `JsonBackupRepository` |
| **Seeds** | `lib/core/data/seeds/` | `anatomy_seed_data.dart` (11/28), `exercise_seed_data.dart` (129), `starter_routines_seed.dart` (3 + idempotent `DatabaseSeeder`) |
| **Shared Widgets** | `lib/core/widgets/athletic_widgets.dart` | `ObsidianCard`, `GradientAccentButton`, `MetricPill`, `SectionHeader` |
| **Body Map UI** | `lib/features/body_map/` | `body_map_view.dart`, `body_heatmap_3d_widget.dart`, `body_heatmap_2d_widget.dart`, `body_map_colors.dart`, `muscle_inspector_sheet.dart` |
| **3D Source** | `body3d_src/src/{anatomy.js,main.js}` + `build.mjs` | Procedural 28 sub-muscle WebGL scene compiled via esbuild to `assets/body3d/body_viewer.html` |
| **Workout UI** | `lib/features/workout/` | `train_screen.dart`, `active_workout_screen.dart`, `exercise_picker_sheet.dart`, `routine_builder_screen.dart` |
| **Exercises UI** | `lib/features/exercises/exercise_library_screen.dart` | Search/filter all 129 exercises + anatomy metadata |
| **Gamification UI** | `lib/features/gamification/{audit_screen,profile_screen}.dart` | 11-muscle balance checklist, 28 sub-muscle breakdown, `fl_chart` volume bar chart, XP ledger, history |
| **Today & Settings** | `lib/features/today/today_screen.dart`, `lib/features/settings/settings_screen.dart` | Dashboard hero banner, quick starts, blind-spot card, unit preferences, JSON backup export/import |

### Existing Riverpod Providers (`lib/app/providers/app_providers.dart`)
- **Repositories:** `anatomyRepositoryProvider`, `workoutRepositoryProvider`, `preferencesRepositoryProvider`, `gamificationRepositoryProvider`, `backupRepositoryProvider`
- **Engines:** `recoveryEngineProvider`, `muscleVolumeEngineProvider`, `imbalanceAnalyzerProvider`, `muscleAuditEngineProvider`, `xpRankEngineProvider`
- **Streams:** `muscleGroupsProvider`, `subMusclesProvider` (derived), `exercisesProvider`, `sessionsProvider`, `routinesProvider`, `userPreferencesProvider`, `totalXpProvider`, `xpEventsProvider`
- **UI Filters:** `selectedTimeWindowProvider` (`HeatmapTimeWindow`), `selectedHeatmapModeProvider` (`HeatmapDisplayMode`)
- **Derived Analytics:** `subMuscleStatsProvider`, `muscleGroupStatsProvider`, `imbalanceAlertsProvider`, `auditGapsProvider`, `coverageScoreProvider`, `liveBalanceScoreProvider`, `streakWeeksProvider`, `rankProgressProvider`, `activeWorkoutSessionProvider`, `exercisesForSubMuscleProvider`
- **Controller:** `activeWorkoutControllerProvider` (`NotifierProvider<ActiveWorkoutController, ActiveWorkoutState>`)

### Existing Repository Contracts (`lib/core/repositories/`)
- **`AnatomyRepository`:** `watchMuscleGroups()`, `getMuscleGroups()`, `getSubMuscles({muscleGroupId})`, `watchExercises()`, `searchExercises(query, {muscleGroupId, subMuscleId, equipment})`, `getExercisesForSubMuscle(subMuscleId, {primaryOnly})`, `upsertCustomExercise(exercise)`
- **`WorkoutRepository`:** `watchSessions()`, `getSessionsInRange(start, end)`, `getSessionById(sessionId)`, `startSession({name, routineId, startedAt, notes})`, `finishSession(sessionId, {endedAt, notes})`, `deleteSession(sessionId)`, `upsertSet(set)`, `deleteSet(setId)`, `watchRoutines()`, `saveRoutine(routine)`, `deleteRoutine(routineId)`, `getLastLoggedSetsForExercise(exerciseId)`
- **`PreferencesRepository`:** `watchPreferences()`, `getPreferences()`, `updatePreferences(preferences)`
- **`GamificationRepository`:** `watchXpEvents()`, `getXpEvents()`, `addXpEvent(event)`, `watchTotalXp()`
- **`BackupRepository`:** `exportAllToJson()`, `importFromJson(jsonPayload)`

### Existing Drift Schema v1 Tables (`lib/core/data/database/tables.dart`)
| Table Name | Drift Class | Primary Key | Notes |
|---|---|---|---|
| `muscle_groups` | `MuscleGroupsTable` | `{id}` | 11 rows (`sortOrder`, `isAnteriorDefault`) |
| `sub_muscles` | `SubMusclesTable` | `{id}` | 28 rows (FK `muscle_group_id` cascade) |
| `exercises` | `ExercisesTable` | `{id}` | 129 seeded + custom (`isCustom`, `isUnilateral`, `isBodyweight`) |
| `exercise_muscle_weights` | `ExerciseMuscleWeightsTable` | `{exerciseId, subMuscleId}` | Fractional `weightFactor`, `role` |
| `workout_routines` | `WorkoutRoutinesTable` | `{id}` | Routine header metadata |
| `routine_exercises` | `RoutineExercisesTable` | `{routineId, orderIndex}` | `targetSets`, `targetRepsMin/Max`, `restSeconds`, `targetRpe`, `notes` |
| `workout_sessions` | `WorkoutSessionsTable` | `{id}` | `startedAtMs`, `endedAtMs` (null = active), FK `routineId` setNull |
| `logged_sets` | `LoggedSetsTable` | `{id}` | `weightKg` (canonical SI), `reps`, `rpe`, `isPerArm`, `isCompleted`, `completedAtMs`, `notes` |
| `xp_events` | `XpEventsTable` | `{id}` | Immutable ledger (`type`, `amount`, `description`, `createdAtMs`, FK `sessionId` setNull) |

### Exact 3D Viewer JS Bridge Contract (`body3d_src/src/main.js` ↔ `body_heatmap_3d_widget.dart`)
**Flutter → WebView (`runJavaScript`):**
```js
// 1. Update colors, intensities, selection, and gap pulse for all 28 sub-muscles.
// Note: Flutter double-encodes JSON string (jsonEncode(jsonEncode(payload))); JS accepts string or object.
window.updateHeatmap({
  mode: "volume",          // "volume" | "recovery"
  highlightGaps: false,    // boolean (pulses zero-set muscles in volume mode)
  selectedId: null,        // subMuscleId string | null
  muscles: {
    rear_delt: {
      status: "zero",              // "zero" | "low" | "optimal" | "high"
      effectiveWeeklySets: 0.0,    // double
      recoveryPercent: 100.0,      // double (0..100)
      sets: 0.0,                   // alias of effectiveWeeklySets
      value: 0.0,                  // normalized 0..1 intensity
      color: "#262F3E"             // hex from BodyMapColors
    }
    // ... all 28 canonical AnatomyIds sub-muscle keys
  }
});

// 2. Switch rendering mode ("volume" | "recovery")
window.setViewMode("volume");

// 3. Smooth camera transition ("front" | "back" | "left" | "right" | "threeQuarter" | "reset")
window.setCameraPreset("front");

// 4. Highlight sub-muscle & optionally rotate camera toward it
window.selectMuscle("rear_delt", true); // or window.selectMuscle(null) to clear
```

**WebView → Flutter (`MuscleChannel`):**
```json
{ "type": "ready" }
{ "type": "selectMuscle", "subMuscleId": "rear_delt", "muscleGroupId": "shoulders" }
{ "type": "clearSelection" }
{ "type": "error", "message": "WebGL context lost" }
```
*(Note: `body_heatmap_3d_widget.dart` also defensively handles legacy `'muscleSelected'` and `'muscleCleared'` event aliases.)*

---

## 4. Phase 2 Detailed Implementation Workstreams (Parallel-Subagent Ready)

> **Important Schema Coordination Note:** Only **Workstream 2A** modifies `tables.dart`, `app_database.dart`, `app_database.g.dart`, and `json_backup_repository.dart` (bumping Drift `schemaVersion` `1 → 2` and `JsonBackupRepository.currentBackupVersion` `1 → 2`). Run `dart run build_runner build --delete-conflicting-outputs` inside 2A. All other workstreams (2B, 2C, 2D) require **zero DB schema changes** and can execute in parallel!

### Workstream 2A — Progressive Overload Coach, PR Detection, Plate Calculator & Supersets

**Goal:** Turn `ActiveWorkoutScreen` into an intelligent strength coach with double-progression load/rep targets, instant PR celebrations, a barbell plate calculator, and superset grouping.

- **New Files:**
  - `lib/core/domain/engines/overload_coach_engine.dart` (pure Dart)
  - `lib/core/domain/entities/overload_entities.dart` (`OverloadRecommendation`, `OverloadAction`, `PersonalRecord`, `PrType`, `PlateBreakdown`)
  - `lib/features/workout/plate_calculator_sheet.dart`
  - `test/core/overload_coach_engine_test.dart`
- **Modified Files:**
  - `lib/core/domain/entities/workout_entities.dart` — add nullable `String? supersetGroupId` to `LoggedSet` and `RoutineExercise` (update `copyWith`, `==`, `hashCode`).
  - `lib/core/data/database/tables.dart` — add `TextColumn get supersetGroupId => text().nullable()();` to `LoggedSetsTable` and `RoutineExercisesTable`.
  - `lib/core/data/database/app_database.dart` — bump `schemaVersion => 2` and implement `onUpgrade`:
    ```dart
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(loggedSetsTable, loggedSetsTable.supersetGroupId);
        await m.addColumn(routineExercisesTable, routineExercisesTable.supersetGroupId);
      }
    },
    ```
    Then regenerate `app_database.g.dart`.
  - `lib/core/data/repositories/drift_workout_repository.dart` — map `supersetGroupId` in reads/writes.
  - `lib/core/data/repositories/json_backup_repository.dart` — bump `currentBackupVersion = 2`, serialize/deserialize `supersetGroupId`, and accept `version >= 1 && version <= currentBackupVersion` for backward compatibility (also accept legacy `'app': 'myoforge'` and `'strive'`).
  - `lib/core/repositories/workout_repository.dart` — add `Future<List<LoggedSet>> getCompletedSetsForExercise(String exerciseId, {int limit = 200});` (implemented in `DriftWorkoutRepository` ordering newest completed sets first).
  - `lib/features/workout/active_workout_screen.dart` — display next-session target chip per exercise card, live PR badge + snackbar/confetti cue, plate calculator icon button on barbell/EZ-bar exercises, and superset group link/badge (`A1`/`A2`, alternating rest behavior).
  - `lib/app/providers/app_providers.dart` — add `overloadCoachEngineProvider`, PR & recommendation wiring in `ActiveWorkoutController` (award `+25 XP` per newly beaten PR via `XpEventType.personalRecord`, tracking awarded PR types per session to prevent duplicate awards). *(Coordinate this edit last or have 2A own `app_providers.dart` while 2B/2C/2D add their providers in separate feature-scoped provider files!)*
- **Pure Dart Algorithms (`OverloadCoachEngine`):**
  1. **Epley e1RM:** `weightKg * (1 + reps / 30.0)` (for `reps == 1`, return `weightKg`; return `0.0` if `weightKg <= 0 || reps <= 0`).
  2. **Double-Progression Rule:** Given the most recent completed session's working sets for an exercise and target range `[targetRepsMin, targetRepsMax]`:
     - If **all** working sets hit `reps >= targetRepsMax` **and** average/max recorded `rpe <= 8.0` (or `rpe == null`): recommend **Increase Load** (`+2.5 kg` barbell/compound upper, `+5.0 kg` barbell/compound lower, `+2.0 kg` or `+2.5 kg` DB/cable; convert cleanly to nearest plate increment in display unit) and reset target reps to `targetRepsMin`.
     - If working sets are within `[targetRepsMin, targetRepsMax - 1]`: recommend **Add Reps** (same load, `+1 rep` on at least first working set).
     - If reps dropped below `targetRepsMin` or `rpe >= 9.5`: recommend **Hold / Consolidate** (same load & target reps, note fatigue).
  3. **PR Detection:** Compare a newly completed working set (`weightKg > 0 && reps > 0`) against all prior completed sets for the same exercise across 4 `PrType` dimensions:
     - `PrType.weight` (strictly higher `weightKg`)
     - `PrType.reps` (strictly higher `reps` at `>=` same `weightKg`)
     - `PrType.volume` (strictly higher `volumeLoadKg` on a single set)
     - `PrType.e1rm` (strictly higher Epley e1RM)
     - Return list of beaten PRs; award **`+25 XP` bonus** (note: `XpRankEngine.basePrBonusXp` is currently `100` — confirm whether PR bonus per beaten record uses a dedicated `perSetPrBonusXp = 25` constant so multiple PR types in one session stay balanced).
  4. **Plate Calculator (`computePlateBreakdown`):**
     - Supports `WeightUnit.kg` (default bar `20.0 kg`, standard plates `[25, 20, 15, 10, 5, 2.5, 1.25]`) and `WeightUnit.lb` (default bar `45.0 lb`, standard plates `[45, 35, 25, 10, 5, 2.5]`).
     - Computes greedy per-side plate stack, achievable total, and exact remainder warning if target weight isn't exactly loadable.
- **Required Tests:**
  - Epley e1RM edge cases (`reps = 0, 1, 5, 10, 12`).
  - Double-progression transitions (increase load at top of range + RPE ≤ 8.0, hold when RPE = 9.0, add reps mid-range).
  - All 4 PR types detected accurately without false positives on warm-up sets.
  - Plate calculator exact stacks and remainder handling in both `kg` and `lb`.
  - Drift v1 → v2 schema migration test preserving existing sessions/sets/routines with `supersetGroupId == null`.
  - Backup JSON v1 import into v2 repository and v2 roundtrip preserving `supersetGroupId`.

---

### Workstream 2B — Routine Balance Simulator & Expanded Program Library

**Goal:** Let users preview weekly muscle volume & imbalances *before* saving a routine, fix 0-set blind spots in 1 tap, and pick from proven multi-day program templates.

- **New Files:**
  - `lib/core/domain/engines/routine_simulator_engine.dart` (pure Dart — reuses `MuscleVolumeEngine.classifyVolume` & `ImbalanceAnalyzer`)
  - `lib/core/data/seeds/program_templates_seed.dart` (expanded library — does **not** break existing 3 seeded routines asserted by `test/core/data_layer_test.dart`!)
  - `lib/features/workout/widgets/routine_balance_simulator_card.dart`
  - `lib/features/workout/program_library_sheet.dart`
  - `test/core/routine_simulator_engine_test.dart`
- **Modified Files:**
  - `lib/features/workout/routine_builder_screen.dart` — embed `RoutineBalanceSimulatorCard` (updates live as exercises/sets change) + 1-tap **"Auto-Fix Gaps"** action button that suggests/appends optimal primary exercises covering uncovered sub-muscles.
  - `lib/features/workout/train_screen.dart` — add a `"Browse programs"` card/action opening `ProgramLibrarySheet` (so users can clone an entire multi-day split into their routines in 1 tap).
- **Algorithms & Templates:**
  - **`RoutineSimulatorEngine.simulate(...)`:** Takes candidate `List<RoutineExercise>`, optional sibling routines (to preview full-week split balance!), `List<Exercise>`, `List<SubMuscle>`, `VolumeCountingMode`, and optional `daysPerWeekMultiplier`. Outputs projected per-sub-muscle `SubMuscleStats`, projected `MuscleGroupStats`, projected `coverageScore` (`0–100`), zero-set sub-muscle IDs, and projected `ImbalanceAlert` list from `ImbalanceAnalyzer`.
  - **1-Tap Auto-Fix (`suggestGapFixes`):** For each uncovered/under-dosed sub-muscle (prioritizing common blind spots: `rear_delt`, `mid_back`, `soleus`, `brachialis`, `hamstrings_outer`, `obliques`, `glute_med`, `lower_chest`, `upper_chest`), pick the highest-weight-factor primary exercise not already in the routine, optionally filtering by equipment preference, and return recommended `RoutineExercise` additions (`targetSets: 3, targetRepsMin: 10, targetRepsMax: 15, restSeconds: 60`).
  - **Expanded Starter Split Templates (cloned via `WorkoutRepository.saveRoutine`):**
    1. **4-Day Upper / Lower** (`Upper A`, `Lower A`, `Upper B`, `Lower B`)
    2. **6-Day Push / Pull / Legs** (`Push A`, `Pull A`, `Legs A`, `Push B`, `Pull B`, `Legs B`)
    3. **3-Day Full Body** (`Full Body A`, `Full Body B`, `Full Body C`)
    4. **4-Day Torso / Limbs** (`Torso A`, `Limbs A`, `Torso B`, `Limbs B`)
- **Required Tests:**
  - Pure unit tests confirming simulation matches fractional vs. `directOnly` counting modes and surfaces imbalances (e.g., push-heavy routine triggers `push_to_pull`).
  - Auto-Fix eliminates zero-set gaps without adding duplicate exercises.
  - Every expanded program template references only valid seeded exercise IDs and achieves high weekly coverage (`>= 85%` across 28 sub-muscles).
  - Widget test on `RoutineBuilderScreen` at `390×844` confirming live simulator updates and 1-tap Auto-Fix with zero overflow.

---

### Workstream 2C — 3D Sculpted Anatomy Upgrades & Per-Muscle Mastery

**Goal:** Elevate the signature 3D physique stage with athletic silhouette presets, muscle-group isolation spotlight, 3D blind-spot markers, and RPG-style per-muscle mastery levels (`Lvl 1–50`).

- **New Files:**
  - `lib/core/domain/engines/muscle_mastery_engine.dart` (pure Dart)
  - `lib/core/domain/entities/mastery_entities.dart` (`MuscleMasteryStats`, `PhysiquePreset`)
  - `lib/features/body_map/body_map_providers.dart` (feature-scoped Riverpod providers so 2C avoids merge conflicts with `app_providers.dart`)
  - `test/core/muscle_mastery_engine_test.dart`
- **Modified Files:**
  - `body3d_src/src/anatomy.js` — add proportional silhouette preset scaling/sculpting (`male` / `female` athletic ecorché proportions: shoulder-to-waist ratio, clavicle width, hip/glute ratio, waist taper) while **keeping all 28 canonical `subMuscleId` keys identical**. Add optional subtle 3D pulsing marker beacons positioned on zero-set blind-spot sub-muscles.
  - `body3d_src/src/main.js` — extend JS bridge with backwards-compatible APIs:
    - `window.setPhysiquePreset("male" | "female")`
    - `window.setIsolatedGroup(muscleGroupIdOrNull)` — smoothly dims all non-matching muscles (low opacity/desaturated slate) and spotlights the selected group.
    - `window.setShowBlindSpotMarkers(boolean)` — toggles floating 3D marker beacons over `status === 'zero'` sub-muscles.
    - Accept optional `physiquePreset`, `isolatedGroupId`, `showBlindSpotMarkers` fields in `window.updateHeatmap(...)`.
  - `assets/body3d/body_viewer.html` — rebuilt via `cd body3d_src && node build.mjs`.
  - `lib/features/body_map/body_heatmap_3d_widget.dart` — expose `physiquePreset`, `isolatedGroupId`, `showBlindSpotMarkers` props and push them over JS bridge (pass gracefully to `BodyHeatmap2DWidget` fallback too).
  - `lib/features/body_map/body_heatmap_2d_widget.dart` — support isolation dimming & silhouette preset rendering in the native 2D canvas fallback.
  - `lib/features/body_map/body_map_view.dart` — add sleek toolbar controls: silhouette toggle (Male/Female), muscle-group spotlight chips, and blind-spot marker toggle.
  - `lib/features/body_map/muscle_inspector_sheet.dart` — display Per-Muscle Mastery badge (`Lvl 1–50`, progress bar to next level, total lifetime effective sets).
  - `lib/core/domain/entities/preferences_entities.dart` — *(optional)* add `physiquePreset` (`'male'` / `'female'`, defaulting to `'male'`) with safe JSON fallback so older prefs deserialize cleanly.
- **Per-Muscle Mastery Algorithm (`MuscleMasteryEngine`):**
  - Purely computed from historical `WorkoutSession` logs (zero extra DB table needed in Phase 2!).
  - Each completed working set contributes `weightFactor * (isHardSet ? 1.15 : 1.0) * 20` mastery XP to each mapped sub-muscle/muscle group (respecting `VolumeCountingMode`).
  - Smooth monotonic curve capped at **Level 50** (e.g., cumulative XP for level `L` = `round(100 * (L - 1)^1.45)` — fast early rewards: Lvl 2 after ~5 effective sets, Lvl 10 after ~120 sets, Lvl 50 for dedicated multi-year mastery).
  - Returns `Map<String, MuscleMasteryStats>` for all 11 muscle groups (and optionally 28 sub-muscles) with `level` (`1..50`), `currentXp`, `xpForNextLevel`, `progress` (`0.0..1.0`), and `lifetimeEffectiveSets`.
- **Required Tests:**
  - `MuscleMasteryEngine` monotonicity, level bounds (`1..50`), zero-history baseline (`Lvl 1`, `0.0` progress), and fractional vs. directOnly parity.
  - `BodyMapView` widget tests at `390×844` verifying silhouette toggle, isolation chip spotlight, blind-spot toggle, and Mastery badge inside `MuscleInspectorSheet`.
  - Rebuild check: `cd body3d_src && node build.mjs` completes cleanly and keeps bundle offline (zero external HTTP URLs).

---

### Workstream 2D — Strength Analytics, e1RM Charts & Deload/Plateau Detector

**Goal:** Give lifters deep progression clarity with per-exercise e1RM & top-set history charts, multi-week volume trendlines, a consistency calendar heatmap, and automated deload/plateau alerts.

- **New Files:**
  - `lib/core/domain/engines/strength_analytics_engine.dart` (pure Dart — computes per-exercise e1RM series, top-set series, weekly volume buckets, and daily consistency map)
  - `lib/core/domain/engines/deload_detector_engine.dart` (pure Dart)
  - `lib/core/domain/entities/strength_analytics_entities.dart` (`ExerciseProgressPoint`, `WeeklyVolumeBucket`, `ConsistencyDay`, `DeloadAlert`, `DeloadReason`)
  - `lib/features/exercises/exercise_detail_screen.dart` (per-exercise e1RM `LineChart`, top-set history list, anatomy weight breakdown, quick-log CTA)
  - `lib/features/gamification/widgets/consistency_heatmap_card.dart` (GitHub-style 12-week training calendar grid using `AppColors` emerald ramp)
  - `lib/features/gamification/widgets/weekly_volume_trend_chart.dart` (`fl_chart` `LineChart`/`BarChart` over 4/8/12 weeks)
  - `lib/features/gamification/analytics_providers.dart` (feature-scoped Riverpod providers avoiding edits to `app_providers.dart`)
  - `test/core/strength_analytics_and_deload_test.dart`
- **Modified Files:**
  - `lib/app/router.dart` — add route `/exercises/:id` pointing to `ExerciseDetailScreen(exerciseId: ...)`. *(Keep route addition minimal & isolated!)*
  - `lib/features/exercises/exercise_library_screen.dart` — tapping an exercise navigates to `/exercises/${exercise.id}`.
  - `lib/features/gamification/profile_screen.dart` — integrate `WeeklyVolumeTrendChart`, `ConsistencyHeatmapCard`, and conditional `DeloadAlert` banner when flagged.
- **Algorithms:**
  - **`StrengthAnalyticsEngine`:**
    - Reuses Epley e1RM (`weightKg * (1 + reps / 30.0)`) per completed non-warmup set. (Keep helper small or import shared `E1rmCalculator` if 2A lands first; otherwise define a pure static helper.)
    - Produces chronological `List<ExerciseProgressPoint>` (best e1RM, best weight×reps top set, total exercise volume kg per session).
    - Produces `List<WeeklyVolumeBucket>` across last `N` weeks (`4`, `8`, `12`) for total sets & total tonnage kg (UI converts via `UnitConverter`).
    - Produces `Map<DateTime, int>` (UTC day key → working sets logged) for the 12-week consistency heatmap.
  - **`DeloadDetectorEngine`:**
    - Accepts `sessions`, `subMuscleStats`, optional `now`.
    - Flags **`DeloadReason.plateau`** when a tracked exercise has ≥ 3 sessions spanning ≥ 21 days with no e1RM improvement (`maxRecent <= maxEarlier * 1.005`) while still logging ≥ 2 working sets per week.
    - Flags **`DeloadReason.fatigue`** when average working-set RPE over the last 14 days is `>= 9.5` (with ≥ 6 RPE-tagged sets) **and** ≥ 3 major muscle groups show `recoveryPercent < 55.0`.
    - Returns prioritized `List<DeloadAlert>` with actionable guidance (e.g., *"Reduce volume by 40–50% or cap sets at RPE 6–7 for 5–7 days."*).
- **Required Tests:**
  - Chronological e1RM progression extraction ignoring warm-up and incomplete sets.
  - Weekly volume bucket boundaries across Monday-anchored weeks.
  - Deload detector fires for 3-week e1RM stall, fires for sustained RPE ≥ 9.5 + low recovery, and stays silent for healthy progressive training.
  - Widget tests at `390×844` for `ExerciseDetailScreen` and `ConsistencyHeatmapCard` (empty state + populated history).

---

## 5. Phase 3 & 4 Pre-Flight Interface Blueprint (Holistic Fitness OS)

When moving beyond Phase 2, keep all new domains strictly behind pure Dart interfaces in `lib/core/repositories/` so offline Drift/SQLite can later swap to Supabase or HealthKit/Health Connect with **zero UI rewrites**.

### Planned Domain Entities & Abstract Repositories
| Phase | Feature Pillar | Planned Domain Entities (`lib/core/domain/entities/`) | Planned Abstract Interface (`lib/core/repositories/`) | Canonical SI Units |
|---|---|---|---|---|
| **3** | Nutrition & Macros | `NutritionEntry`, `MacroTargets`, `DailyNutritionSummary`, `MealType` | `NutritionRepository` (`watchEntriesForDay`, `upsertEntry`, `deleteEntry`, `watchMacroTargets`, `updateMacroTargets`) | `kcal`, grams (`proteinG`, `carbsG`, `fatG`), `ml` (water) |
| **3** | Body Composition | `BodyWeightLog`, `BodyMeasurementLog`, `ProgressPhotoMeta` | `BodyMetricsRepository` (`watchWeightLogs`, `upsertWeightLog`, `watchMeasurements`, `upsertMeasurement`, `savePhotoMeta`) | `kg`, `cm`, `%` body fat |
| **3** | Cardio & Activity | `CardioSession`, `CardioZone`, `DailyActivitySummary` | `CardioRepository` (`watchCardioSessions`, `upsertCardioSession`, `deleteCardioSession`, `getStepsInRange`) | `km`, `seconds`, `kcal`, `bpm` |
| **3** | Health Platform Sync | `HealthReadinessSnapshot`, `SleepSummary`, `HrvReading` | `HealthSyncService` (`isAvailable`, `requestPermissions`, `pullLatestMetrics`, `pushWorkoutSession`) | `hours`, `ms` (HRV), `bpm`, `kcal` |
| **4** | Warm-Up & Mobility | `MobilityDrill`, `WarmupProtocol`, `JointPainCheckIn` | `MobilityEngine` (pure Dart mapping `ImbalanceAlert` → drills + ramp-up sets) | `seconds`, `kg` |
| **4** | Optional Cloud Sync | `SyncCursor`, `SyncConflict`, `SyncStatus` | `CloudSyncAdapter` wrapping all `5+` local repositories (e.g., `SupabaseDataLayerBundle.open(...)`) | Identical to local SI contracts |

### Swapping Drift/SQLite → Supabase (Zero UI Edits)
1. Implement a parallel folder `lib/core/data_supabase/` implementing the exact repository interfaces (`AnatomyRepository`, `WorkoutRepository`, `PreferencesRepository`, `GamificationRepository`, `BackupRepository`, plus any Phase 3 repos added).
2. Provide `SupabaseDataLayerBundle.open(...)` returning those instances.
3. Swap **one line** in `lib/main.dart`: `DataLayerBundle.openLocal()` → `SupabaseDataLayerBundle.open(...)` (or select offline-only vs. synced bundle dynamically).
4. Existing `JsonBackupRepository` exports migrate 100% of offline history without data loss.

---

## 6. Parallel Agent Handoff Checklist & Ready-to-Use Prompts

### Disjoint File Ownership Matrix (Safe Parallel Fan-Out)

| File / Directory | 2A (Overload & PRs) | 2B (Routine Sim) | 2C (3D & Mastery) | 2D (Analytics & Deload) |
|---|:---:|:---:|:---:|:---:|
| `lib/core/data/database/{tables,app_database,app_database.g}.dart` | **OWN** | — | — | — |
| `lib/core/data/repositories/{drift_workout,json_backup}_repository.dart` | **OWN** | — | — | — |
| `lib/core/repositories/workout_repository.dart` | **OWN** | — | — | — |
| `lib/core/domain/entities/workout_entities.dart` | **OWN** | — | — | — |
| `lib/app/providers/app_providers.dart` | **OWN** | — | — | — |
| `lib/features/workout/active_workout_screen.dart` | **OWN** | — | — | — |
| `lib/features/workout/plate_calculator_sheet.dart` *(new)* | **OWN** | — | — | — |
| `lib/features/workout/routine_builder_screen.dart` | — | **OWN** | — | — |
| `lib/features/workout/train_screen.dart` | — | **OWN** | — | — |
| `lib/core/data/seeds/program_templates_seed.dart` *(new)* | — | **OWN** | — | — |
| `body3d_src/**` + `assets/body3d/body_viewer.html` | — | — | **OWN** | — |
| `lib/features/body_map/**` | — | — | **OWN** | — |
| `lib/core/domain/entities/preferences_entities.dart` | — | — | **OWN** *(optional)* | — |
| `lib/app/router.dart` *(add `/exercises/:id` only)* | — | — | — | **OWN** |
| `lib/features/exercises/**` | — | — | — | **OWN** |
| `lib/features/gamification/profile_screen.dart` + `widgets/` | — | — | — | **OWN** |
| `lib/features/gamification/analytics_providers.dart` *(new)* | — | — | — | **OWN** |

> **Merge Tip:** If running all 4 simultaneously in separate git worktrees, **2A** is the only agent that touches Drift schema generation (`build_runner`). Merge **2A** first or rebase **2B/2C/2D** onto `2A`, then run `flutter analyze && flutter test` once at integration.

### Pre-Launch Checklist for Orchestrators
- [ ] Confirm Phase 1 baseline is clean (`flutter analyze` = 0 issues, `flutter test` = all passing).
- [ ] Assign **exact** workstream letter (2A / 2B / 2C / 2D) and enforce the disjoint file matrix above.
- [ ] Remind subagents: **do NOT** run `git add` / `git commit`, **do NOT** rename package `myoforge` or `myoforge.sqlite`, **do NOT** import `lib/core/data/` outside `lib/main.dart`, and test UI widgets at **`390×844`**.
- [ ] Require subagents to report exact test count delta and `flutter analyze` output.

### Ready-to-Use Subagent Prompt Templates

**Workstream 2A Prompt:**
> Implement Workstream 2A from `/home/anish/main/projects/myoforge/phase2_handoff.md`. Build `OverloadCoachEngine` (Epley e1RM, double progression, 4-type PR detection + XP bonus), `PlateCalculatorSheet` (`kg`/`lb` + bar weight), and `supersetGroupId` via Drift schema `v1 → v2` migration + `JsonBackupRepository` v2 (preserving v1 & legacy `'myoforge'` import compatibility). Edit only Workstream 2A's owned files. Run `dart run build_runner build --delete-conflicting-outputs`, `flutter analyze` (0 issues), and `flutter test` (include migration, engine, and `390×844` widget tests). Do NOT run `git add` or `git commit`.

**Workstream 2B Prompt:**
> Implement Workstream 2B from `/home/anish/main/projects/myoforge/phase2_handoff.md`. Build `RoutineSimulatorEngine`, 1-tap "Auto-Fix Gaps", `RoutineBalanceSimulatorCard` inside `RoutineBuilderScreen`, and `ProgramLibrarySheet` backed by `program_templates_seed.dart` (4-day Upper/Lower, 6-day PPL, 3-day Full Body, 4-day Torso/Limbs) without modifying the 3 existing starter routines. Edit only Workstream 2B's owned files. Run `flutter analyze` (0 issues) and `flutter test` (including `390×844` widget tests). Do NOT run `git add` or `git commit`.

**Workstream 2C Prompt:**
> Implement Workstream 2C from `/home/anish/main/projects/myoforge/phase2_handoff.md`. Upgrade `body3d_src/` with `male`/`female` athletic presets, muscle-group isolation spotlight, and pulsing 3D blind-spot markers (keeping all 28 canonical `AnatomyIds` intact), rebuild `assets/body3d/body_viewer.html` via `node build.mjs`, update `BodyHeatmap3DWidget` / `BodyHeatmap2DWidget` / `BodyMapView`, and add `MuscleMasteryEngine` (`Lvl 1–50`) displayed inside `MuscleInspectorSheet`. Use feature-scoped `body_map_providers.dart` and edit only Workstream 2C's owned files. Run `flutter analyze` (0 issues) and `flutter test`. Do NOT run `git add` or `git commit`.

**Workstream 2D Prompt:**
> Implement Workstream 2D from `/home/anish/main/projects/myoforge/phase2_handoff.md`. Build `StrengthAnalyticsEngine`, `DeloadDetectorEngine` (3-week e1RM stall + RPE ≥ 9.5 low-recovery alerts), `ExerciseDetailScreen` with `fl_chart` e1RM curve and top-set history at `/exercises/:id`, plus `WeeklyVolumeTrendChart` and 12-week `ConsistencyHeatmapCard` inside `ProfileScreen`. Use feature-scoped `analytics_providers.dart` and edit only Workstream 2D's owned files. Run `flutter analyze` (0 issues) and `flutter test` (including `390×844` widget tests). Do NOT run `git add` or `git commit`.
