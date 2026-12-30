import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/monetization_config.dart';
import '../data/models/monetization_state.dart';
import '../data/seed/seed_gamification.dart' show dayKey;
import '../data/services/ads_service.dart';
import '../data/services/billing_service.dart';
import 'providers.dart';

// ───────────────────────────── Services ─────────────────────────────

final adsServiceProvider = Provider<AdService>((ref) => createDefaultAdService());

final billingServiceProvider = Provider<BillingService>((ref) => createDefaultBillingService());

/// True once a Rewarded ad unit ID is configured (see
/// `MonetizationConfig.rewardedAdUnitId`). The Settings panel hides the
/// "watch a video" option until then so it never offers an unavailable reward.
final rewardedAdsEnabledProvider = Provider<bool>((ref) => MonetizationConfig.hasRewardedAdUnit);

// ───────────────────────────── Entitlements & caps ─────────────────────────────

final monetizationProvider =
    NotifierProvider<MonetizationNotifier, MonetizationState>(MonetizationNotifier.new);

class MonetizationNotifier extends Notifier<MonetizationState> {
  @override
  MonetizationState build() => ref.read(storeProvider).readMonetization();

  void _write(MonetizationState next) {
    state = next;
    ref.read(storeProvider).writeMonetization(next);
  }

  bool isAdFreeAt(DateTime now) => state.isAdFreeAt(now);

  /// Interstitials are capped to at most one per local calendar day and never
  /// run for users who removed ads or hold an active rewarded pass.
  bool canShowInterstitialAt(DateTime now) {
    if (state.isAdFreeAt(now)) return false;
    return state.lastInterstitialDay != dayKey(now);
  }

  void markInterstitialShown(DateTime now) {
    _write(state.copyWith(lastInterstitialDay: dayKey(now)));
  }

  /// Grants the permanent ad-free entitlement after a verified Play purchase
  /// or restore. Idempotent.
  void grantRemoveAds() {
    if (state.adsRemoved) return;
    _write(state.copyWith(adsRemoved: true));
  }

  /// Grants (or extends) the 24-hour ad-free pass earned from a rewarded video.
  void grantRewardedPass(DateTime now) {
    final current = state.adFreeUntil;
    final base = current != null && current.isAfter(now) ? current : now;
    final until = base.add(MonetizationConfig.rewardedAdFreeDuration);
    _write(state.copyWith(
      adFreeUntil: until,
      rewardedClaims: state.rewardedClaims + 1,
    ));
  }
}

// ───────────────────────────── Ads readiness / UMP ─────────────────────────────

class AdsUiState {
  const AdsUiState({this.ready = false, this.privacyOptionsRequired = false});

  /// True only after consent allows ad requests and Mobile Ads is initialised.
  final bool ready;
  final bool privacyOptionsRequired;

  AdsUiState copyWith({bool? ready, bool? privacyOptionsRequired}) => AdsUiState(
        ready: ready ?? this.ready,
        privacyOptionsRequired: privacyOptionsRequired ?? this.privacyOptionsRequired,
      );
}

final adsUiProvider = NotifierProvider<AdsUiNotifier, AdsUiState>(AdsUiNotifier.new);

class AdsUiNotifier extends Notifier<AdsUiState> {
  bool _started = false;

  @override
  AdsUiState build() => const AdsUiState();

  /// Runs once per app process, non-blocking, and fails closed (no ads).
  Future<void> ensureInitialized() async {
    if (_started) return;
    _started = true;
    final service = ref.read(adsServiceProvider);
    try {
      final ready = await service.initialize();
      var privacyRequired = false;
      try {
        privacyRequired = await service.isPrivacyOptionsRequired();
      } catch (_) {
        privacyRequired = false;
      }
      state = AdsUiState(ready: ready, privacyOptionsRequired: privacyRequired);
    } catch (_) {
      state = const AdsUiState();
    }
  }

  Future<void> showPrivacyOptions() async {
    try {
      final service = ref.read(adsServiceProvider);
      await service.showPrivacyOptions();
      // Consent may have been granted or revoked inside the form, so re-check
      // whether ads may be requested and whether the options entry is needed.
      var ready = false;
      try {
        ready = await service.initialize();
      } catch (_) {
        ready = false;
      }
      var privacyRequired = false;
      try {
        privacyRequired = await service.isPrivacyOptionsRequired();
      } catch (_) {
        privacyRequired = false;
      }
      state = AdsUiState(ready: ready, privacyOptionsRequired: privacyRequired);
    } catch (_) {
      // Ignore — the user can retry from Settings.
    }
  }
}

// ───────────────────────────── Remove-ads store ─────────────────────────────

enum StoreNoticeKind { info, success, error }

class StoreNotice {
  const StoreNotice({required this.id, required this.kind, required this.message});

  final int id;
  final StoreNoticeKind kind;
  final String message;
}

class MonetizationStoreState {
  const MonetizationStoreState({
    this.loading = false,
    this.available = false,
    this.product,
    this.purchasing = false,
    this.restoring = false,
    this.notice,
  });

  final bool loading;
  final bool available;
  final RemoveAdsProduct? product;
  final bool purchasing;
  final bool restoring;
  final StoreNotice? notice;

