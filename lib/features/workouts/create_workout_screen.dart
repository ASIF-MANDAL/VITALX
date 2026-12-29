import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/prop_3d.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../core/widgets/vx_image.dart';
import '../../data/models/enums.dart';
import '../../data/models/exercise.dart';
import '../../data/models/workout.dart';
import '../../data/seed/seed_exercises.dart';
import '../../state/actions.dart';
import '../../state/providers.dart';

class _CoverOption {
  const _CoverOption(this.asset, this.label);
  final String asset;
  final String label;
}

const List<_CoverOption> _coverOptions = [
  _CoverOption('assets/images/img_deadlift_dark.jpg', 'Iron'),
  _CoverOption('assets/images/img_boxing.jpg', 'Combat'),
  _CoverOption('assets/images/img_ropes.jpg', 'Engine'),
  _CoverOption('assets/images/img_squat_barbell.jpg', 'Strength'),
  _CoverOption('assets/images/img_yoga_sunset.jpg', 'Flow'),
  _CoverOption('assets/images/img_runners.jpg', 'Run'),
  _CoverOption('assets/images/img_dumbbell_row.jpg', 'Dumbbell'),
  _CoverOption('assets/images/img_pullup_back.jpg', 'Pull'),
];

class CreateWorkoutScreen extends ConsumerStatefulWidget {
  const CreateWorkoutScreen({super.key});

  @override
  ConsumerState<CreateWorkoutScreen> createState() => _CreateWorkoutScreenState();
}

