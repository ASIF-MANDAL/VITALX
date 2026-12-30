import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/models/enums.dart';
import 'data/services/local_store.dart';
import 'state/monetization_providers.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent),
  );
  final store = await LocalStore.open();
  runApp(
    ProviderScope(
      overrides: [storeProvider.overrideWithValue(store)],
      child: const VitalxApp(),
    ),
  );
}

class VitalxApp extends ConsumerStatefulWidget {
  const VitalxApp({super.key});

  @override
  ConsumerState<VitalxApp> createState() => _VitalxAppState();
}

class _VitalxAppState extends ConsumerState<VitalxApp> {
  bool _billingStarted = false;
  bool _adsKickRequested = false;

  @override
  void initState() {
    super.initState();
    // Non-blocking, after the first frame so cold start is never delayed and
    // no consent form or purchase query interrupts onboarding.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startBillingOnce();
      if (ref.read(profileProvider).onboardingComplete) _startAdsOnce();
    });
  }

  void _startBillingOnce() {
    if (_billingStarted || !mounted) return;
    _billingStarted = true;
    unawaited(ref.read(monetizationStoreProvider.notifier).init());
  }

  void _startAdsOnce() {
    if (_adsKickRequested || !mounted) return;
    _adsKickRequested = true;
    unawaited(ref.read(adsUiProvider.notifier).ensureInitialized());
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(profileProvider.select((p) => p.theme));
    final onboarded = ref.watch(profileProvider.select((p) => p.onboardingComplete));
    final router = ref.watch(routerProvider);
    if (onboarded && !_adsKickRequested) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startAdsOnce());
    }
    return MaterialApp.router(
      title: 'VITALX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (theme) {
        ThemePref.dark => ThemeMode.dark,
        ThemePref.light => ThemeMode.light,
        ThemePref.system => ThemeMode.system,
      },
      routerConfig: router,
      builder: (context, child) {
        // Respect system text scaling but keep extreme sizes from breaking
        // dense numeric layouts.
        final media = MediaQuery.of(context);
        final scaler = media.textScaler.clamp(minScaleFactor: 1.0, maxScaleFactor: 1.3);
        return MediaQuery(
          data: media.copyWith(textScaler: scaler),
          child: ColoredBox(color: context.c.bg, child: child ?? const SizedBox.shrink()),
        );
      },
    );
  }
}
