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

Expected result: `dist\VITALX-release.aab` (~90 MB) and `dist\VITALX-release.apk` (~92 MB), both signed by the upload key, package `com.asifmandal.vitalx`, version `1.0.0 (1)`.

Quick sanity checks:

```powershell
# Manifest: INTERNET + AD_ID declared (AdMob & Play Billing); no unexpected permissions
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

## Monetisation setup (AdMob + Play Billing)

VITALX ships with tasteful, removable ads and a one-time "Remove ads forever" purchase. Everything is wired in code; the following account/console steps are required before the public release.

### How ads and the purchase behave

| Placement | Rule |
| --- | --- |
| Onboarding, active workout, cold start | **Never any ads** |
| Banner | One anchored adaptive banner at the end of the Workout Library list only |
| Interstitial | At most **one per local calendar day**, shown only when leaving the completion screen after a finished workout; failure never blocks leaving |
| Rewarded video | User-initiated from Settings → Ads & support; finishing it grants/extending a **24-hour ad-free pass** |
| Remove ads forever | One-time Play Billing product `remove_ads` (₹99 base); hides banner + interstitial permanently, Restore Purchases available, synced silently from Play on launch |
| Offline | All training features work; ads simply do not load; consent/billing failures fail closed |
| Consent | Google UMP consent form runs only after onboarding is complete, before any ad request; "Ad privacy options" appears in Settings where required |

Monetisation state lives in its own Hive box (`vitalx_monetization`), so **Settings → Reset all data** never revokes a paid entitlement or resets the daily cap. The paid entitlement is also re-checked with Google Play on launch/restore.

### 1. AdMob (linked to your AdSense account)

1. Sign in at <https://admob.google.com> with the same Google account as AdSense (`pub-5827356003240919`), complete payments profile/tax info (needed before payouts; $100 payout threshold).
2. **Apps → Add app → Android**, choose "Is your app listed on a supported app store?" → **No** (until the Play listing exists), app name `VITALX`, package `com.asifmandal.vitalx`.
3. Create three **ad units** under the app: one **Banner**, one **Interstitial**, one **Rewarded**.
4. Paste the App ID (`ca-app-pub-…~…`) and three ad unit IDs (`ca-app-pub-…/…`) into `lib/core/monetization_config.dart` (`admobAppId`, `bannerAdUnitId`, `interstitialAdUnitId`, `rewardedAdUnitId`).
5. Update the `com.google.android.gms.ads.APPLICATION_ID` meta-data in `android/app/src/main/AndroidManifest.xml` to the **same real App ID**.
6. Create an `ads.txt` entry once AdMob asks for it (AdMob → app settings → `ads.txt` snippet on your domain; the app's GitHub Pages site is `https://asif-mandal.github.io/VITALX/`, so host `ads.txt` at `docs/ads.txt` if AdMob lists that domain).
7. In AdMob → **Privacy & messaging**, create and publish the GDPR (and US states) messages so the UMP consent form can appear.

> ✅ **Configured in this repository:** real production IDs for App ID `ca-app-pub-5827356003240919~3527438469`, Banner `/6550078275`, Interstitial `/7821906691` and Rewarded `/3043600619` (all under AdSense publisher `pub-5827356003240919`). No test ad unit IDs remain in the app. Never click your own live ads — use Google's test device / AdMob test ads if you need to exercise an ad unit manually.

### 2. Play Console — in-app product and billing

1. You need a Play Console **payments / merchant profile** (Play Console → Setup → Payments profile) before paid products can go live. In India, complete the required tax/payment details.
2. After the app exists in Play Console: **Monetise → Products → In-app products → Create product**:
   - Product ID: `remove_ads`
   - Name: `Remove ads forever`
   - Description: `Permanently removes banner and interstitial ads from VITALX. Ad-free status follows your Google Play account and can be restored on a new device.`
   - Price: ₹99 (base; Google converts for other countries), status **Active**.
