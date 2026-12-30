import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/monetization_config.dart';

/// Store-facing view of the "Remove ads forever" product.
class RemoveAdsProduct {
  const RemoveAdsProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.currencyCode,
  });

  final String id;
  final String title;
  final String description;

  /// Localised, store-formatted price (e.g. `₹99.00`); may be empty.
  final String price;
  final String currencyCode;

  String get displayPrice {
    final trimmed = price.trim();
    return trimmed.isEmpty ? MonetizationConfig.removeAdsFallbackPrice : trimmed;
  }
}

/// Simplified billing events consumed by the monetisation store notifier.
sealed class BillingEvent {
  const BillingEvent();
}

class BillingPurchased extends BillingEvent {
  const BillingPurchased({required this.productId, required this.restored});

  final String productId;
  final bool restored;
}

class BillingPending extends BillingEvent {
  const BillingPending(this.productId);

  final String productId;
}

class BillingCanceled extends BillingEvent {
  const BillingCanceled(this.productId);

  final String productId;
}

class BillingFailed extends BillingEvent {
  const BillingFailed(this.message);

  final String message;
}

/// Emitted at the end of every [BillingService.restorePurchases] call so the UI
/// can leave its loading state even when the account owns nothing.
class BillingRestoreFinished extends BillingEvent {
  const BillingRestoreFinished({required this.foundOwned, this.failed = false, this.message});

  final bool foundOwned;
  final bool failed;
  final String? message;
}

/// Thin abstraction over Play Billing so the app (and tests) never talk to
/// platform channels directly.
abstract class BillingService {
  Stream<BillingEvent> get events;

  Future<bool> isAvailable();

  Future<RemoveAdsProduct?> queryRemoveAdsProduct();

  Future<bool> buyRemoveAds();

  /// Queries past purchases and emits restored purchases through [events],
  /// always finishing with a [BillingRestoreFinished] event.
  Future<void> restorePurchases();
}

/// Used in widget tests and on platforms without Play Billing (no channels).
class NoopBillingService implements BillingService {
  NoopBillingService();

  final StreamController<BillingEvent> _events = StreamController<BillingEvent>.broadcast();

  @override
  Stream<BillingEvent> get events => _events.stream;

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<RemoveAdsProduct?> queryRemoveAdsProduct() async => null;

  @override
  Future<bool> buyRemoveAds() async => false;

  @override
  Future<void> restorePurchases() async {
    _events.add(const BillingRestoreFinished(foundOwned: false));
  }

  void dispose() => _events.close();
}

/// Real Play Billing implementation backed by `in_app_purchase`.
class PlayBillingService implements BillingService {
  PlayBillingService({InAppPurchase? iap}) : _iap = iap ?? InAppPurchase.instance {
    _subscription = _iap.purchaseStream.listen(_onPurchaseUpdates);
  }

  final InAppPurchase _iap;
  final StreamController<BillingEvent> _events = StreamController<BillingEvent>.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  ProductDetails? _cachedDetails;
  bool _restoring = false;
  bool _restoreFoundOwned = false;

  @override
  Stream<BillingEvent> get events => _events.stream;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _iap.isAvailable();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<RemoveAdsProduct?> queryRemoveAdsProduct() async {
    try {
      final response = await _iap.queryProductDetails({MonetizationConfig.removeAdsProductId});
      ProductDetails? found;
      for (final product in response.productDetails) {
        if (product.id == MonetizationConfig.removeAdsProductId) {
          found = product;
          break;
        }
      }
      if (found == null) return null;
      _cachedDetails = found;
      return RemoveAdsProduct(
        id: found.id,
        title: found.title,
        description: found.description,
        price: found.price,
        currencyCode: found.currencyCode,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> buyRemoveAds() async {
    var details = _cachedDetails;
    if (details == null) {
      final response = await _iap.queryProductDetails({MonetizationConfig.removeAdsProductId});
      for (final product in response.productDetails) {
        if (product.id == MonetizationConfig.removeAdsProductId) {
          details = product;
          _cachedDetails = product;
          break;
        }
      }
    }
    if (details == null) return false;
    return _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: details));
  }

  @override
  Future<void> restorePurchases() async {
    _restoring = true;
    _restoreFoundOwned = false;
    String? failure;
    try {
      await _iap.restorePurchases();
      // Google Play delivers restored purchases through `purchaseStream`; give
      // the stream a turn to deliver them before reporting completion.
      await Future<void>.delayed(const Duration(milliseconds: 120));
    } catch (_) {
      failure = 'Could not reach Google Play. Check your connection and try again.';
    } finally {
      _restoring = false;
    }
    _events.add(BillingRestoreFinished(
      foundOwned: _restoreFoundOwned,
      failed: failure != null,
      message: failure,
    ));
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      final isOwnedProduct = purchase.productID == MonetizationConfig.removeAdsProductId;
      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (purchase.pendingCompletePurchase) {
            try {
              await _iap.completePurchase(purchase);
            } catch (_) {
              // Acknowledgement can be retried by Play on the next launch; the
              // entitlement is still delivered locally now.
            }
          }
          if (isOwnedProduct) {
            if (_restoring) _restoreFoundOwned = true;
            _events.add(BillingPurchased(
              productId: purchase.productID,
              restored: purchase.status == PurchaseStatus.restored,
            ));
          }
          break;
        case PurchaseStatus.pending:
          if (isOwnedProduct || purchase.productID.isEmpty) {
            _events.add(BillingPending(purchase.productID));
          }
          break;
        case PurchaseStatus.canceled:
          if (isOwnedProduct || purchase.productID.isEmpty) {
            _events.add(BillingCanceled(purchase.productID));
          }
          break;
        case PurchaseStatus.error:
          // VITALX only sells `remove_ads`, so every error ends the purchase
          // flow even if Play did not attach a product id.
          _events.add(BillingFailed(purchase.error?.message ?? 'Purchase could not be completed.'));
          break;
      }
    }
  }

  void dispose() {
    _subscription?.cancel();
    _events.close();
  }
}

/// Uses Play Billing on real devices and a no-op in widget tests/web.
BillingService createDefaultBillingService() {
  if (kIsWeb) return NoopBillingService();
  if (Platform.environment['FLUTTER_TEST'] == 'true' || Platform.environment.containsKey('FLUTTER_TEST')) {
    return NoopBillingService();
  }
  return PlayBillingService();
}