class _CreateWorkoutScreenState extends ConsumerState<CreateWorkoutScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  WorkoutCategory _category = WorkoutCategory.strength;
  late ExperienceLevel _level = ref.read(profileProvider).experience;
  String _cover = _coverOptions.first.asset;
  List<WorkoutExercise> _items = [];
  bool _showErrors = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  int get _totalSets => _items.fold(0, (sum, e) => sum + e.sets);

  Set<MuscleGroup> get _muscles {
    final out = <MuscleGroup>{};
    for (final item in _items) {
      final ex = exerciseSeedMap[item.exerciseId];
      if (ex != null) out.addAll(ex.muscles);
    }
    return out;
  }

  Set<Equipment> get _equipment {
    final out = <Equipment>{};
    for (final item in _items) {
      final ex = exerciseSeedMap[item.exerciseId];
      if (ex != null) out.addAll(ex.equipment);
    }
    if (out.isEmpty) out.add(Equipment.bodyweight);
    return out;
  }

  int get _durationMinutes {
    var seconds = 0;
    for (final item in _items) {
      seconds += item.sets * (40 + item.restSeconds);
    }
    return (seconds / 60).round().clamp(5, 180);
  }

  int get _estCalories {
    if (_items.isEmpty) return 0;
    final weightKg = ref.read(profileProvider).weightKg;
    var metSum = 0.0;
    var metCount = 0;
    for (final item in _items) {
      final ex = exerciseSeedMap[item.exerciseId];
      if (ex == null) continue;
      metSum += ex.met;
      metCount++;
    }
    final met = metCount == 0 ? 5.0 : metSum / metCount;
    final kcal = met * 3.5 * weightKg / 200.0 * _durationMinutes;
    return ((kcal / 5).round() * 5).clamp(20, 3000);
  }

  Future<void> _addExercises() async {
    final result = await showVxSheet<List<Exercise>>(
      context,
      (ctx) => _ExercisePickerSheet(
        initialSelected: _items.map((e) => e.exerciseId).toSet(),
      ),
    );
    if (result == null || !mounted) return;
    final selectedIds = result.map((e) => e.id).toSet();
    setState(() {
      final kept = _items.where((it) => selectedIds.contains(it.exerciseId)).toList();
      final keptIds = kept.map((it) => it.exerciseId).toSet();
      final added = [
        for (final ex in result)
          if (!keptIds.contains(ex.id))
            WorkoutExercise(exerciseId: ex.id, sets: 3, reps: '10', restSeconds: 45),
      ];
      _items = [...kept, ...added];
    });
  }

  void _updateItem(int index, WorkoutExercise next) {
    setState(() => _items[index] = next);
  }

  void _removeItem(int index) {
    setState(() => _items.removeAt(index));
  }

  void _moveItem(int index, int delta) {
    final target = index + delta;
    if (target < 0 || target >= _items.length) return;
    setState(() {
      final item = _items.removeAt(index);
      _items.insert(target, item);
    });
    HapticFeedback.selectionClick();
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty || _items.isEmpty) {
      setState(() => _showErrors = true);
      showVxToast(
        context,
        title.isEmpty ? 'Give your workout a name first' : 'Add at least one exercise',
        icon: Icons.error_outline_rounded,
        error: true,
      );
      return;
    }
    final now = DateTime.now();
    final muscles = _muscles.toList();
    final description = _descController.text.trim().isNotEmpty
        ? _descController.text.trim()
        : 'A custom ${_category.label.toLowerCase()} session with ${_items.length} ${_items.length == 1 ? 'movement' : 'movements'} and $_totalSets sets, built by you in Workout Studio.';
    final workout = Workout(
      id: 'custom-${now.microsecondsSinceEpoch}',
      title: title,
      tagline: 'Your custom ${_category.shortLabel.toLowerCase()} session.',
      description: description,
      category: _category,
      level: _level,
      durationMinutes: _durationMinutes,
      estCalories: _estCalories,
      muscles: muscles.isEmpty ? const [MuscleGroup.core] : muscles,
      equipment: _equipment.toList(),
      exercises: List<WorkoutExercise>.unmodifiable(_items),
      cover: _cover,
      tag: 'CUSTOM',
      isCustom: true,
      createdAt: now,
    );
    ref.read(savedProvider.notifier).addCustomWorkout(workout);
    final unlocked = syncAchievements(ref);
    HapticFeedback.mediumImpact();
    showVxToast(
      context,
      unlocked.isEmpty ? 'Workout saved to My Workouts' : 'Workout saved · Achievement unlocked: ${unlocked.first.title}',
      icon: Icons.check_circle_rounded,
    );
    if (context.canPop()) {
      context.pop();
    }
    context.push('/workouts/${workout.id}');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final titleEmpty = _showErrors && _titleController.text.trim().isEmpty;
    final noExercises = _showErrors && _items.isEmpty;

    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        ambient: false,
        child: SafeArea(
          child: Column(
            children: [
              // Header.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 20, 10),
                child: Row(
                  children: [
                    VxIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Close',
                      onTap: () => context.canPop() ? context.pop() : context.go('/workouts'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('WORKOUT STUDIO', style: VxType.overline(c, size: 9.5, spacing: 1.5, color: c.limeInk)),
                          const SizedBox(height: 3),
                          Text('Create a workout', style: context.t.headlineMedium!.copyWith(fontSize: 22)),
                        ],
                      ),
                    ),
                    const VxProp(type: VxPropType.dumbbell, size: 46),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    // Cover picker.
                    ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: SizedBox(
                        height: 170,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              child: VxImage(_cover, key: ValueKey(_cover)),
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.82)],
                                  stops: const [0.35, 1.0],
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
                                  Text('CHOOSE A COVER', style: VxType.overline(c, size: 9, spacing: 1.4, color: Vx.lime)),
                                  const SizedBox(height: 9),
                                  SizedBox(
                                    height: 52,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      physics: const BouncingScrollPhysics(),
                                      itemCount: _coverOptions.length,
                                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                                      itemBuilder: (context, index) {
                                        final option = _coverOptions[index];
                                        final selected = _cover == option.asset;
                                        return Pressable(
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _cover = option.asset);
                                          },
                                          scale: 0.94,
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 200),
                                            width: 52,
                                            height: 52,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(14),
                                              border: Border.all(color: selected ? Vx.lime : Colors.white.withValues(alpha: 0.2), width: selected ? 2.4 : 1),
                                            ),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(12),
                                              child: Stack(
                                                fit: StackFit.expand,
                                                children: [
                                                  VxImage(option.asset),
                                                  if (selected)
                                                    ColoredBox(
                                                      color: Colors.black.withValues(alpha: 0.3),
                                                      child: const Icon(Icons.check_rounded, color: Vx.lime, size: 22),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Title & description.
                    Row(
                      children: [
                        Text('WORKOUT NAME', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: titleEmpty ? c.danger : null)),
                        if (titleEmpty) ...[
                          const SizedBox(width: 8),
                          Text('Required', style: context.t.bodySmall!.copyWith(color: c.danger)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _titleController,
                      maxLength: 36,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => setState(() {}),
                      style: context.t.titleMedium!.copyWith(fontSize: 15.5),
                      decoration: InputDecoration(
                        hintText: 'e.g. Monday Power Hour',
                        counterText: '',
                        prefixIcon: const Icon(Icons.edit_rounded, size: 19),
                        enabledBorder: titleEmpty
                            ? OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c.danger, width: 1.3))
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _descController,
                      maxLines: 3,
                      maxLength: 220,
                      textCapitalization: TextCapitalization.sentences,
                      style: context.t.bodyMedium!.copyWith(color: c.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Description or notes (optional) — what is this session for?',
                        alignLabelWithHint: true,
                        counterStyle: TextStyle(fontSize: 10.5),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Category.
                    Text('CATEGORY', style: VxType.overline(c, size: 9.5, spacing: 1.4)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 9,
                      children: [
                        for (final cat in WorkoutCategory.values)
                          VxPill(
                            label: cat.shortLabel,
                            icon: cat.icon,
                            selected: _category == cat,
                            solid: _category == cat,
                            color: _category == cat ? categoryColor(c, cat) : null,
                            onTap: () => setState(() => _category = cat),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Difficulty.
                    Text('DIFFICULTY', style: VxType.overline(c, size: 9.5, spacing: 1.4)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final lvl in ExperienceLevel.values) ...[
                          Expanded(
                            child: Pressable(
                              onTap: () => setState(() => _level = lvl),
                              scale: 0.96,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: _level == lvl ? levelColor(c, lvl).withValues(alpha: c.isDark ? 0.2 : 0.24) : c.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: _level == lvl ? levelColor(c, lvl).withValues(alpha: 0.7) : c.stroke, width: _level == lvl ? 1.4 : 1),
                                ),
                                child: Column(
                                  children: [
                                    Icon(lvl.icon, size: 18, color: _level == lvl ? accentInk(c, levelColor(c, lvl)) : c.textTertiary),
                                    const SizedBox(height: 5),
                                    Text(
                                      lvl.label,
                                      style: TextStyle(
                                        fontFamily: 'Manrope',
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: _level == lvl ? accentInk(c, levelColor(c, lvl)) : c.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (lvl != ExperienceLevel.values.last) const SizedBox(width: 10),
                        ],
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Exercises.
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('EXERCISES', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: noExercises ? c.danger : null)),
                              const SizedBox(height: 3),
                              Text(
                                _items.isEmpty ? 'Add movements from the VITALX library.' : '${_items.length} selected · $_totalSets sets · tap arrows to reorder',
                                style: context.t.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Pressable(
                          onTap: _addExercises,
                          scale: 0.95,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                            decoration: BoxDecoration(color: c.lime, borderRadius: BorderRadius.circular(100)),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add_rounded, size: 17, color: Vx.ink),
                                SizedBox(width: 4),
                                Text('Add', style: TextStyle(fontFamily: 'Manrope', fontSize: 12.5, fontWeight: FontWeight.w800, color: Vx.ink)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_items.isEmpty)
                      Pressable(
                        onTap: _addExercises,
                        scale: 0.985,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 18),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: noExercises ? c.danger.withValues(alpha: 0.6) : c.stroke),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.playlist_add_rounded, size: 34, color: noExercises ? c.danger : c.textTertiary),
                              const SizedBox(height: 10),
                              Text('Add your first exercise', style: context.t.titleMedium),
                              const SizedBox(height: 4),
                              Text(
                                noExercises
                                    ? 'A workout needs at least one exercise before it can be saved.'
                                    : 'Browse 57 movements, filter by favourites, and set your own reps.',
                                textAlign: TextAlign.center,
                                style: context.t.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < _items.length; i++) ...[
                        _ExerciseEditorCard(
                          key: ValueKey('${_items[i].exerciseId}-$i'),
                          index: i,
                          total: _items.length,
                          item: _items[i],
                          onChanged: (next) => _updateItem(i, next),
                          onRemove: () => _removeItem(i),
                          onMoveUp: i == 0 ? null : () => _moveItem(i, -1),
                          onMoveDown: i == _items.length - 1 ? null : () => _moveItem(i, 1),
                        ),
                        const SizedBox(height: 10),
                      ],
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 14, color: c.textTertiary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Duration and calorie burn update automatically from your sets and rest times. Calories are a model-based estimate using exercise intensity (MET) and your body weight.',
                            style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Bottom summary + save.
              Container(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 12 + MediaQuery.paddingOf(context).bottom),
                decoration: BoxDecoration(
                  color: c.bgAlt,
                  border: Border(top: BorderSide(color: c.stroke)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _SummaryChip(icon: Icons.schedule_rounded, value: '$_durationMinutes min', label: 'Duration')),
                        Expanded(child: _SummaryChip(icon: Icons.local_fire_department_rounded, value: '$_estCalories kcal', label: 'Est. burn')),
                        Expanded(child: _SummaryChip(icon: Icons.fitness_center_rounded, value: '${_items.length} moves', label: '$_totalSets sets')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GlowButton(
                      label: 'Save Workout',
                      icon: Icons.check_rounded,
                      onPressed: _save,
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

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: c.limeInk),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontFamily: 'Sora', fontSize: 13.5, fontWeight: FontWeight.w700, color: Vx.lime, height: 1.1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(label, style: context.t.bodySmall!.copyWith(fontSize: 10.5)),
      ],
    );
  }
}

class _ExerciseEditorCard extends StatefulWidget {
  const _ExerciseEditorCard({
    super.key,
    required this.index,
    required this.total,
    required this.item,
    required this.onChanged,
    required this.onRemove,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final int index;
  final int total;
  final WorkoutExercise item;
  final ValueChanged<WorkoutExercise> onChanged;
  final VoidCallback onRemove;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  @override
  State<_ExerciseEditorCard> createState() => _ExerciseEditorCardState();
}

class _ExerciseEditorCardState extends State<_ExerciseEditorCard> {
  late final TextEditingController _repsController = TextEditingController(text: widget.item.reps);

  @override
  void dispose() {
    _repsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final item = widget.item;
    final exercise = exerciseSeedMap[item.exerciseId] ?? seedExercises.first;

    return VxPanel(
      radius: 24,
      shadow: false,
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.lime, borderRadius: BorderRadius.circular(7)),
                child: Text('${widget.index + 1}', style: const TextStyle(fontFamily: 'Sora', fontSize: 10.5, fontWeight: FontWeight.w800, color: Vx.ink)),
              ),
              const SizedBox(width: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: SizedBox(width: 46, height: 46, child: VxImage(exercise.image)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exercise.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleMedium!.copyWith(fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(
                      exercise.muscles.take(2).map((m) => m.label).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.t.bodySmall!.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              _MiniIconButton(icon: Icons.keyboard_arrow_up_rounded, tooltip: 'Move up', onTap: widget.onMoveUp),
              _MiniIconButton(icon: Icons.keyboard_arrow_down_rounded, tooltip: 'Move down', onTap: widget.onMoveDown),
              _MiniIconButton(icon: Icons.close_rounded, tooltip: 'Remove exercise', onTap: widget.onRemove, danger: true),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: c.stroke),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniStepper(
                  label: 'SETS',
                  value: '${item.sets}',
                  onMinus: item.sets > 1 ? () => widget.onChanged(item.copyWith(sets: item.sets - 1)) : null,
                  onPlus: item.sets < 8 ? () => widget.onChanged(item.copyWith(sets: item.sets + 1)) : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  children: [
                    Text('REPS', style: VxType.overline(c, size: 8.5, spacing: 1.1, color: c.textTertiary)),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 36,
                      child: TextField(
                        controller: _repsController,
                        textAlign: TextAlign.center,
                        maxLength: 9,
                        style: const TextStyle(fontFamily: 'Sora', fontSize: 12.5, fontWeight: FontWeight.w700, height: 1.1),
                        decoration: InputDecoration(
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                          filled: true,
                          fillColor: c.surfaceHigh,
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide(color: c.stroke)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide(color: c.lime, width: 1.3)),
                        ),
                        onChanged: (v) => widget.onChanged(item.copyWith(reps: v.trim().isEmpty ? '10' : v.trim())),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStepper(
                  label: 'REST · ${item.restSeconds}s',
                  value: '${item.restSeconds}',
                  suffix: 's',
                  onMinus: item.restSeconds >= 15 ? () => widget.onChanged(item.copyWith(restSeconds: item.restSeconds - 15)) : null,
                  onPlus: item.restSeconds <= 225 ? () => widget.onChanged(item.copyWith(restSeconds: item.restSeconds + 15)) : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStepper extends StatelessWidget {
  const _MiniStepper({required this.label, required this.value, this.suffix, this.onMinus, this.onPlus});

  final String label;
  final String value;
  final String? suffix;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: VxType.overline(c, size: 8.5, spacing: 1.1, color: c.textTertiary)),
        const SizedBox(height: 6),
        Container(
          height: 36,
          decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: BorderRadius.circular(11), border: Border.all(color: c.stroke)),
          child: Row(
            children: [
              Expanded(
                child: Pressable(
                  onTap: onMinus,
                  scale: 0.86,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    height: 36,
                    child: Icon(Icons.remove_rounded, size: 16, color: onMinus == null ? c.textTertiary.withValues(alpha: 0.4) : c.textPrimary),
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                  TextSpan(
                    text: value,
                    style: TextStyle(fontFamily: 'Sora', fontSize: 12.5, fontWeight: FontWeight.w700, color: c.textPrimary),
                    children: [
                      if (suffix != null)
                        TextSpan(
                          text: suffix,
                          style: TextStyle(fontFamily: 'Manrope', fontSize: 9.5, fontWeight: FontWeight.w600, color: c.textTertiary),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Pressable(
                  onTap: onPlus,
                  scale: 0.86,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    height: 36,
                    child: Icon(Icons.add_rounded, size: 16, color: onPlus == null ? c.textTertiary.withValues(alpha: 0.4) : c.textPrimary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({required this.icon, required this.tooltip, this.onTap, this.danger = false});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onTap,
        scale: 0.85,
        child: SizedBox(
          width: 30,
          height: 34,
          child: Icon(
            icon,
            size: 20,
            color: onTap == null ? c.textTertiary.withValues(alpha: 0.35) : (danger ? c.danger : c.textSecondary),
          ),
        ),
      ),
    );
  }
}

/// Multi-select exercise picker with search, favourites filter and inline
/// favourite toggling.
class _ExercisePickerSheet extends ConsumerStatefulWidget {
  const _ExercisePickerSheet({required this.initialSelected});

  final Set<String> initialSelected;

  @override
  ConsumerState<_ExercisePickerSheet> createState() => _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends ConsumerState<_ExercisePickerSheet> {
  late final TextEditingController _searchController;
  late final Set<String> _selected = {...widget.initialSelected};
  bool _favoritesOnly = false;
  String _query = '';
  String _muscle = 'All';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final favorites = ref.watch(savedProvider.select((s) => s.favoriteExerciseIds));
    final muscles = <String>{'All', for (final m in MuscleGroup.values) m.label};

    final results = seedExercises.where((ex) {
      if (_favoritesOnly && !favorites.contains(ex.id)) return false;
      if (_muscle != 'All' && !ex.muscles.any((m) => m.label == _muscle)) return false;
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      final haystack = '${ex.name} ${ex.muscles.map((m) => m.label).join(' ')} ${ex.equipment.map((e) => e.label).join(' ')}'.toLowerCase();
      return q.split(RegExp(r'\s+')).every(haystack.contains);
    }).toList();

    return VxSheet(
      title: 'Exercise library',
      subtitle: '${seedExercises.length} movements · ${_selected.length} selected',
      trailing: VxIconButton(icon: Icons.close_rounded, size: 40, iconSize: 19, onTap: () => Navigator.of(context).pop()),
      contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      maxHeightFactor: 0.92,
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: GlowButton(
          label: _selected.isEmpty ? 'Select exercises to add' : 'Add ${_selected.length} ${_selected.length == 1 ? 'exercise' : 'exercises'}',
          icon: Icons.check_rounded,
          onPressed: _selected.isEmpty
              ? null
              : () {
                  final chosen = [
                    for (final ex in seedExercises)
                      if (_selected.contains(ex.id)) ex,
                  ];
                  Navigator.of(context).pop(chosen);
                },
        ),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            style: context.t.titleSmall!.copyWith(fontWeight: FontWeight.w600, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search exercises or muscles',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? Pressable(
                      onTap: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      child: const Icon(Icons.close_rounded, size: 18),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: [
                VxPill(
                  label: 'Favorites',
                  icon: Icons.star_rounded,
                  dense: true,
                  selected: _favoritesOnly,
                  color: c.amber,
                  onTap: () => setState(() => _favoritesOnly = !_favoritesOnly),
                ),
                const SizedBox(width: 8),
                for (final m in muscles) ...[
                  VxPill(
                    label: m,
                    dense: true,
                    selected: _muscle == m,
                    solid: _muscle == m,
                    onTap: () => setState(() => _muscle = m),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Column(
                children: [
                  Icon(_favoritesOnly ? Icons.star_border_rounded : Icons.search_off_rounded, size: 38, color: c.textTertiary),
                  const SizedBox(height: 12),
                  Text(
                    _favoritesOnly ? 'No favourite exercises match' : 'No exercises match your search',
                    style: context.t.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _favoritesOnly
                        ? 'Tap the star on any exercise to mark it as a favourite for quick access.'
                        : 'Try a different keyword or clear the muscle filter.',
                    textAlign: TextAlign.center,
                    style: context.t.bodySmall,
                  ),
                ],
              ),
            )
          else
            for (final ex in results)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _PickerRow(
                  exercise: ex,
                  selected: _selected.contains(ex.id),
                  favorite: favorites.contains(ex.id),
                  onToggle: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      if (!_selected.add(ex.id)) _selected.remove(ex.id);
                    });
                  },
                  onToggleFavorite: () {
                    HapticFeedback.selectionClick();
                    ref.read(savedProvider.notifier).toggleFavoriteExercise(ex.id);
                  },
                ),
              ),
        ],
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.exercise,
    required this.selected,
    required this.favorite,
    required this.onToggle,
    required this.onToggleFavorite,
  });

  final Exercise exercise;
  final bool selected;
  final bool favorite;
  final VoidCallback onToggle;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onToggle,
      scale: 0.985,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected ? c.lime.withValues(alpha: c.isDark ? 0.10 : 0.15) : c.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c.lime.withValues(alpha: 0.6) : c.stroke, width: selected ? 1.3 : 1),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: SizedBox(width: 52, height: 52, child: VxImage(exercise.image)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exercise.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleMedium!.copyWith(fontSize: 14)),
                  const SizedBox(height: 3),
                  Text(
                    exercise.muscles.take(3).map((m) => m.label).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.t.bodySmall!.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            Pressable(
              onTap: onToggleFavorite,
              scale: 0.82,
              child: SizedBox(
                width: 36,
                height: 36,
                child: Icon(
                  favorite ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 21,
                  color: favorite ? accentInk(c, c.amber) : c.textTertiary,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: selected ? c.lime : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: selected ? c.lime : c.strokeStrong, width: 1.5),
              ),
              child: Icon(selected ? Icons.check_rounded : Icons.add_rounded, size: 17, color: selected ? Vx.ink : c.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
