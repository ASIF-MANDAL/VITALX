import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/prop_3d.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../data/models/workout.dart';
import '../../state/providers.dart';
import 'widgets/workout_cards.dart';

class SavedWorkoutsScreen extends ConsumerStatefulWidget {
  const SavedWorkoutsScreen({super.key});

  @override
  ConsumerState<SavedWorkoutsScreen> createState() => _SavedWorkoutsScreenState();
}

class _SavedWorkoutsScreenState extends ConsumerState<SavedWorkoutsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final savedIds = ref.watch(savedProvider.select((s) => s.savedWorkoutIds));
    final library = ref.watch(libraryProvider);
    final savedWorkouts = library.where((w) => savedIds.contains(w.id)).toList();
    final customWorkouts = ref.watch(savedProvider.select((s) => s.customWorkouts));

    final List<Workout> visible = _tab == 0 ? savedWorkouts : customWorkouts;

    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 20, 0),
                child: Row(
                  children: [
                    VxIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back',
                      onTap: () => context.canPop() ? context.pop() : context.go('/workouts'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('YOUR COLLECTION', style: VxType.overline(c, size: 9.5, spacing: 1.5, color: c.limeInk)),
                          const SizedBox(height: 3),
                          Text('Saved & Custom', style: context.t.headlineMedium!.copyWith(fontSize: 22)),
                        ],
                      ),
                    ),
                    VxIconButton(
                      icon: Icons.add_rounded,
                      tooltip: 'Create workout',
                      filled: true,
                      onTap: () => context.push('/workouts/create'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: kPagePadding,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: c.surfaceHigh,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: c.stroke),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SegmentButton(
                          label: 'Saved',
                          count: savedWorkouts.length,
                          selected: _tab == 0,
                          onTap: () => setState(() => _tab = 0),
                        ),
                      ),
                      Expanded(
                        child: _SegmentButton(
                          label: 'My Workouts',
                          count: customWorkouts.length,
                          selected: _tab == 1,
                          onTap: () => setState(() => _tab = 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: visible.isEmpty
                    ? _EmptyState(
                        tab: _tab,
                        onBrowse: () => context.go('/workouts'),
                        onCreate: () => context.push('/workouts/create'),
                      )
                    : ListView(
                        padding: EdgeInsets.fromLTRB(20, 10, 20, 30 + MediaQuery.paddingOf(context).bottom),
                        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                        children: [
                          if (_tab == 1) ...[
                            _StudioBanner(onTap: () => context.push('/workouts/create')),
                            const SizedBox(height: 14),
                          ],
                          for (final w in visible) ...[
                            WorkoutTile(
                              workout: w,
                              saved: savedIds.contains(w.id),
                              onTap: () => context.push('/workouts/${w.id}'),
                              onToggleSave: _tab == 0
                                  ? () {
                                      ref.read(savedProvider.notifier).toggleSavedWorkout(w.id);
                                      showVxToast(context, 'Removed from saved workouts', icon: Icons.bookmark_remove_rounded);
                                    }
                                  : null,
                              onDelete: _tab == 1 ? () => _confirmDelete(w) : null,
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Workout workout) async {
    final confirmed = await showVxConfirm(
      context,
      title: 'Delete "${workout.title}"?',
      message: 'This custom workout will be removed permanently. Past sessions in your history are kept.',
      confirmLabel: 'Delete',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed || !mounted) return;
    ref.read(savedProvider.notifier).deleteCustomWorkout(workout.id);
    showVxToast(context, 'Custom workout deleted', icon: Icons.delete_sweep_rounded);
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({required this.label, required this.count, required this.selected, required this.onTap});

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      scale: 0.96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? c.lime : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w800, color: selected ? Vx.ink : c.textSecondary),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: selected ? Vx.ink.withValues(alpha: 0.14) : c.surfaceHigher,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Vx.ink : c.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudioBanner extends StatelessWidget {
  const _StudioBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: c.isDark ? [const Color(0xFF1E2714), const Color(0xFF12161F)] : [const Color(0xFFF1FFD6), Colors.white],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: c.lime.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WORKOUT STUDIO', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: c.limeInk)),
                  const SizedBox(height: 5),
                  Text('Build your own session', style: context.t.titleLarge!.copyWith(fontSize: 17)),
                  const SizedBox(height: 4),
                  Text('Pick exercises, tune sets and rest, save it to your library.', style: context.t.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const VxProp(type: VxPropType.kettlebell, size: 62),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.tab, required this.onBrowse, required this.onCreate});

  final int tab;
  final VoidCallback onBrowse;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final isSaved = tab == 0;
    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(30, 40, 30, 60),
      children: [
        Center(
          child: SizedBox(
            height: 150,
            width: 190,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [c.lime.withValues(alpha: c.isDark ? 0.16 : 0.26), c.lime.withValues(alpha: 0)]),
                  ),
                ),
                VxProp(type: isSaved ? VxPropType.plate : VxPropType.dumbbell, size: 124, accent: c.lime),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          isSaved ? 'Nothing saved yet' : 'No custom workouts yet',
          textAlign: TextAlign.center,
          style: context.t.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          isSaved
              ? 'Tap the bookmark on any workout to keep it here for quick access before your next session.'
              : 'Use the Workout Studio to combine your favourite exercises into a session that fits your goals and schedule.',
          textAlign: TextAlign.center,
          style: context.t.bodyMedium,
        ),
        const SizedBox(height: 22),
        GlowButton(
          label: isSaved ? 'Explore workouts' : 'Open Workout Studio',
          icon: isSaved ? Icons.explore_rounded : Icons.add_rounded,
          expanded: false,
          onPressed: isSaved ? onBrowse : onCreate,
        ),
      ],
    );
  }
}
