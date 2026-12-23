# STRIVE — Master Architecture & Product Specification

> **App Display Name:** STRIVE (`Train every muscle. Master every metric.`)
> **Repository / Dart Package:** `/home/anish/main/projects/strive` (internal `package:myoforge`, preserved for import & history continuity)
> **Platforms:** Android (`minSdk = 23`), iOS (`15.0+` via SwiftPM, compatible with `14.0+`)
> **Stack:** Flutter 3.47.7 (Dart 3.13.5) · Riverpod · GoRouter · Drift/SQLite (swappable) · `webview_flutter` (offline Three.js WebGL heatmap) · `fl_chart`
> **Persistence Strategy:** 100% Offline-first with strict modular repository boundaries
> **Phase 2 Handoff:** See [phase2_handoff.md](phase2_handoff.md) for the agent-ready continuation blueprint.

---

## 1. Project Origin & Core Product Thesis

STRIVE is inspired by **`@aestheticguyofficial`'s** breakdown *"Every Muscle Group Explained (and how to work them)"* and the **Top Challenger** workout visualization workflow, architected from day one to grow into a complete personal **Fitness OS**.

### What Makes It Unique
Most workout trackers store logs as flat lists of exercises and total tonnage. STRIVE maps **every set** back to the exact **sub-muscle anatomy** (using primary & secondary fractional weights), turning raw gym logs into a live visual signal:

- **Spot 0-set blind spots instantly:** Surface commonly neglected heads (Mid Back, Rear Delts, Brachialis, Soleus, Hamstrings, Obliques, Lower Chest).
- **Detect structural imbalances:** Compare opposing or adjacent pairs (Quad:Hamstring, Push:Pull, Front+Side:Rear Delt, Upper:Mid/Lower Chest, Vertical:Horizontal Pull, Gastrocnemius:Soleus).
- **Interactive 3D anatomical body heatmap:** Rotate/inspect a sculpted 3D physique (with a 2D flat SVG/canvas fallback) in **Volume** mode or **Recovery** mode across customizable time windows.
- **Ultra-fast logging:** Minimal taps to log sets, reps, load, RPE, unilateral/per-arm flags, and rest timers.
- **Gamified consistency:** XP for completed working sets, PR bonuses, zero-gap weekly bonuses, and streak multipliers (`+5%` to `+25%`) powering Rank tiers from **Bronze → Apex**.

---

## 2. Complete 11 Muscle Groups & 28 Sub-Muscles Taxonomy

> **Canonical Contract:** Every ID below **MUST** match `lib/core/domain/anatomy_ids.dart`, the Drift seed data, and the 3D mesh node IDs inside `assets/body3d/body_viewer.html`.

