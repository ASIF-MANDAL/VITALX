import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/monetization_providers.dart';

/// The single, limited banner placement in VITALX.
///
/// Renders only when all of these hold:
///  * UMP consent allows ad requests and the Mobile Ads SDK is ready,
///  * the user has not removed ads forever,
///  * no rewarded 24-hour ad-free pass is active.
///
/// When hidden or offline it collapses to zero size, so the app never reserves
/// empty space for an ad. Failures inside the ad SDK are swallowed.
class VxBannerAd extends ConsumerWidget {
  const VxBannerAd({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monetization = ref.watch(monetizationProvider);
    final adsUi = ref.watch(adsUiProvider);
    if (!adsUi.ready || monetization.isAdFreeAt(DateTime.now())) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width - 40;
        if (available <= 0) return const SizedBox.shrink();
        return Center(
          child: ref.watch(adsServiceProvider).buildBanner(width: available),
        );
      },
    );
  }
}
