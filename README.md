# STRIVE

> *Train every muscle. Master every metric.*

**STRIVE** is an offline-first anatomical strength tracker, interactive 3D muscle heatmap, and modular personal Fitness OS built with Flutter, Riverpod, GoRouter, Drift/SQLite, and an offline Three.js WebGL viewer.

> Note: The repository directory (`/home/anish/main/projects/myoforge`), Dart package name (`myoforge`), and local storage filenames (`myoforge.sqlite`, `myoforge.user_preferences.v1`) are preserved intentionally so existing imports, git history, and on-device data remain unbroken. All user-facing brand labels are defined centrally in [lib/app/app_brand.dart](lib/app/app_brand.dart).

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

## Key Capabilities (Phase 1 Complete)
- **11 Muscle Groups / 28 Sub-Muscles** mapped across **129 curated exercises** with primary/secondary fractional volume credit.
- **Interactive 3D / 2D Anatomical Heatmap** (`assets/body3d/body_viewer.html`, ~514 KB offline bundle) with Volume & Recovery modes, camera presets, and automatic native 2D canvas fallback.
- **Fast Active Workout Logger** with RPE picker, unilateral per-arm toggle, live rest timer, and XP / Rank tier progression (`Bronze → Apex`).
- **Routine Builder & Coverage Audit** with 3 starter routines and 6 structural imbalance ratio diagnostics.
- **Strict Modular Storage Boundary** allowing persistence backends (e.g., Drift/SQLite → Supabase) to be swapped in `lib/main.dart` with zero UI or domain changes.
- **Full Unit Preferences & JSON Backup/Restore** with canonical SI metric persistence (`kg`, `km`, `cm`, `kcal`).
