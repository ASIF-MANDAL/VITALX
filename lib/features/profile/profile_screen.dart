import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/external_links.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/share.dart';
import '../../core/widgets/activity_ring.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../core/widgets/vx_image.dart';
import '../../core/widgets/vx_logo.dart';
import '../../core/monetization_config.dart';
import '../../data/models/enums.dart';
import '../../data/seed/seed_exercises.dart';
import '../../state/actions.dart';
import '../../state/monetization_providers.dart';
import '../../state/providers.dart';
import '../workouts/widgets/workout_cards.dart' show SampleBadge;

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _shareProfile(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(profileProvider);
    final stats = ref.read(statsProvider);
    final level = ref.read(levelProvider);
    HapticFeedback.selectionClick();
    final text = buildProfileShareText(
      level: level.level,
      levelTitle: level.title,
      totalWorkouts: stats.totalWorkouts,
      currentStreak: stats.currentStreak,
      totalMinutes: stats.totalMinutes,
      includeStats: profile.shareStats,
      privateProfile: profile.privateProfile,
      displayName: firstNameOf(profile.name),
    );
    await sharePlainText(context, text, subject: 'My VITALX progress');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final profile = ref.watch(profileProvider);
    final stats = ref.watch(statsProvider);
    final saved = ref.watch(savedProvider);
    final level = ref.watch(levelProvider);
    final unlocked = ref.watch(unlockedAchievementsProvider).length;
    final totalAchievements = ref.watch(achievementStatusesProvider).length;
    final sampled = saved.sampleSeeded && ref.watch(sessionsProvider).any((s) => s.isSample);
    final monetization = ref.watch(monetizationProvider);
    final now = DateTime.now();
    final adsRemoved = monetization.adsRemoved;
    final passActive = monetization.hasActivePassAt(now);
    final passUntil = monetization.adFreeUntil;
    final passLabel = passActive && passUntil != null
        ? (passUntil.year == now.year && passUntil.month == now.month && passUntil.day == now.day
            ? 'until ${formatTime(passUntil)}'
            : 'until ${monthShort(passUntil)} ${passUntil.day}, ${formatTime(passUntil)}')
        : '';

    return VxBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, kBottomNavSpace),
          children: [
            SectionHeader(
              overline: 'Your corner',
              title: 'Profile',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VxIconButton(
                    icon: Icons.ios_share_rounded,
                    tooltip: 'Share progress',
                    onTap: () => _shareProfile(context, ref),
                  ),
                  const SizedBox(width: 8),
                  VxIconButton(
                    icon: Icons.settings_outlined,
                    tooltip: 'Settings',
                    onTap: () => context.push('/profile/settings'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ── Identity card ──
            Reveal(
              child: VxPanel(
                padding: EdgeInsets.zero,
                radius: 28,
                onTap: () => context.push('/profile/edit'),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -40,
                        top: -60,
                        child: Container(
                          width: 190,
                          height: 190,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [
                              c.lime.withValues(alpha: c.isDark ? 0.22 : 0.3),
                              c.lime.withValues(alpha: 0),
                            ]),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _Avatar(name: profile.name, size: 66),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        profile.name.isEmpty ? 'Athlete' : profile.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.t.headlineSmall!.copyWith(fontSize: 21),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Level ${level.level} ${level.title} · ${profile.experience.label}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.t.bodySmall!.copyWith(color: c.textSecondary),
                                      ),
                                      const SizedBox(height: 7),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          VxPill(label: '${formatNumber(level.totalXp)} XP', icon: Icons.bolt_rounded, dense: true, color: c.lime),
                                          VxPill(label: profile.units == UnitSystem.metric ? 'Metric' : 'Imperial', icon: Icons.straighten_rounded, dense: true, color: c.violet),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(color: c.surfaceHigh, shape: BoxShape.circle, border: Border.all(color: c.stroke)),
                                  child: Icon(Icons.edit_outlined, size: 17, color: c.textSecondary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: VxProgressBar(
                                    value: level.progress,
                                    color: c.lime,
                                    height: 7,
                                    trackColor: c.isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '${formatNumber(level.xpToNext)} XP to Lv ${level.level + 1}',
                                  style: context.t.bodySmall!.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: c.textSecondary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Container(height: 1, color: c.stroke),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.circle, size: 7, color: c.limeInk),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Member since ${formatMonthYear(profile.createdAt)} · ${profile.goals.isEmpty ? 'General fitness' : profile.goals.map((g) => g.label).join(', ')}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary),
                                  ),
                                ),
                                Text('Edit profile', style: TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.w800, color: c.limeInk)),
                                Icon(Icons.chevron_right_rounded, size: 17, color: c.limeInk),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Quick stats ──
            Reveal(
              index: 1,
              child: VxPanel(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _QuickStat(
                            icon: Icons.fitness_center_rounded,
                            color: c.lime,
                            value: '${stats.totalWorkouts}',
                            label: 'Workouts',
                          ),
                        ),
                        Expanded(
                          child: _QuickStat(
                            icon: Icons.timer_outlined,
                            color: c.cyan,
                            value: formatMinutes(stats.totalMinutes),
                            label: 'Active time',
                          ),
                        ),
                        Expanded(
                          child: _QuickStat(
                            icon: Icons.local_fire_department_rounded,
                            color: Vx.ember,
                            value: formatCompact(stats.totalCalories),
                            label: 'kcal est.',
                          ),
                        ),
                        Expanded(
                          child: _QuickStat(
                            icon: Icons.bolt_rounded,
                            color: c.amber,
                            value: '${stats.currentStreak}',
                            label: stats.currentStreak == 1 ? 'Day streak' : 'Days streak',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(height: 1, color: c.stroke),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.info_outline_rounded, size: 13, color: c.textTertiary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Calories are model-based estimates. Sessions: ${stats.totalWorkouts} total (${formatMinutes(stats.totalMinutes)}).',
                            style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Sample data notice ──
            if (saved.sampleSeeded) ...[
              Reveal(
                index: 2,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                  decoration: BoxDecoration(
                    color: c.violet.withValues(alpha: c.isDark ? 0.10 : 0.12),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: c.violet.withValues(alpha: 0.28)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(color: c.violet.withValues(alpha: c.isDark ? 0.18 : 0.22), borderRadius: BorderRadius.circular(13)),
                        child: Icon(Icons.science_rounded, size: 19, color: accentInk(c, c.violet)),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const SampleBadge(dense: true),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    sampled ? 'Sample history is active' : 'Demo history cleared',
                                    style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 13.5),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              sampled
                                  ? 'Four weeks of demo sessions, rest days, step logs and check-ins make charts explorable. Real workouts you finish are marked separately.'
                                  : 'Sample sessions and check-ins are gone. Your own workouts, logs and records are kept.',
                              style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textSecondary, height: 1.45),
                            ),
                            const SizedBox(height: 9),
                            Row(
                              children: [
                                if (sampled)
                                  _SmallAction(
                                    label: 'Clear samples',
                                    icon: Icons.cleaning_services_rounded,
                                    onTap: () => _confirmClearSamples(context, ref),
                                  ),
                                if (sampled) const SizedBox(width: 8),
                                _SmallAction(
                                  label: 'Manage data',
                                  icon: Icons.tune_rounded,
                                  onTap: () => context.push('/profile/settings'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // ── Account & training menu ──
            _MenuGroup(
              title: 'Account & body',
              children: [
                _MenuTile(
                  icon: Icons.person_outline_rounded,
                  color: c.lime,
                  title: 'Edit profile',
                  subtitle: 'Name, body details, goals and equipment',
                  onTap: () => context.push('/profile/edit'),
                ),
                _MenuTile(
                  icon: Icons.history_rounded,
                  color: c.cyan,
                  title: 'Training history',
                  subtitle: '${stats.totalWorkouts} ${pluralize(stats.totalWorkouts, 'session')} logged · ${formatNumber(stats.totalCalories)} kcal est.',
                  onTap: () => context.push('/profile/history'),
                ),
                _MenuTile(
                  icon: Icons.monitor_weight_outlined,
                  color: Vx.violet,
                  title: 'Body & records',
                  subtitle: 'Check-ins, trend line and personal records',
                  onTap: () => context.push('/progress/body'),
                ),
                _MenuTile(
                  icon: Icons.flag_outlined,
                  color: Vx.amber,
                  title: 'Goals & targets',
                  subtitle: '${profile.weeklyGoalDays} training days · ${profile.dailyMinutesGoal} min · ${formatCompact(profile.dailyStepsGoal)} steps',
                  onTap: () => context.push('/progress/goals'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _MenuGroup(
              title: 'Training',
              children: [
                _MenuTile(
                  icon: Icons.bookmark_border_rounded,
                  color: c.lime,
                  title: 'Saved & custom workouts',
                  subtitle: '${saved.savedWorkoutIds.length} saved · ${saved.customWorkouts.length} custom',
                  onTap: () => context.push('/workouts/saved'),
                ),
                _MenuTile(
                  icon: Icons.favorite_border_rounded,
                  color: Vx.rose,
                  title: 'Favourite exercises',
                  subtitle: saved.favoriteExerciseIds.isEmpty
                      ? 'Tap the heart on any exercise to keep it here'
                      : '${saved.favoriteExerciseIds.length} ${pluralize(saved.favoriteExerciseIds.length, 'exercise')} saved',
                  onTap: () => showVxSheet(context, (_) => const _FavoritesSheet()),
                ),
                _MenuTile(
                  icon: Icons.emoji_events_outlined,
                  color: Vx.amber,
                  title: 'Achievements',
                  subtitle: 'Level ${level.level} ${level.title} · $unlocked of $totalAchievements unlocked',
                  onTap: () => context.push('/achievements'),
                ),
                _MenuTile(
                  icon: Icons.add_circle_outline_rounded,
                  color: c.cyan,
                  title: 'Create a workout',
                  subtitle: 'Open Workout Studio and build your own session',
                  onTap: () => context.push('/workouts/create'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _MenuGroup(
              title: 'App',
              children: [
                _MenuTile(
                  icon: adsRemoved
                      ? Icons.verified_rounded
                      : passActive
                          ? Icons.timer_rounded
                          : Icons.workspace_premium_rounded,
                  color: c.lime,
                  title: adsRemoved ? 'Ad-free forever' : (passActive ? 'Ad-free pass active' : 'Go ad-free'),
                  subtitle: adsRemoved
                      ? 'Thank you for supporting VITALX'
                      : passActive
                          ? 'Ads hidden $passLabel · manage in Settings'
                          : 'Remove ads forever for ${MonetizationConfig.removeAdsFallbackPrice} or watch a video for 24h',
                  onTap: () => context.push('/profile/settings'),
                ),
                _MenuTile(
                  icon: Icons.settings_outlined,
                  color: c.textSecondary,
                  title: 'Settings',
                  subtitle: 'Appearance, units, reminders, privacy and data',
                  onTap: () => context.push('/profile/settings'),
                ),
              ],
            ),
            const SizedBox(height: 26),

            // ── Footer ──
            Center(
              child: Column(
                children: [
                  const VxWordmark(fontSize: 14, markSize: 22),
                  const SizedBox(height: 8),
                  Text(
                    'VITALX · Version 1.0.0',
                    style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Local-first training log. Calorie figures are estimates; steps and body check-ins are manual.',
                    textAlign: TextAlign.center,
                    style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary, height: 1.45),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClearSamples(BuildContext context, WidgetRef ref) async {
    final confirmed = await showVxConfirm(
      context,
      title: 'Clear sample history?',
      message: 'Demo sessions, rest days, step logs and check-in entries will be removed. Your own workouts, custom exercises logs, saved items and records stay.',
      confirmLabel: 'Clear samples',
      destructive: true,
      icon: Icons.cleaning_services_rounded,
    );
    if (!confirmed || !context.mounted) return;
    clearSampleHistory(ref);
    syncAchievements(ref);
    showVxToast(context, 'Sample history cleared', icon: Icons.check_circle_rounded);
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: VxGradients.lime,
        boxShadow: [BoxShadow(color: Vx.lime.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 6))],
      ),
      alignment: Alignment.center,
      child: Text(
        initialsOf(name),
        style: TextStyle(fontFamily: 'Sora', fontSize: size * 0.34, fontWeight: FontWeight.w800, color: Vx.ink, letterSpacing: -0.5),
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  const _QuickStat({required this.icon, required this.color, required this.value, required this.label});

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: color.withValues(alpha: c.isDark ? 0.14 : 0.18), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 18, color: accentInk(c, color)),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: VxType.numeric(c, size: 19)),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, maxLines: 1, style: context.t.bodySmall!.copyWith(fontSize: 10.5, color: c.textTertiary)),
        ),
      ],
    );
  }
}

class _SmallAction extends StatelessWidget {
  const _SmallAction({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      scale: 0.95,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: c.isDark ? Colors.white.withValues(alpha: 0.07) : Colors.white,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: c.stroke),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: c.textPrimary),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(fontFamily: 'Manrope', fontSize: 11.5, fontWeight: FontWeight.w800, color: c.textPrimary)),
          ],
        ),
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 9),
          child: Text(title.toUpperCase(), style: VxType.overline(c, size: 9.5, spacing: 1.5, color: c.textTertiary)),
        ),
        VxPanel(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
          radius: 24,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1) Padding(padding: const EdgeInsets.only(left: 56), child: Container(height: 1, color: c.stroke)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 11, 8, 11),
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
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodySmall!.copyWith(fontSize: 11.3, color: c.textTertiary)),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _FavoritesSheet extends ConsumerWidget {
  const _FavoritesSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final ids = ref.watch(savedProvider.select((s) => s.favoriteExerciseIds));
    final exercises = [for (final id in ids) if (exerciseSeedMap.containsKey(id)) exerciseSeedMap[id]!];
    return VxSheet(
      title: 'Favourite exercises',
      subtitle: 'Keep the movements you love within easy reach when building workouts.',
      trailing: VxIconButton(icon: Icons.close_rounded, size: 40, iconSize: 19, onTap: () => Navigator.of(context).pop()),
      footer: exercises.isEmpty
          ? null
          : GlowButton(
              label: 'Build a workout with these',
              icon: Icons.add_rounded,
              onPressed: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                router.push('/workouts/create');
              },
            ),
      child: exercises.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(color: Vx.rose.withValues(alpha: c.isDark ? 0.12 : 0.16), shape: BoxShape.circle),
                    child: Icon(Icons.favorite_border_rounded, size: 34, color: accentInk(c, Vx.rose)),
                  ),
                  const SizedBox(height: 16),
                  Text('No favourites yet', style: context.t.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    'Open any workout, tap an exercise and hit the heart to save it here.',
                    textAlign: TextAlign.center,
                    style: context.t.bodySmall,
                  ),
                ],
              ),
            )
          : Column(
              children: [
                for (final ex in exercises)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Pressable(
                      scale: 0.98,
                      onTap: () {
                        final router = GoRouter.of(context);
                        Navigator.of(context).pop();
                        router.push('/exercises/${Uri.encodeComponent(ex.id)}');
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: c.surfaceHigh.withValues(alpha: c.isDark ? 0.45 : 0.7),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: c.stroke),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(width: 46, height: 46, child: VxImage(ex.image)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(ex.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 14)),
                                  const SizedBox(height: 3),
                                  Text(
                                    ex.muscles.map((m) => m.label).join(' · '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.t.bodySmall!.copyWith(fontSize: 11.3, color: c.textTertiary),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.smart_display_rounded, size: 18, color: c.textTertiary),
                            const SizedBox(width: 2),
                            VxIconButton(
                              icon: Icons.favorite_rounded,
                              tooltip: 'Remove from favourites',
                              size: 38,
                              iconSize: 18,
                              color: c.danger,
                              blur: 0,
                              onTap: () {
                                ref.read(savedProvider.notifier).toggleFavoriteExercise(ex.id);
                                showVxToast(context, '${ex.name} removed from favourites', icon: Icons.favorite_border_rounded);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
