<p align="center">
  <img src="docs/icon-512.png" width="96" height="96" alt="VITALX app icon" />
</p>

<h1 align="center">VITALX</h1>

<p align="center">
  <strong>Train with intent. Track your evolution.</strong><br />
  An offline-first Android fitness app — personalised workouts, 28 guided trainer demos,
  tutorials and written guides for 62 exercises, private progress tracking,
  and limited ads you can remove forever.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Android-7.0%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android 7.0+" />
  <img src="https://img.shields.io/badge/Version-1.0.0-c6ff4d?style=for-the-badge&labelColor=08090d" alt="Version 1.0.0" />
  <img src="https://img.shields.io/badge/Offline--first-100%25-12141c?style=for-the-badge" alt="Offline-first" />
</p>

<p align="center">
  <a href="https://asif-mandal.github.io/VITALX/"><strong>Website</strong></a>
  &nbsp;·&nbsp;
  <a href="https://asif-mandal.github.io/VITALX/privacy.html"><strong>Privacy Policy</strong></a>
  &nbsp;·&nbsp;
  <a href="https://asif-mandal.github.io/VITALX/terms.html"><strong>Terms of Use</strong></a>
  &nbsp;·&nbsp;
  <a href="store/play/listing.md"><strong>Play Store Kit</strong></a>
</p>

<p align="center">
  <img src="docs/feature-graphic.png" alt="VITALX — Train with intent. Track your evolution. Guided exercise demos, written steps and video tutorials plus offline workout tracking." width="100%" />
</p>

---

## About

VITALX turns your phone into a private training studio. There is no account, no sign-up and no server storing your training data — your profile, workouts, body check-ins and progress stay in the app's private storage on your device, with Android cloud backup disabled.

| | |
|---|---|
| **62 exercises** | every one with a hand-picked YouTube tutorial plus trusted written guides |
| **28 guided demos** | 3D-rendered trainer animations across three camera angles |
| **22 curated workouts** | plus a custom workout builder |
| **0 accounts** | no login, no subscription, no data leaving your device |

## Screenshots

| Today | Workout Library | Guided trainer demo | Watch & learn |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01-home.webp" width="210" alt="VITALX Today dashboard" /> | <img src="docs/screenshots/02-workouts.webp" width="210" alt="VITALX Workout Library" /> | <img src="docs/screenshots/03-guided-demo.webp" width="210" alt="Guided trainer demo of a Barbell Back Squat" /> | <img src="docs/screenshots/04-watch-and-learn.webp" width="210" alt="Exercise tutorials in VITALX" /> |
| Recommended workout, activity rings and daily focus | Search, filter by category and pick a session | Front, three-quarter and side views with speed controls | Hand-picked tutorial videos open in your browser |

| Exercise guide | Active workout | Progress | Your corner |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/05-exercise-guide.webp" width="210" alt="Written exercise guide" /> | <img src="docs/screenshots/06-active-workout.webp" width="210" alt="Active workout tracker" /> | <img src="docs/screenshots/07-progress.webp" width="210" alt="VITALX Progress screen" /> | <img src="docs/screenshots/08-profile.webp" width="210" alt="VITALX Profile screen" /> |
| Steps, form cues, muscle focus and coach tips | Set-by-set logging, rest timer and next-exercise preview | Weekly activity, totals, streaks and personal records | Level, XP, lifetime stats, history and settings |

## Highlights

- **Onboarding & personalisation** — collects goals, experience level, training styles, equipment and weekly schedule to tailor workout recommendations.
- **Workout Library & builder** — 22 curated workouts, 62 exercises, search and filtering, saved/favourite workouts, and a custom workout builder.
- **Guided exercise demonstrations** — 28 unique exercises rendered from a rigged athlete model across 3 camera angles (`front`, `threeQuarter`, `side`), with playback speed (`0.5×` / `1×` / `1.5×`), equipment props, phase timeline, form cues, common mistakes and corrections, interactive front/back muscle map, and customisable sets/reps/rest.
- **Exercise learning resources** — every one of the 62 exercises has a hand-picked YouTube tutorial plus links to trusted written guides. Demo-less exercises open a full written guide with steps, coach's tip, muscles and equipment, and the active-workout screen can open the guide for any exercise.
- **Active workout mode** — live session timer, set tracking, rest countdown, integrated trainer preview, optional TTS coach voice cues (`flutter_tts`), pause/resume and partial-session saving.
- **Progress, body tracking & gamification** — streaks, weekly volume/minutes charts (`fl_chart`), PRs, weight and body measurement history, goals, XP levels and achievements.
- **Sharing & legal** — share workout/profile summaries (honouring the "Include stats" and "Private profile" settings), plus offline Privacy Policy and Terms screens in Settings.
- **Local persistence** — offline-first Hive storage (`local_store.dart`), dark and light themes with `Sora` and `Manrope` typography. Every training feature works without a connection.
- **Free with removable ads** — Google AdMob banner at the end of the Workout Library, at most one post-workout interstitial per local day, and an opt-in rewarded video that grants a 24-hour ad-free pass. Remove ads forever with a one-time ₹99 Google Play purchase and Restore Purchases; Google UMP handles consent where required. No ads during onboarding, in an active workout or on cold start, and no ads are ever requested while ad-free.

