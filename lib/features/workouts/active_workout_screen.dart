import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/activity_ring.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/prop_3d.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../core/widgets/vx_image.dart';
import '../../data/demo/exercise_demos.dart';
import '../../state/actions.dart';
import '../../state/active_workout_provider.dart';
import '../../state/providers.dart';
import '../exercise_demo/voice_service.dart';
import '../exercise_demo/widgets/trainer_stage.dart';

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  const ActiveWorkoutScreen({super.key, required this.workoutId});

  final String workoutId;

  @override
  ConsumerState<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  bool _finishing = false;
  bool _exitSheetOpen = false;
  int _replayToken = 0;
  VoiceService? _voice;

  @override
  void initState() {
    super.initState();
    _voice = ref.read(voiceServiceProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureStarted());
  }

  @override
  void dispose() {
    _voice?.stop();
    super.dispose();
  }

  /// Speaks short, non-intrusive coaching prompts on phase changes when the
  /// user has coach voice enabled for workouts. Never blocks the timer.
  void _onWorkoutStateChanged(ActiveWorkoutState? prev, ActiveWorkoutState? next) {
    if (!mounted || next == null) return;
    if (next.completed) {
      _voice?.stop();
      return;
    }
    if (next.isPaused) {
      if (prev == null || !prev.isPaused) _voice?.stop();
      return;
    }
    if (prev != null && prev.isPaused) return;

    final prefs = ref.read(demoPrefsProvider);
    if (!prefs.voiceEnabled || !prefs.voiceInWorkout) return;

    final exercise = next.currentExercise;
    final demo = demoForExercise(exercise.id);
    final exerciseChanged = prev == null ||
        prev.exerciseIndex != next.exerciseIndex ||
        prev.workout.id != next.workout.id ||
        prev.phase != next.phase;
    if (!exerciseChanged) return;

    String? line;
    if (next.phase == WorkoutPhase.rest) {
      final secs = next.restRemaining;
      if (prev != null && prev.phase == WorkoutPhase.exercise && prev.exerciseIndex != next.exerciseIndex) {
        line = 'Rest for $secs seconds. Up next: ${demo?.title ?? exercise.name}.';
      } else if (prev == null || prev.phase != WorkoutPhase.rest) {
        line = 'Set complete. Rest for $secs seconds.';
      }
    } else if (prev != null && prev.phase == WorkoutPhase.rest && prev.exerciseIndex == next.exerciseIndex) {
      line = 'Rest complete. Set ${next.currentSetNumber} of ${next.current.sets}. ${demo?.coachCues.first ?? exercise.tip}';
    } else if (prev == null || prev.exerciseIndex != next.exerciseIndex || prev.workout.id != next.workout.id) {
      line = demo?.voiceIntro ?? '${exercise.name}. ${exercise.tip}';
    }
    if (line == null || line.isEmpty) return;
    _voice?.speak(line, rate: prefs.voicePace.rate);
  }

  void _replayTrainer() {
    HapticFeedback.selectionClick();
    setState(() => _replayToken++);
  }

  void _openDemo(ActiveWorkoutState state) {
    final exercise = state.currentExercise;
    // Pause the session while the athlete studies the full demonstration or
    // exercise guide so the timer and coach voice stay quiet.
    if (!state.isPaused) ref.read(activeWorkoutProvider.notifier).togglePause();
    context.push('/exercises/${Uri.encodeComponent(exercise.id)}');
  }

  void _ensureStarted() {
    if (!mounted) return;
    final workout = ref.read(workoutByIdProvider(widget.workoutId));
    if (workout == null) return;
    final active = ref.read(activeWorkoutProvider);
    if (active == null || active.workout.id != workout.id || active.completed) {
      ref.read(activeWorkoutProvider.notifier).start(workout);
    }
  }

  void _completeAndExit() {
    if (_finishing || !mounted) return;
    _finishing = true;
    final result = ref.read(activeWorkoutProvider.notifier).finish();
    if (result == null) {
      _finishing = false;
      return;
    }
    final completion = commitSession(ref, result);
    ref.read(activeWorkoutProvider.notifier).cancel();
    HapticFeedback.mediumImpact();
    context.pushReplacement('/workouts/${widget.workoutId}/complete', extra: completion);
  }

  void _discard() {
    ref.read(activeWorkoutProvider.notifier).cancel();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/workouts/${widget.workoutId}');
    }
  }

  Future<void> _showExitSheet(ActiveWorkoutState state) async {
    if (_exitSheetOpen || _finishing) return;
    _exitSheetOpen = true;
    final setsDone = state.completedSetsTotal;
    final elapsed = state.elapsedSeconds;
    await showVxSheet<void>(context, (sheetCtx) {
      final c = sheetCtx.c;
      return VxSheet(
        title: setsDone > 0 ? 'End this session?' : 'Leave this session?',
        subtitle: setsDone > 0
            ? 'You have completed $setsDone of ${state.totalSets} sets in ${formatClock(elapsed)}. Save your progress or keep going.'
            : 'No sets logged yet. Your timer is still running.',
        trailing: VxIconButton(icon: Icons.close_rounded, size: 40, iconSize: 19, onTap: () => Navigator.of(sheetCtx).pop()),
        child: Column(
          children: [
            if (setsDone > 0) ...[
              GlowButton(
                label: 'Finish & Save',
                icon: Icons.flag_rounded,
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  _completeAndExit();
                },
              ),
              const SizedBox(height: 10),
            ],
            GlowButton(
              label: 'Keep Training',
              icon: Icons.play_arrow_rounded,
              variant: GlowButtonVariant.dark,
              onPressed: () => Navigator.of(sheetCtx).pop(),
            ),
            const SizedBox(height: 10),
            GlowButton(
              label: 'Discard Session',
              icon: Icons.delete_outline_rounded,
              variant: GlowButtonVariant.danger,
              onPressed: () {
                Navigator.of(sheetCtx).pop();
                _discard();
              },
            ),
            const SizedBox(height: 12),
            Text(
              setsDone > 0
                  ? 'Finishing early saves a partial session with estimated calories based on the sets and time you completed.'
                  : 'Nothing will be recorded if you discard.',
              style: sheetCtx.t.bodySmall!.copyWith(color: c.textTertiary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    });
    _exitSheetOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ActiveWorkoutState?>(activeWorkoutProvider, _onWorkoutStateChanged);
    final workout = ref.watch(workoutByIdProvider(widget.workoutId));
    if (workout == null) {
      return _ActiveMessage(
        title: 'Workout unavailable',
        message: 'We could not find this workout in your library.',
        onBack: () => context.canPop() ? context.pop() : context.go('/workouts'),
      );
    }
    final state = ref.watch(activeWorkoutProvider);
    if (state == null || state.workout.id != workout.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ensureStarted());
      return const _ActiveLoading();
    }
    if (state.completed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _completeAndExit());
      return const _ActiveLoading();
    }

    final c = context.c;
    final notifier = ref.read(activeWorkoutProvider.notifier);
    final accent = categoryColor(c, state.workout.category);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showExitSheet(state);
      },
      child: Scaffold(
        backgroundColor: c.bg,
        body: VxBackground(
          ambient: false,
          child: Stack(
            children: [
              // Ambient accent glow.
              Positioned(
                top: -160,
                right: -120,
                child: IgnorePointer(
                  child: Container(
                    width: 420,
                    height: 420,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accent.withValues(alpha: c.isDark ? 0.16 : 0.20),
                          accent.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    _TopBar(
                      title: state.workout.title,
                      elapsedSeconds: state.elapsedSeconds,
                      onClose: () => _showExitSheet(state),
                      progress: state.progress,
                      setsDone: state.completedSetsTotal,
                      totalSets: state.totalSets,
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: state.isRest
                            ? _RestView(
                                key: ValueKey('rest-${state.exerciseIndex}'),
                                state: state,
                                onAddTime: () => notifier.addRestSeconds(15),
                                onSkip: notifier.skipRest,
                              )
                            : _ExerciseView(
                                key: ValueKey('exercise-${state.exerciseIndex}'),
                                state: state,
                                replayToken: _replayToken,
                                onReplay: _replayTrainer,
                                onPause: () {
                                  HapticFeedback.selectionClick();
                                  notifier.togglePause();
                                },
                                onOpenDemo: () => _openDemo(state),
                              ),
                      ),
                    ),
                    _BottomBar(
                      state: state,
                      onPrevious: notifier.previous,
                      onCompleteSet: () {
                        HapticFeedback.mediumImpact();
                        notifier.completeSet();
                      },
                      onSkipExercise: () {
                        HapticFeedback.lightImpact();
                        notifier.skipExercise();
                      },
                      onSkipRest: notifier.skipRest,
                      onAddRest: () => notifier.addRestSeconds(15),
                    ),
                  ],
                ),
              ),
              if (state.isPaused)
                Positioned.fill(
                  child: _PauseOverlay(
                    onResume: notifier.togglePause,
                    onEnd: () => _showExitSheet(state),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Top bar ─────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.elapsedSeconds,
    required this.onClose,
    required this.progress,
    required this.setsDone,
    required this.totalSets,
  });

  final String title;
  final int elapsedSeconds;
  final VoidCallback onClose;
  final double progress;
  final int setsDone;
  final int totalSets;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Column(
        children: [
          Row(
            children: [
              VxIconButton(icon: Icons.close_rounded, tooltip: 'End session', onTap: onClose),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      title.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VxType.overline(c, size: 10, spacing: 1.4, color: c.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.timer_outlined, size: 16, color: c.limeInk),
                        const SizedBox(width: 6),
                        Text(formatClock(elapsedSeconds), style: VxType.numeric(c, size: 21, spacing: 0.4)),
                      ],
                    ),
                  ],
                ),
              ),
              VxIconButton(icon: Icons.more_horiz_rounded, tooltip: 'Session options', onTap: onClose),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text('SETS $setsDone/$totalSets', style: VxType.overline(c, size: 9.5, spacing: 1.3, color: c.textTertiary)),
              const Spacer(),
              Text('${(progress * 100).round()}%', style: VxType.numeric(c, size: 13, color: c.limeInk)),
            ],
          ),
          const SizedBox(height: 8),
          VxProgressBar(value: progress, color: c.lime, height: 6, gradient: VxGradients.limeButton),
        ],
      ),
    );
  }
}

