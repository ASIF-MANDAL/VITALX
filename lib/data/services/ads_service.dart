import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/monetization_config.dart';

/// Result of an opt-in rewarded video attempt.
enum RewardedOutcome {
  /// The user watched the video to the end and earned the reward.
  earned,

  /// The video was shown but closed before the reward was earned.
  dismissed,

  /// No video could be loaded or shown (offline, no fill, consent declined).
  unavailable,
}

/// Ad abstraction so the app stays testable and can gracefully no-op when ads
/// are not available (tests, unsupported platforms, offline).
abstract class AdService {
  /// Runs the UMP consent flow and initialises the Mobile Ads SDK.
  /// Returns `true` only when ads may be requested. Safe to call more than once.
  Future<bool> initialize();

  Future<bool> isPrivacyOptionsRequired();

  Future<void> showPrivacyOptions();

  /// Loads and shows a rewarded video. Never throws.
  Future<RewardedOutcome> showRewarded();

  /// Best-effort preload of the post-workout interstitial. Never throws.
  Future<void> preloadInterstitial();

  /// Shows a previously preloaded interstitial. Returns `true` if it was shown
  /// and dismissed. Returns `false` immediately when none is ready.
  Future<bool> showInterstitial();

  /// Returns the banner widget for the current ad-free eligibility.
  Widget buildBanner({required double width});
}

/// Used in widget tests and on platforms without ads support.
class NoopAdService implements AdService {
  const NoopAdService();

  @override
  Future<bool> initialize() async => false;

  @override
  Future<bool> isPrivacyOptionsRequired() async => false;

  @override
  Future<void> showPrivacyOptions() async {}

  @override
  Future<RewardedOutcome> showRewarded() async => RewardedOutcome.unavailable;

  @override
  Future<void> preloadInterstitial() async {}

  @override
  Future<bool> showInterstitial() async => false;

  @override
  Widget buildBanner({required double width}) => const SizedBox.shrink();
}

/// Real Google Mobile Ads + UMP implementation.
class AdMobService implements AdService {
  bool _initialized = false;
  Future<bool>? _initializing;

  InterstitialAd? _interstitial;
  bool _loadingInterstitial = false;
  Completer<bool>? _interstitialShow;

  @override
  Future<bool> initialize() {
    if (_initialized) return Future.value(true);
    final inFlight = _initializing;
    if (inFlight != null) return inFlight;
    final future = _doInitialize();
    _initializing = future;
    return future.whenComplete(() => _initializing = null);
  }

