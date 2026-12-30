/// Central place for every monetisation identifier and rule.
///
/// ── Before publishing to Google Play ─────────────────────────────────────────
/// 1. Create an AdMob account linked to AdSense publisher
///    `pub-5827356003240919` and register the Android app
///    `com.asifmandal.vitalx`.
/// 2. Replace the four Google **test** IDs below with the real AdMob App ID and
///    ad unit IDs, and update the `com.google.android.gms.ads.APPLICATION_ID`
///    meta-data in `android/app/src/main/AndroidManifest.xml` to the same App
///    ID. While these test IDs are in use, ads are Google's official test ads
///    (safe to click, no revenue).
/// 3. In Play Console → Monetise → Products → In-app products, create a
///    one-time, non-consumable product with ID `remove_ads` priced at ₹99.
///    Add yourself as a licence tester to try the purchase flow.
/// ─────────────────────────────────────────────────────────────────────────────
class MonetizationConfig {
  const MonetizationConfig._();

  // Google's official Android test IDs (see file header).
  static const String admobAppId = 'ca-app-pub-3940256099942544~3347511713';
  static const String bannerAdUnitId = 'ca-app-pub-3940256099942544/9214589741';
  static const String interstitialAdUnitId = 'ca-app-pub-3940256099942544/1033172371';
  static const String rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';

  /// True while the IDs above are Google's test IDs. Shown in debug/settings
  /// copy only via comments — never surfaced as user-facing text.
  static const bool usingTestAds = true;

  /// One-time, non-consumable Play Billing product.
  static const String removeAdsProductId = 'remove_ads';

  /// Shown when Play cannot return a localised price (offline, emulator, etc.).
  static const String removeAdsFallbackPrice = '₹99';

  /// How long the rewarded video's ad-free pass lasts.
  static const Duration rewardedAdFreeDuration = Duration(hours: 24);

  /// Interstitials are capped to at most one per local calendar day.
  static const int maxInterstitialsPerDay = 1;

  /// Maximum time we wait for a rewarded video to load before giving up.
  static const Duration rewardedLoadTimeout = Duration(seconds: 12);

  /// Maximum time we wait for the UMP consent flow on launch.
  static const Duration consentTimeout = Duration(seconds: 8);

  /// Maximum time we wait for an interstitial to load before giving up.
  static const Duration interstitialLoadTimeout = Duration(seconds: 8);
}