| # | Muscle Group ID | Group Name | Sub-Muscle ID | Sub-Muscle Name | Primary Biomechanical Role | Key Movement Patterns | Common Imbalance / Blind-Spot Risk |
|---:|---|---|---|---|---|---|---|
| 1 | `shoulders` | Shoulders | `front_delt` | Front Delt | Shoulder flexion & horizontal adduction | Overhead press, incline press | Overdeveloped from chest/press volume |
| 2 | `shoulders` | Shoulders | `side_delt` | Side Delt | Shoulder abduction (creates V-taper width) | Lateral raise, upright row | Undertrained by compound-only splits |
| 3 | `shoulders` | Shoulders | `rear_delt` | Rear Delt | Horizontal abduction & external rotation | Face pull, reverse pec deck | Chronic 0-set blind spot; hunched posture |
| 4 | `chest` | Chest | `upper_chest` | Upper Chest (Clavicular) | Shoulder flexion + diagonal adduction | Incline press, low-to-high fly | Lags behind flat bench-heavy programs |
| 5 | `chest` | Chest | `mid_chest` | Mid Chest (Sternal) | Horizontal adduction | Flat bench press, machine press | Usually well-covered; dominates push bias |
| 6 | `chest` | Chest | `lower_chest` | Lower Chest (Costal) | Shoulder extension + downward adduction | Weighted dip, decline press, high-to-low fly | Neglected in minimalist routines |
| 7 | `back` | Back | `lats` | Lats | Shoulder extension & adduction | Pull-up, lat pulldown, straight-arm pulldown | Dominates back when horizontal pulling lacks |
| 8 | `back` | Back | `upper_traps` | Upper Traps | Scapular elevation & upward rotation | Barbell/DB shrug, rack pull | Often over-recruited vs. mid traps |
| 9 | `back` | Back | `mid_back` | Mid Back (Rhomboids / Mid-Low Traps) | Scapular retraction & depression | Chest-supported row, seated cable row | Frequent 0-set blind spot; rounded shoulders |
| 10 | `back` | Back | `lower_back` | Lower Back (Erectors) | Spinal extension & isometric bracing | Deadlift, RDL, back extension | Fatigue bottleneck if stacked with heavy squats |
| 11 | `biceps` | Biceps | `biceps_long` | Biceps (Long Head) | Elbow flexion & supination (peak) | Incline DB curl, behind-the-body cable curl | Missed when only preaching/spider curling |
| 12 | `biceps` | Biceps | `biceps_short` | Biceps (Short Head) | Elbow flexion & supination (width) | Preacher curl, concentration curl, wide curl | Less stretch-mediated stimulus if over-relied |
| 13 | `biceps` | Biceps | `brachialis` | Brachialis | Pure elbow flexion (arm thickness) | Hammer curl, reverse curl | Chronic 0-set blind spot in curl-only splits |
| 14 | `triceps` | Triceps | `triceps_long` | Triceps (Long Head) | Elbow extension + shoulder extension | Overhead cable extension, skull crusher | Underworked by pushdowns alone |
| 15 | `triceps` | Triceps | `triceps_lat_med` | Triceps (Lateral & Medial) | Pure elbow extension (lockout) | Cable pushdown, close-grip press, dip | Well-hit by pressing + pushdowns |
| 16 | `forearms` | Forearms | `forearm_flexors` | Forearm Flexors | Wrist flexion & grip endurance | Wrist curl, farmer's carry, dead hang | Often ignored until grip limits pulls |
| 17 | `forearms` | Forearms | `forearm_extensors` | Forearm Extensors | Wrist extension & radial deviation | Reverse wrist curl, reverse curl | Almost always a 0-set blind spot |
| 18 | `abs` | Abs | `rectus_abdominis` | Rectus Abdominis | Spinal flexion & anti-extension | Cable crunch, hanging leg raise | Over-relied on isometric holds vs. loaded flexion |
| 19 | `abs` | Abs | `obliques` | Obliques | Trunk rotation & anti-lateral flexion | Woodchop, Pallof press, side plank | Neglected compared to straight crunches |
| 20 | `glutes` | Glutes | `glute_max` | Glute Max | Hip extension & posterior pelvic tilt | Hip thrust, squat, RDL, lunge | Under-recruited in quad-dominant squatters |
| 21 | `glutes` | Glutes | `glute_med` | Glute Medius | Hip abduction & pelvic stability | Cable hip abduction, lateral band walk | Classic 0-set blind spot; knee valgus risk |
| 22 | `quads` | Quads | `rectus_femoris` | Rectus Femoris | Knee extension + hip flexion | Leg extension, reverse Nordic | Poorly stimulated by squats alone (bi-articular) |
| 23 | `quads` | Quads | `vastus_lateralis` | Vastus Lateralis | Knee extension (outer sweep) | Squat, leg press, hack squat | Drives quad dominance if posterior lags |
| 24 | `quads` | Quads | `vastus_medialis` | Vastus Medialis (VMO) | Terminal knee extension | Deep squat, split squat, step-up | Neglected by shallow ROM lifting |
| 25 | `hamstrings` | Hamstrings | `hamstrings_outer` | Hamstrings (Outer / Biceps Femoris) | Hip extension & knee flexion | Seated/lying leg curl, RDL | Chronic imbalance vs. quads |
| 26 | `hamstrings` | Hamstrings | `hamstrings_inner` | Hamstrings (Inner / Semitend. & Semimemb.) | Hip extension & knee flexion | Nordic curl, seated leg curl, good morning | Frequently under-dosed without knee flexion |
| 27 | `calves` | Calves | `gastrocnemius` | Gastrocnemius | Plantarflexion (straight knee) | Standing calf raise, donkey calf raise | Trained inconsistently or with bounce |
| 28 | `calves` | Calves | `soleus` | Soleus | Plantarflexion (bent knee) | Seated calf raise | Classic 0-set blind spot in standing-only work |

### Key Imbalance Ratios Monitored (`ImbalanceAnalyzer`)
1. **Quad : Hamstring** — flag if ratio > `1.5 : 1` (injury risk) or hamstrings severely under-dosed.
2. **Push : Pull** — aggregate Chest + Front Delt + Triceps vs. Back + Rear Delt + Biceps; flag if push > `1.35 : 1`.
3. **Front + Side Delt : Rear Delt** — flag if anterior/lateral exceeds `2.5 : 1` relative to rear delts.
4. **Upper Chest : Mid + Lower Chest** — flag if upper chest < `25%` of total chest volume.
5. **Vertical Pull : Horizontal Pull** — approximate via `lats` vs `mid_back`; flag if `lats` > `2.0 : 1` over `mid_back`.
6. **Gastrocnemius : Soleus** — flag if standing calf work exceeds `2.5 : 1` over bent-knee soleus work.

---

## 3. Full 7-Pillar Fitness OS Vision

