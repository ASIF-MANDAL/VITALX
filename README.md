# VITALX

A local-first Flutter training app featuring personalized workouts, guided 3D-rendered exercise demonstrations, interactive muscle anatomy, coach voice guidance, progress analytics, body tracking, and gamified XP/achievements.

## Highlights

- **Onboarding & Personalization** — Collects goals, experience level, training styles, equipment, and weekly schedule to tailor workout recommendations.
- **Workout Library & Builder** — 22 curated workouts, 62 exercises, search/filtering, saved/favorite workouts, and a custom workout builder.
- **Guided Exercise Demonstrations** — 28 unique exercises rendered from a rigged athlete model across 3 camera angles (`front`, `threeQuarter`, `side`), with playback speed control (`0.5×` / `1×` / `1.5×`), equipment props, phase timeline, form cues, common mistakes & corrections, interactive front/back muscle map, and customizable sets/reps/rest.
- **Active Workout Mode** — Live session timer, set tracking, rest countdown, integrated trainer preview, optional TTS coach voice cues (`flutter_tts`), pause/resume, and partial-session saving.
- **Progress, Body Tracking & Gamification** — Streaks, weekly volume/minutes charts (`fl_chart`), PRs, weight & body measurements history, goals, XP levels, and achievements.
- **Local Persistence** — Offline-first storage via Hive (`local_store.dart`), dark and light themes with `Sora` and `Manrope` typography.

## Project Structure

```text
lib/
  core/        Theme, router (go_router), formatting, stats, gamification, shared widgets
  data/        Models, Hive local store, seeded workouts/exercises, demo library & poses
  features/    Home, Onboarding, Workouts, Exercise Demo, Progress, Achievements, Profile
  state/       Riverpod providers, active workout controller, session actions
assets/
  fonts/       Sora & Manrope TTF fonts
  images/      Workout & coaching photography
  trainer/     84 encoded WebP sprite sheets (28 demos × 3 cameras, 6×5 grid, 480×600 cells)
tool/
  trainer/     Blender base rig, polish script, prop-enabled renderer, and batch export scripts
test/          Unit tests, demo registry & asset checks, widget integration tests
```

## Development Commands

```powershell
# Analyze and test
flutter analyze
flutter test

# Build release APK
flutter build apk --release
```

### Regenerating Trainer Sprite Sheets

Requires **Blender 5.3+** (with MPFB rig inside `tool/trainer/trainer_base.blend`) and **FFmpeg** on `PATH`:

```powershell
# 1. Re-export animation JSON targets from Dart pose data
flutter test test/tools/export_animation_data_test.dart

# 2. (Optional) Re-polish base blend textures/materials
blender -b tool/trainer/trainer_base.blend --python tool/trainer/polish_trainer.py -- tool/trainer/trainer_base.blend

# 3. Preview one exercise/camera
blender -b tool/trainer/trainer_base.blend --python tool/trainer/render_trainer.py -- --demo dumbbell-curl --cam threeQuarter --out <dir> --preview-only

# 4. Batch render all 28 × 3 sprite sheets into assets/trainer/
.\tool\trainer\render_all.ps1
```
