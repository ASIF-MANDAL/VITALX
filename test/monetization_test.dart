import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vitalx/core/monetization_config.dart';
import 'package:vitalx/core/widgets/vx_banner_ad.dart';
import 'package:vitalx/data/models/monetization_state.dart';
import 'package:vitalx/data/services/ads_service.dart';
import 'package:vitalx/data/services/billing_service.dart';
import 'package:vitalx/data/services/local_store.dart';
import 'package:vitalx/features/monetization/ad_free_panel.dart';
import 'package:vitalx/state/monetization_providers.dart';
import 'package:vitalx/state/providers.dart';

import 'support.dart';

class FakeAdService implements AdService {
  FakeAdService({this.ready = true, this.rewarded = true, this.interstitial = false});

  bool ready;
  bool rewarded;
  bool interstitial;
  int initializeCalls = 0;
  int rewardedCalls = 0;
  int preloadCalls = 0;
  int interstitialCalls = 0;

  @override
  Future<bool> initialize() async {
    initializeCalls++;
    return ready;
  }

  @override
  Future<bool> isPrivacyOptionsRequired() async => false;

  @override
  Future<void> showPrivacyOptions() async {}

  @override
  Future<RewardedOutcome> showRewarded() async {
    rewardedCalls++;
    return rewarded ? RewardedOutcome.earned : RewardedOutcome.unavailable;
  }

  @override
  Future<void> preloadInterstitial() async {
    preloadCalls++;
  }

  @override
  Future<bool> showInterstitial() async {
    interstitialCalls++;
    return interstitial;
  }

  @override
  Widget buildBanner({required double width}) =>
      const SizedBox(key: ValueKey('fake-banner'), width: 320, height: 50);
}

class FakeBillingService implements BillingService {
  FakeBillingService({
    this.available = true,
    this.product = const RemoveAdsProduct(
      id: MonetizationConfig.removeAdsProductId,
      title: 'Remove ads forever',
      description: 'One-time purchase',
      price: '₹99.00',
      currencyCode: 'INR',
    ),
    this.ownedOnRestore = false,
    this.restoreFails = false,
  });

  final StreamController<BillingEvent> _events = StreamController<BillingEvent>.broadcast(sync: true);

  bool available;
  RemoveAdsProduct? product;
  bool ownedOnRestore;
  bool restoreFails;
  int buyCalls = 0;
  int restoreCalls = 0;

  @override
  Stream<BillingEvent> get events => _events.stream;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<RemoveAdsProduct?> queryRemoveAdsProduct() async => product;

  @override
  Future<bool> buyRemoveAds() async {
    buyCalls++;
    _events.add(const BillingPurchased(productId: MonetizationConfig.removeAdsProductId, restored: false));
    return true;
  }

  @override
  Future<void> restorePurchases() async {
    restoreCalls++;
    if (restoreFails) {
      _events.add(const BillingRestoreFinished(
        foundOwned: false,
        failed: true,
        message: 'Could not reach Google Play.',
      ));
      return;
    }
    if (ownedOnRestore) {
      _events.add(const BillingPurchased(productId: MonetizationConfig.removeAdsProductId, restored: true));
    }
    _events.add(BillingRestoreFinished(foundOwned: ownedOnRestore));
  }

  void emit(BillingEvent event) => _events.add(event);

  Future<void> dispose() => _events.close();
}

ProviderContainer makeContainer(
  LocalStore store, {
  AdService? ads,
  BillingService? billing,
  bool rewardedEnabled = false,
}) {
  return ProviderContainer(
    overrides: [
      storeProvider.overrideWithValue(store),
      if (ads != null) adsServiceProvider.overrideWithValue(ads),
      if (billing != null) billingServiceProvider.overrideWithValue(billing),
      rewardedAdsEnabledProvider.overrideWithValue(rewardedEnabled),
    ],
  );
}

Future<LocalStore> openStore(WidgetTester tester) async {
  final store = await tester.runAsync(openTestStore);
  return store!;
}

