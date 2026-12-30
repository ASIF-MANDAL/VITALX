import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/monetization_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../data/services/ads_service.dart';
import '../../state/monetization_providers.dart';

/// Settings panel for the "Remove ads forever" purchase, Restore Purchases and
/// the opt-in rewarded video that grants a 24-hour ad-free pass.
class AdFreePanel extends ConsumerStatefulWidget {
  const AdFreePanel({super.key});

  @override
  ConsumerState<AdFreePanel> createState() => _AdFreePanelState();
}

class _AdFreePanelState extends ConsumerState<AdFreePanel> {
  bool _rewardBusy = false;

  String _passEndsLabel(DateTime until, DateTime now) {
    final sameDay = until.year == now.year && until.month == now.month && until.day == now.day;
    final time = formatTime(until);
    return sameDay ? 'today at $time' : '${monthShort(until)} ${until.day} at $time';
  }

  Future<void> _buy() async {
    await ref.read(monetizationStoreProvider.notifier).buyRemoveAds();
  }

  Future<void> _restore() async {
    await ref.read(monetizationStoreProvider.notifier).restorePurchases();
  }

  Future<void> _watchRewarded() async {
    if (_rewardBusy) return;
    if (!ref.read(adsUiProvider).ready) {
      showVxToast(
        context,
        'Videos need an internet connection. Try again once you are online.',
        icon: Icons.wifi_off_rounded,
        error: true,
      );
      return;
    }
    final confirmed = await showVxConfirm(
      context,
      title: 'Watch a video for 24h ad-free?',
      message:
          'A short video unlocks 24 hours without ads on this device: no banners and no post-workout interstitials. The reward is applied as soon as the video finishes.',
      confirmLabel: 'Watch video',
      cancelLabel: 'Not now',
      icon: Icons.play_circle_outline_rounded,
    );
    if (!confirmed || !mounted) return;
    setState(() => _rewardBusy = true);
    try {
      final outcome = await ref.read(adsServiceProvider).showRewarded();
      if (!mounted) return;
      switch (outcome) {
        case RewardedOutcome.earned:
          ref.read(monetizationProvider.notifier).grantRewardedPass(DateTime.now());
          showVxToast(
            context,
            '24 hours ad-free unlocked. Enjoy your training!',
            icon: Icons.verified_rounded,
          );
        case RewardedOutcome.dismissed:
          showVxToast(
            context,
            'Video closed early — watch to the end to unlock 24 hours ad-free.',
            icon: Icons.info_outline_rounded,
            error: true,
          );
        case RewardedOutcome.unavailable:
          showVxToast(
            context,
            'No video available right now. Check your connection and try again.',
            icon: Icons.info_outline_rounded,
            error: true,
          );
      }
    } catch (_) {
      if (mounted) {
        showVxToast(
          context,
          'Could not load a video. Please try again later.',
          icon: Icons.error_outline_rounded,
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _rewardBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final now = DateTime.now();
    final monetization = ref.watch(monetizationProvider);
    final store = ref.watch(monetizationStoreProvider);
    final adsUi = ref.watch(adsUiProvider);
    final rewardedEnabled = ref.watch(rewardedAdsEnabledProvider);
    final adsRemoved = monetization.adsRemoved;
    final passActive = monetization.hasActivePassAt(now);
    final until = monetization.adFreeUntil;
    final price = store.product?.displayPrice ?? MonetizationConfig.removeAdsFallbackPrice;

    ref.listen<MonetizationStoreState>(monetizationStoreProvider, (previous, next) {
      final notice = next.notice;
      if (notice == null || notice.id == previous?.notice?.id) return;
      showVxToast(
        context,
        notice.message,
        icon: switch (notice.kind) {
          StoreNoticeKind.success => Icons.check_circle_rounded,
          StoreNoticeKind.error => Icons.error_outline_rounded,
          StoreNoticeKind.info => Icons.info_outline_rounded,
        },
        error: notice.kind == StoreNoticeKind.error,
      );
    });

    final title = adsRemoved
        ? 'Ad-free forever'
        : passActive
            ? 'Ad-free pass active'
            : 'Ad-free VITALX';
    final subtitle = adsRemoved
        ? 'Thank you for supporting VITALX. Banners and interstitials stay off on this device and restore automatically wherever you sign in to Google Play.'
        : passActive && until != null
            ? (rewardedEnabled
                ? 'Ads are hidden until ${_passEndsLabel(until, now)}. Watch another video to extend it by 24 hours, or remove ads forever.'
                : 'Ads are hidden until ${_passEndsLabel(until, now)}. Remove ads forever to keep them off permanently.')
            : (rewardedEnabled
                ? 'VITALX is free, offline-first and private. Remove ads forever with a one-time purchase, or watch a short video for 24 hours ad-free.'
                : 'VITALX is free, offline-first and private. Remove ads forever with a one-time purchase from Google Play.');

    return VxPanel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: adsRemoved ? VxGradients.lime : null,
                  color: adsRemoved ? null : c.lime.withValues(alpha: c.isDark ? 0.14 : 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  adsRemoved
                      ? Icons.verified_rounded
                      : passActive
                          ? Icons.timer_rounded
                          : Icons.workspace_premium_rounded,
                  size: 22,
                  color: adsRemoved ? Vx.ink : accentInk(c, c.lime),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(
                      adsRemoved
                          ? 'Owned on this device'
                          : passActive
                              ? 'Temporary reward'
                              : 'Limited ads · removable forever',
                      style: context.t.bodySmall!.copyWith(
                        fontSize: 11.3,
                        color: adsRemoved ? c.limeInk : c.textTertiary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: context.t.bodySmall!.copyWith(fontSize: 12, color: c.textSecondary, height: 1.45),
          ),
          if (!adsRemoved) ...[
            const SizedBox(height: 14),
            GlowButton(
              label: store.purchasing ? 'Opening Google Play…' : 'Remove ads forever · $price',
              icon: Icons.block_rounded,
              height: 52,
              loading: store.purchasing,
              onPressed: (store.purchasing || store.loading) ? null : _buy,
            ),
            if (rewardedEnabled) ...[
              const SizedBox(height: 10),
              GlowButton(
                label: passActive ? 'Extend 24h with a video' : 'Watch a video · 24h ad-free',
                icon: Icons.play_circle_outline_rounded,
                variant: GlowButtonVariant.dark,
                height: 50,
                loading: _rewardBusy,
                onPressed: _rewardBusy ? null : _watchRewarded,
              ),
            ],
            if (!store.available && !store.loading) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 14, color: c.textTertiary),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Google Play billing is not available on this device. Install VITALX from Google Play to remove ads.',
                      style: context.t.bodySmall!.copyWith(fontSize: 11.2, color: c.textTertiary, height: 1.4),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'One-time purchase · no subscription · restored with your Google account',
                    style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary, height: 1.35),
                  ),
                ),
                const SizedBox(width: 8),
                VxLink(
                  label: store.restoring ? 'Restoring…' : 'Restore purchases',
                  icon: Icons.restore_rounded,
                  color: c.textSecondary,
                  fontSize: 12,
                  onTap: (store.restoring || store.loading) ? null : _restore,
                ),
              ],
            ),
          ],
          if (adsUi.privacyOptionsRequired) ...[
            const SizedBox(height: 12),
            Container(height: 1, color: c.stroke),
            const SizedBox(height: 6),
            VxLink(
              label: 'Ad privacy options',
              icon: Icons.privacy_tip_outlined,
              color: c.limeInk,
              fontSize: 12.5,
              onTap: () => ref.read(adsUiProvider.notifier).showPrivacyOptions(),
            ),
          ],
        ],
      ),
    );
  }
}
