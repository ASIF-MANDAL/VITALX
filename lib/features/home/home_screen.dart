import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/gamification.dart';
import '../../core/utils/stats.dart';
import '../../core/widgets/activity_ring.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/prop_3d.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../core/widgets/vx_image.dart';
import '../../core/widgets/vx_logo.dart';
import '../../data/models/user_profile.dart';
import '../../data/models/workout.dart';
import '../../data/seed/seed_gamification.dart' show dayKey;
import '../../state/actions.dart';
import '../../state/providers.dart';
import '../workouts/widgets/workout_cards.dart';
import 'home_sheets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final profile = ref.watch(profileProvider);
    final stats = ref.watch(statsProvider);
    final saved = ref.watch(savedProvider);
    final recs = ref.watch(recommendationsProvider);
    final today = ref.watch(todayWorkoutProvider);
    final level = ref.watch(levelProvider);
    final now = DateTime.now();
    final todayKey = dayKey(now);
    final realToday = ref.watch(
      sessionsProvider.select((list) => list.any((s) => !s.isSample && dayKey(s.completedAt) == todayKey)),
    );
    final reminderOn = profile.notifications['workoutReminders'] ?? true;
    final anyNotif = profile.notifications.values.any((v) => v);

    return VxBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, kBottomNavSpace),
          children: [
            // ── Header ──
            Row(
              children: [
                const VxWordmark(fontSize: 18, markSize: 30),
                const Spacer(),
                VxIconButton(
                  icon: Icons.notifications_none_rounded,
                  size: 44,
                  badge: anyNotif && !realToday,
                  tooltip: 'Notifications',
                  onTap: () => showNotificationsSheet(context),
                ),
                const SizedBox(width: 10),
                Pressable(
                  onTap: () => context.go('/profile'),
                  scale: 0.92,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: VxGradients.lime,
                      boxShadow: [BoxShadow(color: Vx.lime.withValues(alpha: 0.28), blurRadius: 16, offset: const Offset(0, 4))],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initialsOf(profile.name),
                      style: const TextStyle(fontFamily: 'Sora', fontSize: 14.5, fontWeight: FontWeight.w800, color: Vx.ink),
                    ),
                  ),
                ),
              ],
            ).animate().fadeIn(duration: 450.ms),
            const SizedBox(height: 22),

            // ── Greeting ──
            Text(
              '${greetingFor(now).toUpperCase()} · ${weekdayShort(now).toUpperCase()} ${formatMonthDay(now).toUpperCase()}',
              style: VxType.overline(c, size: 10, color: c.limeInk),
            ),
            const SizedBox(height: 8),
            Text(
              realToday
                  ? 'Strong work today, ${firstNameOf(profile.name)}.'
                  : '${greetingFor(now)}, ${firstNameOf(profile.name)}.',
              style: context.t.headlineLarge!.copyWith(fontSize: 27),
            ),
            const SizedBox(height: 6),
            Text(
              realToday ? 'Session logged. That is how momentum is built.' : motivationFor(stats: stats, now: now, name: profile.name),
              style: context.t.bodyMedium,
            ),
            const SizedBox(height: 20),

            // ── Reminder banner ──
            if (reminderOn && !realToday) ...[
              _ReminderBanner(workout: today, time: profile.reminderTime, onStart: () => launchWorkout(ref, context, today)),
              const SizedBox(height: 16),
            ],

            // ── Today's hero session ──
            _HeroSessionCard(
              workout: today,
              doneToday: realToday,
              saved: saved.savedWorkoutIds.contains(today.id),
              onStart: () => launchWorkout(ref, context, today),
              onDetails: () => context.push('/workouts/${today.id}'),
              onToggleSave: () {
                ref.read(savedProvider.notifier).toggleSavedWorkout(today.id);
                HapticFeedback.selectionClick();
              },
            ).animate().fadeIn(duration: 600.ms, delay: 80.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 18),

            // ── Daily activity rings ──
            _DailyRingsCard(
              stats: stats,
              profile: profile,
              onLogSteps: () => showStepsSheet(context),
            ).animate().fadeIn(duration: 520.ms, delay: 160.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 16),

            // ── Weekly strip ──
            _WeekStripCard(
              stats: stats,
              weeklyGoalDays: profile.weeklyGoalDays,
              onToggleRest: (day) {
                ref.read(savedProvider.notifier).toggleRestDay(day);
                HapticFeedback.selectionClick();
                final marked = ref.read(savedProvider).restDays.contains(dayKey(day));
                showVxToast(
                  context,
                  marked ? 'Rest day marked — recovery counts.' : 'Rest day removed.',
                  icon: marked ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                );
              },
            ).animate().fadeIn(duration: 520.ms, delay: 220.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 16),

            // ── Level / XP ──
            _LevelCard(
              level: level,
              onTap: () => context.push('/achievements'),
            ).animate().fadeIn(duration: 520.ms, delay: 280.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 30),

            // ── Recommendations ──
            SectionHeader(
              overline: 'Curated for your goals',
              title: 'Recommended for you',
              actionLabel: 'See all',
              onAction: () => context.go('/workouts'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 292,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(right: 4),
                itemCount: recs.take(8).length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final w = recs[index];
                  final isSaved = saved.savedWorkoutIds.contains(w.id);
                  return WorkoutPosterCard(
                    workout: w,
                    saved: isSaved,
                    onTap: () => context.push('/workouts/${w.id}'),
                    onToggleSave: () {
                      ref.read(savedProvider.notifier).toggleSavedWorkout(w.id);
                      HapticFeedback.selectionClick();
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 26),

            // ── Data transparency footer ──
            Pressable(
              onTap: () => showSampleInfoSheet(context),
              behavior: HitTestBehavior.translucent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: c.isDark ? Colors.white.withValues(alpha: 0.035) : Colors.white.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.stroke),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified_user_rounded, size: 16, color: c.textTertiary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        saved.sampleSeeded
                            ? 'Includes sample history. Calories are model-based estimates.'
                            : 'Calories are model-based estimates, not sensor measurements.',
                        style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textSecondary),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.chevron_right_rounded, size: 18, color: c.textTertiary),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── Reminder banner ─────────────────────────────

class _ReminderBanner extends StatelessWidget {
  const _ReminderBanner({required this.workout, required this.time, required this.onStart});

  final Workout workout;
  final String time;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onStart,
      scale: 0.985,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              c.lime.withValues(alpha: c.isDark ? 0.17 : 0.30),
              c.lime.withValues(alpha: c.isDark ? 0.05 : 0.10),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.lime.withValues(alpha: 0.32)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: c.lime, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.alarm_rounded, size: 20, color: Vx.ink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TRAINING REMINDER · ${formatReminderTime(time).toUpperCase()}',
                    style: VxType.overline(c, size: 9, spacing: 1.2, color: c.limeInk),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${workout.title} is ready when you are',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 13.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: c.lime, shape: BoxShape.circle),
              child: const Icon(Icons.play_arrow_rounded, color: Vx.ink, size: 22),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 450.ms, delay: 40.ms).slideY(begin: -0.15, end: 0, curve: Curves.easeOutCubic);
  }
}