// ───────────────────────────── Exercise phase ─────────────────────────────

class _ExerciseView extends ConsumerWidget {
  const _ExerciseView({
    super.key,
    required this.state,
    required this.replayToken,
    required this.onReplay,
    required this.onPause,
    required this.onOpenDemo,
  });

  final ActiveWorkoutState state;
  final int replayToken;
  final VoidCallback onReplay;
  final VoidCallback onPause;
  final VoidCallback onOpenDemo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final exercise = state.currentExercise;
    final prescription = state.current;
    final accent = categoryColor(c, state.workout.category);
    final done = state.completedSets[state.exerciseIndex];
    final next = state.nextExercise;
    final nextPrescription = state.nextPrescription;
    final demo = demoForExercise(exercise.id);
    final prefs = ref.watch(demoPrefsProvider);

    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        // Hero: live trainer for coached exercises, photo fallback otherwise.
        ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: SizedBox(
            height: demo == null ? 236 : 286,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (demo != null)
                  TrainerStage(
                    demo: demo,
                    camera: prefs.cameraFor(demo),
                    playing: !state.isPaused,
                    speed: prefs.animationSpeed,
                    replayToken: replayToken,
                    showLoadingBadge: true,
                  )
                else
                  VxImage(exercise.image),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: demo == null
                            ? [Colors.black.withValues(alpha: 0.42), Colors.transparent, Colors.black.withValues(alpha: 0.88)]
                            : [Colors.black.withValues(alpha: 0.5), Colors.transparent, Colors.black.withValues(alpha: 0.92)],
                        stops: const [0.0, 0.42, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  top: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                    ),
                    child: Text(
                      'EXERCISE ${state.exerciseIndex + 1} OF ${state.workout.exerciseCount}',
                      style: const TextStyle(fontFamily: 'Manrope', fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Colors.white),
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (demo != null) ...[
                        _HeroAction(
                          icon: Icons.replay_rounded,
                          tooltip: 'Replay demonstration',
                          onTap: onReplay,
                        ),
                        const SizedBox(width: 6),
                        _HeroAction(
                          icon: Icons.pause_rounded,
                          tooltip: 'Pause session',
                          onTap: onPause,
                        ),
                        const SizedBox(width: 6),
                      ],
                      _HeroAction(
                        icon: demo != null ? Icons.open_in_full_rounded : Icons.menu_book_rounded,
                        tooltip: demo != null ? 'Open full guided demo' : 'Open exercise guide',
                        onTap: onOpenDemo,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 16,
                  child: IgnorePointer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SET ${state.currentSetNumber} OF ${prescription.sets}',
                          style: const TextStyle(fontFamily: 'Manrope', fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.4, color: Vx.lime),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          exercise.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 26,
                            height: 1.08,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          exercise.muscles.map((m) => m.label).join(' · '),
                          style: TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.72)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Set tracker + target stats.
        VxPanel(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          radius: 26,
          child: Column(
            children: [
              Row(
                children: [
                  for (var i = 0; i < prescription.sets; i++) ...[
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        height: 8,
                        decoration: BoxDecoration(
                          color: i < done ? c.lime : (i == done ? c.lime.withValues(alpha: 0.35) : c.surfaceHigher),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: i < done ? [BoxShadow(color: Vx.lime.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: -2)] : null,
                        ),
                      ),
                    ),
                    if (i != prescription.sets - 1) const SizedBox(width: 6),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _TargetStat(
                      label: 'TARGET REPS',
                      value: prescription.reps,
                      icon: Icons.repeat_rounded,
                      color: c.lime,
                    ),
                  ),
                  Container(width: 1, height: 46, color: c.stroke),
                  Expanded(
                    child: _TargetStat(
                      label: 'REST AFTER SET',
                      value: '${prescription.restSeconds}s',
                      icon: Icons.timer_outlined,
                      color: c.cyan,
                    ),
                  ),
                  Container(width: 1, height: 46, color: c.stroke),
                  Expanded(
                    child: _TargetStat(
                      label: 'EST. BURN',
                      value: '${((state.workout.estCalories / state.workout.totalSets) * state.completedSetsTotal).round()}',
                      icon: Icons.local_fire_department_rounded,
                      color: Vx.ember,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Form cue.
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: c.isDark ? 0.08 : 0.12),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent.withValues(alpha: 0.22)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: accent.withValues(alpha: c.isDark ? 0.18 : 0.24), borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.tips_and_updates_rounded, size: 18, color: accentInk(c, accent)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FORM CUE', style: VxType.overline(c, size: 9, spacing: 1.3, color: accentInk(c, accent))),
                    const SizedBox(height: 4),
                    Text(exercise.tip, style: context.t.bodySmall!.copyWith(color: c.textPrimary, height: 1.45, fontSize: 12.5)),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Next up.
        if (next != null && nextPrescription != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: c.stroke),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: SizedBox(width: 52, height: 52, child: VxImage(next.image)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('UP NEXT', style: VxType.overline(c, size: 8.5, spacing: 1.3, color: c.textTertiary)),
                      const SizedBox(height: 3),
                      Text(next.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleMedium!.copyWith(fontSize: 14)),
                      const SizedBox(height: 2),
                      Text('${nextPrescription.sets} sets × ${nextPrescription.reps}', style: context.t.bodySmall!.copyWith(fontSize: 11.5)),
                    ],
                  ),
                ),
                const VxProp(type: VxPropType.dumbbell, size: 40, accent: Vx.lime),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _HeroAction extends StatelessWidget {
  const _HeroAction({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Pressable(
          onTap: onTap,
          scale: 0.9,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.5),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, size: 17, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _TargetStat extends StatelessWidget {
  const _TargetStat({required this.label, required this.value, required this.icon, required this.color});

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 12, color: accentInk(c, color)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VxType.overline(c, size: 8, spacing: 1.0, color: c.textTertiary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: VxType.numeric(c, size: 21)),
        ),
      ],
    );
  }
}

// ───────────────────────────── Rest phase ─────────────────────────────

class _RestView extends ConsumerWidget {
  const _RestView({super.key, required this.state, required this.onAddTime, required this.onSkip});

  final ActiveWorkoutState state;
  final VoidCallback onAddTime;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final progress = state.restTotal <= 0 ? 0.0 : state.restRemaining / state.restTotal;
    final upNext = state.nextExercise;
    final upNextPrescription = state.nextPrescription;
    final finished = state.currentExercise;
    final nextDemo = upNext == null ? null : demoForExercise(upNext.id);
    final prefs = ref.watch(demoPrefsProvider);

    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Vx.cyan.withValues(alpha: c.isDark ? 0.13 : 0.18), borderRadius: BorderRadius.circular(100)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.self_improvement_rounded, size: 14, color: accentInk(c, Vx.cyan)),
                const SizedBox(width: 6),
                Text(
                  'RECOVER · BREATHE · RESET',
                  style: VxType.overline(c, size: 9, spacing: 1.3, color: accentInk(c, Vx.cyan)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 26),
        Center(
          child: ActivityRing(
            progress: progress,
            size: 232,
            stroke: 14,
            color: c.cyan,
            glow: true,
            capDot: true,
            duration: const Duration(milliseconds: 450),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('REST', style: VxType.overline(c, size: 10, spacing: 2.2, color: c.textTertiary)),
                const SizedBox(height: 4),
                Text(formatClock(state.restRemaining), style: VxType.numeric(c, size: 52, spacing: -1.5)),
                const SizedBox(height: 4),
                Text('of ${state.restTotal}s', style: context.t.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Set complete',
          textAlign: TextAlign.center,
          style: context.t.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          finished.name,
          textAlign: TextAlign.center,
          style: context.t.bodyMedium,
        ),
        const SizedBox(height: 22),
        if (upNext != null && upNextPrescription != null)
          VxPanel(
            padding: const EdgeInsets.all(12),
            radius: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (nextDemo != null) ...[
                  SizedBox(
                    height: 214,
                    child: TrainerStage(
                      demo: nextDemo,
                      camera: prefs.cameraFor(nextDemo),
                      playing: !state.isPaused,
                      speed: prefs.animationSpeed,
                      stageBackground: true,
                      showLoadingBadge: true,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('UP NEXT · EXERCISE ${state.exerciseIndex + 2} OF ${state.workout.exerciseCount}', style: VxType.overline(c, size: 8.5, spacing: 1.2, color: c.limeInk)),
                        const SizedBox(height: 4),
                        Text(upNext.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleLarge!.copyWith(fontSize: 16.5)),
                        const SizedBox(height: 3),
                        Text('${upNextPrescription.sets} sets × ${upNextPrescription.reps} · ${upNextPrescription.restSeconds}s rest', style: context.t.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                ] else
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: SizedBox(width: 64, height: 64, child: VxImage(upNext.image)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('UP NEXT · EXERCISE ${state.exerciseIndex + 2} OF ${state.workout.exerciseCount}', style: VxType.overline(c, size: 8.5, spacing: 1.2, color: c.limeInk)),
                            const SizedBox(height: 4),
                            Text(upNext.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleLarge!.copyWith(fontSize: 16.5)),
                            const SizedBox(height: 3),
                            Text('${upNextPrescription.sets} sets × ${upNextPrescription.reps} · ${upNextPrescription.restSeconds}s rest', style: context.t.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          )
        else
          VxPanel(
            padding: const EdgeInsets.all(16),
            radius: 24,
            child: Row(
              children: [
                const VxProp(type: VxPropType.orb, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Final set coming up', style: context.t.titleMedium),
                      const SizedBox(height: 3),
                      Text('Finish strong — the session is nearly in the books.', style: context.t.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Pressable(
              onTap: onAddTime,
              scale: 0.95,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: BorderRadius.circular(100), border: Border.all(color: c.stroke)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: 16, color: c.textSecondary),
                    const SizedBox(width: 4),
                    Text('15 seconds', style: context.t.titleSmall!.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ───────────────────────────── Bottom controls ─────────────────────────────

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.state,
    required this.onPrevious,
    required this.onCompleteSet,
    required this.onSkipExercise,
    required this.onSkipRest,
    required this.onAddRest,
  });

  final ActiveWorkoutState state;
  final VoidCallback onPrevious;
  final VoidCallback onCompleteSet;
  final VoidCallback onSkipExercise;
  final VoidCallback onSkipRest;
  final VoidCallback onAddRest;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final canGoBack = state.completedSetsTotal > 0;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 14 + MediaQuery.paddingOf(context).bottom),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.bg.withValues(alpha: 0), c.bg.withValues(alpha: 0.96)],
        ),
      ),
      child: state.isRest
          ? Row(
              children: [
                Expanded(
                  child: GlowButton(
                    label: 'Skip Rest',
                    icon: Icons.fast_forward_rounded,
                    height: 58,
                    onPressed: onSkipRest,
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _SquareControl(
                      icon: Icons.skip_previous_rounded,
                      label: 'Previous set',
                      onTap: canGoBack ? onPrevious : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GlowButton(
                        label: 'Complete Set ${state.currentSetNumber}',
                        icon: Icons.check_rounded,
                        height: 60,
                        fontSize: 16,
                        onPressed: onCompleteSet,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _SquareControl(
                      icon: Icons.skip_next_rounded,
                      label: 'Skip exercise',
                      onTap: onSkipExercise,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Tap "Complete Set" when you finish the prescribed reps. Rest starts automatically.',
                  textAlign: TextAlign.center,
                  style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary),
                ),
              ],
            ),
    );
  }
}

class _SquareControl extends StatelessWidget {
  const _SquareControl({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = onTap != null;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: Pressable(
          onTap: onTap,
          scale: 0.92,
          child: Opacity(
            opacity: enabled ? 1 : 0.4,
            child: Container(
              width: 58,
              height: 60,
              decoration: BoxDecoration(
                color: c.surfaceHigh,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.stroke),
              ),
              child: Icon(icon, color: enabled ? c.textPrimary : c.textTertiary, size: 25),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Pause overlay ─────────────────────────────

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({required this.onResume, required this.onEnd});

  final VoidCallback onResume;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      color: c.bg.withValues(alpha: 0.90),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.lime.withValues(alpha: c.isDark ? 0.14 : 0.2),
                    border: Border.all(color: c.lime.withValues(alpha: 0.45)),
                  ),
                  child: Icon(Icons.pause_rounded, size: 44, color: c.limeInk),
                ),
                const SizedBox(height: 24),
                Text('Session paused', style: context.t.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  'The timer and rest countdown are frozen. Take the time you need — your progress is safe.',
                  textAlign: TextAlign.center,
                  style: context.t.bodyMedium,
                ),
                const SizedBox(height: 28),
                GlowButton(label: 'Resume Workout', icon: Icons.play_arrow_rounded, onPressed: onResume),
                const SizedBox(height: 12),
                GlowButton(label: 'End Session', variant: GlowButtonVariant.ghost, height: 52, onPressed: onEnd),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Loading & error states ─────────────────────────────

class _ActiveLoading extends StatelessWidget {
  const _ActiveLoading();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const VxProp(type: VxPropType.orb, size: 84),
              const SizedBox(height: 18),
              Text('Preparing your session…', style: context.t.titleMedium),
              const SizedBox(height: 14),
              const SizedBox(width: 140, child: LinearProgressIndicator(minHeight: 4, borderRadius: BorderRadius.all(Radius.circular(4)))),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveMessage extends StatelessWidget {
  const _ActiveMessage({required this.title, required this.message, required this.onBack});

  final String title;
  final String message;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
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
                  const VxProp(type: VxPropType.kettlebell, size: 110),
                  const SizedBox(height: 18),
                  Text(title, style: context.t.headlineMedium),
                  const SizedBox(height: 8),
                  Text(message, textAlign: TextAlign.center, style: context.t.bodyMedium),
                  const SizedBox(height: 22),
                  GlowButton(label: 'Back to library', icon: Icons.arrow_back_rounded, expanded: false, onPressed: onBack),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