3. **Setup → License testing**: add your own Google account (and any testers) so test purchases are free. Test: buy → panel switches to "Ad-free forever"; cancel → toast; Restore Purchases on a fresh install → entitlement returns.
4. Upload at least one build to a testing track (the product ID must exist in the app's Play listing) before testing billing on a device.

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
   - Ads: **Yes, the app contains ads** (Google AdMob)
   - Content rating: complete the questionnaire — answer "Allows users to purchase digital goods: Yes" (Health & Fitness → expected Everyone / 3+)
   - Target audience: 13+ (do not target children)
   - Data safety: **Yes, collects/shares the AdMob SDK data types listed in `store/play/listing.md`** (approximate location, device/advertising IDs, diagnostics, ad interactions — shared for advertising, analytics and fraud prevention; encrypted in transit; purchase history for app functionality); training data stays on-device; deletion available in-app (Settings → Reset all data)
   - Health apps: Health & Fitness → Fitness, not medical
   - Government apps / News apps / Financial features: No
   - Advertising ID: **used** (`com.google.android.gms.permission.AD_ID`) for AdMob
4. **Grow → Store presence → Main store listing**: paste the title, short description and full description from `store/play/listing.md`; upload:
   - App icon: `store/play/icon-512.png`
   - Feature graphic: `store/play/feature-graphic-1024x500.png`
   - Phone screenshots (in order): `01-home.png`, `02-workouts.png`, `03-guided-demo.png`, `04-watch-and-learn.png`, `05-exercise-guide.png`, `06-active-workout.png`, `07-progress.png`, `08-profile.png`
5. **Monetise → Products → In-app products**: create `remove_ads` (see "Monetisation setup" above), and add testers in **Setup → License testing**.
6. **Release → Testing → Internal testing** (recommended first): create a release, upload `dist/VITALX-release.aab`, add your own email as a tester, roll out, install from the opt-in link and do a final walkthrough on a real device — including a test purchase and Restore Purchases.
7. **Release → Production**: create a release, upload `dist/VITALX-release.aab`, use the "What's new" text from `store/play/listing.md`, select countries, and roll out. First-time apps may take a few days for review.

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
| Android permissions | Declared: `INTERNET` and `com.google.android.gms.permission.AD_ID`; merged from Google SDKs: `ACCESS_NETWORK_STATE`, Ads Services (AD_ID/attribution/topics), `com.android.vending.BILLING`, `WAKE_LOCK`, `FOREGROUND_SERVICE`; package-visibility `<queries>` for https/mailto links, share sheet and TTS engine |
| Monetisation | `google_mobile_ads` 9.3.0 (UMP consent, real AdMob banner/interstitial/rewarded units), `in_app_purchase` 3.3.2 (product `remove_ads`), all configured in `lib/core/monetization_config.dart` |
| R8 / ProGuard | `android/app/proguard-rules.pro` keeps Room/WorkManager reflective classes pulled in by the AdMob SDK so minified release builds launch correctly |
| Backup | Android cloud backup disabled (`allowBackup="false"`) |
| Legal | Bundled offline screens (`Privacy Policy`, `Terms of Use`) + Settings support/legal tiles; public copies in `docs/` |
| Store assets | Icon, feature graphic, 8 real 1080×2400 screenshots and full listing copy |
| Tests | `flutter analyze` clean; full `flutter test` suite green (including monetisation unit/widget tests with fake ad and billing services) |

> **Before publishing:** real AdMob IDs and the manifest App ID are already wired; create the `remove_ads` in-app product in Play Console and add yourself as a licence tester.

### Known non-blocking build notices

- Gradle prints a deprecation warning about `flutter_tts` applying the Kotlin Gradle Plugin; the build succeeds and future Flutter versions may require an updated `flutter_tts` release. Check `flutter pub outdated` before major upgrades.
- The release build uses the real AdMob production IDs (`lib/core/monetization_config.dart` + `AndroidManifest.xml`). Real ads only fill with network access and are subject to AdMob's fill rate; offline, the banner collapses and interstitial/rewarded simply stay unavailable.
- The bundle is large (~90 MB) because it embeds 84 WebP trainer sprite sheets, photography and the AdMob/Play Billing SDKs. This is fine for Play (limit is 200 MB base download); Android App Bundles deliver only the densities/assets a device needs.
- `flutter_tts` uses the device's built-in speech engine. If a device has no TTS engine installed, voice guidance silently does nothing; text cues remain on screen.

---

## 7. Post-launch checklist

- [ ] Reply to Play Console policy emails within the stated deadline.
- [ ] Keep the upload keystore + `key.properties` backed up in two places.
- [ ] Re-check the privacy/terms pages whenever app data practices change, and update the "Last updated" date in both `lib/data/legal/legal_docs.dart` and `docs/*.html`.
- [ ] Test the "Rate VITALX" link once the listing is live (it opens `https://play.google.com/store/apps/details?id=com.asifmandal.vitalx`).
- [ ] Verify real AdMob ads fill on a Play-installed build, check the UMP consent form in an EEA test location, and run a licence-tester purchase + Restore Purchases of `remove_ads`.
- [ ] Complete AdMob payments/tax (W-8BEN / PAN) and monitor the AdSense/AdMob $100 payout threshold.
- [ ] Spot-check a few exercise links periodically — YouTube videos can be removed by their creators; each exercise also has a "More videos" and "Written guides" search fallback.