// ───────────────────────────── Hero session card ─────────────────────────────

class _HeroSessionCard extends StatelessWidget {
  const _HeroSessionCard({
    required this.workout,
    required this.doneToday,
    required this.saved,
    required this.onStart,
    required this.onDetails,
    required this.onToggleSave,
  });

  final Workout workout;
  final bool doneToday;
  final bool saved;
  final VoidCallback onStart;
  final VoidCallback onDetails;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      height: 348,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: c.isDark ? 0.55 : 0.20), blurRadius: 36, offset: const Offset(0, 18)),
          BoxShadow(color: Vx.lime.withValues(alpha: c.isDark ? 0.10 : 0.12), blurRadius: 46, spreadRadius: -8),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const VxImage('assets/images/img_pullup_back.jpg', alignment: Alignment(0.35, -0.2)),
            // Horizontal + vertical cinematic fade.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFF07080C).withValues(alpha: 0.96),
                    const Color(0xFF07080C).withValues(alpha: 0.72),
                    const Color(0xFF07080C).withValues(alpha: 0.12),
                  ],
                  stops: const [0.0, 0.48, 1.0],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF07080C).withValues(alpha: 0.30),
                    Colors.transparent,
                    const Color(0xFF07080C).withValues(alpha: 0.90),
                  ],
                  stops: const [0.0, 0.35, 1.0],
                ),
              ),
            ),
            // Top-left badge.
            Positioned(
              left: 18,
              top: 18,
              right: 16,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(
                      color: doneToday ? Vx.lime : Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: Colors.white.withValues(alpha: doneToday ? 0.35 : 0.22)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(doneToday ? Icons.check_circle_rounded : Icons.bolt_rounded, size: 13, color: doneToday ? Vx.ink : Vx.lime),
                        const SizedBox(width: 5),
                        Text(
                          doneToday ? 'TODAY\'S SESSION DONE · UP NEXT' : 'UP NEXT · RECOMMENDED',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: doneToday ? Vx.ink : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Pressable(
                    onTap: onToggleSave,
                    scale: 0.86,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: saved ? Vx.lime : Colors.black.withValues(alpha: 0.40),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                      ),
                      child: Icon(
                        saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        size: 19,
                        color: saved ? Vx.ink : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Orb accent.
            const Positioned(
              right: 6,
              bottom: 118,
              child: IgnorePointer(child: VxProp(type: VxPropType.orb, size: 78)),
            ),
            // Bottom content.
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: _HeroTag(icon: workout.category.icon, label: workout.category.shortLabel),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: _HeroTag(icon: Icons.schedule_rounded, label: '${workout.durationMinutes} min'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: _HeroTag(icon: Icons.local_fire_department_rounded, label: '${workout.estCalories} kcal est.'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    workout.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 28,
                      height: 1.08,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.9,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    workout.tagline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: GlowButton(
                          label: doneToday ? 'Train Again' : 'Start Now',
                          icon: Icons.play_arrow_rounded,
                          height: 54,
                          onPressed: onStart,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Pressable(
                        onTap: onDetails,
                        scale: 0.92,
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(19),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                          ),
                          child: const Icon(Icons.info_outline_rounded, color: Colors.white, size: 23),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  const _HeroTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Vx.lime),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontFamily: 'Manrope', fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Daily rings ─────────────────────────────

class _DailyRingsCard extends StatelessWidget {
  const _DailyRingsCard({required this.stats, required this.profile, required this.onLogSteps});

  final FitnessStats stats;
  final UserProfile profile;
  final VoidCallback onLogSteps;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final calGoal = profile.dailyCalorieGoal;
    final minGoal = profile.dailyMinutesGoal;
    final stepsGoal = profile.dailyStepsGoal;
    final todayMinutes = (stats.todaySeconds / 60).round();

    return VxPanel(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('Today\'s activity', style: context.t.titleLarge!.copyWith(fontSize: 16.5))),
              VxLink(label: 'Log steps', icon: Icons.add_rounded, onTap: onLogSteps),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _RingStat(
                  progress: stats.todayCalories / (calGoal == 0 ? 1 : calGoal),
                  color: Vx.ember,
                  icon: Icons.local_fire_department_rounded,
                  value: formatNumber(stats.todayCalories),
                  unit: 'kcal',
                  label: 'Energy · est.',
                  goalLabel: 'of ${formatNumber(calGoal)}',
                ),
              ),
              Expanded(
                child: _RingStat(
                  progress: stats.todaySeconds / ((minGoal == 0 ? 1 : minGoal) * 60),
                  color: c.lime,
                  icon: Icons.timer_rounded,
                  value: '$todayMinutes',
                  unit: 'min',
                  label: 'Training',
                  goalLabel: 'of $minGoal min',
                ),
              ),
              Expanded(
                child: _RingStat(
                  progress: stats.todaySteps / (stepsGoal == 0 ? 1 : stepsGoal),
                  color: Vx.cyan,
                  icon: Icons.directions_walk_rounded,
                  value: formatCompact(stats.todaySteps),
                  unit: '',
                  label: 'Steps · manual',
                  goalLabel: 'of ${formatCompact(stepsGoal)}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 13, color: c.textTertiary),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Energy is estimated from workout intensity and completed sets — not a heart-rate measurement. Steps are logged manually.',
                  style: context.t.bodySmall!.copyWith(fontSize: 10.8, height: 1.4, color: c.textTertiary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingStat extends StatelessWidget {
  const _RingStat({
    required this.progress,
    required this.color,
    required this.icon,
    required this.value,
    required this.unit,
    required this.label,
    required this.goalLabel,
  });

  final double progress;
  final Color color;
  final IconData icon;
  final String value;
  final String unit;
  final String label;
  final String goalLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        ActivityRing(
          progress: progress,
          size: 88,
          stroke: 8.5,
          color: color,
          capDot: true,
          child: Icon(icon, size: 23, color: accentInk(c, color)),
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: VxType.numeric(c, size: 19)),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 2),
                Text(unit, style: context.t.bodySmall!.copyWith(fontWeight: FontWeight.w700, fontSize: 11)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodySmall!.copyWith(fontSize: 10.5, color: c.textSecondary)),
        Text(goalLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodySmall!.copyWith(fontSize: 10, color: c.textTertiary)),
      ],
    );
  }
}

// ───────────────────────────── Weekly strip ─────────────────────────────

class _WeekStripCard extends StatelessWidget {
  const _WeekStripCard({
    required this.stats,
    required this.weeklyGoalDays,
    required this.onToggleRest,
  });

  final FitnessStats stats;
  final int weeklyGoalDays;
  final ValueChanged<DateTime> onToggleRest;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final today = DateTime.now();
    final todayRest = stats.last7.last.rest;
    final goal = weeklyGoalDays <= 0 ? 1 : weeklyGoalDays;

    return VxPanel(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('This week', style: context.t.titleLarge!.copyWith(fontSize: 16.5))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: c.amber.withValues(alpha: c.isDark ? 0.14 : 0.18),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_fire_department_rounded, size: 14, color: accentInk(c, c.amber)),
                    const SizedBox(width: 4),
                    Text(
                      '${stats.currentStreak}-day streak',
                      style: TextStyle(fontFamily: 'Manrope', fontSize: 11.5, fontWeight: FontWeight.w800, color: accentInk(c, c.amber)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${stats.sessionsThisWeek} of $weeklyGoalDays sessions · ${stats.activeDaysThisWeek} active day${stats.activeDaysThisWeek == 1 ? '' : 's'} · ${formatMinutes(stats.weeklyMinutes)} trained',
            style: context.t.bodySmall,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < stats.last7.length; i++)
                Expanded(
                  child: _DayCell(
                    activity: stats.last7[i],
                    isToday: i == stats.last7.length - 1,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          VxProgressBar(
            value: stats.sessionsThisWeek / goal,
            color: c.lime,
            height: 6,
            gradient: VxGradients.limeButton,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Pressable(
                  onTap: () => onToggleRest(today),
                  scale: 0.97,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: todayRest ? c.violet.withValues(alpha: c.isDark ? 0.16 : 0.2) : c.surfaceHigh,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: todayRest ? c.violet.withValues(alpha: 0.5) : c.stroke),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(todayRest ? Icons.nightlight_round : Icons.bedtime_outlined, size: 16, color: todayRest ? accentInk(c, c.violet) : c.textSecondary),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            todayRest ? 'Rest day marked · undo' : 'Mark today as rest day',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: todayRest ? accentInk(c, c.violet) : c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.activity, required this.isToday});

  final DayActivity activity;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final done = activity.sessions > 0;
    final rest = activity.rest && !done;
    final Color bg = done
        ? c.lime
        : rest
            ? c.violet.withValues(alpha: c.isDark ? 0.22 : 0.25)
            : c.surfaceHigh;
    final Color fg = done
        ? Vx.ink
        : rest
            ? accentInk(c, c.violet)
            : (activity.sessions == 0 ? c.textTertiary : c.textSecondary);

    return Column(
      children: [
        Text(
          weekdayShort(activity.day).substring(0, 1),
          style: VxType.overline(c, size: 9.5, spacing: 0.5, color: isToday ? c.limeInk : c.textTertiary),
        ),
        const SizedBox(height: 7),
        AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(
              color: isToday ? (done ? Colors.white.withValues(alpha: 0.5) : c.lime) : (rest ? c.violet.withValues(alpha: 0.5) : c.stroke),
              width: isToday ? 2 : 1,
            ),
            boxShadow: done ? [BoxShadow(color: Vx.lime.withValues(alpha: 0.32), blurRadius: 12, spreadRadius: -2)] : null,
          ),
          child: done
              ? const Icon(Icons.check_rounded, size: 18, color: Vx.ink)
              : rest
                  ? Icon(Icons.nightlight_round, size: 15, color: fg)
                  : activity.sessions > 0
                      ? const Icon(Icons.check_rounded, size: 18, color: Vx.ink)
                      : Container(
                          margin: const EdgeInsets.all(13),
                          decoration: BoxDecoration(color: c.surfaceHigher, shape: BoxShape.circle),
                        ),
        ),
        const SizedBox(height: 6),
        Text(
          isToday ? 'Today' : formatMonthDay(activity.day).split(' ').last,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 9.5,
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            color: isToday ? c.limeInk : c.textTertiary,
          ),
        ),
      ],
    );
  }
}

// ───────────────────────────── Level card ─────────────────────────────

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.level, required this.onTap});

  final LevelInfo level;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final levelNumber = level.level;
    final title = level.title;
    final into = level.xpIntoLevel;
    final forLevel = level.xpForLevel;
    final toNext = level.xpToNext;
    final progress = level.progress;

    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 12, 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: c.isDark
                ? [const Color(0xFF1F2A12), const Color(0xFF131A10), const Color(0xFF10131B)]
                : [const Color(0xFFF4FFD9), const Color(0xFFFFFFFF)],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: c.lime.withValues(alpha: c.isDark ? 0.26 : 0.5)),
          boxShadow: [
            BoxShadow(color: Vx.lime.withValues(alpha: c.isDark ? 0.08 : 0.14), blurRadius: 28, offset: const Offset(0, 12)),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(color: c.lime, borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          'LEVEL $levelNumber',
                          style: const TextStyle(fontFamily: 'Manrope', fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: Vx.ink),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(title.toUpperCase(), style: VxType.overline(c, size: 10, spacing: 1.4, color: c.limeInk)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('${formatNumber(into)} / ${formatNumber(forLevel)} XP', style: VxType.numeric(c, size: 24)),
                  const SizedBox(height: 10),
                  VxProgressBar(value: progress, color: c.lime, height: 7, gradient: VxGradients.limeButton),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$toNext XP to level ${levelNumber + 1}',
                          style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textSecondary),
                        ),
                      ),
                      Text('Achievements', style: TextStyle(fontFamily: 'Manrope', fontSize: 11.5, fontWeight: FontWeight.w800, color: c.limeInk)),
                      Icon(Icons.arrow_forward_rounded, size: 14, color: c.limeInk),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const VxProp(type: VxPropType.orb, size: 90),
          ],
        ),
      ),
    );
  }
}
