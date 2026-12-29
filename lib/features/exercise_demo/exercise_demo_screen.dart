import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/learn_more_section.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../core/widgets/vx_image.dart';
import '../../data/demo/anatomy.dart';
import '../../data/demo/demo_prefs.dart';
import '../../data/demo/demo_timeline.dart';
import '../../data/demo/exercise_demo.dart';
import '../../data/demo/exercise_demos.dart';
import '../../data/guides/exercise_guides.dart';
import '../../data/seed/seed_exercises.dart';
import '../../state/providers.dart';
import 'voice_service.dart';
import 'widgets/muscle_map_view.dart';
import 'widgets/trainer_stage.dart';

/// Guided exercise demonstration: animated 2D trainer, setup prescription,
/// interactive muscle anatomy and step-by-step coaching.
class ExerciseDemoScreen extends ConsumerStatefulWidget {
  const ExerciseDemoScreen({super.key, required this.exerciseId});

  /// Seed exercise id (e.g. `bodyweightSquat`) or demo id (e.g. `bodyweight-squat`).
  final String exerciseId;

  @override
  ConsumerState<ExerciseDemoScreen> createState() => _ExerciseDemoScreenState();
}

class _ExerciseDemoScreenState extends ConsumerState<ExerciseDemoScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  VoiceService? _voice;

  bool _playing = true;
  int _replayToken = 0;
  late DemoPhase _phase;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _phase = const DemoPhase(index: 0, label: '', cue: '', holding: true, total: 0);
    _voice = ref.read(voiceServiceProvider);
  }

  @override
  void dispose() {
    _tabs.dispose();
    // Never leave the coach talking after the screen closes.
    _voice?.stop();
    super.dispose();
  }

  void _onPhase(DemoPhase phase) {
    if (!mounted) return;
    if (phase.index != _phase.index || phase.label != _phase.label) {
      setState(() => _phase = phase);
    }
  }

  Future<void> _speak(String text, {bool announceDisabled = false}) async {
    final prefs = ref.read(demoPrefsProvider);
    if (!prefs.voiceEnabled) {
      if (announceDisabled && mounted) {
        showVxToast(context, 'Coach voice is off. Turn it on to hear guidance.', icon: Icons.volume_off_rounded);
      }
      return;
    }
    await _voice?.speak(text, rate: prefs.voicePace.rate);
  }

  void _toggleVoice(bool enabled) {
    HapticFeedback.selectionClick();
    ref.read(savedProvider.notifier).setVoiceEnabled(enabled);
    if (!enabled) _voice?.stop();
  }

  @override
  Widget build(BuildContext context) {
    final demo = demoForExercise(widget.exerciseId);
    if (demo == null) return _ExerciseGuide(exerciseId: widget.exerciseId);
    return _buildDemo(context, demo);
  }

  Widget _buildDemo(BuildContext context, ExerciseDemo demo) {
    final c = context.c;
    final prefs = ref.watch(demoPrefsProvider);
    final camera = prefs.cameraFor(demo);
    final setup = prefs.setupFor(demo);
    final favoriteId =
        demo.exerciseIds.contains(widget.exerciseId) ? widget.exerciseId : demo.primaryExerciseId;
    final favorite = ref.watch(savedProvider.select((s) => s.favoriteExerciseIds.contains(favoriteId)));
    final guide = guideForExercise(
      favoriteId,
      exerciseSeedMap[favoriteId]?.name ?? demo.title,
    );
    final screen = MediaQuery.sizeOf(context);
    final stageHeight = (screen.height * 0.54).clamp(360.0, 480.0);

    return Scaffold(
      backgroundColor: c.bg,
      body: Column(
        children: [
          SizedBox(
            height: stageHeight,
            child: _StageHero(
              demo: demo,
              camera: camera,
              cameraOptions: demo.cameras,
              playing: _playing,
              speed: prefs.animationSpeed,
              replayToken: _replayToken,
              phase: _phase,
              voiceEnabled: prefs.voiceEnabled,
              favorite: favorite,
              setup: setup,
              onPhase: _onPhase,
              onBack: () => context.canPop() ? context.pop() : context.go('/workouts'),
              onTogglePlay: () {
                HapticFeedback.selectionClick();
                setState(() => _playing = !_playing);
              },
              onReplay: () {
                HapticFeedback.selectionClick();
                setState(() {
                  _playing = true;
                  _replayToken++;
                });
              },
              onToggleVoice: () => _toggleVoice(!prefs.voiceEnabled),
              onCamera: (cam) {
                HapticFeedback.selectionClick();
                ref.read(savedProvider.notifier).setDemoCamera(demo.id, cam.name);
              },
              onSpeed: (value) {
                HapticFeedback.selectionClick();
                ref.read(savedProvider.notifier).setAnimationSpeed(value);
              },
              onFavorite: () {
                HapticFeedback.selectionClick();
                ref.read(savedProvider.notifier).toggleFavoriteExercise(favoriteId);
                showVxToast(
                  context,
                  favorite ? 'Removed from favourites' : 'Added to favourites',
                  icon: favorite ? Icons.star_border_rounded : Icons.star_rounded,
                );
              },
            ),
          ),
          _DemoTabBar(controller: _tabs),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _DemonstrationTab(
                  demo: demo,
                  prefs: prefs,
                  setup: setup,
                  phase: _phase,
                  onSetup: (next) => ref.read(savedProvider.notifier).setDemoSetup(demo.id, next),
                  onResetSetup: () => ref.read(savedProvider.notifier).resetDemoSetup(demo.id),
                  onPlayVoice: () => _speak(demo.voiceIntro, announceDisabled: true),
                  onVoiceEnabled: _toggleVoice,
                  onVoicePace: (pace) => ref.read(savedProvider.notifier).setVoicePace(pace),
                  onVoiceInWorkout: (value) => ref.read(savedProvider.notifier).setVoiceInWorkout(value),
                ),
                _MusclesTab(demo: demo),
                _HowToTab(demo: demo, guide: guide),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Stage hero ─────────────────────────────

class _StageHero extends StatelessWidget {
  const _StageHero({
    required this.demo,
    required this.camera,
    required this.cameraOptions,
    required this.playing,
    required this.speed,
    required this.replayToken,
    required this.phase,
    required this.voiceEnabled,
    required this.favorite,
    required this.setup,
    required this.onPhase,
    required this.onBack,
    required this.onTogglePlay,
    required this.onReplay,
    required this.onToggleVoice,
    required this.onCamera,
    required this.onSpeed,
    required this.onFavorite,
  });

  final ExerciseDemo demo;
  final DemoCamera camera;
  final List<DemoCamera> cameraOptions;
  final bool playing;
  final double speed;
  final int replayToken;
  final DemoPhase phase;
  final bool voiceEnabled;
  final bool favorite;
  final DemoSetup setup;
  final ValueChanged<DemoPhase> onPhase;
  final VoidCallback onBack;
  final VoidCallback onTogglePlay;
  final VoidCallback onReplay;
  final VoidCallback onToggleVoice;
  final ValueChanged<DemoCamera> onCamera;
  final ValueChanged<double> onSpeed;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        TrainerStage(
          demo: demo,
          camera: camera,
          playing: playing,
          speed: speed,
          replayToken: replayToken,
          onPhaseChanged: onPhase,
          showLoadingBadge: true,
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
        // Top scrim for legibility of the title block.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 170,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(0)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withValues(alpha: 0.62), Colors.black.withValues(alpha: 0.0)],
                ),
              ),
            ),
          ),
        ),
        // Bottom scrim behind the playback controls.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 150,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withValues(alpha: 0.0), Colors.black.withValues(alpha: 0.66)],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    VxIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back',
                      size: 42,
                      background: const Color(0x66101419),
                      color: Colors.white,
                      onTap: onBack,
                    ),
                    const Spacer(),
                    VxIconButton(
                      icon: favorite ? Icons.star_rounded : Icons.star_border_rounded,
                      tooltip: favorite ? 'Remove from favourites' : 'Add to favourites',
                      size: 42,
                      background: const Color(0x66101419),
                      color: favorite ? Vx.lime : Colors.white,
                      onTap: onFavorite,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _DarkPill(label: demo.category.label.toUpperCase(), color: Vx.lime),
                          const SizedBox(width: 6),
                          _DarkPill(label: demo.level.label.toUpperCase(), color: levelColor(context.c, demo.level)),
                          if (demo.isUnilateral) ...[
                            const SizedBox(width: 6),
                            const _DarkPill(label: 'PER SIDE', color: Vx.cyan),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        demo.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.4,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Phase + camera view.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Row(
                    children: [
                      Flexible(child: _PhaseChip(phase: phase)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: _CameraToggle(options: cameraOptions, selected: camera, onChanged: onCamera),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Transport + speed.
                Row(
                  children: [
                    _RoundControl(
                      icon: Icons.replay_rounded,
                      tooltip: 'Replay from start',
                      onTap: onReplay,
                    ),
                    const SizedBox(width: 10),
                    _PlayButton(playing: playing, onTap: onTogglePlay),
                    const SizedBox(width: 10),
                    _RoundControl(
                      icon: voiceEnabled ? Icons.record_voice_over_rounded : Icons.voice_over_off_rounded,
                      tooltip: voiceEnabled ? 'Mute coach voice' : 'Enable coach voice',
                      active: voiceEnabled,
                      onTap: onToggleVoice,
                    ),
                    const Spacer(),
                    _SpeedPicker(speed: speed, onChanged: onSpeed),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

}

class _DarkPill extends StatelessWidget {
  const _DarkPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.9,
          color: color,
        ),
      ),
    );
  }
}

class _PhaseChip extends StatelessWidget {
  const _PhaseChip({required this.phase});

  final DemoPhase phase;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0x99101419),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: const Color(0x26FFFFFF)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: phase.holding ? Vx.lime : Colors.white70,
                boxShadow: phase.holding
                    ? [BoxShadow(color: Vx.lime.withValues(alpha: 0.8), blurRadius: 7)]
                    : null,
              ),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: Text(
                  phase.label.isEmpty ? 'Ready' : phase.label,
                  key: ValueKey(phase.label),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraToggle extends StatelessWidget {
  const _CameraToggle({required this.options, required this.selected, required this.onChanged});

  final List<DemoCamera> options;
  final DemoCamera selected;
  final ValueChanged<DemoCamera> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0x99101419),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: const Color(0x26FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            Pressable(
              onTap: () => onChanged(option),
              scale: 0.94,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: option == selected ? Vx.lime : Colors.transparent,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  option.label,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: option == selected ? Vx.ink : Colors.white70,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RoundControl extends StatelessWidget {
  const _RoundControl({required this.icon, required this.onTap, this.tooltip, this.active = false});

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final button = Pressable(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? Vx.lime.withValues(alpha: 0.18) : const Color(0x99101419),
          border: Border.all(color: active ? Vx.lime.withValues(alpha: 0.7) : const Color(0x33FFFFFF)),
        ),
        child: Icon(icon, size: 19, color: active ? Vx.lime : Colors.white),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.playing, required this.onTap});

  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.92,
      child: Tooltip(
        message: playing ? 'Pause demonstration' : 'Play demonstration',
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: VxGradients.limeButton,
            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
            boxShadow: [
              BoxShadow(color: Vx.lime.withValues(alpha: 0.4), blurRadius: 22, offset: const Offset(0, 8), spreadRadius: -4),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
            child: Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              key: ValueKey(playing),
              size: 30,
              color: Vx.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpeedPicker extends StatelessWidget {
  const _SpeedPicker({required this.speed, required this.onChanged});

  final double speed;
  final ValueChanged<double> onChanged;

  static String label(double value) {
    if (value == 0.5) return '0.5×';
    if (value == 1.5) return '1.5×';
    return '1×';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0x99101419),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: const Color(0x26FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in DemoPrefs.speedOptions)
            Pressable(
              onTap: () => onChanged(option),
              scale: 0.94,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: option == speed ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  label(option),
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: option == speed ? Vx.ink : Colors.white70,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Tab bar ─────────────────────────────

class _DemoTabBar extends StatelessWidget {
  const _DemoTabBar({required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Material(
      color: c.bg,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
        child: TabBar(
          controller: controller,
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.label,
          indicatorPadding: const EdgeInsets.only(top: 36),
          indicator: BoxDecoration(
            color: c.lime,
            borderRadius: BorderRadius.circular(100),
            boxShadow: [BoxShadow(color: c.lime.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 3))],
          ),
          labelColor: c.isDark ? c.lime : c.limeInk,
          unselectedLabelColor: c.textSecondary,
          labelStyle: const TextStyle(fontFamily: 'Sora', fontSize: 12.5, fontWeight: FontWeight.w700, letterSpacing: -0.1),
          unselectedLabelStyle: const TextStyle(fontFamily: 'Sora', fontSize: 12.5, fontWeight: FontWeight.w600, letterSpacing: -0.1),
          labelPadding: const EdgeInsets.symmetric(horizontal: 6),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          tabs: const [
            Tab(height: 38, text: 'Demonstration'),
            Tab(height: 38, text: 'Muscles'),
            Tab(height: 38, text: 'How to Perform'),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── Demonstration tab ─────────────────────────────

class _DemonstrationTab extends StatelessWidget {
  const _DemonstrationTab({
    required this.demo,
    required this.prefs,
    required this.setup,
    required this.phase,
    required this.onSetup,
    required this.onResetSetup,
    required this.onPlayVoice,
    required this.onVoiceEnabled,
    required this.onVoicePace,
    required this.onVoiceInWorkout,
  });

  final ExerciseDemo demo;
  final DemoPrefs prefs;
  final DemoSetup setup;
  final DemoPhase phase;
  final ValueChanged<DemoSetup> onSetup;
  final VoidCallback onResetSetup;
  final VoidCallback onPlayVoice;
  final ValueChanged<bool> onVoiceEnabled;
  final ValueChanged<VoicePace> onVoicePace;
  final ValueChanged<bool> onVoiceInWorkout;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final customised = setup != demo.setup.copyWith(unit: demo.setup.unit, note: demo.setup.note).clamped();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 48),
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(demo.summary, style: TextStyle(color: c.textSecondary, fontSize: 14, height: 1.55)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            VxPill(label: demo.prescriptionLabel, icon: Icons.repeat_rounded, dense: true, color: c.lime, selected: true),
            VxPill(label: '${setup.restSeconds}s rest', icon: Icons.timer_outlined, dense: true),
            for (final e in demo.equipment) VxPill(label: e.label, icon: e.icon, dense: true),
          ],
        ),
        const SizedBox(height: 20),
        _SetupCard(demo: demo, setup: setup, customised: customised, onSetup: onSetup, onReset: onResetSetup),
        const SizedBox(height: 22),
        _SectionTitle(overline: 'REPETITION PHASES', title: 'Follow the loop', subtitle: 'The trainer loops through each phase shown below.'),
        const SizedBox(height: 12),
        _PhaseTimeline(demo: demo, activeIndex: phase.index, holding: phase.holding),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _FactTile(
                icon: Icons.speed_rounded,
                label: 'TEMPO',
                value: demo.tempo,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _FactTile(
                icon: Icons.air_rounded,
                label: 'BREATHING',
                value: demo.breathing,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _SectionTitle(overline: 'COACHING', title: 'Cues to remember'),
        const SizedBox(height: 12),
        VxPanel(
          radius: 22,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              for (var i = 0; i < demo.coachCues.length; i++) ...[
                if (i > 0) Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1, color: c.stroke)),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(color: c.lime.withValues(alpha: c.isDark ? 0.16 : 0.22), shape: BoxShape.circle),
                      child: Icon(Icons.bolt_rounded, size: 14, color: c.isDark ? Vx.lime : c.limeInk),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(demo.coachCues[i], style: TextStyle(color: c.textPrimary, fontSize: 13.5, height: 1.45)),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        _SectionTitle(overline: 'VOICE GUIDANCE', title: 'Coach voice'),
        const SizedBox(height: 12),
        _VoiceCard(
          demo: demo,
          prefs: prefs,
          onEnabled: onVoiceEnabled,
          onPace: onVoicePace,
          onPlay: onPlayVoice,
          onInWorkout: onVoiceInWorkout,
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.overline, required this.title, this.subtitle});

  final String overline;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          overline,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: c.isDark ? Vx.lime : c.limeInk,
          ),
        ),
        const SizedBox(height: 4),
        Text(title, style: TextStyle(fontFamily: 'Sora', fontSize: 18, fontWeight: FontWeight.w700, color: c.textPrimary, letterSpacing: -0.3)),
        if (subtitle != null) ...[
          const SizedBox(height: 3),
          Text(subtitle!, style: TextStyle(fontFamily: 'Manrope', fontSize: 12.5, color: c.textSecondary, height: 1.4)),
        ],
      ],
    );
  }
}

class _SetupCard extends StatelessWidget {
  const _SetupCard({
    required this.demo,
    required this.setup,
    required this.customised,
    required this.onSetup,
    required this.onReset,
  });

  final ExerciseDemo demo;
  final DemoSetup setup;
  final bool customised;
  final ValueChanged<DemoSetup> onSetup;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final timed = setup.isTimed;
    return VxPanel(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune_rounded, size: 17, color: c.isDark ? Vx.lime : c.limeInk),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your setup',
                  style: TextStyle(fontFamily: 'Sora', fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary),
                ),
              ),
              if (customised)
                Pressable(
                  onTap: onReset,
                  scale: 0.95,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Text(
                      'Reset',
                      style: TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.w800, color: c.isDark ? Vx.lime : c.limeInk),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Adjust for your level. Saved automatically for this exercise.',
            style: TextStyle(fontFamily: 'Manrope', fontSize: 11.8, color: c.textTertiary),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SetupStepper(
                  label: 'SETS',
                  value: '${setup.sets}',
                  onMinus: setup.sets > 1 ? () => onSetup(setup.copyWith(sets: setup.sets - 1)) : null,
                  onPlus: setup.sets < 8 ? () => onSetup(setup.copyWith(sets: setup.sets + 1)) : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SetupStepper(
                  label: timed ? 'SECONDS' : 'REPS',
                  value: '${setup.reps}',
                  sublabel: demo.isUnilateral ? 'per side' : null,
                  onMinus: () {
                    final next = timed ? setup.reps - 5 : setup.reps - 1;
                    onSetup(setup.copyWith(reps: next));
                  },
                  onPlus: () {
                    final next = timed ? setup.reps + 5 : setup.reps + 1;
                    onSetup(setup.copyWith(reps: next));
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SetupStepper(
                  label: 'REST',
                  value: '${setup.restSeconds}s',
                  onMinus: () => onSetup(setup.copyWith(restSeconds: setup.restSeconds - 15)),
                  onPlus: () => onSetup(setup.copyWith(restSeconds: setup.restSeconds + 15)),
                ),
              ),
            ],
          ),
          if (setup.note != null && setup.note!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.lime.withValues(alpha: c.isDark ? 0.07 : 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.lime.withValues(alpha: 0.22)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 15, color: c.isDark ? Vx.lime : c.limeInk),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      setup.note!,
                      style: TextStyle(fontFamily: 'Manrope', fontSize: 12, height: 1.4, color: c.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SetupStepper extends StatelessWidget {
  const _SetupStepper({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.sublabel,
  });

  final String label;
  final String value;
  final String? sublabel;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 9, 6, 8),
      decoration: BoxDecoration(
        color: c.surfaceHigh.withValues(alpha: c.isDark ? 0.55 : 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.stroke),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: c.textTertiary,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StepButton(icon: Icons.remove_rounded, onTap: onMinus, semanticLabel: 'Decrease $label'),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
              _StepButton(icon: Icons.add_rounded, onTap: onPlus, semanticLabel: 'Increase $label'),
            ],
          ),
          SizedBox(
            height: 14,
            child: sublabel == null
                ? null
                : Center(
                    child: Text(
                      sublabel!,
                      style: TextStyle(fontFamily: 'Manrope', fontSize: 9.5, fontWeight: FontWeight.w600, color: c.textTertiary),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap, required this.semanticLabel});

  final IconData icon;
  final VoidCallback? onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Pressable(
        onTap: onTap,
        scale: 0.88,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: enabled ? c.surface : c.surfaceHigh.withValues(alpha: 0.4),
            border: Border.all(color: enabled ? c.strokeStrong : c.stroke),
          ),
          child: Icon(icon, size: 16, color: enabled ? c.textPrimary : c.textTertiary.withValues(alpha: 0.5)),
        ),
      ),
    );
  }
}

class _PhaseTimeline extends StatelessWidget {
  const _PhaseTimeline({required this.demo, required this.activeIndex, required this.holding});

  final ExerciseDemo demo;
  final int activeIndex;
  final bool holding;

  @override
  Widget build(BuildContext context) {
    final keyframes = demo.animation.keyframes;
    return VxPanel(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        children: [
          for (var i = 0; i < keyframes.length; i++)
            _PhaseRow(
              index: i,
              label: keyframes[i].label,
              cue: keyframes[i].cue,
              seconds: keyframes[i].durationMs / 1000.0,
              active: i == activeIndex,
              holding: holding,
              isLast: i == keyframes.length - 1,
            ),
        ],
      ),
    );
  }
}

class _PhaseRow extends StatelessWidget {
  const _PhaseRow({
    required this.index,
    required this.label,
    required this.cue,
    required this.seconds,
    required this.active,
    required this.holding,
    required this.isLast,
  });

  final int index;
  final String label;
  final String cue;
  final double seconds;
  final bool active;
  final bool holding;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: active ? 22 : 20,
                  height: active ? 22 : 20,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? Vx.lime : c.surfaceHigh,
                    border: Border.all(color: active ? Vx.lime : c.strokeStrong),
                    boxShadow: active
                        ? [BoxShadow(color: Vx.lime.withValues(alpha: 0.45), blurRadius: 12)]
                        : null,
                  ),
                  child: Center(
                    child: active && !holding
                        ? const Icon(Icons.play_arrow_rounded, size: 13, color: Vx.ink)
                        : Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: active ? Vx.ink : c.textSecondary,
                            ),
                          ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        color: active ? c.lime.withValues(alpha: 0.5) : c.stroke,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: EdgeInsets.only(bottom: isLast ? 4 : 10),
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
              decoration: BoxDecoration(
                color: active ? c.lime.withValues(alpha: c.isDark ? 0.09 : 0.16) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: active ? c.lime.withValues(alpha: 0.35) : Colors.transparent),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: active ? c.textPrimary : c.textPrimary.withValues(alpha: 0.86),
                          ),
                        ),
                      ),
                      Text(
                        '${seconds.toStringAsFixed(1)}s',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: active ? (c.isDark ? Vx.lime : c.limeInk) : c.textTertiary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(cue, style: TextStyle(fontFamily: 'Manrope', fontSize: 12.2, height: 1.42, color: c.textSecondary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: c.isDark ? Vx.lime : c.limeInk),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: c.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontFamily: 'Manrope', fontSize: 12.5, height: 1.45, color: c.textPrimary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _VoiceCard extends StatelessWidget {
  const _VoiceCard({
    required this.demo,
    required this.prefs,
    required this.onEnabled,
    required this.onPace,
    required this.onPlay,
    required this.onInWorkout,
  });

  final ExerciseDemo demo;
  final DemoPrefs prefs;
  final ValueChanged<bool> onEnabled;
  final ValueChanged<VoicePace> onPace;
  final VoidCallback onPlay;
  final ValueChanged<bool> onInWorkout;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = prefs.voiceEnabled;
    return VxPanel(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: enabled ? Vx.lime.withValues(alpha: 0.16) : c.surfaceHigh,
                  border: Border.all(color: enabled ? Vx.lime.withValues(alpha: 0.4) : c.stroke),
                ),
                child: Icon(
                  enabled ? Icons.graphic_eq_rounded : Icons.voice_over_off_rounded,
                  size: 19,
                  color: enabled ? (c.isDark ? Vx.lime : c.limeInk) : c.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Coach voice', style: TextStyle(fontFamily: 'Sora', fontSize: 14.5, fontWeight: FontWeight.w700, color: c.textPrimary)),
                    const SizedBox(height: 2),
                    Text(
                      enabled ? 'Spoken guidance is on' : 'Spoken guidance is muted',
                      style: TextStyle(fontFamily: 'Manrope', fontSize: 11.8, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled,
                onChanged: onEnabled,
                activeTrackColor: Vx.lime,
                activeThumbColor: Vx.ink,
                inactiveTrackColor: c.surfaceHigher,
                inactiveThumbColor: c.isDark ? Colors.white70 : Colors.white,
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: enabled ? 1 : 0.45,
            child: IgnorePointer(
              ignoring: !enabled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: GlowButton(
                      label: 'Replay voice guide',
                      icon: Icons.volume_up_rounded,
                      variant: GlowButtonVariant.dark,
                      height: 46,
                      radius: 16,
                      fontSize: 13.5,
                      onPressed: onPlay,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'SPEAKING PACE',
                    style: TextStyle(fontFamily: 'Manrope', fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: c.textTertiary),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      for (final pace in VoicePace.values) ...[
                        if (pace != VoicePace.values.first) const SizedBox(width: 8),
                        Expanded(
                          child: Pressable(
                            onTap: () => onPace(pace),
                            scale: 0.95,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: prefs.voicePace == pace ? Vx.lime : c.surfaceHigh.withValues(alpha: c.isDark ? 0.7 : 0.9),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: prefs.voicePace == pace ? Vx.lime : c.stroke),
                              ),
                              child: Text(
                                pace.label,
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: prefs.voicePace == pace ? Vx.ink : c.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: c.stroke),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Guide me during workouts', style: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w700, color: c.textPrimary)),
                            const SizedBox(height: 2),
                            Text(
                              'Announces each exercise and counts down rest without touching your timers.',
                              style: TextStyle(fontFamily: 'Manrope', fontSize: 11.5, color: c.textSecondary, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: prefs.voiceInWorkout,
                        onChanged: onInWorkout,
                        activeTrackColor: Vx.lime,
                        activeThumbColor: Vx.ink,
                        inactiveTrackColor: c.surfaceHigher,
                        inactiveThumbColor: c.isDark ? Colors.white70 : Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Muscles tab ─────────────────────────────

class _MusclesTab extends StatelessWidget {
  const _MusclesTab({required this.demo});

  final ExerciseDemo demo;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 48),
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      children: [
        MuscleMapView(muscles: demo.muscles, height: 318),
        const SizedBox(height: 20),
        _SectionTitle(overline: 'ACTIVATION PROFILE', title: 'How the muscles share the work'),
        const SizedBox(height: 12),
        for (final role in MuscleRole.values) ...[
          _RolePanel(role: role, muscles: demo.muscles.forRole(role)),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 8),
        Text(
          'Highlighted regions shift with each exercise loop. Tap the body in the map above to inspect a specific muscle.',
          style: TextStyle(fontFamily: 'Manrope', fontSize: 12, color: c.textTertiary, height: 1.45),
        ),
      ],
    );
  }
}

class _RolePanel extends StatelessWidget {
  const _RolePanel({required this.role, required this.muscles});

  final MuscleRole role;
  final List<AnatomyMuscle> muscles;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final Color accent;
    final double alpha;
    final bool outlined;
    switch (role) {
      case MuscleRole.primary:
        accent = Vx.lime;
        alpha = 1.0;
        outlined = false;
      case MuscleRole.secondary:
        accent = const Color(0xFFA6E637);
        alpha = 0.72;
        outlined = false;
      case MuscleRole.stabilizer:
        accent = const Color(0xFF7FA83A);
        alpha = 0.46;
        outlined = true;
    }
    if (muscles.isEmpty) return const SizedBox.shrink();
    return VxPanel(
      radius: 22,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: outlined ? Colors.transparent : accent.withValues(alpha: alpha),
                    border: outlined ? Border.all(color: accent.withValues(alpha: 0.8), width: 1.6) : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      role.label,
                      style: TextStyle(fontFamily: 'Sora', fontSize: 13.5, fontWeight: FontWeight.w700, color: c.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      role.description,
                      style: TextStyle(fontFamily: 'Manrope', fontSize: 11, color: c.textTertiary, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in muscles)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: c.isDark ? alpha * 0.14 : alpha * 0.2),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: accent.withValues(alpha: alpha * 0.45)),
                  ),
                  child: Text(
                    m.label,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.isDark ? c.textPrimary : c.textPrimary,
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

// ───────────────────────────── How to Perform tab ─────────────────────────────

class _HowToTab extends StatelessWidget {
  const _HowToTab({required this.demo, required this.guide});

  final ExerciseDemo demo;
  final ExerciseGuide guide;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 48),
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      children: [
        _SectionTitle(overline: 'STEP BY STEP', title: 'Master the movement', subtitle: demo.summary),
        const SizedBox(height: 14),
        VxPanel(
          radius: 24,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          child: Column(
            children: [
              for (var i = 0; i < demo.instructions.length; i++)
                _InstructionRow(
                  index: i,
                  step: demo.instructions[i],
                  isLast: i == demo.instructions.length - 1,
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: c.isDark
                  ? [Vx.cyan.withValues(alpha: 0.14), const Color(0xFF10141D)]
                  : [Vx.cyan.withValues(alpha: 0.16), Colors.white],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Vx.cyan.withValues(alpha: 0.28)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: Vx.cyan.withValues(alpha: 0.16), shape: BoxShape.circle),
                child: Icon(Icons.air_rounded, size: 19, color: c.isDark ? Vx.cyan : const Color(0xFF0B7E99)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BREATHING',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.3,
                        color: c.isDark ? Vx.cyan : const Color(0xFF0B7E99),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(demo.breathing, style: TextStyle(fontFamily: 'Manrope', fontSize: 13, height: 1.5, color: c.textPrimary)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _SectionTitle(
          overline: 'COMMON MISTAKES',
          title: 'Fix these before they stick',
          subtitle: '${demo.mistakes.length} form faults to watch for — and how to correct each one.',
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < demo.mistakes.length; i++) ...[
          _MistakeCard(index: i, mistake: demo.mistakes[i]),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 14),
        _SectionTitle(overline: 'PROGRESSIONS', title: 'Make it easier or harder'),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _VariationCard(
                icon: Icons.trending_down_rounded,
                label: 'EASIER',
                color: Vx.cyan,
                text: demo.easier,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _VariationCard(
                icon: Icons.trending_up_rounded,
                label: 'HARDER',
                color: Vx.lime,
                text: demo.harder,
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        LearnMoreSection(guide: guide),
      ],
    );
  }
}

class _InstructionRow extends StatelessWidget {
  const _InstructionRow({required this.index, required this.step, required this.isLast});

  final int index;
  final InstructionStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == 0 ? Vx.lime : c.surfaceHigh,
                    border: Border.all(color: index == 0 ? Vx.lime : c.strokeStrong),
                  ),
                  child: Center(
                    child: index == 0
                        ? const Icon(Icons.flag_rounded, size: 14, color: Vx.ink)
                        : Text(
                            '${index + 1}',
                            style: TextStyle(fontFamily: 'Sora', fontSize: 11.5, fontWeight: FontWeight.w700, color: c.textSecondary),
                          ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(color: c.stroke, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 14 : 18, top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.label.toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: index == 0 ? (c.isDark ? Vx.lime : c.limeInk) : c.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(step.detail, style: TextStyle(fontFamily: 'Manrope', fontSize: 13.5, height: 1.52, color: c.textPrimary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MistakeCard extends StatelessWidget {
  const _MistakeCard({required this.index, required this.mistake});

  final int index;
  final CommonMistake mistake;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return VxPanel(
      radius: 22,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Vx.amber.withValues(alpha: c.isDark ? 0.16 : 0.2),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Vx.amber.withValues(alpha: 0.35)),
                ),
                child: const Icon(Icons.warning_amber_rounded, size: 15, color: Vx.amber),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    mistake.title,
                    style: TextStyle(fontFamily: 'Sora', fontSize: 14, fontWeight: FontWeight.w700, color: c.textPrimary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 36),
            child: Text(mistake.detail, style: TextStyle(fontFamily: 'Manrope', fontSize: 12.8, height: 1.48, color: c.textSecondary)),
          ),
          const SizedBox(height: 10),
          Container(
            margin: const EdgeInsets.only(left: 36),
            padding: const EdgeInsets.fromLTRB(11, 9, 12, 9),
            decoration: BoxDecoration(
              color: c.lime.withValues(alpha: c.isDark ? 0.08 : 0.16),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.lime.withValues(alpha: 0.26)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.build_circle_rounded, size: 16, color: c.isDark ? Vx.lime : c.limeInk),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Fix  ',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: c.isDark ? Vx.lime : c.limeInk,
                          ),
                        ),
                        TextSpan(
                          text: mistake.correction,
                          style: TextStyle(fontFamily: 'Manrope', fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.42, color: c.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VariationCard extends StatelessWidget {
  const _VariationCard({required this.icon, required this.label, required this.color, required this.text});

  final IconData icon;
  final String label;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: accentInk(c, color)),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: accentInk(c, color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: TextStyle(fontFamily: 'Manrope', fontSize: 12.5, height: 1.45, color: c.textPrimary)),
        ],
      ),
    );
  }
}

// ───────────────────────────── Unmapped exercise fallback ─────────────────────────────

class _ExerciseGuide extends StatelessWidget {
  const _ExerciseGuide({required this.exerciseId});

  final String exerciseId;

  void _back(BuildContext context) => context.canPop() ? context.pop() : context.go('/workouts');

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final exercise = exerciseSeedMap[exerciseId];
    if (exercise == null) {
      return Scaffold(
        backgroundColor: c.bg,
        body: VxBackground(
          child: SafeArea(
            child: Column(
              children: [
                VxSubHeader(
                  overline: 'Exercise guide',
                  title: 'Exercise not found',
                  onBack: () => _back(context),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Text(
                    'We could not find this exercise in the VITALX library.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'Manrope', fontSize: 13.5, height: 1.5, color: c.textSecondary),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                  child: GlowButton(
                    label: 'Back to workout',
                    icon: Icons.arrow_back_rounded,
                    expanded: false,
                    height: 50,
                    onPressed: () => _back(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final guide = guideForExercise(exercise.id, exercise.name);
    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        ambient: true,
        limeOpacity: c.isDark ? 0.07 : 0.14,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              VxSubHeader(
                overline: 'Exercise guide',
                title: exercise.name,
                subtitle: 'Steps, form cues & video tutorials',
                onBack: () => _back(context),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: EdgeInsets.fromLTRB(20, 14, 20, 28 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    // Hero photo.
                    ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: SizedBox(
                        height: 210,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            VxImage(exercise.image),
                            IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.16),
                                      Colors.black.withValues(alpha: 0.10),
                                      Colors.black.withValues(alpha: 0.86),
                                    ],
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
                                  color: Colors.black.withValues(alpha: 0.52),
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(color: Vx.lime.withValues(alpha: 0.5)),
                                ),
                                child: const Text(
                                  'GUIDED DEMO COMING SOON',
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 9.2,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                    color: Vx.lime,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 16,
                              right: 16,
                              bottom: 14,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    exercise.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 23,
                                      height: 1.1,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    exercise.muscles.map((m) => m.label).join(' · '),
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white.withValues(alpha: 0.78),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${exercise.name} is in your workout. Its animated trainer demo is still in production — use the written steps, coaching cues and video tutorials below to train it safely today.',
                      style: TextStyle(fontFamily: 'Manrope', fontSize: 13, height: 1.5, color: c.textSecondary),
                    ),
                    const SizedBox(height: 22),
                    const _SectionTitle(overline: 'STEP BY STEP', title: 'How to perform it'),
                    const SizedBox(height: 12),
                    VxPanel(
                      radius: 24,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Column(
                        children: [
                          for (var i = 0; i < exercise.steps.length; i++)
                            Padding(
                              padding: EdgeInsets.only(bottom: i == exercise.steps.length - 1 ? 12 : 16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 26,
                                    height: 26,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: c.lime.withValues(alpha: c.isDark ? 0.16 : 0.24),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: c.lime.withValues(alpha: 0.4)),
                                    ),
                                    child: Text(
                                      '${i + 1}',
                                      style: TextStyle(
                                        fontFamily: 'Sora',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: c.isDark ? Vx.lime : c.limeInk,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        exercise.steps[i],
                                        style: TextStyle(fontFamily: 'Manrope', fontSize: 13.2, height: 1.5, color: c.textPrimary),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: c.isDark
                              ? [Vx.cyan.withValues(alpha: 0.14), const Color(0xFF10141D)]
                              : [Vx.cyan.withValues(alpha: 0.16), Colors.white],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Vx.cyan.withValues(alpha: 0.28)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(color: Vx.cyan.withValues(alpha: 0.16), shape: BoxShape.circle),
                            child: Icon(Icons.tips_and_updates_outlined, size: 19, color: c.isDark ? Vx.cyan : const Color(0xFF0B7E99)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'COACH\'S TIP',
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.3,
                                    color: c.isDark ? Vx.cyan : const Color(0xFF0B7E99),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  exercise.tip,
                                  style: TextStyle(fontFamily: 'Manrope', fontSize: 13, height: 1.5, color: c.textPrimary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const _SectionTitle(overline: 'TARGETS & GEAR', title: 'What it works'),
                    const SizedBox(height: 12),
                    VxPanel(
                      radius: 24,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MUSCLES WORKED',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.3,
                              color: c.textTertiary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final muscle in exercise.muscles) VxPill(label: muscle.label, dense: true, color: c.lime),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'EQUIPMENT',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.3,
                              color: c.textTertiary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final gear in exercise.equipment) VxPill(label: gear.label, dense: true, color: Vx.cyan),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    LearnMoreSection(guide: guide),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 12 + MediaQuery.paddingOf(context).bottom),
                child: GlowButton(
                  label: 'Back to workout',
                  icon: Icons.arrow_back_rounded,
                  height: 52,
                  onPressed: () => _back(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
