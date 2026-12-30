/// Central place for every monetisation identifier and rule.
///
/// ── Current AdMob setup ─────────────────────────────────────────────────────
/// The App ID and Banner unit below are the real production IDs from the AdMob
/// account linked to AdSense publisher `pub-5827356003240919` for the Android
/// app `com.asifmandal.vitalx`.
///
/// All three ad formats are live production units for the same AdMob app:
///   • Banner — anchored adaptive banner at the end of the Workout Library only.
///   • Interstitial — at most one per local calendar day, shown only when
///     leaving a finished workout's completion screen.
///   • Rewarded — opt-in from Settings → Ads & support; finishing the video
///     grants (or extends) a 24-hour ad-free pass.
/// No test ad unit IDs remain in the app, so test traffic cannot leak into
/// release builds.
///
/// Play Console → Monetise → Products → In-app products still needs the
/// one-time, non-consumable product `remove_ads` priced at ₹99, and your
/// account added under Setup → License testing to test purchases.
/// ─────────────────────────────────────────────────────────────────────────────
class MonetizationConfig {
  const MonetizationConfig._();

  /// Real AdMob App ID — must match the `APPLICATION_ID` meta-data in
  /// `android/app/src/main/AndroidManifest.xml`.
  static const String admobAppId = 'ca-app-pub-5827356003240919~3527438469';

  /// Real AdMob Banner unit, shown only at the end of the Workout Library.
  static const String bannerAdUnitId = 'ca-app-pub-5827356003240919/6550078275';

  /// Real AdMob Interstitial unit — capped post-workout interstitial, shown
  /// only when leaving the completion screen, at most once per local day.
  static const String interstitialAdUnitId = 'ca-app-pub-5827356003240919/7821906691';

  /// Real AdMob Rewarded unit — opt-in from Settings; finishing the video
  /// grants (or extends) a 24-hour ad-free pass.
  static const String rewardedAdUnitId = 'ca-app-pub-5827356003240919/3043600619';

  static bool get hasBannerAdUnit => bannerAdUnitId.isNotEmpty;
  static bool get hasInterstitialAdUnit => interstitialAdUnitId.isNotEmpty;
  static bool get hasRewardedAdUnit => rewardedAdUnitId.isNotEmpty;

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
