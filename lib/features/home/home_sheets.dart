import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/activity_ring.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_logo.dart';
import '../../data/seed/seed_gamification.dart' show dayKey;
import '../../state/actions.dart';
import '../../state/providers.dart';

Future<void> showStepsSheet(BuildContext context) {
  return showVxSheet(context, (ctx) => const _StepsSheet());
}

Future<void> showSampleInfoSheet(BuildContext context) {
  return showVxSheet(context, (ctx) => const _SampleInfoSheet());
}

Future<void> showNotificationsSheet(BuildContext context) {
  return showVxSheet(context, (ctx) => _NotificationsSheet(hostContext: context));
}

class _StepsSheet extends ConsumerStatefulWidget {
  const _StepsSheet();

  @override
  ConsumerState<_StepsSheet> createState() => _StepsSheetState();
}

class _StepsSheetState extends ConsumerState<_StepsSheet> {
  late final TextEditingController _controller;
  int _steps = 0;

  @override
  void initState() {
    super.initState();
    _steps = ref.read(statsProvider).todaySteps;
    _controller = TextEditingController(text: _steps == 0 ? '' : _steps.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add(int delta) {
    setState(() {
      _steps = (_steps + delta).clamp(0, 100000);
      _controller.text = _steps.toString();
    });
  }

  void _save() {
    final parsed = int.tryParse(_controller.text.trim());
    final value = parsed ?? _steps;
    ref.read(savedProvider.notifier).setSteps(DateTime.now(), value);
    Navigator.of(context).pop();
    showVxToast(context, 'Logged ${formatNumber(value)} steps for today', icon: Icons.directions_walk_rounded);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final goal = ref.watch(profileProvider.select((p) => p.dailyStepsGoal));
    final progress = goal <= 0 ? 0.0 : (_steps / goal).clamp(0.0, 1.0);
    return VxSheet(
      title: 'Log steps',
      subtitle: 'Manually recorded — VITALX does not read from a wearable or sensor.',
      trailing: VxIconButton(icon: Icons.close_rounded, size: 40, iconSize: 19, onTap: () => Navigator.of(context).pop()),
      footer: GlowButton(label: 'Save steps', icon: Icons.check_rounded, onPressed: _save),
      child: Column(
        children: [
          const SizedBox(height: 6),
          ActivityRing(
            progress: progress,
            size: 168,
            stroke: 13,
            color: c.cyan,
            capDot: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(formatNumber(_steps), style: VxType.numeric(c, size: 34)),
                const SizedBox(height: 2),
                Text('of ${formatNumber(goal)} steps', style: context.t.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            progress >= 1 ? 'Daily step goal smashed.' : '${formatNumber((goal - _steps).clamp(0, goal))} steps to your goal',
            style: context.t.titleMedium!.copyWith(color: progress >= 1 ? c.limeInk : c.textSecondary),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) => setState(() => _steps = int.tryParse(v) ?? 0),
            style: VxType.numeric(c, size: 22, weight: FontWeight.w700),
            textAlign: TextAlign.center,
            decoration: const InputDecoration(hintText: 'Total steps today', prefixIcon: Icon(Icons.directions_walk_rounded)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final delta in const [500, 1000, 2500]) ...[
                Expanded(
                  child: Pressable(
                    onTap: () => _add(delta),
                    scale: 0.95,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        color: c.surfaceHigh,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: c.stroke),
                      ),
                      alignment: Alignment.center,
                      child: Text('+${formatNumber(delta)}', style: context.t.titleSmall!.copyWith(fontSize: 14)),
                    ),
                  ),
                ),
                if (delta != 2500) const SizedBox(width: 10),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SampleInfoSheet extends ConsumerWidget {
  const _SampleInfoSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final seeded = ref.watch(savedProvider.select((s) => s.sampleSeeded));
    final sampleCount = ref.watch(sessionsProvider).where((s) => s.isSample).length;

    const rows = [
      (Icons.science_rounded, 'Sample history', 'To make the dashboard explorable from day one, VITALX pre-loads four weeks of demo sessions, rest days, step logs and body check-ins. Every sample record carries a SAMPLE badge.'),
      (Icons.local_fire_department_rounded, 'Calorie estimates', 'Calories shown anywhere in the app are model-based estimates derived from workout intensity, duration and completed sets — never readings from a heart-rate monitor or wearable.'),
      (Icons.directions_walk_rounded, 'Manual logs', 'Steps and body check-ins are entered by you. They are stored only on this device and are not synced to any server.'),
      (Icons.emoji_events_rounded, 'Real progress', 'Completing a workout updates your history, streak, charts, XP and achievements immediately. Demo data never mixes with your real sessions without the SAMPLE label.'),
    ];

    return VxSheet(
      title: 'How your data works',
      subtitle: 'Transparency about samples, estimates and manual entries.',
      trailing: VxIconButton(icon: Icons.close_rounded, size: 40, iconSize: 19, onTap: () => Navigator.of(context).pop()),
      child: Column(
        children: [
          for (final row in rows) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: c.lime.withValues(alpha: c.isDark ? 0.12 : 0.18), borderRadius: BorderRadius.circular(14)),
                  child: Icon(row.$1, size: 20, color: c.limeInk),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(row.$2, style: context.t.titleMedium),
                      const SizedBox(height: 3),
                      Text(row.$3, style: context.t.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
          ],
          if (seeded || sampleCount > 0) ...[
            const SizedBox(height: 4),
            GlowButton(
              label: sampleCount > 0 ? 'Clear $sampleCount sample sessions' : 'Clear sample data',
              icon: Icons.delete_sweep_rounded,
              variant: GlowButtonVariant.ghost,
              height: 52,
              onPressed: () async {
                final confirmed = await showVxConfirm(
                  context,
                  title: 'Clear sample history?',
                  message: 'This removes the demo sessions, rest days, step logs and body check-ins generated for you. Real sessions you completed are kept, and your streak is recalculated.',
                  confirmLabel: 'Clear samples',
                  icon: Icons.delete_sweep_rounded,
                  destructive: true,
                );
                if (!confirmed || !context.mounted) return;
                clearSampleHistory(ref);
                if (context.mounted) Navigator.of(context).pop();
                if (context.mounted) {
                  showVxToast(context, 'Sample history cleared', icon: Icons.check_circle_rounded);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _NotificationsSheet extends ConsumerWidget {
  const _NotificationsSheet({required this.hostContext});

  final BuildContext hostContext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final profile = ref.watch(profileProvider);
    final stats = ref.watch(statsProvider);
    final todayWorkout = ref.watch(todayWorkoutProvider);
    final unlocked = ref.watch(unlockedAchievementsProvider);
    final notifications = profile.notifications;
    final items = <Widget>[];
    final todayKey = dayKey(DateTime.now());
    final realToday = ref.watch(
      sessionsProvider.select((list) => list.any((s) => !s.isSample && dayKey(s.completedAt) == todayKey)),
    );

    void close() => Navigator.of(context).pop();

    if (notifications['workoutReminders'] ?? true) {
      items.add(
        _NoticeCard(
          icon: realToday ? Icons.verified_rounded : Icons.notifications_active_rounded,
          accent: c.lime,
          title: realToday ? 'Today\'s session is in the bank' : 'Scheduled for ${formatReminderTime(profile.reminderTime)}',
          body: realToday
              ? 'You trained today. Hydrate, refuel and let your body adapt.'
              : '${todayWorkout.title} is lined up — ${todayWorkout.durationMinutes} min, ${todayWorkout.level.label}.',
          actionLabel: realToday ? 'Browse workouts' : 'Train now',
          onAction: () {
            close();
            if (realToday) {
              hostContext.go('/workouts');
            } else {
              launchWorkout(ref, hostContext, todayWorkout);
            }
          },
        ),
      );
    }

    if (notifications['achievementAlerts'] ?? true) {
      if (unlocked.isEmpty) {
        items.add(
          _NoticeCard(
            icon: Icons.emoji_events_rounded,
            accent: c.amber,
            title: 'Achievements are waiting',
            body: 'Complete your next workout to start unlocking milestones and bonus XP.',
            actionLabel: 'View achievements',
            onAction: () {
              close();
              hostContext.push('/achievements');
            },
          ),
        );
      } else {
        final latest = unlocked.take(2).toList();
        items.add(
          _NoticeCard(
            icon: latest.first.def.icon,
            accent: c.amber,
            title: '${latest.first.def.title} unlocked',
            body: latest.length == 1
                ? latest.first.def.description
                : '${latest.first.def.title} and ${latest.length - 1} more milestone${latest.length > 2 ? 's' : ''} earned. Keep stacking wins.',
            actionLabel: 'See all ${unlocked.length} unlocked',
            onAction: () {
              close();
              hostContext.push('/achievements');
            },
          ),
        );
      }
    }

    if (notifications['weeklyReport'] ?? true) {
      items.add(
        _NoticeCard(
          icon: Icons.insights_rounded,
          accent: c.cyan,
          title: 'Weekly report',
          body: '${stats.sessionsThisWeek} of ${profile.weeklyGoalDays} sessions done · ${stats.weeklyMinutes} active min · ${formatNumber(stats.weeklyCalories)} est. kcal burned this week.',
          actionLabel: 'Open progress',
          onAction: () {
            close();
            hostContext.go('/progress');
          },
        ),
      );
    }

    if (notifications['restDayNudges'] ?? false) {
      final isRest = stats.last7.last.rest;
      items.add(
        _NoticeCard(
          icon: Icons.nightlight_round,
          accent: c.violet,
          title: 'Recovery check-in',
          body: isRest
              ? 'Today is marked as a rest day. Recovery is where adaptation happens.'
              : 'Feeling drained? Mark today as a rest day — it still counts toward your streak.',
          actionLabel: isRest ? null : 'Mark rest day',
          onAction: isRest
              ? null
              : () {
                  ref.read(savedProvider.notifier).toggleRestDay(DateTime.now());
                  close();
                  showVxToast(hostContext, 'Today marked as a rest day', icon: Icons.nightlight_round);
                },
        ),
      );
    }

    return VxSheet(
      title: 'Notifications',
      subtitle: 'In-app nudges, reminders and reports based on your settings.',
      trailing: VxIconButton(icon: Icons.close_rounded, size: 40, iconSize: 19, onTap: close),
      child: items.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 26),
              child: Column(
                children: [
                  VxMark(size: 46),
                  const SizedBox(height: 16),
                  Text('You\'re all caught up', style: context.t.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    'All in-app notifications are switched off. Turn them on in Settings to get reminders and weekly reports.',
                    style: context.t.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  GlowButton(
                    label: 'Open settings',
                    icon: Icons.tune_rounded,
                    variant: GlowButtonVariant.dark,
                    height: 50,
                    expanded: false,
                    onPressed: () {
                      close();
                      hostContext.push('/profile/settings');
                    },
                  ),
                ],
              ),
            )
          : Column(children: items),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: accent.withValues(alpha: c.isDark ? 0.14 : 0.18), borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, size: 19, color: accentInk(c, accent)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: context.t.titleMedium)),
            ],
          ),
          const SizedBox(height: 10),
          Text(body, style: context.t.bodySmall),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Pressable(
                onTap: onAction,
                behavior: HitTestBehavior.translucent,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(actionLabel!, style: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w800, color: c.limeInk)),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, size: 15, color: c.limeInk),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Small reusable label used in sheets for estimate disclosures.
class EstimateNote extends StatelessWidget {
  const EstimateNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 14, color: c.textTertiary),
        const SizedBox(width: 7),
        Expanded(child: Text(text, style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary))),
      ],
    );
  }
}

/// A pill stat occasionally reused by sheets.
class MiniStat extends StatelessWidget {
  const MiniStat({super.key, required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: VxType.numeric(c, size: 20, color: color)),
        const SizedBox(height: 3),
        Text(label, style: context.t.bodySmall!.copyWith(fontSize: 11)),
      ],
    );
  }
}