void main() {
  group('MonetizationState', () {
    test('rewarded pass lasts 24 hours and expires cleanly', () {
      final now = DateTime(2026, 12, 30, 10);
      final state = MonetizationState.initial().copyWith(
        adFreeUntil: now.add(MonetizationConfig.rewardedAdFreeDuration),
      );
      expect(state.hasActivePassAt(now), isTrue);
      expect(state.hasActivePassAt(now.add(const Duration(hours: 23, minutes: 59))), isTrue);
      expect(state.hasActivePassAt(now.add(const Duration(hours: 24))), isFalse);
      expect(state.isAdFreeAt(now.add(const Duration(hours: 25))), isFalse);
      expect(state.passRemainingAt(now.add(const Duration(hours: 25))), Duration.zero);
    });

    test('permanent purchase is ad-free forever', () {
      const state = MonetizationState(adsRemoved: true);
      expect(state.isAdFreeAt(DateTime(2099, 1, 1)), isTrue);
    });

    test('JSON round-trip preserves every field', () {
      final state = MonetizationState(
        adsRemoved: true,
        adFreeUntil: DateTime(2026, 12, 31, 9, 30),
        lastInterstitialDay: '2026-12-30',
        rewardedClaims: 3,
      );
      final decoded = MonetizationState.fromJson(state.toJson());
      expect(decoded.adsRemoved, isTrue);
      expect(decoded.adFreeUntil, state.adFreeUntil);
      expect(decoded.lastInterstitialDay, '2026-12-30');
      expect(decoded.rewardedClaims, 3);
    });
  });

  group('MonetizationNotifier', () {
    test('interstitials are capped to once per calendar day', () async {
      final store = await openTestStore();
      final container = makeContainer(store, ads: FakeAdService(), billing: FakeBillingService());
      addTearDown(container.dispose);

      final notifier = container.read(monetizationProvider.notifier);
      final day = DateTime(2026, 12, 30, 18);
      expect(notifier.canShowInterstitialAt(day), isTrue);
      notifier.markInterstitialShown(day);
      expect(store.readMonetization().lastInterstitialDay, '2026-12-30');
      expect(notifier.canShowInterstitialAt(DateTime(2026, 12, 30, 23, 59)), isFalse);
      expect(notifier.canShowInterstitialAt(DateTime(2026, 12, 31, 0, 1)), isTrue);
    });

    test('rewarded pass grants ad-free time, stacks, and suppresses interstitials', () async {
      final store = await openTestStore();
      final container = makeContainer(store, ads: FakeAdService(), billing: FakeBillingService());
      addTearDown(container.dispose);

      final notifier = container.read(monetizationProvider.notifier);
      final now = DateTime(2026, 12, 30, 10);
      notifier.grantRewardedPass(now);
      expect(store.readMonetization().adFreeUntil, now.add(const Duration(hours: 24)));
      expect(notifier.isAdFreeAt(now.add(const Duration(hours: 2))), isTrue);
      expect(notifier.canShowInterstitialAt(now.add(const Duration(hours: 2))), isFalse);

      notifier.grantRewardedPass(now.add(const Duration(hours: 2)));
      expect(container.read(monetizationProvider).adFreeUntil, now.add(const Duration(hours: 48)));
      expect(container.read(monetizationProvider).rewardedClaims, 2);
      expect(notifier.canShowInterstitialAt(now.add(const Duration(hours: 49))), isTrue);
    });

    test('removing ads forever also suppresses interstitials', () async {
      final store = await openTestStore();
      final container = makeContainer(store, ads: FakeAdService(), billing: FakeBillingService());
      addTearDown(container.dispose);

      final notifier = container.read(monetizationProvider.notifier);
      notifier.grantRemoveAds();
      expect(notifier.canShowInterstitialAt(DateTime(2026, 12, 30, 18)), isFalse);
      // Idempotent: a second grant keeps the entitlement and does not throw.
      notifier.grantRemoveAds();
      expect(container.read(monetizationProvider).adsRemoved, isTrue);
    });

    test('paid entitlement survives Reset all data', () async {
      final store = await openTestStore();
      await store.writeMonetization(const MonetizationState(adsRemoved: true, lastInterstitialDay: '2026-12-30'));
      await store.clearAll();
      final after = store.readMonetization();
      expect(after.adsRemoved, isTrue);
      expect(after.lastInterstitialDay, '2026-12-30');
    });
  });

  group('Remove-ads store flow', () {
    test('purchase delivers the permanent entitlement and a success notice', () async {
      final store = await openTestStore();
      final ads = FakeAdService();
      final billing = FakeBillingService();
      final container = makeContainer(store, ads: ads, billing: billing);
      addTearDown(container.dispose);
      addTearDown(billing.dispose);

      final storeNotifier = container.read(monetizationStoreProvider.notifier);
      await storeNotifier.init();
      expect(container.read(monetizationStoreProvider).available, isTrue);
      expect(container.read(monetizationStoreProvider).product?.displayPrice, '₹99.00');

      await storeNotifier.buyRemoveAds();
      final state = container.read(monetizationStoreProvider);
      expect(billing.buyCalls, 1);
      expect(state.purchasing, isFalse);
      expect(state.notice?.kind, StoreNoticeKind.success);
      expect(container.read(monetizationProvider).adsRemoved, isTrue);
      expect(store.readMonetization().adsRemoved, isTrue);
    });

    test('a past purchase is restored silently on launch', () async {
      final store = await openTestStore();
      final billing = FakeBillingService(ownedOnRestore: true);
      final container = makeContainer(store, ads: FakeAdService(), billing: billing);
      addTearDown(container.dispose);
      addTearDown(billing.dispose);

      await container.read(monetizationStoreProvider.notifier).init();
      expect(container.read(monetizationProvider).adsRemoved, isTrue);
      expect(container.read(monetizationStoreProvider).notice, isNull);
      expect(container.read(monetizationStoreProvider).restoring, isFalse);
    });

    test('manual restore reports owned and empty accounts clearly', () async {
      final store = await openTestStore();
      final billing = FakeBillingService();
      final container = makeContainer(store, ads: FakeAdService(), billing: billing);
      addTearDown(container.dispose);
      addTearDown(billing.dispose);

      final notifier = container.read(monetizationStoreProvider.notifier);
      await notifier.init();
      expect(container.read(monetizationStoreProvider).notice, isNull);

      await notifier.restorePurchases();
      expect(container.read(monetizationStoreProvider).restoring, isFalse);
      expect(container.read(monetizationStoreProvider).notice?.kind, StoreNoticeKind.info);
      expect(container.read(monetizationStoreProvider).notice!.message, contains('No previous purchase'));

      billing.ownedOnRestore = true;
      await notifier.restorePurchases();
      expect(container.read(monetizationStoreProvider).notice?.kind, StoreNoticeKind.success);
      expect(container.read(monetizationProvider).adsRemoved, isTrue);
    });

    test('restore failure is surfaced without throwing', () async {
      final store = await openTestStore();
      final billing = FakeBillingService(restoreFails: true);
      final container = makeContainer(store, ads: FakeAdService(), billing: billing);
      addTearDown(container.dispose);
      addTearDown(billing.dispose);

      final notifier = container.read(monetizationStoreProvider.notifier);
      await notifier.init();
      await notifier.restorePurchases();
      expect(container.read(monetizationStoreProvider).restoring, isFalse);
      expect(container.read(monetizationStoreProvider).notice?.kind, StoreNoticeKind.error);
    });

    test('unavailable billing fails closed and explains why', () async {
      final store = await openTestStore();
      final billing = FakeBillingService(available: false);
      final container = makeContainer(store, ads: FakeAdService(), billing: billing);
      addTearDown(container.dispose);
      addTearDown(billing.dispose);

      final notifier = container.read(monetizationStoreProvider.notifier);
      await notifier.init();
      expect(container.read(monetizationStoreProvider).available, isFalse);
      await notifier.buyRemoveAds();
      expect(billing.buyCalls, 0);
      expect(container.read(monetizationStoreProvider).notice?.kind, StoreNoticeKind.error);
    });
  });

  group('Ad UI', () {
    testWidgets('rewarded video in Settings grants a 24-hour ad-free pass', (tester) async {
      final store = await openStore(tester);
      final ads = FakeAdService();
      final billing = FakeBillingService();
      final container = makeContainer(store, ads: ads, billing: billing, rewardedEnabled: true);
      addTearDown(container.dispose);
      addTearDown(billing.dispose);

      await container.read(adsUiProvider.notifier).ensureInitialized();
      await container.read(monetizationStoreProvider.notifier).init();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: AdFreePanel(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Ad-free VITALX'), findsOneWidget);
      expect(find.text('Remove ads forever · ₹99.00'), findsOneWidget);

      await tester.tap(find.text('Watch a video · 24h ad-free'));
      await tester.pumpAndSettle();
      expect(find.text('Watch a video for 24h ad-free?'), findsOneWidget);
      await tester.tap(find.text('Watch video'));
      await tester.pumpAndSettle();

      expect(ads.rewardedCalls, 1);
      expect(container.read(monetizationProvider).hasActivePassAt(DateTime.now()), isTrue);
      expect(find.text('Ad-free pass active'), findsOneWidget);
      expect(find.text('Extend 24h with a video'), findsOneWidget);
    });

    testWidgets('rewarded video that cannot load grants no pass', (tester) async {
      final store = await openStore(tester);
      final ads = FakeAdService(rewarded: false);
      final billing = FakeBillingService();
      final container = makeContainer(store, ads: ads, billing: billing, rewardedEnabled: true);
      addTearDown(container.dispose);
      addTearDown(billing.dispose);

      await container.read(adsUiProvider.notifier).ensureInitialized();
      await container.read(monetizationStoreProvider.notifier).init();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: AdFreePanel(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Watch a video · 24h ad-free'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Watch video'));
      await tester.pumpAndSettle();

      expect(ads.rewardedCalls, 1);
      expect(container.read(monetizationProvider).hasActivePassAt(DateTime.now()), isFalse);
      expect(find.text('Ad-free VITALX'), findsOneWidget);
    });

    testWidgets('rewarded option is hidden until a rewarded ad unit is configured', (tester) async {
      final store = await openStore(tester);
      final billing = FakeBillingService();
      final container = makeContainer(store, ads: FakeAdService(), billing: billing);
      addTearDown(container.dispose);
      addTearDown(billing.dispose);

      await container.read(adsUiProvider.notifier).ensureInitialized();
      await container.read(monetizationStoreProvider.notifier).init();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: AdFreePanel(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Ad-free VITALX'), findsOneWidget);
      expect(find.text('Watch a video · 24h ad-free'), findsNothing);
      expect(find.text('Extend 24h with a video'), findsNothing);
      expect(find.textContaining('watch a short video'), findsNothing);
    });

    testWidgets('buying remove ads switches the panel to the owned state', (tester) async {
      final store = await openStore(tester);
      final billing = FakeBillingService();
      final container = makeContainer(store, ads: FakeAdService(), billing: billing);
      addTearDown(container.dispose);
      addTearDown(billing.dispose);

      await container.read(monetizationStoreProvider.notifier).init();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: AdFreePanel(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Remove ads forever · ₹99.00'));
      await tester.pumpAndSettle();

      expect(find.text('Ad-free forever'), findsOneWidget);
      expect(find.text('Remove ads forever · ₹99.00'), findsNothing);
      expect(container.read(monetizationProvider).adsRemoved, isTrue);
    });

    testWidgets('banner shows only when ready and not ad-free', (tester) async {
      final store = await openStore(tester);
      final ads = FakeAdService();
      final container = makeContainer(store, ads: ads, billing: FakeBillingService());
      addTearDown(container.dispose);

      await container.read(adsUiProvider.notifier).ensureInitialized();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: Scaffold(body: VxBannerAd())),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('fake-banner')), findsOneWidget);

      container.read(monetizationProvider.notifier).grantRewardedPass(DateTime.now());
      await tester.pump();
      expect(find.byKey(const ValueKey('fake-banner')), findsNothing);

      container.read(monetizationProvider.notifier).grantRemoveAds();
      await tester.pump();
      expect(find.byKey(const ValueKey('fake-banner')), findsNothing);
    });

    testWidgets('banner stays hidden when consent/SDK is not ready', (tester) async {
      final store = await openStore(tester);
      final ads = FakeAdService(ready: false);
      final container = makeContainer(store, ads: ads, billing: FakeBillingService());
      addTearDown(container.dispose);

      await container.read(adsUiProvider.notifier).ensureInitialized();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: Scaffold(body: VxBannerAd())),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('fake-banner')), findsNothing);
    });
  });
}
