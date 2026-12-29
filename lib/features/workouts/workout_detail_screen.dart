import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/body_map.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/prop_3d.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../core/widgets/vx_image.dart';
import '../../data/demo/exercise_demos.dart';
import '../../data/models/exercise.dart';
import '../../data/models/workout.dart';
import '../../data/seed/seed_exercises.dart';
import '../../state/actions.dart';
import '../../state/providers.dart';

class WorkoutDetailScreen extends ConsumerWidget {
  const WorkoutDetailScreen({super.key, required this.workoutId});

  final String workoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workout = ref.watch(workoutByIdProvider(workoutId));
    if (workout == null) {
      return _WorkoutNotFound(onBack: () => context.canPop() ? context.pop() : context.go('/workouts'));
    }
    final c = context.c;
    final savedIds = ref.watch(savedProvider.select((s) => s.savedWorkoutIds));
    final favIds = ref.watch(savedProvider.select((s) => s.favoriteExerciseIds));
    final isSaved = savedIds.contains(workout.id);
    final accent = categoryColor(c, workout.category);

    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        ambient: false,
        child: Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 360,
                  backgroundColor: c.bg,
                  surfaceTintColor: Colors.transparent,
                  leadingWidth: 68,
                  leading: Center(
                    child: VxIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back',
                      onTap: () => context.canPop() ? context.pop() : context.go('/workouts'),
                    ),
                  ),
                  actions: [
                    if (workout.isCustom)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: VxIconButton(
                          icon: Icons.delete_outline_rounded,
                          tooltip: 'Delete custom workout',
                          onTap: () => _confirmDelete(context, ref, workout),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: VxIconButton(
                        icon: isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        tooltip: isSaved ? 'Remove from saved' : 'Save workout',
                        color: isSaved ? c.lime : null,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          ref.read(savedProvider.notifier).toggleSavedWorkout(workout.id);
                          showVxToast(
                            context,
                            isSaved ? 'Removed from saved workouts' : 'Saved to your workouts',
                            icon: isSaved ? Icons.bookmark_remove_rounded : Icons.bookmark_added_rounded,
                          );
                        },
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.parallax,
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        VxImage(workout.cover, alignment: const Alignment(0, -0.25)),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.55),
                                Colors.black.withValues(alpha: 0.05),
                                c.bg.withValues(alpha: 0.75),
                                c.bg,
                              ],
                              stops: const [0.0, 0.32, 0.86, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 14,
                          child: Row(
                            children: [
                              if (workout.tag.isNotEmpty) ...[
                                VxPill(label: workout.tag, dense: true, solid: true, color: accent),
                                const SizedBox(width: 8),
                              ],
                              if (workout.isCustom) VxPill(label: 'CUSTOM', dense: true, solid: true, color: c.lime),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 140),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            VxPill(label: workout.category.label, icon: workout.category.icon, dense: true, color: accent),
                            const SizedBox(width: 8),
                            VxPill(label: workout.level.label, icon: workout.level.icon, dense: true, color: levelColor(c, workout.level)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(workout.title, style: context.t.displaySmall!.copyWith(fontSize: 31, height: 1.06)),
                        const SizedBox(height: 10),
                        Text(
                          workout.tagline,
                          style: context.t.bodyLarge!.copyWith(color: c.textSecondary, fontSize: 15),
                        ),
                        const SizedBox(height: 20),
                        _StatsRow(workout: workout),
                        const SizedBox(height: 24),
                        Text(workout.description, style: context.t.bodyMedium!.copyWith(color: c.textSecondary, height: 1.6)),
                        const SizedBox(height: 28),

                        // ── Muscles ──
                        const SectionHeader(overline: 'Target areas', title: 'Muscles worked', subtitle: 'Highlighted regions are trained in this session.'),
                        const SizedBox(height: 16),
                        VxPanel(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
                          child: Column(
                            children: [
                              BodyMapPair(active: workout.muscles, height: 188, accent: accentInk(c, accent)),
                              const SizedBox(height: 18),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final m in workout.muscles)
                                    VxPill(label: m.label, dense: true, color: accent, selected: true),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // ── Equipment ──
                        const SectionHeader(overline: 'What you need', title: 'Equipment'),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final e in workout.equipment)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: c.stroke),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(e.icon, size: 17, color: c.limeInk),
                                    const SizedBox(width: 8),
                                    Text(e.label, style: context.t.titleSmall!.copyWith(fontSize: 13)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 28),

                        // ── Exercise list ──
                        SectionHeader(
                          overline: workout.isCustom ? 'Your circuit' : 'Step by step',
                          title: 'Exercises',
                          subtitle: '${workout.exerciseCount} movements · ${workout.totalSets} sets total',
                        ),
                        const SizedBox(height: 14),
                        for (var i = 0; i < workout.exercises.length; i++) ...[
                          _ExerciseRow(
                            index: i,
                            prescription: workout.exercises[i],
                            favorite: favIds.contains(workout.exercises[i].exerciseId),
                            onTap: () => context.push('/exercises/${Uri.encodeComponent(workout.exercises[i].exerciseId)}'),
                            onInfo: () => _showExerciseSheet(context, ref, workout.exercises[i], i),
                          ),
                          const SizedBox(height: 10),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline_rounded, size: 14, color: c.textTertiary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Calorie burn is a model-based estimate for a typical session (${workout.estCalories} kcal). Your logged total adapts to the time and sets you actually complete.',
                                style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ── Sticky CTA ──
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(20, 26, 20, 16 + MediaQuery.paddingOf(context).bottom),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [c.bg.withValues(alpha: 0), c.bg.withValues(alpha: 0.94), c.bg],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GlowButton(
                        label: 'Start Workout',
                        icon: Icons.play_arrow_rounded,
                        height: 58,
                        onPressed: () => launchWorkout(ref, context, workout),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Pressable(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        ref.read(savedProvider.notifier).toggleSavedWorkout(workout.id);
                      },
                      scale: 0.92,
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: isSaved ? c.lime.withValues(alpha: c.isDark ? 0.18 : 0.24) : c.surfaceHigh,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isSaved ? c.lime.withValues(alpha: 0.6) : c.stroke),
                        ),
                        child: Icon(
                          isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                          color: isSaved ? c.limeInk : c.textSecondary,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Workout workout) async {
    final confirmed = await showVxConfirm(
      context,
      title: 'Delete this workout?',
      message: '"${workout.title}" will be permanently removed from your custom workouts. Your training history stays intact.',
      confirmLabel: 'Delete',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed || !context.mounted) return;
    ref.read(savedProvider.notifier).deleteCustomWorkout(workout.id);
    if (context.canPop()) context.pop();
    showVxToast(context, 'Custom workout deleted', icon: Icons.delete_sweep_rounded);
  }

  void _showExerciseSheet(BuildContext context, WidgetRef ref, WorkoutExercise prescription, int index) {
    showVxSheet<void>(
      context,
      (ctx) => _ExerciseSheet(
        prescription: prescription,
        index: index,
        onOpenDemo: () {
          Navigator.of(ctx).pop();
          context.push('/exercises/${Uri.encodeComponent(prescription.exerciseId)}');
        },
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final items = [
      (Icons.schedule_rounded, '${workout.durationMinutes}', 'min', 'Duration', c.lime),
      (Icons.local_fire_department_rounded, '${workout.estCalories}', 'kcal', 'Est. burn', Vx.ember),
      (Icons.format_list_numbered_rounded, '${workout.exerciseCount}', '', 'Exercises', Vx.cyan),
      (Icons.layers_rounded, '${workout.totalSets}', '', 'Sets', Vx.violet),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 12, 8, 12),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.stroke),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(items[i].$1, size: 17, color: accentInk(c, items[i].$5)),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(items[i].$2, style: VxType.numeric(c, size: 20)),
                        if (items[i].$3.isNotEmpty) ...[
                          const SizedBox(width: 2),
                          Text(items[i].$3, style: context.t.bodySmall!.copyWith(fontSize: 10.5, fontWeight: FontWeight.w700)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(items[i].$4, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodySmall!.copyWith(fontSize: 10.5)),
                ],
              ),
            ),
          ),
          if (i != items.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({
    required this.index,
    required this.prescription,
    required this.favorite,
    required this.onTap,
    required this.onInfo,
  });

  final int index;
  final WorkoutExercise prescription;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final exercise = exerciseSeedMap[prescription.exerciseId] ?? seedExercises.first;
    final hasDemo = demoForExercise(prescription.exerciseId) != null;
    return VxPanel(
      onTap: onTap,
      radius: 22,
      shadow: false,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: SizedBox(
              width: 66,
              height: 66,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VxImage(exercise.image),
                  Positioned(
                    left: 6,
                    top: 6,
                    child: Container(
                      width: 21,
                      height: 21,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(7)),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(fontFamily: 'Sora', fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ),
                  if (hasDemo)
                    Positioned(
                      right: 5,
                      bottom: 5,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Vx.lime,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black.withValues(alpha: 0.35)),
                        ),
                        child: const Icon(Icons.play_arrow_rounded, size: 15, color: Vx.ink),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleMedium!.copyWith(fontSize: 14.5)),
                const SizedBox(height: 4),
                Text(
                  exercise.muscles.take(3).map((m) => m.label).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.t.bodySmall!.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    _MiniChip(label: '${prescription.sets} sets'),
                    const SizedBox(width: 5),
                    _MiniChip(label: prescription.reps),
                    const SizedBox(width: 5),
                    _MiniChip(label: '${prescription.restSeconds}s rest'),
                  ],
                ),
              ],
            ),
          ),
          if (favorite)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(Icons.star_rounded, size: 17, color: c.amber),
            ),
          Pressable(
            onTap: onInfo,
            scale: 0.9,
            child: Tooltip(
              message: 'Quick view',
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(Icons.info_outline_rounded, size: 20, color: c.textTertiary),
              ),
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 22, color: c.textTertiary),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
        decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: BorderRadius.circular(7)),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontFamily: 'Manrope', fontSize: 10.5, fontWeight: FontWeight.w800, color: c.textSecondary),
        ),
      ),
    );
  }
}