## Ads, privacy & data

- **No account and no analytics SDK** — VITALX does not run a server that stores training data and does not include third-party analytics or crash-reporting SDKs.
- **Ads need a connection** — banner, interstitial and rewarded videos load only when online and never block a workout. Without a connection the app is fully functional and ads simply do not appear.
- **Consent first** — where required by law (EEA, UK, Switzerland, regulated US states), the Google UMP SDK shows a consent form before ads are requested, and a **Privacy options** entry is available in Settings.
- **Purchase without a backend** — the "Remove ads forever" entitlement is verified and restored through Google Play Billing (`in_app_purchase`); it survives reinstalls via Restore Purchases on the same Google Play account.
- **Erase everything** — Settings → Reset all data clears all local training data at any time. Full details are in the [Privacy Policy](https://asif-mandal.github.io/VITALX/privacy.html) and [Terms of Use](https://asif-mandal.github.io/VITALX/terms.html), both mirrored offline in the app.

## Tech stack

| Layer | Choice |
|---|---|
| Framework | Flutter (Dart 3) |
| State | Riverpod |
| Navigation | `go_router` |
| Local storage | Hive (`local_store.dart`), cloud backup disabled |
| Charts | `fl_chart` |
| Ads | Google Mobile Ads (AdMob) + UMP consent SDK |
| Purchases | Google Play Billing via `in_app_purchase` |
| Voice | `flutter_tts` |
| Animation assets | 84 encoded WebP sprite sheets (28 demos × 3 cameras) generated from a Blender rig |
| Legal screens | Bundled offline in `lib/data/legal/legal_docs.dart` |

## Project structure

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
test/          Unit tests, demo registry & asset checks, guide/share/legal tests, widget integration tests, monetization tests
docs/          GitHub Pages site: landing page, privacy policy, terms, screenshots (published from /docs)
store/         Release guide (kept out of the published /docs site) and Play Store listing kit
  play/        Copy, Data safety answers, icon, feature graphic, screenshots
android/       Android project, signing config (from git-ignored key.properties), R8 ProGuard rules
```

## Development

Requires Flutter 3.x and the Android SDK (minSdk 24, targetSdk 36).

```powershell
# Fetch dependencies
flutter pub get

# Static analysis and tests
flutter analyze
flutter test

# Release builds (signed with the upload key from android/key.properties)
flutter build appbundle --release   # dist/VITALX-release.aab  (upload to Play)
flutter build apk --release         # dist/VITALX-release.apk  (sideload / test)
```

Release artifacts are written to the git-ignored `dist/` folder. The upload keystore (`android/app/vitalx-upload-key.jks`) and `android/key.properties` are never committed.

## Release & Play Store

VITALX `1.0.0` is configured for release under the application id `com.asifmandal.vitalx` with release signing, adaptive launcher icon, dark splash screen, R8-safe release rules and disabled Android backup.

- [`store/PLAY_STORE_RELEASE.md`](store/PLAY_STORE_RELEASE.md) — complete Play Store release guide: signing-key backup, AdMob & Play Billing setup, UMP messages, GitHub Pages setup and update procedure.
- [`store/play/listing.md`](store/play/listing.md) — copy/paste store listing copy plus Data safety and Content rating answers.
- [`docs/index.html`](docs/index.html), [`docs/privacy.html`](docs/privacy.html), [`docs/terms.html`](docs/terms.html) — public site published with GitHub Pages from `/docs`.

The legal text is bundled offline in `lib/data/legal/legal_docs.dart`; keep it in sync with the HTML pages when either changes.

<details>
<summary><strong>Regenerating trainer sprite sheets</strong></summary>

Requires **Blender 5.3+** (with the MPFB rig inside `tool/trainer/trainer_base.blend`) and **FFmpeg** on `PATH`:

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

</details>

---

<p align="center">
  <sub>VITALX · version 1.0.0 · Built by Asif Mandal · <a href="mailto:asifmandal67@gmail.com">asifmandal67@gmail.com</a></sub>
</p>