1. **Strength & Hypertrophy Logger:** Ultra-fast set logging, routines/templates, supersets, unilateral/per-arm tracking, RPE, set types (`warmup`, `working`, `dropset`, `failure`), smart rest timers, and personal records (e1RM, rep PR, volume PR).
2. **3D / 2D Anatomical Heatmap & Recovery:** Interactive offline WebGL sculpted anatomy viewer + 2D fallback with Volume & Recovery heatmaps, multi-window filtering (`This Week`, `30d`, `90d`, `All Time`), and tap-to-inspect sub-muscle drawers.
3. **Adaptive Progressive Overload Coach (Phase 2):** Double-progression suggestions, RPE-autoreguated load increments, deload detection, and mesocycle volume landmarks (MEV / MAV / MRV).
4. **Cardio, Activity & Health Sync (Phase 3):** Zone 2 / HIIT / steps logging, GPS route imports, Apple HealthKit & Google Health Connect integration, unified readiness scoring.
5. **Nutrition & Body Composition (Phase 3):** Macro & calorie targets (`kcal` / `kJ`), body weight trend smoothing, circumference measurements (`cm` / `in`), progress photo vault (encrypted on-device).
6. **Warm-Up, Mobility & Injury Prevention (Phase 4):** Exercise-specific ramp-up sets, joint prep checklists linked to detected muscle imbalances, soreness/pain check-ins.
7. **Gamification, XP & Ranks:** Working-set XP, PR bonuses, zero-gap weekly audit rewards, consecutive-week streak multipliers (`+5%` to `+25%`), and 7 Rank tiers:
   - `Bronze` → `Silver` → `Gold` → `Platinum` → `Diamond` → `Obsidian` → `Apex`.

---

## 4. Design System & Selective Gradient Policy

STRIVE uses an **OLED Dark Athletic** aesthetic: razor-sharp obsidian layers, disciplined contrast, tabular numeric precision, and **restrained selective gradients**.

### Color Tokens (`lib/app/theme/app_colors.dart`)

| Token | Hex | Purpose |
|---|---|---|
| `oledBackground` | `#05070B` | True OLED root canvas & scaffold |
| `surfaceBase` | `#0C1018` | Primary cards, bottom bar, drawers |
| `surfaceElevated` | `#131924` | Nested cards, input fields, modal sheets |
| `surfaceHighest` | `#1B2333` | Active pills, chips, pressed states |
| `borderSubtle` | `#222B3B` | Crisp 1px hairline dividers & card outlines |
| `borderStrong` | `#324056` | Focused inputs, active toggles |
| `textPrimary` | `#F4F7FB` | Headlines, key values, primary labels |
| `textSecondary` | `#9CA9BC` | Descriptions, metadata, table labels |
| `textMuted` | `#667387` | Hints, disabled text, axis ticks |
| `accentEmerald` | `#18E096` | Primary athletic action, optimal volume |
| `accentCyan` | `#38BDF8` | Fresh/recovered state, analytical highlights |
| `accentAmber` | `#F59E0B` | Low volume warning, streak/RPE warmth |
| `accentCoral` | `#FF5A5F` | High/MRV volume, imbalance critical alerts |
| `accentViolet` | `#8B5CF6` | Obsidian/Apex rank accents, secondary focal cues |

### Heatmap Semantic Palette
- **0 sets (Blind Spot):** `#262F3E` (desaturated slate outline — immediately distinct)
- **Low Volume:** `#F59E0B` (`lowAmber`)
- **Optimal Volume:** `#18E096` (`optimalEmerald`)
- **High / MRV Volume:** `#FF5A5F` (`highCoral`)
- **Fresh / Recovered:** `#38BDF8` (`recoveryFreshCyan`) blending down through `#18E096` → `#F59E0B` → `#FF5A5F` as fatigue rises.

### Selective, Thoughtful Gradient Policy
Gradients are **high-signal visual punctuation**, never decorative wallpaper.

- **DO use `AppGradients` on:**
  - Rank / Hero summary banner (`obsidianHero`, `rankObsidian`)
  - Primary workout CTA button (`kineticEmerald`)
  - XP progress bar fill (`kineticEmerald` or `rankObsidian`)
  - Active streak / intensity flame badges (`moltenAmber`)
  - Subtle top-edge highlight inside hero/3D stage cards (`surfaceSheen`)
- **DO NOT use gradients on:**
  - Every list card, exercise row, or settings tile (keep those solid `#0C1018` / `#131924` with `#222B3B` 1px borders)
  - Body text or dense numeric tables
  - Bottom navigation bar backgrounds or routine dialogs

