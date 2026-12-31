# VITALX

A local-first Flutter training app featuring personalized workouts, guided 3D-rendered exercise demonstrations, interactive muscle anatomy, coach voice guidance, progress analytics, body tracking, and gamified XP/achievements.

## Highlights

- **Onboarding & Personalization** — Collects goals, experience level, training styles, equipment, and weekly schedule to tailor workout recommendations.
- **Workout Library & Builder** — 22 curated workouts, 62 exercises, search/filtering, saved/favorite workouts, and a custom workout builder.
- **Guided Exercise Demonstrations** — 28 unique exercises rendered from a rigged athlete model across 3 camera angles (`front`, `threeQuarter`, `side`), with playback speed control (`0.5×` / `1×` / `1.5×`), equipment props, phase timeline, form cues, common mistakes & corrections, interactive front/back muscle map, and customizable sets/reps/rest.
- **Exercise Learning Resources** — Every one of the 62 exercises has a hand-picked YouTube tutorial (verified via YouTube oEmbed) plus fallbacks to more videos and trusted written guides. Demo-less exercises open a full written guide page with steps, coach's tip, muscles and equipment, and the active-workout screen can open the guide for any exercise.
- **Active Workout Mode** — Live session timer, set tracking, rest countdown, integrated trainer preview, optional TTS coach voice cues (`flutter_tts`), pause/resume, and partial-session saving.
- **Progress, Body Tracking & Gamification** — Streaks, weekly volume/minutes charts (`fl_chart`), PRs, weight & body measurements history, goals, XP levels, and achievements.
- **Sharing & Legal** — Share workout/profile summaries from the app (honouring the "Include stats" and "Private profile" settings), plus offline Privacy Policy and Terms screens, open-source licences and support contact in Settings.
- **Local Persistence** — Offline-first storage via Hive (`local_store.dart`) and Android cloud backup disabled; dark and light themes with `Sora` and `Manrope` typography. Every training feature works without a connection.
- **Monetisation (removable)** — Google AdMob banner (Workout Library only), capped post-workout interstitial (max 1/day) and opt-in rewarded video for a 24-hour ad-free pass; one-time Play Billing purchase `remove_ads` ("Remove ads forever") with Restore Purchases and Google UMP consent. No ads during onboarding, active workouts or cold start; ads never block training offline. Real AdMob App ID, banner, interstitial and rewarded unit IDs and all rules live in `lib/core/monetization_config.dart`. See [`store/PLAY_STORE_RELEASE.md`](store/PLAY_STORE_RELEASE.md#monetisation-setup-admob--play-billing).

## Project Structure

```text
lib/
  core/        Theme, router (go_router), app info, monetization config, external links, share helpers, formatting, stats, gamification, shared widgets
  data/        Models, Hive local store, AdMob & Play Billing services, seeded workouts/exercises, demo library & poses, exercise guides, legal docs
  features/    Home, Onboarding, Workouts, Exercise Demo, Progress, Achievements, Profile, Monetization (ad-free panel), Legal
  state/       Riverpod providers, active workout controller, monetization providers, session actions
assets/
  fonts/       Sora & Manrope TTF fonts
  images/      Workout & coaching photography
  trainer/     84 encoded WebP sprite sheets (28 demos × 3 cameras, 8×6 grid, 400×500 cells, 3200×3000 RGBA)
tool/
  trainer/     Blender base rig, polish script, prop-enabled renderer, and batch export scripts
  make_icons.py         Launcher icons, adaptive icon layers, 512px store icon
  make_store_assets.py  Play feature graphic (1024×500) from a real phone screenshot
test/          Unit tests, demo registry & asset checks, guide/share/legal tests, widget integration tests
docs/          GitHub Pages site: landing page, privacy policy, terms, screenshots
store/play/    Play Store listing kit: copy, data-safety answers, icon, feature graphic, screenshots
store/         Release guide (kept out of the published `/docs` site) + Play listing kit
```

## Development Commands

```powershell
# Analyze and test
flutter analyze
flutter test

# Release builds (signed with the upload key from android/key.properties)
flutter build appbundle --release   # dist/VITALX-release.aab  (upload to Play)
flutter build apk --release         # dist/VITALX-release.apk  (sideload / test)
```

## Release & Play Store

VITALX `1.0.0` is configured for release under the application id `com.asifmandal.vitalx` with release signing, adaptive launcher icon, dark splash screen and disabled Android backup. See:

- [`store/PLAY_STORE_RELEASE.md`](store/PLAY_STORE_RELEASE.md) — complete Play Store release guide, signing-key backup, GitHub Pages setup and update procedure (kept outside `docs/` so it is not published on the public site).
- [`store/play/listing.md`](store/play/listing.md) — copy/paste store listing copy plus Data safety and Content rating answers.
- [`docs/index.html`](docs/index.html), [`docs/privacy.html`](docs/privacy.html), [`docs/terms.html`](docs/terms.html) — public site published with GitHub Pages from `/docs`.

The legal text is bundled offline in `lib/data/legal/legal_docs.dart`; keep it in sync with the HTML pages when it changes.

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
