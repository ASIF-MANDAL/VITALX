# VITALX — Play Store release guide

This is the end-to-end checklist for shipping VITALX `1.0.0` on Google Play. Everything that can be prepared in the repository is already done: the release is signed, the store graphics/list copy exist and the legal pages are published from `docs/`.

| Item | Location |
| --- | --- |
| Release App Bundle (upload to Play) | `dist/VITALX-release.aab` |
| Release APK (local testing / sideload) | `dist/VITALX-release.apk` |
| App icon (512×512) | `store/play/icon-512.png` |
| Feature graphic (1024×500) | `store/play/feature-graphic-1024x500.png` |
| Phone screenshots (1080×2400, 8 images) | `store/play/screenshots/` |
| Store listing copy & Play forms | `store/play/listing.md` |
| Public legal pages | `docs/privacy.html`, `docs/terms.html`, `docs/index.html` |
| Upload keystore (git-ignored — **back this up**) | `android/app/vitalx-upload-key.jks` |
| Signing credentials (git-ignored) | `android/key.properties` |

> `dist/`, `android/key.properties`, `*.jks` and `*.keystore` are git-ignored. Never commit them or paste the keystore password into the repository.

---

## 1. Back up the upload key (do this first)

Play App Signing uses two keys:

- **Upload key** — signs the bundles you upload from this project. It was generated at `android/app/vitalx-upload-key.jks` (alias `vitalx-upload`, RSA 2048, valid until 2054). The passwords are in `android/key.properties`.
- **App signing key** — generated and held by Google Play on first upload. You never see it, and you cannot lose it.

If the upload key is lost, you must request an upload key reset in Play Console. So **copy `android/app/vitalx-upload-key.jks` and the contents of `android/key.properties` to a password manager / encrypted backup now.**

The release build reads the credentials from `android/key.properties`:

```properties
storePassword=<see key.properties>
keyPassword=<see key.properties>
keyAlias=vitalx-upload
storeFile=vitalx-upload-key.jks
```

If the file is missing, `flutter build` still works but falls back to the debug key — never upload such a build to Play.

Verify the built APK is signed with the upload key:

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
& "C:\src\Android\Sdk\build-tools\36.0.0\apksigner.bat" verify --print-certs dist\VITALX-release.apk
# Signer #1 certificate DN: CN=VITALX, OU=Mobile, O=VITALX, L=Kolkata, ST=West Bengal, C=IN
```

---

## 2. Publish the legal pages (GitHub Pages)

The in-app Privacy Policy and Terms are also mirrored offline, but Play Console requires **public URLs**.

1. Push this repository to GitHub (`master`).
2. Open `https://github.com/ASIF-MANDAL/VITALX/settings/pages`.
3. Under **Build and deployment → Source**, choose **Deploy from a branch**.
4. Pick branch **`master`** and folder **`/docs`**, then **Save**.
5. Wait a minute and check these URLs return the pages:
   - `https://asif-mandal.github.io/VITALX/` — landing page
   - `https://asif-mandal.github.io/VITALX/privacy.html` — privacy policy
   - `https://asif-mandal.github.io/VITALX/terms.html` — terms of use

If you host the pages elsewhere, update `privacyPolicyUrl` and `termsUrl` in `lib/core/app_info.dart`, the "View online" buttons in the app, and the URLs in `store/play/listing.md` so all three match.

---

## 3. Build the release artifacts

From the repository root (requires Flutter 3.x, Android SDK 36, JDK 17 from Android Studio):

```powershell
flutter pub get
flutter analyze
flutter test

flutter build appbundle --release
flutter build apk --release

Copy-Item build\app\outputs\bundle\release\app-release.aab dist\VITALX-release.aab -Force
Copy-Item build\app\outputs\flutter-apk\app-release.apk dist\VITALX-release.apk -Force
```

Expected result: `dist\VITALX-release.aab` (~84 MB) and `dist\VITALX-release.apk` (~88 MB), both signed by the upload key, package `com.asifmandal.vitalx`, version `1.0.0 (1)`.

Quick sanity checks:

```powershell
# Manifest: no INTERNET permission, no unexpected permissions
& "C:\src\Android\Sdk\build-tools\36.0.0\aapt2.exe" dump badging dist\VITALX-release.apk | Select-String "package:|uses-permission|sdkVersion"

# Sideload onto an emulator/device to smoke-test the exact release binary
adb install -r dist\VITALX-release.apk
```

Store graphics can be regenerated at any time (requires Pillow, `pip install pillow`):

```powershell
python tool\make_icons.py            # launcher icons, adaptive icon layers, store icon
python tool\make_store_assets.py     # feature graphic (uses store/play/screenshots/01-home.png)
```

---

## 4. Create the app in Google Play Console