### Typography Rules (`lib/app/theme/app_typography.dart`)
- Clean geometric sans system font stack with tight display tracking (`-0.5` to `-0.8`) and generous line height on body copy.
- **Sentence case** across headers, buttons, and tabs (avoid noisy ALL-CAPS headers; reserve uppercase solely for tiny 10–11px tracked tags if strictly necessary).
- **Tabular figures (`FontFeature.tabularFigures()`)** mandatory on all weights, reps, set counts, timers, RPE values, percentages, and XP readouts so numbers never jitter during live updates.

---

## 5. Modular Offline-First Architecture

STRIVE enforces a strict unidirectional dependency rule so persistence can be swapped (e.g., Drift/SQLite → Supabase, Isar, or REST API) with **ZERO edits to `lib/core/domain/`, `lib/core/repositories/`, or `lib/features/**`**.

```mermaid
flowchart TD
    UI["lib/features/** (Screens, Controllers, Widgets)"] --> REPO["lib/core/repositories/ (Pure Dart Interfaces)"]
    UI --> ENG["lib/core/domain/engines/ (Pure Dart Math)"]
    UI --> ENT["lib/core/domain/entities/ & anatomy_ids.dart"]
    ENG --> ENT
    REPO --> ENT
    DATA["lib/core/data/ (Drift/SQLite, SharedPrefs, Seeders)"] -. implements .-> REPO
    MAIN["lib/main.dart (DataLayerBundle.openLocal() Override)"] --> DATA
    DI["lib/app/providers/app_providers.dart (Riverpod Wiring)"] --> REPO
```

### Strict Layering Contract
| Directory | Allowed Imports | Forbidden Imports |
|---|---|---|
| `lib/core/domain/**` | Dart SDK, `meta`, `collection`, sibling domain files | `flutter`, `drift`, `sqlite3`, `shared_preferences`, `webview_flutter`, `data/**`, `features/**` |
| `lib/core/repositories/**` | Dart SDK, `lib/core/domain/**` | `drift`, `sqlite3`, `shared_preferences`, `data/**`, `features/**` |
| `lib/core/data/**` | `drift`, `sqlite3`, `shared_preferences`, `repositories/**`, `domain/**` | `features/**` |
| `lib/features/**` | `flutter`, `flutter_riverpod`, `go_router`, `fl_chart`, `webview_flutter`, `repositories/**`, `domain/**`, `app/theme/**`, `core/widgets/**` | `lib/core/data/**` (Drift tables, DAOs, DB classes) |
| `lib/app/**` | Wires everything together (theme, router, Riverpod overrides) | `lib/core/data/**`, business logic inside widgets |

### Implemented Folder Tree & Key Files
```text
assets/
  body3d/
    body_viewer.html                 # Self-contained offline Three.js WebGL viewer (~515 KB)
body3d_src/
  build.mjs                          # esbuild bundler -> assets/body3d/body_viewer.html
  package.json
  src/
    anatomy.js                       # Procedural sculpted 28 sub-muscle meshes
    main.js                          # WebGL scene, OrbitControls, JS bridge (MuscleChannel)
lib/
  main.dart                          # Composition root calling DataLayerBundle.openLocal()
  app/
    router.dart                      # GoRouter 5-tab StatefulShellRoute + pushed routes
    providers/
      app_providers.dart             # Riverpod providers, derived analytics & ActiveWorkoutController
    theme/
      app_colors.dart                # OLED dark palette, semantic heatmap colors & AppGradients
      app_theme.dart                 # Material 3 dark theme
      app_typography.dart            # Tabular figures & athletic type scale
  core/
    domain/
      anatomy_ids.dart               # Canonical 11 group IDs & 28 sub-muscle IDs
      entities/
        anatomy_entities.dart        # MuscleGroup, SubMuscle, Exercise, ExerciseMuscleWeight
        workout_entities.dart        # WorkoutSession, LoggedSet, WorkoutRoutine, RoutineExercise
        analytics_entities.dart      # SubMuscleStats, MuscleGroupStats, ImbalanceAlert, RankProgress, XpEvent
        preferences_entities.dart    # UserPreferences & unit/counting/window enums
      engines/
        muscle_volume_engine.dart    # Fractional/direct set aggregation & window filtering
        recovery_engine.dart         # Exponential fatigue/recovery % curve
        imbalance_analyzer.dart      # 6 structural ratio diagnostics
        muscle_audit_engine.dart     # Routine coverage score & 0-set gap finder
        xp_rank_engine.dart          # Working-set XP, zero-gap bonus, streak boosts, Bronze→Apex ranks
        unit_converter.dart          # Canonical SI metric ↔ display unit conversion & formatters
    repositories/
      anatomy_repository.dart
      workout_repository.dart
      preferences_repository.dart
      gamification_repository.dart
      backup_repository.dart
    data/
      data_layer_bundle.dart         # openLocal() & openInMemory() composition helpers
      database/
        app_database.dart            # Drift database factory & schema
        app_database.g.dart          # Generated Drift code
        tables.dart                  # Relational table definitions
      repositories/
        drift_anatomy_repository.dart
        drift_workout_repository.dart
        drift_gamification_repository.dart
        shared_prefs_preferences_repository.dart
        json_backup_repository.dart
      seeds/
        anatomy_seed_data.dart       # 11 muscle groups, 28 sub-muscles
        exercise_seed_data.dart      # 129 curated exercises with primary/secondary weights
        starter_routines_seed.dart   # 3 starter routines + idempotent DatabaseSeeder
    widgets/
      athletic_widgets.dart          # ObsidianCard, GradientAccentButton, MetricPill, SectionHeader
  features/
    today/
      today_screen.dart              # Hero rank banner, quick start, weekly stats, blind-spot callouts
    body_map/
      body_map_view.dart             # Unified 3D/2D heatmap stage, filters, imbalance pills
      body_heatmap_3d_widget.dart    # Offline WebView Three.js bridge + auto fallback
      body_heatmap_2d_widget.dart    # Native Canvas front/back anatomical fallback
      body_map_colors.dart           # Volume & recovery color mapping helpers
      muscle_inspector_sheet.dart    # Tap-to-inspect biomechanics drawer & quick log CTA
    workout/
      train_screen.dart              # Active resume/start, routine cards, library link
      active_workout_screen.dart     # Live logger, RPE picker, per-arm toggle, rest timer, finish summary
      exercise_picker_sheet.dart     # Search/group/sub-muscle/equipment modal picker
      routine_builder_screen.dart    # Routine editor with live coverage feedback
    exercises/
      exercise_library_screen.dart   # Browse & filter all 129 exercises + anatomy metadata
    gamification/
      audit_screen.dart              # 11-muscle balance checklist, structural alerts, 28 sub-muscles
      profile_screen.dart            # Rank card, fl_chart volume bars, XP ledger, workout history
    settings/
      settings_screen.dart           # Units, volume mode, MAV target, rest timer, 2D toggle, JSON backup
test/
  core/
    engines_test.dart                # Pure Dart domain engine tests
    data_layer_test.dart             # In-memory Drift seed, repository & backup tests
  features/
    body_map/
      body_map_view_test.dart        # BodyMapView, 2D fallback & inspector widget tests
  widget_test.dart                   # End-to-end 5-tab, settings persistence & workout/XP integration tests
```

