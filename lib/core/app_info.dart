/// Single source of truth for app identity, store links and support contacts.
///
/// Keep [version] in sync with `version:` in `pubspec.yaml` and the Play Store
/// listing copy in `store/play/listing.md`.
class AppInfo {
  const AppInfo._();

  static const String name = 'VITALX';
  static const String version = '1.0.0';
  static const String buildNumber = '1';
  static const String tagline = 'Train with intent. Track your evolution.';

  /// Android application id (also the iOS bundle id).
  static const String packageId = 'com.asifmandal.vitalx';

  static const String developer = 'Asif Mandal';
  static const String supportEmail = 'asifmandal67@gmail.com';

  static const String playStoreUrl = 'https://play.google.com/store/apps/details?id=$packageId';
  static const String repoUrl = 'https://github.com/ASIF-MANDAL/VITALX';

  /// Public legal pages (served from the repository's `docs/` folder via
  /// GitHub Pages). The same text is bundled offline in the app.
  static const String privacyPolicyUrl = 'https://asif-mandal.github.io/VITALX/privacy.html';
  static const String termsUrl = 'https://asif-mandal.github.io/VITALX/terms.html';

  static String get mailtoSupport => 'mailto:$supportEmail?subject=${Uri.encodeComponent('$name $version support')}';

  static String get shareAppText =>
      '$name — $tagline\n\nDiscover workouts, train with guided exercise demos, and track your progress.\n$playStoreUrl';
}