  MonetizationStoreState copyWith({
    bool? loading,
    bool? available,
    RemoveAdsProduct? product,
    bool? purchasing,
    bool? restoring,
    StoreNotice? notice,
  }) {
    return MonetizationStoreState(
      loading: loading ?? this.loading,
      available: available ?? this.available,
      product: product ?? this.product,
      purchasing: purchasing ?? this.purchasing,
      restoring: restoring ?? this.restoring,
      notice: notice ?? this.notice,
    );
  }
}

final monetizationStoreProvider =
    NotifierProvider<MonetizationStoreNotifier, MonetizationStoreState>(MonetizationStoreNotifier.new);

class MonetizationStoreNotifier extends Notifier<MonetizationStoreState> {
  StreamSubscription<BillingEvent>? _subscription;
  bool _initialized = false;
  bool _restoreFromUser = false;
  int _noticeId = 0;

  @override
  MonetizationStoreState build() {
    final billing = ref.watch(billingServiceProvider);
    _subscription = billing.events.listen(_onEvent);
    ref.onDispose(() => _subscription?.cancel());
    return const MonetizationStoreState();
  }

  /// Queries the product and silently syncs any existing purchase with Play.
  /// Safe to call more than once; never opens UI.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    final billing = ref.read(billingServiceProvider);
    state = state.copyWith(loading: true);
    try {
      final available = await billing.isAvailable();
      if (!available) {
        state = state.copyWith(loading: false, available: false);
        return;
      }
      RemoveAdsProduct? product;
      try {
        product = await billing.queryRemoveAdsProduct();
      } catch (_) {
        product = null;
      }
      state = state.copyWith(loading: false, available: true, product: product);
      // Re-apply a purchase made on another install/device.
      if (!ref.read(monetizationProvider).adsRemoved) {
        try {
          await billing.restorePurchases();
        } catch (_) {
          // Offline or Play unavailable — cached entitlement stays as-is.
        }
      }
    } catch (_) {
      state = state.copyWith(loading: false, available: false);
    }
  }

  Future<void> buyRemoveAds() async {
    if (state.purchasing) return;
    if (ref.read(monetizationProvider).adsRemoved) {
      _emit(StoreNoticeKind.info, 'Ads are already removed forever on this device.');
      return;
    }
    final billing = ref.read(billingServiceProvider);
    if (!state.available) {
      _emit(StoreNoticeKind.error, 'Google Play billing is not available on this device.');
      return;
    }
    state = state.copyWith(purchasing: true);
    try {
      final started = await billing.buyRemoveAds();
      if (!started) {
        state = state.copyWith(purchasing: false);
        _emit(StoreNoticeKind.error, 'Could not start the purchase. Please try again.');
      }
    } catch (_) {
      state = state.copyWith(purchasing: false);
      _emit(StoreNoticeKind.error, 'Could not start the purchase. Please try again.');
    }
  }

  Future<void> restorePurchases() async {
    if (state.restoring || state.loading) return;
    final billing = ref.read(billingServiceProvider);
    if (!state.available) {
      _emit(StoreNoticeKind.error, 'Google Play billing is not available on this device.');
      return;
    }
    _restoreFromUser = true;
    state = state.copyWith(restoring: true);
    try {
      await billing.restorePurchases();
    } catch (_) {
      _restoreFromUser = false;
      state = state.copyWith(restoring: false);
      _emit(StoreNoticeKind.error, 'Could not restore purchases. Check your connection and try again.');
    }
  }

  void _onEvent(BillingEvent event) {
    switch (event) {
      case BillingPurchased(:final productId):
        if (productId != MonetizationConfig.removeAdsProductId) return;
        ref.read(monetizationProvider.notifier).grantRemoveAds();
        if (_restoreFromUser) return; // BillingRestoreFinished reports the restore.
        if (state.purchasing) {
          state = state.copyWith(purchasing: false);
          _emit(StoreNoticeKind.success, 'Ads removed forever. Thank you for supporting VITALX!');
        }
        break;
      case BillingPending():
        if (state.purchasing) {
          state = state.copyWith(purchasing: false);
          _emit(StoreNoticeKind.info, 'Purchase pending. Ads stay off once Google Play confirms payment.');
        }
        break;
      case BillingCanceled():
        if (state.purchasing) {
          state = state.copyWith(purchasing: false);
          _emit(StoreNoticeKind.info, 'Purchase canceled. No charge was made.');
        }
        break;
      case BillingFailed(:final message):
        final wasPurchasing = state.purchasing;
        state = state.copyWith(purchasing: false);
        if (wasPurchasing) {
          _emit(StoreNoticeKind.error, _friendlyPurchaseError(message));
        }
        break;
      case BillingRestoreFinished(:final foundOwned, :final failed, :final message):
        final wasUserRestore = _restoreFromUser;
        _restoreFromUser = false;
        state = state.copyWith(restoring: false);
        if (!wasUserRestore) return;
        if (failed) {
          _emit(StoreNoticeKind.error, message ?? 'Could not restore purchases. Check your connection and try again.');
        } else if (foundOwned) {
          _emit(StoreNoticeKind.success, 'Purchases restored. Ads are removed forever.');
        } else {
          _emit(StoreNoticeKind.info, 'No previous purchase found for this Google account.');
        }
        break;
    }
  }

  String _friendlyPurchaseError(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return 'Purchase could not be completed. Please try again.';
    return 'Purchase failed: $text';
  }

  void _emit(StoreNoticeKind kind, String message) {
    state = state.copyWith(notice: StoreNotice(id: ++_noticeId, kind: kind, message: message));
  }
}
