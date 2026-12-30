import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../core/widgets/vx_logo.dart';
import '../../data/models/achievement.dart';
import '../../state/actions.dart';
import '../../state/monetization_providers.dart';
import '../../state/providers.dart';
import '../home/home_sheets.dart' show EstimateNote;

class WorkoutCompleteScreen extends ConsumerStatefulWidget {
  const WorkoutCompleteScreen({super.key, required this.workoutId, this.completion});

  final String workoutId;
  final SessionCompletion? completion;

  @override
  ConsumerState<WorkoutCompleteScreen> createState() => _WorkoutCompleteScreenState();
}

class _WorkoutCompleteScreenState extends ConsumerState<WorkoutCompleteScreen> {
  bool _leaving = false;
  bool _preloadStarted = false;

  @override
  void initState() {
    super.initState();
    if (widget.completion != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _preloadInterstitialIfEligible());
    }
  }

  /// Warms up at most one interstitial while the user reads their results, so
  /// leaving the screen is never blocked by a network fetch.
  void _preloadInterstitialIfEligible() {
    if (!mounted || _preloadStarted) return;
    final now = DateTime.now();
    if (!ref.read(adsUiProvider).ready) return;
    if (!ref.read(monetizationProvider.notifier).canShowInterstitialAt(now)) return;
    _preloadStarted = true;
    unawaited(ref.read(adsServiceProvider).preloadInterstitial());
  }

  /// Leaves the completion screen. At most one capped interstitial may run
  /// here — never on cold start, during onboarding or inside an active workout.
  Future<void> _goHome() async {
    if (_leaving) return;
    _leaving = true;
    try {
      if (widget.completion != null) {
        final now = DateTime.now();
        final adsUi = ref.read(adsUiProvider);
        final monetization = ref.read(monetizationProvider.notifier);
        if (adsUi.ready && monetization.canShowInterstitialAt(now)) {
          final shown = await ref.read(adsServiceProvider).showInterstitial();
          if (shown) monetization.markInterstitialShown(DateTime.now());
        }
      }
    } catch (_) {
      // An ad failure must never trap the user on the results screen.
    } finally {
      _leaving = false;
      if (mounted) context.go('/');
    }
  }

  Future<void> _shareWorkout(SessionCompletion completion) async {
    final profile = ref.read(profileProvider);
    final result = completion.result;
    final text = buildWorkoutShareText(
      workoutTitle: result.workout.title,
      finishedAll: result.finishedAll,
      durationSeconds: completion.session.durationSeconds,
      setsCompleted: result.setsCompleted,
      totalSets: result.totalSets,
      xpEarned: result.xpEarned,
      caloriesEstimate: completion.session.caloriesEstimate,
      includeStats: profile.shareStats,
      privateProfile: profile.privateProfile,
      displayName: firstNameOf(profile.name),
    );
    await sharePlainText(context, text, subject: 'VITALX workout');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final completion = widget.completion;
    final profile = ref.watch(profileProvider);

    if (completion == null) {
      return Scaffold(
        backgroundColor: c.bg,
        body: VxBackground(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const VxMark(size: 56),
                    const SizedBox(height: 18),
                    Text('Nothing to show here yet', style: context.t.headlineMedium, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                      'Finish a workout and your results will appear on this screen.',
                      style: context.t.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    GlowButton(label: 'Back to Home', icon: Icons.home_rounded, expanded: false, onPressed: _goHome),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final result = completion.result;
    final session = completion.session;
    final level = completion.levelAfter;
    final leveledUp = level.level > completion.levelBefore.level;
    final first = firstNameOf(profile.name);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome();
      },
      child: Scaffold(
        backgroundColor: c.bg,
        body: VxBackground(
          limeOpacity: c.isDark ? 0.20 : 0.30,
          cyanOpacity: c.isDark ? 0.08 : 0.14,
          child: Stack(
            children: [
              // Celebration burst behind the header.
              Positioned(
                top: -40,
                left: 0,
                right: 0,
                height: 380,
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _BurstPainter(
                      colors: [c.lime, c.cyan, c.amber, c.violet, Vx.limeBright],
                      origin: const Alignment(0, 0.42),
                    ),
                  ),
                ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.85, 0.85), end: const Offset(1, 1), duration: 900.ms, curve: Curves.easeOutCubic),
              ),
              SafeArea(
                child: ListView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: VxIconButton(icon: Icons.close_rounded, tooltip: 'Close', onTap: _goHome),
                    ),
                    const SizedBox(height: 4),
                    // Trophy / ring emblem.
                    Center(
                      child: SizedBox(
                        width: 184,
                        height: 184,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            ActivityRing(
                              progress: 1,
                              size: 184,
                              stroke: 7,
                              color: c.lime,
                              capDot: true,
                              duration: const Duration(milliseconds: 1300),
                            ),
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: VxGradients.lime,
                                boxShadow: [BoxShadow(color: Vx.lime.withValues(alpha: 0.45), blurRadius: 44, spreadRadius: 2)],
                              ),
                              child: Icon(
                                result.finishedAll ? Icons.emoji_events_rounded : Icons.flag_rounded,
                                size: 56,
                                color: Vx.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                        .animate()
                        .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1), duration: 700.ms, curve: Curves.elasticOut)
                        .fadeIn(duration: 300.ms),
                    const SizedBox(height: 20),
                    Text(
                      (result.finishedAll ? 'SESSION COMPLETE' : 'PARTIAL SESSION SAVED').toUpperCase(),
                      textAlign: TextAlign.center,
                      style: VxType.overline(c, size: 10.5, spacing: 2.2, color: c.limeInk),
                    ).animate().fadeIn(delay: 180.ms, duration: 450.ms),
                    const SizedBox(height: 10),
                    Text(
                      result.finishedAll ? 'Outstanding work, $first.' : 'Progress is progress, $first.',
                      textAlign: TextAlign.center,
                      style: context.t.headlineLarge!.copyWith(fontSize: 29, height: 1.1),
                    ).animate().fadeIn(delay: 240.ms, duration: 500.ms).slideY(begin: 0.12, end: 0, curve: Curves.easeOutCubic),
                    const SizedBox(height: 8),
                    Text(
                      result.finishedAll
                          ? 'You completed ${result.workout.title}. Every rep just moved you forward.'
                          : 'You banked ${result.setsCompleted} of ${result.totalSets} sets from ${result.workout.title}. Pick it back up whenever you are ready.',
                      textAlign: TextAlign.center,
                      style: context.t.bodyMedium,
                    ).animate().fadeIn(delay: 300.ms, duration: 500.ms),
                    const SizedBox(height: 20),

                    // XP chip.
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: c.lime.withValues(alpha: c.isDark ? 0.14 : 0.22),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: c.lime.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bolt_rounded, size: 18, color: c.limeInk),
                            const SizedBox(width: 6),
                            Text('+${result.xpEarned} XP EARNED', style: VxType.overline(c, size: 11, spacing: 1.3, color: c.limeInk)),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 380.ms, duration: 500.ms).scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), curve: Curves.easeOutBack),

                    // Level up banner.
                    if (leveledUp) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [c.lime.withValues(alpha: c.isDark ? 0.22 : 0.32), c.cyan.withValues(alpha: c.isDark ? 0.10 : 0.16)]),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: c.lime.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(color: c.lime, borderRadius: BorderRadius.circular(15)),
                              child: const Icon(Icons.trending_up_rounded, color: Vx.ink, size: 25),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('LEVEL UP', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: c.limeInk)),
                                  const SizedBox(height: 3),
                                  Text('Level ${level.level} · ${level.title}', style: context.t.titleLarge!.copyWith(fontSize: 17)),
                                ],
                              ),
                            ),
                            const VxMark(size: 30),
                          ],
                        ),
                      ).animate().fadeIn(delay: 420.ms, duration: 500.ms).shimmer(delay: 900.ms, duration: 1100.ms, color: Colors.white.withValues(alpha: 0.35)),
                    ],

                    const SizedBox(height: 22),

                    // Stats grid.
                    Reveal(
                      index: 2,
                      child: Row(
                        children: [
                          Expanded(child: _CompleteStat(icon: Icons.schedule_rounded, value: formatClock(session.durationSeconds), label: 'Time trained', color: c.lime)),
                          const SizedBox(width: 12),
                          Expanded(child: _CompleteStat(icon: Icons.local_fire_department_rounded, value: '${session.caloriesEstimate}', label: 'kcal · estimated', color: Vx.ember)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Reveal(
                      index: 3,
                      child: Row(
                        children: [
                          Expanded(
                            child: _CompleteStat(
                              icon: Icons.check_circle_rounded,
                              value: '${result.setsCompleted}/${result.totalSets}',
                              label: 'Sets completed',
                              color: Vx.cyan,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _CompleteStat(
                              icon: Icons.fitness_center_rounded,
                              value: '${result.exercisesCompleted}/${result.exercisesTotal}',
                              label: 'Exercises done',
                              color: Vx.violet,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Level progress.
                    Reveal(
                      index: 4,
                      child: VxPanel(
                        padding: const EdgeInsets.all(18),
                        radius: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                  decoration: BoxDecoration(color: c.lime, borderRadius: BorderRadius.circular(8)),
                                  child: Text(
                                    'LEVEL ${level.level}',
                                    style: const TextStyle(fontFamily: 'Manrope', fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: Vx.ink),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(level.title.toUpperCase(), style: VxType.overline(c, size: 10, spacing: 1.3, color: c.limeInk)),
                                const Spacer(),
                                Text('${formatNumber(level.xpIntoLevel)} / ${formatNumber(level.xpForLevel)} XP', style: context.t.bodySmall!.copyWith(fontWeight: FontWeight.w700)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            VxProgressBar(value: level.progress, color: c.lime, height: 8, gradient: VxGradients.limeButton),
                            const SizedBox(height: 8),
                            Text('${formatNumber(level.xpToNext)} XP to Level ${level.level + 1}', style: context.t.bodySmall!.copyWith(color: c.textTertiary)),
                          ],
                        ),
                      ),
                    ),

                    // New achievements.
                    if (completion.newlyUnlocked.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Container(width: 14, height: 2, color: c.amber),
                          const SizedBox(width: 8),
                          Text('NEW ACHIEVEMENTS', style: VxType.overline(c, size: 10, spacing: 1.5, color: accentInk(c, c.amber))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < completion.newlyUnlocked.length; i++) ...[
                        Reveal(
                          index: 5 + i,
                          child: _UnlockedAchievementCard(def: completion.newlyUnlocked[i]),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],

                    const SizedBox(height: 16),
                    EstimateNote(
                      text: 'Estimated burn: ${result.caloriesEstimate} kcal is a model-based estimate from this session\'s intensity, duration and sets completed — not a sensor measurement.',
                    ),
                    const SizedBox(height: 24),

                    // Actions.
                    GlowButton(label: 'Back to Home', icon: Icons.home_rounded, onPressed: _goHome),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: GlowButton(
                            label: 'Share',
                            icon: Icons.ios_share_rounded,
                            variant: GlowButtonVariant.dark,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            onPressed: () => _shareWorkout(completion),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GlowButton(
                            label: 'Train Again',
                            icon: Icons.replay_rounded,
                            variant: GlowButtonVariant.dark,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            onPressed: () => launchWorkout(ref, context, result.workout),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: Text(
                        'Saved to your training history',
                        style: context.t.bodySmall!.copyWith(color: c.textTertiary, fontSize: 11.5),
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
}

class _CompleteStat extends StatelessWidget {
  const _CompleteStat({required this.icon, required this.value, required this.label, required this.color});

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return VxPanel(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 14),
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: color.withValues(alpha: c.isDark ? 0.15 : 0.2), borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, size: 19, color: accentInk(c, color)),
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: VxType.numeric(c, size: 26)),
          ),
          const SizedBox(height: 4),
          Text(label, style: context.t.bodySmall!.copyWith(fontSize: 11.5)),
        ],
      ),
    );
  }
}

class _UnlockedAchievementCard extends StatelessWidget {
  const _UnlockedAchievementCard({required this.def});

  final AchievementDef def;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final accent = tierColor(def.tier);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: c.isDark
              ? [accent.withValues(alpha: 0.15), const Color(0xFF141824)]
              : [accent.withValues(alpha: 0.22), Colors.white],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(gradient: VxGradients.lime, borderRadius: BorderRadius.circular(17)),
            child: Icon(def.icon, color: Vx.ink, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(def.title, style: context.t.titleLarge!.copyWith(fontSize: 16.5)),
                const SizedBox(height: 3),
                Text(def.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.t.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              Icon(Icons.bolt_rounded, size: 16, color: accentInk(c, accent)),
              Text('+${def.xp}', style: VxType.numeric(c, size: 15, color: accentInk(c, accent))),
            ],
          ),
        ],
      ),
    );
  }
}

/// Deterministic radial confetti burst drawn behind the completion header.
class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.colors, required this.origin});

  final List<Color> colors;
  final Alignment origin;

  @override
  void paint(Canvas canvas, Size size) {
    final center = origin.alongSize(size);
    final rnd = math.Random(7);
    for (var i = 0; i < 46; i++) {
      final angle = (i / 46) * math.pi * 2 + rnd.nextDouble() * 0.25;
      final distance = 70 + rnd.nextDouble() * (size.height * 0.42);
      final pos = center + Offset(math.cos(angle) * distance, math.sin(angle) * distance * 0.92);
      final radius = 1.6 + rnd.nextDouble() * 3.2;
      final color = colors[i % colors.length];
      final isRing = i % 4 == 0;
      final paint = Paint()
        ..color = color.withValues(alpha: 0.22 + rnd.nextDouble() * 0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, isRing ? 0.6 : 0.2);
      if (isRing) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6;
        canvas.drawCircle(pos, radius + 1.6, paint);
      } else {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(angle);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: radius * 2.6, height: radius * 1.1), const Radius.circular(2)),
          paint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) => oldDelegate.colors != colors;
}