### Canonical Seed Data Counts (First-Launch Idempotent Seeder)
- **Muscle Groups:** `11` (`lib/core/data/seeds/anatomy_seed_data.dart`)
- **Sub-Muscles:** `28` (`lib/core/data/seeds/anatomy_seed_data.dart`)
- **Curated Exercises:** `129` (`lib/core/data/seeds/exercise_seed_data.dart`)
- **Starter Routines:** `3` (`Balanced Full Body`, `Upper / Lower Split`, `Push / Pull / Legs` in `lib/core/data/seeds/starter_routines_seed.dart`)

### How to Swap Storage Later (e.g., Drift → Supabase / Isar / REST)
Only **`lib/main.dart`** needs to change — zero edits are required in `lib/core/domain/`, `lib/core/repositories/`, `lib/app/providers/app_providers.dart`, or `lib/features/**`.

1. Create a new adapter folder (e.g., `lib/core/data_supabase/`) implementing the 5 repository interfaces:
   - `AnatomyRepository`
   - `WorkoutRepository`
   - `PreferencesRepository`
   - `GamificationRepository`
   - `BackupRepository`
2. Provide a matching bundle factory (e.g., `SupabaseDataLayerBundle.open(...)`) returning those 5 instances.
3. Replace `final bundle = await DataLayerBundle.openLocal();` in `lib/main.dart` with your new bundle factory — the existing `ProviderScope` overrides wire all 5 repositories across the entire app automatically.
4. Existing offline JSON backups (`BackupRepository.exportAllToJson` / `importFromJson`) transfer 100% of user data seamlessly.

---

## 6. 3D Anatomical Heatmap WebGL Architecture

The 3D physique viewer runs **100% offline** inside `webview_flutter` (Android WebGL2 + iOS WKWebView Metal/WebGL) with zero external CDN requests at runtime.

- **Authoring source:** `body3d_src/` (Three.js + bundled procedural sculpted anatomy meshes in `src/anatomy.js` and scene/bridge logic in `src/main.js`, compiled via `esbuild` into a single self-contained HTML artifact).
- **Bundled runtime asset:** `assets/body3d/body_viewer.html` (declared in `pubspec.yaml`, ~515 KB offline bundle).
- **Rebuild command:**
  ```bash
  cd body3d_src && npm install && node build.mjs
  ```
  This outputs the updated self-contained offline viewer directly to `assets/body3d/body_viewer.html`.