1. Sign in at <https://play.google.com/console> with the Google account for `asifmandal67@gmail.com` and enroll as a developer if you have not already (one-time fee).
2. **Create app**:
   - App name: `VITALX: Home Workout Tracker`
   - Default language: English (US)
   - App or game: **App**
   - Free or paid: **Free**
   - Declarations: tick the Play Console policies and US export laws checkboxes.
3. **Set up your app → App content** — answer using the tables in `store/play/listing.md`:
   - Privacy policy: `https://asif-mandal.github.io/VITALX/privacy.html`
   - App access: all functionality available without special access
   - Ads: no ads
   - Content rating: complete the questionnaire (Health & Fitness → expected Everyone / 3+)
   - Target audience: 13+ (do not target children)
   - Data safety: **does not collect or share user data**; processed on-device only; no encryption question applies; deletion available in-app (Settings → Reset all data)
   - Health apps: Health & Fitness → Fitness, not medical
   - Government apps / News apps / Financial features: No
   - Advertising ID: not used
4. **Grow → Store presence → Main store listing**: paste the title, short description and full description from `store/play/listing.md`; upload:
   - App icon: `store/play/icon-512.png`
   - Feature graphic: `store/play/feature-graphic-1024x500.png`
   - Phone screenshots (in order): `01-home.png`, `02-workouts.png`, `03-guided-demo.png`, `04-watch-and-learn.png`, `05-exercise-guide.png`, `06-active-workout.png`, `07-progress.png`, `08-profile.png`
5. **Release → Testing → Internal testing** (recommended first): create a release, upload `dist/VITALX-release.aab`, add your own email as a tester, roll out, install from the opt-in link and do a final walkthrough on a real device.
6. **Release → Production**: create a release, upload `dist/VITALX-release.aab`, use the "What's new" text from `store/play/listing.md`, select countries, and roll out. First-time apps may take a few days for review.

> When asked about **Play App Signing**, accept it (default). Google holds the app signing key; this project's keystore is the upload key.

---

## 5. Shipping updates (version 1.0.1, 1.1.0, …)

1. Bump `version: 1.0.0+1` in `pubspec.yaml` (the number after `+` is the Android `versionCode`, which must strictly increase for every upload) and update `AppInfo.version` in `lib/core/app_info.dart` if the public version changes.
2. Update the "What's new" text and any changed parts of `store/play/listing.md` if features changed.
3. Re-run `flutter analyze`, `flutter test`, then rebuild the AAB and copy it to `dist/`.
4. In Play Console → **Production → Create new release**, upload the new `.aab` and roll out.

---

## 6. What is already configured in the repository

| Area | Status |
| --- | --- |
| Application ID / namespace | `com.asifmandal.vitalx` (Kotlin `MainActivity` moved to the matching package) |
| iOS bundle identifier | `com.asifmandal.vitalx` (for any future iOS build) |
| Release signing | `android/app/build.gradle.kts` reads `android/key.properties`; upload key generated |
| Launcher icon | Legacy icons + adaptive icon (gradient background drawable + foreground layers for all densities) |
| Splash / launch theme | Dark `#08090D` canvas with the VITALX mark, including Android 12+ `windowSplashScreen*` attributes |
| Android permissions | No `INTERNET`; package-visibility `<queries>` for https/mailto links, share sheet and TTS engine |
| Backup | Android cloud backup disabled (`allowBackup="false"`) |
| Legal | Bundled offline screens (`Privacy Policy`, `Terms of Use`) + Settings support/legal tiles |
| Store assets | Icon, feature graphic, 8 real 1080×2400 screenshots and full listing copy |
| Tests | `flutter analyze` clean; full `flutter test` suite green |

### Known non-blocking build notices

- Gradle prints a deprecation warning about `flutter_tts` applying the Kotlin Gradle Plugin; the build succeeds and future Flutter versions may require an updated `flutter_tts` release. Check `flutter pub outdated` before major upgrades.
- The bundle is large (~84 MB) because it embeds 84 WebP trainer sprite sheets and photography. This is fine for Play (limit is 200 MB base download); Android App Bundles deliver only the densities/assets a device needs.
- `flutter_tts` uses the device's built-in speech engine. If a device has no TTS engine installed, voice guidance silently does nothing; text cues remain on screen.

---

## 7. Post-launch checklist

- [ ] Reply to Play Console policy emails within the stated deadline.
- [ ] Keep the upload keystore + `key.properties` backed up in two places.
- [ ] Re-check the privacy/terms pages whenever app data practices change, and update the "Last updated" date in both `lib/data/legal/legal_docs.dart` and `docs/*.html`.
- [ ] Test the "Rate VITALX" link once the listing is live (it opens `https://play.google.com/store/apps/details?id=com.asifmandal.vitalx`).
- [ ] Spot-check a few exercise links periodically — YouTube videos can be removed by their creators; each exercise also has a "More videos" and "Written guides" search fallback.
