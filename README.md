# STRIVE

> *Train every muscle. Master every metric.*

**STRIVE** is an offline-first anatomical strength tracker, interactive 3D muscle heatmap, and modular personal Fitness OS built with Flutter, Riverpod, GoRouter, Drift/SQLite, and an offline Three.js WebGL viewer.

> Note: The project lives at `/home/anish/main/projects/strive`. The internal Dart package name (`myoforge`) and local storage filenames (`myoforge.sqlite`, `myoforge.user_preferences.v1`) are preserved so existing imports, git history, and on-device data remain unbroken. All user-facing brand labels are defined centrally in [lib/app/app_brand.dart](lib/app/app_brand.dart).

## Documentation
- **Master Architecture & Product Spec:** [docs.md](docs.md)
- **Phase 2 Agent Handoff Blueprint:** [phase2_handoff.md](phase2_handoff.md)

## Quick Commands
```bash
# Fetch dependencies
flutter pub get

# Static analysis (must be 0 issues)
flutter analyze

# Run full unit, widget, and E2E test suite
flutter test

# Regenerate Drift database code after schema changes
dart run build_runner build --delete-conflicting-outputs

# Rebuild the self-contained offline 3D WebGL viewer (assets/body3d/body_viewer.html)
cd body3d_src && npm install && node build.mjs
```

## Key Capabilities (All 4 Phases Complete)
- **11 Muscle Groups / 28 Sub-Muscles** mapped across **129 curated exercises** with primary/secondary fractional volume credit.
- **Interactive 3D / 2D Anatomical Heatmap** (`assets/body3d/body_viewer.html`, ~520 KB offline bundle) with Volume & Recovery modes, Male/Female athletic presets, muscle-group isolation spotlight, pulsing blind-spot markers, camera presets, automatic 2D canvas parity fallback, quick physique card sharing, and **Per-Muscle Mastery (`Lvl 1–50`)**.
- **Adaptive Active Workout Logger** with double-progression overload coaching, 4-type live PR detection (`weight`, `reps`, `volume`, `e1rm`) + XP bonuses, barbell `PlateCalculatorSheet` (`kg`/`lb`), `A1`/`A2` supersets with smart alternating rest, RPE picker, unilateral per-arm toggle, and Rank tier progression (`Bronze → Apex`).
- **Live Routine Balance Simulator & Program Library** with 1-tap **Auto-Fix Gaps**, 3 starter routines, 4 multi-day program splits (Upper/Lower, PPL, Full Body, Torso/Limbs), and 6 structural imbalance diagnostics.
- **Strength Analytics, Weekly Quests & Deload Detection** featuring per-exercise Epley e1RM progression charts (`/exercises/:id`), `4w`/`8w`/`12w` weekly volume trendlines, a 12-week GitHub-style consistency heatmap, automated plateau/fatigue deload alerts, and 5 dynamic Monday-anchored **Weekly Quests**.
- **Holistic Fitness OS (`Health OS`):** Unified `HealthHubScreen` (`/health`) and Today command strip integrating **Nutrition & Macros** (`kcal`/`kJ`, hydration, quick-add presets, protein streak + XP), **Body Composition** (7-day EMA weight trend chart, 10-site circumferences, progress photo vault), and **Cardio & Daily Readiness** (`0–100` readiness score blending muscle recovery/sleep/HRV, Zone 2 / HIIT logger with live pace & XP, daily steps, Apple Health / Health Connect / manual sync).
- **Warm-Up & Mobility, Coach Sharing & CSV/Cloud Sync:** Imbalance-linked 5-minute dynamic warm-ups with guided timers, ramp-up set calculator, and joint pain check-ins (`/mobility`); capturable OLED `PhysiqueShareCard`, portable read-only `strive://share/v1/...` coach share codes, RFC-4180 formula-safe CSV exports (`/share`); and offline-first `CloudSyncAdapter` + pluggable `SupabaseDataLayerBundle` seam with conflict resolution.
- **Strict Modular Storage Boundary** (Drift SQLite schema v4 + JSON backup v4, 21 tables, 11 repository/service contracts) allowing persistence backends to be swapped in `lib/main.dart` with zero UI or domain changes.
- **Full Unit Preferences & JSON/CSV Backup** with canonical SI metric persistence (`kg`, `km`, `cm`, `kcal`, `ml`, `ms`, `hours`, `seconds`).