- **2D Fallback:** Native Flutter custom-painted anatomical front/back silhouette (`BodyHeatmap2DWidget`) if WebGL fails to initialize, on non-mobile/test platforms, or when the user enables `Prefer 2D body heatmap` in Settings.

### JS Bridge Protocol (Flutter → WebView)
Every call passes clean JSON referencing the exact canonical 28 sub-muscle IDs from `AnatomyIds`:

```js
// Update color/intensity for every sub-muscle (0.0 .. 1.0 normalized + status)
window.updateHeatmap({
  mode: "volume", // "volume" | "recovery"
  muscles: {
    front_delt: { value: 0.72, status: "optimal", color: "#18E096", sets: 10.5 },
    rear_delt:  { value: 0.00, status: "zero",    color: "#262F3E", sets: 0.0 }
    // ... all 28 sub-muscle IDs
  }
});

// Switch rendering mode
window.setViewMode("volume"); // "volume" | "recovery"

// Smooth camera transition
window.setCameraPreset("front"); // "front" | "back" | "left" | "right" | "threeQuarter" | "reset"

// Highlight a specific sub-muscle programmatically
window.selectMuscle("rear_delt"); // or null to clear
```

### Native Channel (WebView → Flutter)
Registered as JavaScript channel **`MuscleChannel`**:

```json
{ "type": "ready" }
{ "type": "muscleSelected", "subMuscleId": "rear_delt", "muscleGroupId": "shoulders" }
{ "type": "muscleCleared" }
{ "type": "error", "message": "WebGL context lost" }
```

---

## 7. Measurement Preferences & Canonical Storage

**Golden Rule:** All persisted numerical measurements use **canonical SI metric units**:
- Weights: `kg` (`LoggedSet.weightKg`)
- Distances: `km`
- Body lengths / circumferences: `cm`
- Height: `cm`
- Energy: `kcal`

Conversion and formatting happen **strictly at the UI boundary** via `UnitConverter` (`lib/core/domain/engines/unit_converter.dart`) driven by `UserPreferences`:

| Preference Field | Options | Default |
|---|---|---|
| `weightUnit` | `kg`, `lb` | `kg` |
| `distanceUnit` | `km`, `mi` | `km` |
| `bodyLengthUnit` | `cm`, `inch` | `cm` |
| `heightUnit` | `cm`, `ftIn` | `cm` |
| `energyUnit` | `kcal`, `kj` | `kcal` |
| `volumeCountingMode` | `fractional` (1.0 / 0.5), `directOnly` (1.0 / 0.0) | `fractional` |
| `defaultWeeklySetTarget` | `int` (typically 6–20) | `10` |
| `defaultRestSeconds` | `int` (e.g., 60–300) | `90` |
| `prefer2dHeatmap` | `bool` | `false` |

---

## 8. Current Implementation Status & Phased Roadmap

