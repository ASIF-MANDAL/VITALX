import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/gamification.dart';
import '../../core/widgets/activity_ring.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../core/widgets/vx_logo.dart';
import '../../data/models/achievement.dart';
import '../../state/actions.dart';
import '../../state/providers.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  int _filter = 0; // 0 = all, 1 = unlocked, 2 = locked

  void _claim(WeeklyChallengeStatus status) {
    if (!status.complete || status.claimed) return;
    final before = ref.read(levelProvider);
    ref.read(savedProvider.notifier).claimChallenge(status);
    final unlocked = syncAchievements(ref);
    final after = ref.read(levelProvider);
    if (after.level > before.level) {
      showVxToast(context, 'Level ${after.level} unlocked · ${status.def.title} claimed', icon: Icons.workspace_premium_rounded);
    } else if (unlocked.isNotEmpty) {
      showVxToast(context, '+${status.def.xp} XP · Achievement unlocked: ${unlocked.first.title}', icon: Icons.emoji_events_rounded);
    } else {
      showVxToast(context, '${status.def.title} claimed · +${status.def.xp} XP', icon: Icons.bolt_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final level = ref.watch(levelProvider);
    final challenges = ref.watch(challengeStatusesProvider);
    final statuses = ref.watch(achievementStatusesProvider);
    final stats = ref.watch(statsProvider);
    final saved = ref.watch(savedProvider);

    final unlockedCount = statuses.where((s) => s.unlocked).length;
    final lockedCount = statuses.length - unlockedCount;
    final claimable = challenges.where((s) => s.complete && !s.claimed).length;
    final visible = statuses.where((s) {
      if (_filter == 1) return s.unlocked;
      if (_filter == 2) return !s.unlocked;
      return true;
    }).toList()
      ..sort((a, b) {
        if (a.unlocked != b.unlocked) return a.unlocked ? -1 : 1;
        if (a.unlocked && b.unlocked) {
          return (b.unlockedAt ?? DateTime(2000)).compareTo(a.unlockedAt ?? DateTime(2000));
        }
        return a.def.tier.compareTo(b.def.tier);
      });

    final accent = tierColor(level.level >= 8 ? 3 : (level.level >= 4 ? 2 : 1));

    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              VxSubHeader(
                overline: 'Gamification',
                title: 'Achievements',
                onBack: () => context.canPop() ? context.pop() : context.go('/profile'),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 36 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    // ── Level hero ──
                    Reveal(
                      child: _LevelHero(level: level, accent: accent),
                    ),
                    const SizedBox(height: 22),

                    // ── Weekly challenges ──
                    SectionHeader(
                      title: 'Weekly challenges',
                      subtitle: 'Fresh targets every Monday · ${claimable > 0 ? '$claimable ready to claim' : '${stats.sessionsThisWeek} ${pluralize(stats.sessionsThisWeek, 'session')} logged this week'}',
                      trailing: claimable > 0
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: c.lime, borderRadius: BorderRadius.circular(100)),
                              child: Text(
                                '$claimable READY',
                                style: VxType.overline(c, size: 9, spacing: 1.1, color: Vx.ink),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < challenges.length; i++) ...[
                      Reveal(
                        index: i,
                        child: _ChallengeCard(
                          status: challenges[i],
                          onClaim: () => _claim(challenges[i]),
                        ),
                      ),
                      if (i != challenges.length - 1) const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 24),

                    // ── Achievements ──
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Achievement hall', style: context.t.titleLarge!.copyWith(fontSize: 18)),
                              const SizedBox(height: 3),
                              Text(
                                '$unlockedCount of ${statuses.length} unlocked${saved.sampleSeeded ? ' · includes sample progress' : ''}',
                                style: context.t.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 52,
                          height: 52,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              ActivityRing(
                                progress: statuses.isEmpty ? 0 : unlockedCount / statuses.length,
                                size: 52,
                                stroke: 5.5,
                                color: c.lime,
                                glow: false,
                                capDot: true,
                              ),
                              Text(
                                '${statuses.isEmpty ? 0 : ((unlockedCount / statuses.length) * 100).round()}%',
                                style: VxType.numeric(c, size: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _FilterBar(
                      selected: _filter,
                      onChanged: (v) => setState(() => _filter = v),
                      all: statuses.length,
                      unlocked: unlockedCount,
                      locked: lockedCount,
                    ),
                    const SizedBox(height: 14),
                    if (visible.isEmpty)
                      VxPanel(
                        padding: const EdgeInsets.fromLTRB(20, 26, 20, 26),
                        child: Column(
                          children: [
                            Icon(
                              _filter == 1 ? Icons.lock_open_rounded : Icons.emoji_events_outlined,
                              size: 34,
                              color: c.textTertiary,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _filter == 1 ? 'No achievements unlocked yet' : 'Every achievement unlocked',
                              textAlign: TextAlign.center,
                              style: context.t.titleMedium!.copyWith(color: c.textPrimary),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              _filter == 1
                                  ? 'Complete workouts, build streaks and log check-ins to start filling this hall.'
                                  : 'Outstanding work. Keep training to hold your form and claim weekly challenges.',
                              textAlign: TextAlign.center,
                              style: context.t.bodySmall,
                            ),
                          ],
                        ),
                      )
                    else
                      for (var i = 0; i < visible.length; i++) ...[
                        Reveal(
                          index: i % 6,
                          child: _AchievementCard(status: visible[i]),
                        ),
                        if (i != visible.length - 1) const SizedBox(height: 10),
                      ],
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 14, color: c.textTertiary),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'XP comes from completed sessions, unlocked achievements, weekly challenges and a welcome bonus. Sample history from setup also contributes, so progress is labelled accordingly.',
                            style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary, height: 1.45),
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
      ),
    );
  }
}

class _LevelHero extends StatelessWidget {
  const _LevelHero({required this.level, required this.accent});

  final LevelInfo level;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: c.isDark
              ? [const Color(0xFF1C2712), const Color(0xFF10141D), const Color(0xFF0D1118)]
              : [const Color(0xFFF1FFD8), const Color(0xFFFFFFFF), const Color(0xFFF7FBF0)],
        ),
        border: Border.all(color: accent.withValues(alpha: c.isDark ? 0.32 : 0.4)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: c.isDark ? 0.16 : 0.14),
            blurRadius: 34,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              right: -26,
              top: -36,
              child: Opacity(opacity: c.isDark ? 0.7 : 0.45, child: OrbitRings(size: 210, color: accent, spin: false)),
            ),
            Positioned.fill(child: DotGrid(spacing: 20)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                          color: c.isDark ? Colors.black.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: accent.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.workspace_premium_rounded, size: 14, color: accentInk(c, accent)),
                            const SizedBox(width: 6),
                            Text(
                              'LEVEL ${level.level} · ${level.title.toUpperCase()}',
                              style: VxType.overline(c, size: 9.5, spacing: 1.4, color: accentInk(c, accent)),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const VxWordmark(fontSize: 13, markSize: 20),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      ActivityRing(
                        progress: level.progress,
                        size: 108,
                        stroke: 10,
                        color: accent,
                        capDot: true,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${level.level}', style: VxType.numeric(c, size: 34)),
                            Text('LEVEL', style: VxType.overline(c, size: 8.5, spacing: 1.4, color: c.textTertiary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              level.title,
                              style: context.t.headlineMedium!.copyWith(fontSize: 26, letterSpacing: -0.8),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${formatNumber(level.totalXp)} total XP earned',
                              style: context.t.bodySmall!.copyWith(color: c.textSecondary),
                            ),
                            const SizedBox(height: 14),
                            VxProgressBar(
                              value: level.progress,
                              color: accent,
                              height: 8,
                              trackColor: c.isDark ? Colors.white.withValues(alpha: 0.09) : Colors.black.withValues(alpha: 0.07),
                              gradient: LinearGradient(colors: [accent.withValues(alpha: 0.6), accent]),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  '${formatNumber(level.xpIntoLevel)} / ${formatNumber(level.xpForLevel)} XP',
                                  style: context.t.bodySmall!.copyWith(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.textSecondary),
                                ),
                                const Spacer(),
                                Text(
                                  '${formatNumber(level.xpToNext)} XP to next',
                                  style: context.t.bodySmall!.copyWith(fontSize: 11.5, fontWeight: FontWeight.w700, color: accentInk(c, accent)),
                                ),
                              ],
                            ),
                          ],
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

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.status, required this.onClaim});

  final WeeklyChallengeStatus status;
  final VoidCallback onClaim;

  String get _progressLabel {
    final def = status.def;
    final current = formatNumber(status.current);
    final target = formatNumber(def.target);
    return switch (def.metric) {
      AchievementMetric.weeklyCalories => '$current / $target kcal est.',
      AchievementMetric.weeklyMinutes => '$current / $target min',
      AchievementMetric.workoutsThisWeek => '$current / $target workouts',
      AchievementMetric.strengthSessions => '$current / $target strength sessions',
      AchievementMetric.activeDaysThisWeek => '$current / $target active days',
      _ => '$current / $target',
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final def = status.def;
    final accent = accentInk(c, def.accent);
    final ready = status.complete && !status.claimed;
    final done = status.claimed;

    return VxPanel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      radius: 24,
      borderColor: ready ? def.accent.withValues(alpha: 0.5) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: def.accent.withValues(alpha: c.isDark ? 0.15 : 0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(def.icon, size: 22, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            def.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.t.titleMedium!.copyWith(color: c.textPrimary, fontSize: 15.5),
                          ),
                        ),
                        if (done) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.verified_rounded, size: 16, color: accent),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(def.description, style: context.t.bodySmall!.copyWith(fontSize: 11.8, color: c.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: c.isDark ? Colors.white.withValues(alpha: 0.06) : c.surfaceHigh,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: c.stroke),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt_rounded, size: 13, color: c.limeInk),
                    const SizedBox(width: 2),
                    Text(
                      '${def.xp} XP',
                      style: TextStyle(fontFamily: 'Sora', fontSize: 11, fontWeight: FontWeight.w700, color: c.textPrimary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: VxProgressBar(value: status.progress, color: def.accent, height: 7)),
              const SizedBox(width: 10),
              Text(
                '${(status.progress * 100).round()}%',
                style: VxType.numeric(c, size: 13, color: c.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  done ? 'Claimed · come back Monday for new challenges' : _progressLabel,
                  style: context.t.bodySmall!.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: done ? accentInk(c, c.lime) : (ready ? accentInk(c, c.amber) : c.textTertiary),
                  ),
                ),
              ),
              if (ready) ...[
                const SizedBox(width: 10),
                GlowButton(
                  label: 'Claim',
                  icon: Icons.redeem_rounded,
                  expanded: false,
                  height: 40,
                  radius: 14,
                  fontSize: 12.5,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  onPressed: onClaim,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.onChanged,
    required this.all,
    required this.unlocked,
    required this.locked,
  });

  final int selected;
  final ValueChanged<int> onChanged;
  final int all;
  final int unlocked;
  final int locked;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final items = [('All', all), ('Unlocked', unlocked), ('Locked', locked)];
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: c.surfaceHigh,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: c.stroke),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: Pressable(
                onTap: () => onChanged(i),
                scale: 0.96,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected == i ? c.lime : Colors.transparent,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        items[i].$1,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: selected == i ? Vx.ink : c.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${items[i].$2}',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected == i ? Vx.ink.withValues(alpha: 0.65) : c.textTertiary,
                        ),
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

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.status});

  final AchievementStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final def = status.def;
    final tier = tierColor(def.tier);
    final unlocked = status.unlocked;
    final accent = accentInk(c, tier);

    return VxPanel(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      radius: 22,
      shadow: unlocked,
      borderColor: unlocked ? tier.withValues(alpha: c.isDark ? 0.3 : 0.42) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: unlocked
                      ? tier.withValues(alpha: c.isDark ? 0.18 : 0.24)
                      : c.surfaceHigh,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: unlocked ? tier.withValues(alpha: 0.45) : c.stroke,
                  ),
                  boxShadow: unlocked
                      ? [BoxShadow(color: tier.withValues(alpha: c.isDark ? 0.26 : 0.2), blurRadius: 16, offset: const Offset(0, 5))]
                      : null,
                ),
                child: Icon(def.icon, size: 24, color: unlocked ? accent : c.textTertiary),
              ),
              if (unlocked)
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: tier,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.isDark ? const Color(0xFF111420) : Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.check_rounded, size: 11, color: Vx.ink),
                  ),
                )
              else
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: c.surfaceHigher,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.isDark ? const Color(0xFF111420) : Colors.white, width: 2),
                    ),
                    child: Icon(Icons.lock_rounded, size: 10, color: c.textTertiary),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        def.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.t.titleMedium!.copyWith(
                          color: unlocked ? c.textPrimary : c.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: (unlocked ? tier : c.surfaceHigher).withValues(alpha: unlocked ? (c.isDark ? 0.16 : 0.2) : 1),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        def.tierLabel.toUpperCase(),
                        style: VxType.overline(c, size: 8.5, spacing: 1.1, color: unlocked ? accent : c.textTertiary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  def.description,
                  style: context.t.bodySmall!.copyWith(fontSize: 12, color: unlocked ? c.textSecondary : c.textTertiary, height: 1.4),
                ),
                const SizedBox(height: 10),
                if (unlocked)
                  Row(
                    children: [
                      Icon(Icons.verified_rounded, size: 14, color: accent),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          status.unlockedAt == null
                              ? 'Unlocked'
                              : 'Unlocked ${formatMonthDay(status.unlockedAt!)} · ${formatNumber(status.current)} / ${formatNumber(def.threshold)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.t.bodySmall!.copyWith(fontSize: 11.3, fontWeight: FontWeight.w700, color: accent),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '+${def.xp} XP',
                        style: TextStyle(fontFamily: 'Sora', fontSize: 12, fontWeight: FontWeight.w700, color: accent),
                      ),
                    ],
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: VxProgressBar(value: status.progress, color: tier, height: 6),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${formatNumber(status.current)} / ${formatNumber(def.threshold)}',
                        style: context.t.bodySmall!.copyWith(fontSize: 11.3, fontWeight: FontWeight.w800, color: c.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${formatNumber(status.remaining)} to go',
                          style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary),
                        ),
                      ),
                      Text(
                        'Reward +${def.xp} XP',
                        style: TextStyle(fontFamily: 'Manrope', fontSize: 11, fontWeight: FontWeight.w700, color: c.textTertiary),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