class _ExerciseSheet extends ConsumerWidget {
  const _ExerciseSheet({required this.prescription, required this.index, required this.onOpenDemo});

  final WorkoutExercise prescription;
  final int index;
  final VoidCallback onOpenDemo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final exercise = exerciseSeedMap[prescription.exerciseId] ?? seedExercises.first;
    final favorite = ref.watch(savedProvider.select((s) => s.favoriteExerciseIds.contains(exercise.id)));

    return VxSheet(
      title: exercise.name,
      subtitle: 'Exercise ${index + 1} · ${exercise.muscles.map((m) => m.label).join(', ')}',
      trailing: VxIconButton(icon: Icons.close_rounded, size: 40, iconSize: 19, onTap: () => Navigator.of(context).pop()),
      contentPadding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 188,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VxImage(exercise.image),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 14,
                    child: Row(
                      children: [
                        for (final e in exercise.equipment.take(2)) ...[
                          Container(
                            margin: const EdgeInsets.only(right: 7),
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                            ),
                            child: Text(
                              e.shortLabel,
                              style: const TextStyle(fontFamily: 'Manrope', fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Pressable(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ref.read(savedProvider.notifier).toggleFavoriteExercise(exercise.id);
                          },
                          scale: 0.9,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                            decoration: BoxDecoration(
                              color: favorite ? Vx.lime : Colors.black.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(favorite ? Icons.star_rounded : Icons.star_border_rounded, size: 16, color: favorite ? Vx.ink : Colors.white),
                                const SizedBox(width: 5),
                                Text(
                                  favorite ? 'Favourite' : 'Favourite',
                                  style: TextStyle(fontFamily: 'Manrope', fontSize: 11.5, fontWeight: FontWeight.w800, color: favorite ? Vx.ink : Colors.white),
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
            ),
          ),
          const SizedBox(height: 18),
          GlowButton(
            label: demoForExercise(prescription.exerciseId) != null ? 'Watch guided demo' : 'Open exercise guide',
            icon: demoForExercise(prescription.exerciseId) != null ? Icons.smart_display_rounded : Icons.menu_book_rounded,
            height: 50,
            radius: 18,
            onPressed: onOpenDemo,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _PrescriptionTile(label: 'SETS', value: '${prescription.sets}')),
              const SizedBox(width: 10),
              Expanded(child: _PrescriptionTile(label: 'TARGET REPS', value: prescription.reps)),
              const SizedBox(width: 10),
              Expanded(child: _PrescriptionTile(label: 'REST', value: '${prescription.restSeconds}s')),
            ],
          ),
          if (prescription.note != null && prescription.note!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.lime.withValues(alpha: c.isDark ? 0.08 : 0.14),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.lime.withValues(alpha: 0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.sticky_note_2_rounded, size: 18, color: c.limeInk),
                  const SizedBox(width: 10),
                  Expanded(child: Text(prescription.note!, style: context.t.bodySmall!.copyWith(color: c.textPrimary))),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          Text('HOW TO PERFORM', style: VxType.overline(c, size: 9.5, spacing: 1.4)),
          const SizedBox(height: 12),
          for (var i = 0; i < exercise.steps.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.surfaceHigh, shape: BoxShape.circle, border: Border.all(color: c.stroke)),
                  child: Text('${i + 1}', style: VxType.numeric(c, size: 11.5, color: c.textSecondary)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(exercise.steps[i], style: context.t.bodyMedium!.copyWith(color: c.textPrimary, height: 1.5)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: c.isDark ? [const Color(0xFF1C2333), const Color(0xFF121622)] : [Colors.white, const Color(0xFFF5F8EE)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: c.stroke),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const VxProp(type: VxPropType.kettlebell, size: 50, accent: Vx.cyan),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('COACH\'S TIP', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: c.cyan)),
                      const SizedBox(height: 6),
                      Text(exercise.tip, style: context.t.bodySmall!.copyWith(color: c.textPrimary, height: 1.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class _PrescriptionTile extends StatelessWidget {
  const _PrescriptionTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.stroke)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: VxType.overline(c, size: 8.5, spacing: 1.2, color: c.textTertiary)),
          const SizedBox(height: 5),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: VxType.numeric(c, size: 18))),
        ],
      ),
    );
  }
}

class _WorkoutNotFound extends StatelessWidget {
  const _WorkoutNotFound({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      body: VxBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const VxProp(type: VxPropType.plate, size: 110),
                  const SizedBox(height: 18),
                  Text('Workout not found', style: context.t.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    'This workout may have been removed or belongs to a newer version of your library.',
                    textAlign: TextAlign.center,
                    style: context.t.bodyMedium!.copyWith(color: c.textSecondary),
                  ),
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