### Current Implementation Status (All 4 Roadmap Phases Complete)
Phases 1, 2, 3, and 4 of **STRIVE** are implemented, independently reviewed, and verified end-to-end with zero architecture violations:
- **Domain & Engines (`lib/core/domain/`):** Canonical 11-group / 28-sub-muscle taxonomy, immutable entities across strength + holistic health + mobility/sync/sharing, and 17 deterministic pure Dart engines (`MuscleVolumeEngine`, `RecoveryEngine`, `ImbalanceAnalyzer`, `MuscleAuditEngine`, `XpRankEngine`, `UnitConverter`, `OverloadCoachEngine`, `RoutineSimulatorEngine`, `MuscleMasteryEngine`, `StrengthAnalyticsEngine`, `DeloadDetectorEngine`, `NutritionEngine`, `BodyCompositionEngine`, `ReadinessAndCardioEngine`, `MobilityEngine`, `ExportAndShareEngine`, `WeeklyQuestEngine`) plus `ProgramTemplatesCatalog` (4 multi-day splits).
- **Offline Data Layer (`lib/core/data/` & `lib/core/data_supabase/`):** Drift/SQLite (`schemaVersion = 4` with `v1 → v2 → v3 → v4` migrations covering 21 tables) + SharedPreferences + `LocalHealthSyncService` + `LocalCloudSyncAdapter` + pluggable 1-line swap `SupabaseDataLayerBundle` implementing all 11 repository/service contracts, with idempotent seeding of **11 muscle groups**, **28 sub-muscles**, **129 curated exercises**, and **3 starter routines**, plus backward-compatible v4 JSON backup export/import (accepting v1/v2/v3/v4 and `'strive'` or legacy `'myoforge'`).
- **3D/2D Heatmap (`lib/features/body_map/` & `body3d_src/`):** Self-contained offline Three.js WebGL viewer (`assets/body3d/body_viewer.html`, ~520 KB) with `MuscleChannel` JS bridge, volume/recovery modes, camera presets, **Male/Female athletic silhouette presets**, **muscle-group isolation spotlight**, **3D pulsing blind-spot markers**, automatic native 2D canvas parity fallback, quick **Share physique card** button, and tap-to-inspect `MuscleInspectorSheet` with **Per-Muscle Mastery (`Lvl 1–50`)**.
- **Workout Coaching & Routine Simulation (`lib/features/workout/`):** `ActiveWorkoutScreen` with live double-progression overload targets, 4-type PR detection (`weight`, `reps`, `volume`, `e1rm`) with deduplicated `+25 XP` bonuses, `PlateCalculatorSheet` (`kg`/`lb` + bar weight + remainder warning), and `A1`/`A2` superset grouping with smart alternating rest; `RoutineBuilderScreen` with live `RoutineBalanceSimulatorCard` and 1-tap **Auto-Fix Gaps**; `ProgramLibrarySheet` cloning 4-day Upper/Lower, 6-day PPL, 3-day Full Body, and 4-day Torso/Limbs splits.
- **Strength Analytics, Quests & Deload Detection (`lib/features/exercises/`, `gamification/`, `quests/`):** `ExerciseDetailScreen` (`/exercises/:id`) with `fl_chart` Epley e1RM progression curves and top-set history, `WeeklyVolumeTrendChart` (`4w`/`8w`/`12w`), 12-week GitHub-style `ConsistencyHeatmapCard`, prioritized `DeloadDetectorEngine` banners, and 5 dynamic Monday-anchored **Weekly Quests** (`WeeklyQuestsCard`) with race-safe deduplicated XP claims.
- **Holistic Health OS (`lib/features/health/`, `nutrition/`, `body_metrics/`, `cardio/`):** `HealthHubScreen` (`/health`), `TodayScreen` compact Health OS strip, `SettingsScreen` Health Platform Sync controls, `NutritionScreen` (`/health/nutrition`), `BodyMetricsScreen` (`/health/body-metrics`), and `CardioScreen` (`/health/cardio`) with unified `0–100` Daily Readiness.
- **Warm-Up & Mobility, Physique Sharing, CSV Export & Optional Cloud Sync (`lib/features/mobility/`, `sharing/`, `sync/`):**
  - `MobilityScreen` (`/mobility`): imbalance-linked 5-minute dynamic warm-ups across all 6 `ImbalanceAnalyzer` alerts / 11 groups / 7 joints, guided countdown timers, plate-rounded ramp-up set calculator (`kg`/`lb`), and joint pain/stiffness check-ins with safety advisories.
  - `ShareAndExportScreen` (`/share`): capturable OLED `PhysiqueShareCard` (`RepaintBoundary` PNG), portable read-only `strive://share/v1/...` coach share codes + offline preview decoder, unit-aware Coach Markdown report, RFC-4180 formula-safe CSV exports (Workouts, Nutrition, Body Weight, Cardio), and Full JSON Backup v4.
  - `CloudSyncSheet` (from `SettingsScreen`): offline-first / Supabase HTTPS sync configuration, deterministic sync cursor (`v4_seqN`), and interactive conflict resolution (`Keep local` / `Merge newest` / `Keep remote`).
- **Verification:** `flutter analyze` = **0 issues**, **202/202** passing tests across pure engines, Drift `v1 → v2 → v3 → v4` migrations & backup roundtrips, `390×844` widget tests across every feature screen, and end-to-end integration tests across all 4 phases, with zero forbidden imports outside `lib/core/data/`, `lib/core/data_supabase/`, and `lib/main.dart`.

### Phase 1 — Core MVP (Completed)
- Project foundation, OLED theme, modular domain layer, pure Dart engines.
- Drift/SQLite offline database + seeded **11 groups**, **28 sub-muscles**, **129 curated exercises** with accurate primary/secondary weights, and **3 starter routines**.
- Interactive 3D WebGL body heatmap (`assets/body3d/body_viewer.html`) + 2D fallback.
- Active workout logger (fast set entry, RPE, set types, unilateral toggle, live rest timer, finish XP summary).
- Routine builder & 11-muscle routine coverage audit (0-set blind spots).
- Muscle imbalance insights & XP / Rank tier progression with streak boost.
- Full unit preferences & JSON offline backup/restore.

