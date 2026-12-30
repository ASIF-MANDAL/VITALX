import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../core/widgets/vx_banner_ad.dart';
import '../../data/models/enums.dart';
import '../../state/providers.dart';
import 'widgets/workout_cards.dart';

class WorkoutsScreen extends ConsumerStatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  ConsumerState<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends ConsumerState<WorkoutsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: ref.read(workoutFilterProvider).query);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final filter = ref.watch(workoutFilterProvider);
    final workouts = ref.watch(filteredWorkoutsProvider);
    final saved = ref.watch(savedProvider.select((s) => s.savedWorkoutIds));
    final libraryIds = ref.watch(libraryProvider.select((list) => list.map((w) => w.id).toSet()));
    final savedCount = saved.where(libraryIds.contains).length;

    return VxBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: SectionHeader(
                overline: 'Train with intent',
                title: 'Workout Library',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VxIconButton(
                      icon: Icons.bookmark_border_rounded,
                      tooltip: 'Saved workouts',
                      badge: savedCount > 0,
                      onTap: () => context.push('/workouts/saved'),
                    ),
                    const SizedBox(width: 10),
                    VxIconButton(
                      icon: Icons.add_rounded,
                      tooltip: 'Create workout',
                      filled: true,
                      onTap: () => context.push('/workouts/create'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: kPagePadding,
              child: TextField(
                controller: _searchController,
                onChanged: (v) => ref.read(workoutFilterProvider.notifier).setQuery(v),
                textInputAction: TextInputAction.search,
                style: context.t.titleSmall!.copyWith(fontWeight: FontWeight.w600, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search workouts, muscles, equipment',
                  prefixIcon: const Icon(Icons.search_rounded, size: 21),
                  suffixIcon: filter.query.isNotEmpty
                      ? Pressable(
                          onTap: () {
                            _searchController.clear();
                            ref.read(workoutFilterProvider.notifier).setQuery('');
                          },
                          child: const Icon(Icons.close_rounded, size: 19),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: kPagePadding,
                physics: const BouncingScrollPhysics(),
                children: [
                  VxPill(
                    label: 'All',
                    icon: Icons.grid_view_rounded,
                    selected: filter.category == null,
                    solid: filter.category == null,
                    onTap: () => ref.read(workoutFilterProvider.notifier).setCategory(null),
                  ),
                  for (final cat in WorkoutCategory.values) ...[
                    const SizedBox(width: 8),
                    VxPill(
                      label: cat.shortLabel,
                      icon: cat.icon,
                      selected: filter.category == cat,
                      solid: filter.category == cat,
                      onTap: () => ref
                          .read(workoutFilterProvider.notifier)
                          .setCategory(filter.category == cat ? null : cat),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: kPagePadding,
              child: Row(
                children: [
                  Text(
                    '${workouts.length} ${workouts.length == 1 ? 'workout' : 'workouts'}',
                    style: context.t.bodySmall!.copyWith(fontWeight: FontWeight.w700, color: c.textSecondary),
                  ),
                  const Spacer(),
                  if (filter.hasAny)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: VxPill(
                        label: 'Clear',
                        icon: Icons.restart_alt_rounded,
                        dense: true,
                        onTap: () {
                          _searchController.clear();
                          ref.read(workoutFilterProvider.notifier).clear();
                        },
                      ),
                    ),
                  Pressable(
                    onTap: () => _showFilterSheet(context),
                    scale: 0.95,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: filter.activeFilterCount > 0 ? c.lime : c.surfaceHigh,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: filter.activeFilterCount > 0 ? c.lime : c.stroke),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.tune_rounded, size: 15, color: filter.activeFilterCount > 0 ? Vx.ink : c.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            filter.activeFilterCount > 0 ? 'Filters · ${filter.activeFilterCount}' : 'Filters',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: filter.activeFilterCount > 0 ? Vx.ink : c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (filter.activeFilterCount > 0) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: kPagePadding,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    if (filter.level != null) ...[
                      _ActiveFilter(label: filter.level!.label, onRemove: () => ref.read(workoutFilterProvider.notifier).setLevel(null)),
                      const SizedBox(width: 8),
                    ],
                    if (filter.duration != DurationBucket.any) ...[
                      _ActiveFilter(label: filter.duration.label, onRemove: () => ref.read(workoutFilterProvider.notifier).setDuration(DurationBucket.any)),
                      const SizedBox(width: 8),
                    ],
                    if (filter.muscle != null)
                      _ActiveFilter(label: filter.muscle!.label, onRemove: () => ref.read(workoutFilterProvider.notifier).setMuscle(null)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Expanded(
              child: workouts.isEmpty
                  ? _EmptyLibrary(
                      hasFilters: filter.hasAny,
                      onClear: () {
                        _searchController.clear();
                        ref.read(workoutFilterProvider.notifier).clear();
                      },
                      onCreate: () => context.push('/workouts/create'),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, kBottomNavSpace),
                      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                      itemCount: workouts.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        // The single limited banner lives at the end of the
                        // library, away from primary actions and off during
                        // onboarding, active workouts, ad-free passes and after
                        // "Remove ads forever".
                        if (index == workouts.length) return const VxBannerAd();
                        final w = workouts[index];
                        return WorkoutTile(
                          workout: w,
                          saved: saved.contains(w.id),
                          onToggleSave: () => ref.read(savedProvider.notifier).toggleSavedWorkout(w.id),
                          onTap: () => context.push('/workouts/${w.id}'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showVxSheet<void>(context, (ctx) {
      return Consumer(
        builder: (ctx, ref, _) {
          final c = ctx.c;
          final filter = ref.watch(workoutFilterProvider);
          final notifier = ref.read(workoutFilterProvider.notifier);
          final count = ref.watch(filteredWorkoutsProvider).length;
          return VxSheet(
            title: 'Refine workouts',
            subtitle: 'Stack filters to find exactly the session you need.',
            trailing: VxIconButton(icon: Icons.close_rounded, size: 40, iconSize: 19, onTap: () => Navigator.of(ctx).pop()),
            footer: Row(
              children: [
                Expanded(
                  child: GlowButton(
                    label: 'Reset',
                    variant: GlowButtonVariant.ghost,
                    height: 52,
                    onPressed: filter.activeFilterCount == 0 ? null : notifier.clear,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: GlowButton(
                    label: 'Show $count ${count == 1 ? 'workout' : 'workouts'}',
                    height: 52,
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FilterGroup(
                  title: 'DIFFICULTY',
                  children: [
                    for (final level in ExperienceLevel.values)
                      VxPill(
                        label: level.label,
                        icon: level.icon,
                        selected: filter.level == level,
                        color: levelColor(c, level),
                        onTap: () => notifier.setLevel(filter.level == level ? null : level),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                _FilterGroup(
                  title: 'DURATION',
                  children: [
                    for (final bucket in DurationBucket.values)
                      VxPill(
                        label: bucket.label,
                        selected: filter.duration == bucket,
                        onTap: () => notifier.setDuration(bucket),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                _FilterGroup(
                  title: 'MUSCLE GROUP',
                  children: [
                    for (final muscle in MuscleGroup.values)
                      VxPill(
                        label: muscle.label,
                        selected: filter.muscle == muscle,
                        color: Vx.cyan,
                        onTap: () => notifier.setMuscle(filter.muscle == muscle ? null : muscle),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    });
  }
}

class _FilterGroup extends StatelessWidget {
  const _FilterGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: VxType.overline(c, size: 9.5, spacing: 1.4)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 9, children: children),
      ],
    );
  }
}

class _ActiveFilter extends StatelessWidget {
  const _ActiveFilter({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onRemove,
      scale: 0.94,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: c.lime.withValues(alpha: c.isDark ? 0.14 : 0.2),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: c.lime.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(fontFamily: 'Manrope', fontSize: 11.5, fontWeight: FontWeight.w800, color: c.limeInk)),
            const SizedBox(width: 5),
            Icon(Icons.close_rounded, size: 14, color: c.limeInk),
          ],
        ),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.hasFilters, required this.onClear, required this.onCreate});

  final bool hasFilters;
  final VoidCallback onClear;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(30, 50, 30, 120),
      children: [
        Container(
          width: 88,
          height: 88,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.surfaceHigh,
            shape: BoxShape.circle,
            border: Border.all(color: c.stroke),
          ),
          child: Icon(Icons.search_off_rounded, size: 38, color: c.textTertiary),
        ),
        const SizedBox(height: 22),
        Text(
          hasFilters ? 'No workouts match those filters' : 'Your library is empty',
          textAlign: TextAlign.center,
          style: context.t.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          hasFilters
              ? 'Try removing a filter or searching for a different muscle group, equipment or style.'
              : 'Create your own custom session to get started.',
          textAlign: TextAlign.center,
          style: context.t.bodyMedium,
        ),
        const SizedBox(height: 22),
        Center(
          child: GlowButton(
            label: hasFilters ? 'Reset filters' : 'Create a workout',
            icon: hasFilters ? Icons.restart_alt_rounded : Icons.add_rounded,
            expanded: false,
            height: 52,
            onPressed: hasFilters ? onClear : onCreate,
          ),
        ),
      ],
    );
  }
}
