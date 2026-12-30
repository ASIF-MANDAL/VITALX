import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_info.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/external_links.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../core/widgets/vx_logo.dart';
import '../../data/models/enums.dart';
import '../../data/models/user_profile.dart';
import '../../state/actions.dart';
import '../../state/providers.dart';
import '../monetization/ad_free_panel.dart';
import '../workouts/widgets/workout_cards.dart' show SampleBadge;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final profile = ref.watch(profileProvider);
    final saved = ref.watch(savedProvider);
    final notif = profile.notifications;
    final reminderOn = notif['workoutReminders'] ?? true;
    final sampleCount = ref.watch(sessionsProvider).where((s) => s.isSample).length;

    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        ambient: true,
        limeOpacity: c.isDark ? 0.08 : 0.16,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              VxSubHeader(
                overline: 'Make it yours',
                title: 'Settings',
                subtitle: 'Changes apply instantly and are saved on this device.',
                onBack: () => context.canPop() ? context.pop() : context.go('/profile'),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 36 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    // ── Ad-free & support ──
                    _SectionLabel('Ads & support'),
                    const AdFreePanel(),
                    const SizedBox(height: 18),

                    // ── Appearance ──
                    _SectionLabel('Appearance'),
                    VxPanel(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Theme', style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 14)),
                          const SizedBox(height: 3),
                          Text('VITALX is designed dark-first, with a crisp light mode for daylight.', style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary)),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              for (final pref in ThemePref.values) ...[
                                Expanded(
                                  child: _ThemeOption(
                                    pref: pref,
                                    selected: profile.theme == pref,
                                    onTap: () {
                                      ref.read(profileProvider.notifier).setTheme(pref);
                                      showVxToast(context, '${pref.label} theme applied', icon: pref.icon);
                                    },
                                  ),
                                ),
                                if (pref != ThemePref.values.last) const SizedBox(width: 10),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ── Units ──
                    _SectionLabel('Units'),
                    VxPanel(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Measurement system', style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 14)),
                          const SizedBox(height: 3),
                          Text('Switches how weight, height and body measurements are displayed. Stored values stay in metric.', style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary)),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: c.surfaceHigh,
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: c.stroke),
                            ),
                            child: Row(
                              children: [
                                for (final u in UnitSystem.values)
                                  Expanded(
                                    child: Pressable(
                                      onTap: () {
                                        if (profile.units == u) return;
                                        ref.read(profileProvider.notifier).setUnits(u);
                                        showVxToast(context, 'Units set to ${u == UnitSystem.metric ? 'metric (kg, cm)' : 'imperial (lb, in)'}', icon: Icons.straighten_rounded);
                                      },
                                      scale: 0.96,
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 220),
                                        padding: const EdgeInsets.symmetric(vertical: 11),
                                        decoration: BoxDecoration(
                                          color: profile.units == u ? c.lime : Colors.transparent,
                                          borderRadius: BorderRadius.circular(100),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          u == UnitSystem.metric ? 'Metric · kg, cm' : 'Imperial · lb, in',
                                          style: TextStyle(
                                            fontFamily: 'Manrope',
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                            color: profile.units == u ? Vx.ink : c.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ── Reminders ──
                    _SectionLabel('Reminders & notifications'),
                    VxPanel(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                      child: Column(
                        children: [
                          _SwitchTile(
                            icon: Icons.notifications_active_outlined,
                            color: c.lime,
                            title: 'Workout reminders',
                            subtitle: 'In-app reminder banner on Home when you have not trained yet',
                            value: reminderOn,
                            onChanged: (v) {
                              ref.read(profileProvider.notifier).setNotification('workoutReminders', v);
                              showVxToast(context, v ? 'Workout reminders on' : 'Workout reminders off', icon: Icons.notifications_active_outlined);
                            },
                          ),
                          _TileDivider(color: c.stroke),
                          _SwitchTile(
                            icon: Icons.self_improvement_rounded,
                            color: c.violet,
                            title: 'Rest-day nudges',
                            subtitle: 'Remind you to mark recovery days and keep your streak alive',
                            value: notif['restDayNudges'] ?? false,
                            onChanged: (v) {
                              ref.read(profileProvider.notifier).setNotification('restDayNudges', v);
                              showVxToast(context, v ? 'Rest-day nudges on' : 'Rest-day nudges off', icon: Icons.self_improvement_rounded);
                            },
                          ),
                          _TileDivider(color: c.stroke),
                          _SwitchTile(
                            icon: Icons.emoji_events_outlined,
                            color: Vx.amber,
                            title: 'Achievement alerts',
                            subtitle: 'Highlight newly unlocked achievements and claimable challenges',
                            value: notif['achievementAlerts'] ?? true,
                            onChanged: (v) {
                              ref.read(profileProvider.notifier).setNotification('achievementAlerts', v);
                              showVxToast(context, v ? 'Achievement alerts on' : 'Achievement alerts off', icon: Icons.emoji_events_outlined);
                            },
                          ),
                          _TileDivider(color: c.stroke),
                          _SwitchTile(
                            icon: Icons.insights_rounded,
                            color: c.cyan,
                            title: 'Weekly report',
                            subtitle: 'Show a weekly summary card at the top of Progress',
                            value: notif['weeklyReport'] ?? true,
                            onChanged: (v) {
                              ref.read(profileProvider.notifier).setNotification('weeklyReport', v);
                              showVxToast(context, v ? 'Weekly report shown' : 'Weekly report hidden', icon: Icons.insights_rounded);
                            },
                          ),
                          _TileDivider(color: c.stroke),
                          _ActionTile(
                            icon: Icons.schedule_rounded,
                            color: Vx.amber,
                            title: 'Preferred training time',
                            subtitle: reminderOn
                                ? 'Reminders use ${formatReminderTime(profile.reminderTime)} — tap to change'
                                : 'Turn on workout reminders to use this time',
                            trailingText: formatReminderTime(profile.reminderTime),
                            dimmed: !reminderOn,
                            onTap: () => _pickTime(context, ref, profile),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 14, color: c.textTertiary),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'Reminders are delivered inside VITALX as banners, badges and notification cards when you open the app. VITALX does not send push notifications or run background alarms while the app is closed.',
                            style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary, height: 1.45),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // ── Privacy ──
                    _SectionLabel('Privacy'),
                    VxPanel(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                      child: Column(
                        children: [
                          _SwitchTile(
                            icon: Icons.lock_outline_rounded,
                            color: c.lime,
                            title: 'Private profile',
                            subtitle: 'Keep your profile details off any shared surfaces',
                            value: profile.privateProfile,
                            onChanged: (v) {
                              ref.read(profileProvider.notifier).setPrivacy(privateProfile: v);
                            },
                          ),
                          _TileDivider(color: c.stroke),
                          _SwitchTile(
                            icon: Icons.ios_share_rounded,
                            color: c.cyan,
                            title: 'Include stats in shares',
                            subtitle: 'When sharing a milestone, include your training totals',
                            value: profile.shareStats,
                            onChanged: (v) {
                              ref.read(profileProvider.notifier).setPrivacy(shareStats: v);
                            },
                          ),
                          _TileDivider(color: c.stroke),
                          _SwitchTile(
                            icon: Icons.analytics_outlined,
                            color: c.violet,
                            title: 'Usage analytics',
                            subtitle: 'Stored locally only — this preference and your training data never leave the device',
                            value: profile.analytics,
                            onChanged: (v) {
                              ref.read(profileProvider.notifier).setPrivacy(analytics: v);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ── Data ──
                    _SectionLabel('Your data'),
                    VxPanel(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                      child: Column(
                        children: [
                          _ActionTile(
                            icon: Icons.science_outlined,
                            color: c.violet,
                            title: 'Clear sample history',
                            subtitle: saved.sampleSeeded
                                ? 'Remove $sampleCount demo ${pluralize(sampleCount, 'session')}, demo rest days, step logs and check-ins'
                                : 'No sample history is currently stored',
                            trailing: saved.sampleSeeded ? const SampleBadge(dense: true) : null,
                            dimmed: !saved.sampleSeeded,
                            onTap: saved.sampleSeeded ? () => _confirmClearSamples(context, ref) : null,
                          ),
                          _TileDivider(color: c.stroke),
                          _ActionTile(
                            icon: Icons.restart_alt_rounded,
                            color: c.danger,
                            title: 'Reset all data',
                            subtitle: 'Erase sessions, saved items, check-ins, records and answers on this device',
                            titleColor: c.danger,
                            onTap: () => _confirmReset(context, ref),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ── Support & legal ──
                    _SectionLabel('Support & legal'),
                    VxPanel(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                      child: Column(
                        children: [
                          _ActionTile(
                            icon: Icons.star_border_rounded,
                            color: Vx.amber,
                            title: 'Rate VITALX',
                            subtitle: 'Open the Play Store listing and leave a rating',
                            onTap: () => openExternalUrl(
                              context,
                              AppInfo.playStoreUrl,
                              failureMessage: 'Could not open the Play Store.',
                            ),
                          ),
                          _TileDivider(color: c.stroke),
                          _ActionTile(
                            icon: Icons.ios_share_rounded,
                            color: Vx.cyan,
                            title: 'Share VITALX',
                            subtitle: 'Send the app link to a training partner',
                            onTap: () => sharePlainText(context, AppInfo.shareAppText, subject: 'Train with me on ${AppInfo.name}'),
                          ),
                          _TileDivider(color: c.stroke),
                          _ActionTile(
                            icon: Icons.privacy_tip_outlined,
                            color: Vx.lime,
                            title: 'Privacy policy',
                            subtitle: 'How VITALX keeps your data on this device',
                            onTap: () => context.push('/profile/legal/privacy'),
                          ),
                          _TileDivider(color: c.stroke),
                          _ActionTile(
                            icon: Icons.gavel_rounded,
                            color: Vx.violet,
                            title: 'Terms of use',
                            subtitle: 'Health disclaimer, licence and limitations',
                            onTap: () => context.push('/profile/legal/terms'),
                          ),
                          _TileDivider(color: c.stroke),
                          _ActionTile(
                            icon: Icons.article_outlined,
                            color: Vx.cyan,
                            title: 'Open-source licenses',
                            subtitle: 'Third-party packages used to build VITALX',
                            onTap: () => showLicensePage(
                              context: context,
                              applicationName: AppInfo.name,
                              applicationVersion: 'v${AppInfo.version}',
                              applicationLegalese: '© 2026 ${AppInfo.developer}',
                            ),
                          ),
                          _TileDivider(color: c.stroke),
                          _ActionTile(
                            icon: Icons.mail_outline_rounded,
                            color: Vx.amber,
                            title: 'Contact support',
                            subtitle: AppInfo.supportEmail,
                            onTap: () => openExternalUrl(
                              context,
                              AppInfo.mailtoSupport,
                              failureMessage: 'No email app found on this device.',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ── About ──
                    _SectionLabel('About VITALX'),
                    VxPanel(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const VxWordmark(fontSize: 16, markSize: 26),
                              const Spacer(),
                              VxPill(label: 'v${AppInfo.version}', dense: true, color: c.cyan),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'A premium, local-first training companion: discover sessions tuned to your goals, train with guided timers and sets, and watch your consistency compound.',
                            style: context.t.bodySmall!.copyWith(color: c.textSecondary, height: 1.5),
                          ),
                          const SizedBox(height: 14),
                          Container(height: 1, color: c.stroke),
                          const SizedBox(height: 12),
                          const _Disclosure(
                            icon: Icons.local_fire_department_rounded,
                            title: 'Calories are estimates',
                            text: 'Energy burn is calculated from activity intensity (MET), duration and body weight using a model — never from a heart-rate monitor or wearable.',
                          ),
                          const SizedBox(height: 11),
                          const _Disclosure(
                            icon: Icons.directions_walk_rounded,
                            title: 'Manual logs stay manual',
                            text: 'Steps, body check-ins and personal records are entered by you and stored only on this device using local persistence.',
                          ),
                          const SizedBox(height: 11),
                          const _Disclosure(
                            icon: Icons.health_and_safety_outlined,
                            title: 'Not medical advice',
                            text: 'VITALX is a fitness journal, not a medical device. Listen to your body, warm up, and consult a professional before starting a new programme.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        'Made for your evolution · VITALX',
                        style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref, UserProfile profile) async {
    if (!(profile.notifications['workoutReminders'] ?? true)) {
      showVxToast(context, 'Turn on workout reminders first', icon: Icons.info_outline_rounded, error: true);
      return;
    }
    final minutes = minutesOfDay(profile.reminderTime);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: (minutes ~/ 60) % 24, minute: minutes % 60),
      helpText: 'PREFERRED TRAINING TIME',
      cancelText: 'Cancel',
      confirmText: 'Set time',
      builder: (ctx, child) {
        final media = MediaQuery.of(ctx);
        return MediaQuery(
          data: media.copyWith(alwaysUse24HourFormat: false),
          child: Theme(
            data: Theme.of(ctx).copyWith(
              timePickerTheme: TimePickerThemeData(
                backgroundColor: ctx.c.bgAlt,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              ),
            ),
            child: child!,
          ),
        );
      },
    );
    if (picked == null || !context.mounted) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    final value = '$hh:$mm';
    ref.read(profileProvider.notifier).setReminderTime(value);
    showVxToast(context, 'Reminder time set to ${formatReminderTime(value)}', icon: Icons.schedule_rounded);
  }

  Future<void> _confirmClearSamples(BuildContext context, WidgetRef ref) async {
    final confirmed = await showVxConfirm(
      context,
      title: 'Clear sample history?',
      message: 'Demo sessions, rest days, step logs and check-in entries will be removed. Your own sessions, custom workouts, saved items, records and profile stay.',
      confirmLabel: 'Clear samples',
      destructive: true,
      icon: Icons.cleaning_services_rounded,
    );
    if (!confirmed || !context.mounted) return;
    clearSampleHistory(ref);
    syncAchievements(ref);
    showVxToast(context, 'Sample history cleared', icon: Icons.check_circle_rounded);
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showVxConfirm(
      context,
      title: 'Reset everything?',
      message: 'This permanently erases your profile, training history, saved and custom workouts, favourite exercises, body check-ins, personal records and progress. You will return to onboarding and cannot undo this. An ad-free purchase stays attached to your Google account.',
      confirmLabel: 'Reset all data',
      destructive: true,
      icon: Icons.restart_alt_rounded,
    );
    if (!confirmed || !context.mounted) return;
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    resetAllData(ref);
    router.go('/onboarding');
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Vx.lime, size: 20),
            SizedBox(width: 10),
            Expanded(child: Text('All data reset. Welcome back to the start.')),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 9),
      child: Text(label.toUpperCase(), style: VxType.overline(c, size: 9.5, spacing: 1.5, color: c.limeInk)),
    );
  }
}

class _TileDivider extends StatelessWidget {
  const _TileDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(left: 56), child: Container(height: 1, color: color));
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({required this.pref, required this.selected, required this.onTap});

  final ThemePref pref;
  final bool selected;
  final VoidCallback onTap;

  Color _previewBg(VxColors c) {
    switch (pref) {
      case ThemePref.dark:
        return const Color(0xFF0B0D13);
      case ThemePref.light:
        return const Color(0xFFF3F5EE);
      case ThemePref.system:
        return c.isDark ? const Color(0xFF0B0D13) : const Color(0xFFF3F5EE);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final previewBg = _previewBg(c);
    final isDarkPreview = pref == ThemePref.dark || (pref == ThemePref.system && c.isDark);
    final previewFg = isDarkPreview ? const Color(0xFFF4F6EF) : const Color(0xFF0B0E09);
    return Pressable(
      onTap: onTap,
      scale: 0.96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        decoration: BoxDecoration(
          color: selected ? c.lime.withValues(alpha: c.isDark ? 0.10 : 0.15) : c.surfaceHigh.withValues(alpha: c.isDark ? 0.55 : 0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c.lime.withValues(alpha: 0.7) : c.stroke, width: selected ? 1.5 : 1),
        ),
        child: Column(
          children: [
            // Tiny app preview.
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 58,
                decoration: BoxDecoration(color: previewBg),
                child: Stack(
                  children: [
                    if (pref == ThemePref.system)
                      Positioned.fill(
                        child: Row(
                          children: [
                            Expanded(child: ColoredBox(color: previewBg)),
                            Expanded(child: ColoredBox(color: c.isDark ? const Color(0xFFF3F5EE) : const Color(0xFF0B0D13))),
                          ],
                        ),
                      ),
                    Positioned(
                      left: 9,
                      top: 9,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: Vx.lime, borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                    Positioned(
                      left: 9,
                      top: 23,
                      child: Container(
                        width: 34,
                        height: 7,
                        decoration: BoxDecoration(color: previewFg.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                    Positioned(
                      left: 9,
                      top: 34,
                      child: Container(
                        width: 24,
                        height: 5,
                        decoration: BoxDecoration(color: previewFg.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                    Positioned(
                      left: 9,
                      bottom: 6,
                      child: Container(
                        width: 30,
                        height: 8,
                        decoration: BoxDecoration(color: Vx.lime, borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 9),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(pref.icon, size: 14, color: selected ? accentInk(c, c.lime) : c.textSecondary),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    pref.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: selected ? accentInk(c, c.lime) : c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 4, 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: color.withValues(alpha: c.isDark ? 0.13 : 0.16), borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, size: 19, color: accentInk(c, color)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 14)),
                const SizedBox(height: 2),
                Text(subtitle, style: context.t.bodySmall!.copyWith(fontSize: 11.3, color: c.textTertiary, height: 1.35)),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.trailingText,
    this.titleColor,
    this.dimmed = false,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final String? trailingText;
  final Color? titleColor;
  final bool dimmed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(8, 11, 8, 11),
      child: Row(
        children: [
          Opacity(
            opacity: dimmed ? 0.5 : 1,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: color.withValues(alpha: c.isDark ? 0.13 : 0.16), borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, size: 19, color: accentInk(c, color)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.t.titleSmall!.copyWith(color: titleColor ?? (dimmed ? c.textTertiary : c.textPrimary), fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: context.t.bodySmall!.copyWith(fontSize: 11.3, color: c.textTertiary, height: 1.35)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ?trailing,
          if (trailingText != null) ...[
            if (trailing != null) const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: BorderRadius.circular(100), border: Border.all(color: c.stroke)),
              child: Text(
                trailingText!,
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: dimmed ? c.textTertiary : c.textPrimary,
                ),
              ),
            ),
          ],
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.textTertiary),
          ],
        ],
      ),
    );
    if (onTap == null) return Opacity(opacity: dimmed ? 0.75 : 1, child: row);
    return Pressable(onTap: onTap, scale: 0.985, behavior: HitTestBehavior.opaque, child: row);
  }
}

class _Disclosure extends StatelessWidget {
  const _Disclosure({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.stroke)),
          child: Icon(icon, size: 15, color: c.textSecondary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 12.8)),
              const SizedBox(height: 2),
              Text(text, style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary, height: 1.45)),
            ],
          ),
        ),
      ],
    );
  }
}
