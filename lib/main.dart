import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/models/enums.dart';
import 'data/services/local_store.dart';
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

class VitalxApp extends ConsumerWidget {
  const VitalxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(profileProvider.select((p) => p.theme));
    final router = ref.watch(routerProvider);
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