### Phase 2 — Adaptive Overload, 3D Upgrades & Analytics Depth (Completed)
- **2A:** Double-progression `OverloadCoachEngine`, 4-type live PR detection + XP bonus, `PlateCalculatorSheet` (`kg`/`lb`), and `A1`/`A2` supersets backed by Drift `v1 → v2` migration & `JsonBackupRepository` v2.
- **2B:** Live `RoutineSimulatorEngine`, `RoutineBalanceSimulatorCard` with 1-tap **Auto-Fix Gaps**, and `ProgramLibrarySheet` (4-day Upper/Lower, 6-day PPL, 3-day Full Body, 4-day Torso/Limbs).
- **2C:** 3D/2D **Male/Female** athletic presets, muscle-group isolation spotlight, pulsing 3D blind-spot markers, and RPG-style **Per-Muscle Mastery (`Lvl 1–50`)** inside `MuscleInspectorSheet`.
- **2D:** `ExerciseDetailScreen` (`/exercises/:id`) with `fl_chart` e1RM curves, `WeeklyVolumeTrendChart`, 12-week `ConsistencyHeatmapCard`, and `DeloadDetectorEngine` plateau/fatigue alerts.

### Phase 3 — Holistic Fitness OS: Nutrition, Body Composition, Cardio & Readiness (Completed)
- **3-Core:** Pure Dart contracts (`NutritionRepository`, `BodyMetricsRepository`, `CardioRepository`, `HealthSyncService`), Drift `v2 → v3` migration (9 new tables), offline adapters, `JsonBackupRepository` v3, and `DataLayerBundle` + `phase3_providers.dart`.
- **3A (Nutrition & Macros):** `NutritionEngine`, `NutritionScreen` (`/health/nutrition`), quick-add meal presets, macro targets editor (`kcal`/`kJ`), hydration tracker (`+250/+500 ml`), and consecutive-day protein streak with deduplicated `+30 XP` goal bonus.
- **3B (Body Composition):** `BodyCompositionEngine` (7-day EMA weight trendline, weekly rate, lean/fat mass, aesthetic ratios, 10-site deltas), `BodyMetricsScreen` (`/health/body-metrics`) with `fl_chart` EMA curve (`kg`/`lb`), circumferences (`cm`/`in`), and local progress photo vault.
- **3C (Cardio & Daily Readiness):** `ReadinessAndCardioEngine` (unified `0–100` readiness blending muscle recovery, sleep, HRV, and recent Zone 4/5 cardio load), `CardioScreen` (`/health/cardio`), Zone 2 / HIIT logger (`km`/`mi`, live pace, cardio XP), daily steps (`+25 XP` goal bonus), and Apple Health / Health Connect / manual readiness check-in.
- **3D (Holistic Integration):** Unified `HealthHubScreen` (`/health`), `TodayScreen` compact Health OS strip, `SettingsScreen` Health Platform Sync controls, and full `390×844` E2E verification.

### Phase 4 — Mobility, Weekly Quests, Coach Sharing & Optional Cloud Sync (Completed)
- **4-Core:** Pure Dart contracts (`MobilityRepository`, `CloudSyncAdapter`, `WeeklyQuest`, `CoachShareSummary`), Drift `v3 → v4` migration (3 new tables), `DriftMobilityRepository`, `LocalCloudSyncAdapter` with conflict resolution, pluggable 1-line swap `SupabaseDataLayerBundle`, and `JsonBackupRepository` v4.
- **4A (Warm-Up & Mobility):** `MobilityEngine` (19 curated drills across all 6 imbalance alerts, 11 groups & 7 joints; plate-rounded ramp-up set calculator; joint safety advisories), `MobilityScreen` (`/mobility`) with guided countdown timers, and `JointCheckinSheet`.
- **4B (Physique Sharing & CSV Export):** `ExportAndShareEngine` (RFC-4180 formula-safe CSV exports for workouts/nutrition/body weight/cardio, portable `strive://share/v1/...` coach share codes, unit-aware Markdown report), capturable `PhysiqueShareCard`, and `ShareAndExportScreen` (`/share`).
- **4C (Weekly Quests & Cloud Sync UI):** `WeeklyQuestEngine` (5 Monday-anchored weekly quests), `WeeklyQuestsCard` with race-safe deduplicated XP claiming, and `CloudSyncSheet` (HTTPS Supabase setup, sync cursor, conflict resolution).
- **4D (Integration & E2E):** Wired `/mobility` and `/share`, `TrainScreen` warm-up card, `ProfileScreen` Weekly Quests + Share CTA, `BodyMapView` share action, `SettingsScreen` Cloud Sync & CSV export, and full Phase 4 E2E integration tests.

---

## 9. Coding & Testing Conventions

- **Immutability:** Domain entities and `UserPreferences` are immutable with `const` constructors, `copyWith`, equality (`==`/`hashCode`), and JSON helpers where useful.
- **No dynamic leaks:** Always type collections, enums, and repository return types explicitly.
- **Pure Engines:** Every engine in `lib/core/domain/engines/` is deterministic and accepts an optional `DateTime? now` so unit tests never flake.
- **Testing:** Test pure engines with plain `package:test`/`flutter_test` (zero mocks required), repository consumers with `mocktail`, and critical flows with widget tests.
- **Static Hygiene:** Keep `flutter analyze` at **0 errors** across every module before handoff.