  Future<bool> _doInitialize() async {
    final consent = ConsentInformation.instance;
    try {
      final updateDone = Completer<void>();
      consent.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () {
          if (!updateDone.isCompleted) updateDone.complete();
        },
        (FormError error) {
          if (!updateDone.isCompleted) updateDone.complete();
        },
      );
      await updateDone.future.timeout(MonetizationConfig.consentTimeout, onTimeout: () {});
    } catch (_) {
      // Offline or UMP unavailable — continue to the canRequestAds check.
    }
    try {
      await ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) {})
          .timeout(MonetizationConfig.consentTimeout, onTimeout: () {});
    } catch (_) {
      // The consent form is best-effort; canRequestAds below is authoritative.
    }
    bool canRequestAds = false;
    try {
      canRequestAds = await consent.canRequestAds();
    } catch (_) {
      canRequestAds = false;
    }
    if (!canRequestAds) return false;
    try {
      await MobileAds.instance.initialize();
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.t),
      );
      _initialized = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> isPrivacyOptionsRequired() async {
    try {
      final status = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> showPrivacyOptions() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((FormError? error) {})
          .timeout(MonetizationConfig.consentTimeout, onTimeout: () {});
    } catch (_) {
      // Nothing else to do — privacy form can be retried from Settings.
    }
  }

  @override
  Future<RewardedOutcome> showRewarded() async {
    if (!_initialized || !MonetizationConfig.hasRewardedAdUnit) {
      return RewardedOutcome.unavailable;
    }
    final loaded = Completer<RewardedAd?>();
    try {
      await RewardedAd.load(
        adUnitId: MonetizationConfig.rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (!loaded.isCompleted) loaded.complete(ad);
          },
          onAdFailedToLoad: (error) {
            if (!loaded.isCompleted) loaded.complete(null);
          },
        ),
      );
    } catch (_) {
      return RewardedOutcome.unavailable;
    }
    final ad = await loaded.future.timeout(
      MonetizationConfig.rewardedLoadTimeout,
      onTimeout: () => null,
    );
    if (ad == null) return RewardedOutcome.unavailable;

    final dismissed = Completer<bool>();
    var earned = false;
    var failedToShow = false;
    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!dismissed.isCompleted) dismissed.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        failedToShow = true;
        ad.dispose();
        if (!dismissed.isCompleted) dismissed.complete(false);
      },
    );
    try {
      await ad.show(onUserEarnedReward: (ad, reward) => earned = true);
    } catch (_) {
      try {
        ad.dispose();
      } catch (_) {}
      return RewardedOutcome.unavailable;
    }
    final closed = await dismissed.future.timeout(const Duration(minutes: 5), onTimeout: () => true);
    if (!closed || failedToShow) return RewardedOutcome.unavailable;
    return earned ? RewardedOutcome.earned : RewardedOutcome.dismissed;
  }

  @override
  Future<void> preloadInterstitial() async {
    if (!_initialized || !MonetizationConfig.hasInterstitialAdUnit) return;
    if (_interstitial != null || _loadingInterstitial) return;
    _loadingInterstitial = true;
    try {
      await InterstitialAd.load(
        adUnitId: MonetizationConfig.interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _loadingInterstitial = false;
            _interstitial = ad;
            ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                if (identical(_interstitial, ad)) _interstitial = null;
                _finishInterstitialShow(true);
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                ad.dispose();
                if (identical(_interstitial, ad)) _interstitial = null;
                _finishInterstitialShow(false);
              },
            );
          },
          onAdFailedToLoad: (error) {
            _loadingInterstitial = false;
          },
        ),
      );
    } catch (_) {
      _loadingInterstitial = false;
    }
  }

  @override
  Future<bool> showInterstitial() async {
    final ad = _interstitial;
    if (ad == null || !_initialized || !MonetizationConfig.hasInterstitialAdUnit) {
      return false;
    }
    _interstitial = null;
    final done = Completer<bool>();
    _interstitialShow = done;
    try {
      await ad.show();
    } catch (_) {
      _interstitialShow = null;
      try {
        ad.dispose();
      } catch (_) {}
      return false;
    }
    return done.future.timeout(const Duration(minutes: 5), onTimeout: () => true);
  }

  void _finishInterstitialShow(bool shown) {
    final pending = _interstitialShow;
    _interstitialShow = null;
    if (pending != null && !pending.isCompleted) pending.complete(shown);
  }

  @override
  Widget buildBanner({required double width}) {
    if (!MonetizationConfig.hasBannerAdUnit) return const SizedBox.shrink();
    return _AdMobBanner(width: width);
  }
}

/// Loads one anchored adaptive banner and shows it once filled. Fails silently
/// (collapses to zero size) when offline or when no ad is available.
class _AdMobBanner extends StatefulWidget {
  const _AdMobBanner({required this.width});

  final double width;

  @override
  State<_AdMobBanner> createState() => _AdMobBannerState();
}

class _AdMobBannerState extends State<_AdMobBanner> {
  BannerAd? _banner;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading || _banner != null) return;
    _loading = true;
    try {
      final width = widget.width.clamp(300.0, 720.0).truncate();
      final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSizeWithOrientation(
        Orientation.portrait,
        width,
      );
      if (!mounted || size == null) {
        _loading = false;
        return;
      }
      final banner = BannerAd(
        adUnitId: MonetizationConfig.bannerAdUnitId,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
              _loading = false;
              return;
            }
            setState(() {
              _banner = ad as BannerAd;
              _loading = false;
            });
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            _loading = false;
          },
        ),
      );
      await banner.load();
    } catch (_) {
      _loading = false;
    }
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;
    if (banner == null) return const SizedBox.shrink();
    return SizedBox(
      width: banner.size.width.toDouble(),
      height: banner.size.height.toDouble(),
      child: AdWidget(ad: banner),
    );
  }
}

/// Picks the real implementation on devices and a safe no-op in tests/web.
AdService createDefaultAdService() {
  if (kIsWeb) return const NoopAdService();
  if (Platform.environment['FLUTTER_TEST'] == 'true' || Platform.environment.containsKey('FLUTTER_TEST')) {
    return const NoopAdService();
  }
  return AdMobService();
}
