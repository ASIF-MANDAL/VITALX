import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../data/models/enums.dart';
import '../../state/providers.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late int _age;
  late ExperienceLevel _experience;
  late Set<FitnessGoal> _goals;
  late Set<WorkoutCategory> _preferred;
  late Set<Equipment> _equipment;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileProvider);
    _name = TextEditingController(text: p.name);
    _height = TextEditingController(text: _fmt(lengthInUnit(p.heightCm, p.units)));
    _weight = TextEditingController(text: _fmt(weightInUnit(p.weightKg, p.units)));
    _age = p.age.clamp(13, 90);
    _experience = p.experience;
    _goals = {...p.goals};
    _preferred = {...p.preferredWorkouts};
    _equipment = {...p.equipment};
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  static String _fmt(double v) => v % 1 == 0 ? v.round().toString() : v.toStringAsFixed(1);

  static double? _parse(String raw) => double.tryParse(raw.trim().replaceAll(',', '.'));

  double? _heightCm(UnitSystem units) {
    final v = _parse(_height.text);
    if (v == null) return null;
    return lengthFromUnit(v, units);
  }

  double? _weightKg(UnitSystem units) {
    final v = _parse(_weight.text);
    if (v == null) return null;
    return weightFromUnit(v, units);
  }

  bool _heightValid(UnitSystem units) {
    final cm = _heightCm(units);
    return cm != null && cm >= 120 && cm <= 230;
  }

  bool _weightValid(UnitSystem units) {
    final kg = _weightKg(units);
    return kg != null && kg >= 30 && kg <= 300;
  }

  void _save() {
    final profile = ref.read(profileProvider);
    final units = profile.units;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _showErrors = true);
      showVxToast(context, 'Please enter your name', error: true, icon: Icons.error_outline_rounded);
      return;
    }
    if (!_heightValid(units)) {
      setState(() => _showErrors = true);
      showVxToast(
        context,
        'Enter a height between ${lengthInUnit(120, units).round()} and ${lengthInUnit(230, units).round()} ${lengthUnitLabel(units)}',
        error: true,
        icon: Icons.error_outline_rounded,
      );
      return;
    }
    if (!_weightValid(units)) {
      setState(() => _showErrors = true);
      showVxToast(
        context,
        'Enter a weight between ${weightInUnit(30, units).round()} and ${weightInUnit(300, units).round()} ${weightUnitLabel(units)}',
        error: true,
        icon: Icons.error_outline_rounded,
      );
      return;
    }
    if (_goals.isEmpty) {
      setState(() => _showErrors = true);
      showVxToast(context, 'Pick at least one goal', error: true, icon: Icons.error_outline_rounded);
      return;
    }
    if (_equipment.isEmpty) {
      setState(() => _showErrors = true);
      showVxToast(context, 'Select the equipment you can access', error: true, icon: Icons.error_outline_rounded);
      return;
    }

    ref.read(profileProvider.notifier).update(
          profile.copyWith(
            name: name,
            age: _age,
            heightCm: _heightCm(units),
            weightKg: _weightKg(units),
            experience: _experience,
            goals: _goals.toList(),
            preferredWorkouts: _preferred.toList(),
            equipment: _equipment.toList(),
          ),
        );
    showVxToast(context, 'Profile updated', icon: Icons.check_circle_rounded);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final units = ref.watch(profileProvider.select((p) => p.units));
    final nameInvalid = _showErrors && _name.text.trim().isEmpty;
    final heightInvalid = _showErrors && !_heightValid(units);
    final weightInvalid = _showErrors && !_weightValid(units);
    final goalsInvalid = _showErrors && _goals.isEmpty;
    final equipmentInvalid = _showErrors && _equipment.isEmpty;

    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              VxSubHeader(
                overline: 'Personal details',
                title: 'Edit profile',
                subtitle: 'Keeps workout recommendations and targets in tune with you.',
                onBack: () => context.canPop() ? context.pop() : context.go('/profile'),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  children: [
                    // ── About you ──
                    VxPanel(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('ABOUT YOU', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: c.limeInk)),
                              if (nameInvalid) ...[
                                const SizedBox(width: 8),
                                Text('Name is required', style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.danger)),
                              ],
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            maxLength: 24,
                            onChanged: (_) => setState(() {}),
                            style: context.t.titleMedium!.copyWith(fontSize: 16),
                            decoration: InputDecoration(
                              hintText: 'Your name',
                              counterText: '',
                              prefixIcon: const Icon(Icons.person_rounded, size: 20),
                              enabledBorder: nameInvalid
                                  ? OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c.danger, width: 1.3))
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('HEIGHT', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: heightInvalid ? c.danger : null)),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _height,
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                                      onChanged: (_) => setState(() {}),
                                      style: VxType.numeric(c, size: 20, weight: FontWeight.w700),
                                      decoration: InputDecoration(
                                        suffixText: lengthUnitLabel(units),
                                        suffixStyle: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w700, color: c.textTertiary),
                                        enabledBorder: heightInvalid
                                            ? OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c.danger, width: 1.3))
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('WEIGHT', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: weightInvalid ? c.danger : null)),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _weight,
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                                      onChanged: (_) => setState(() {}),
                                      style: VxType.numeric(c, size: 20, weight: FontWeight.w700),
                                      decoration: InputDecoration(
                                        suffixText: weightUnitLabel(units),
                                        suffixStyle: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w700, color: c.textTertiary),
                                        enabledBorder: weightInvalid
                                            ? OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c.danger, width: 1.3))
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('AGE', style: VxType.overline(c, size: 9.5, spacing: 1.4)),
                                    const SizedBox(height: 4),
                                    Text('Used for calorie estimates only', style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary)),
                                  ],
                                ),
                              ),
                              _RoundStep(
                                icon: Icons.remove_rounded,
                                enabled: _age > 13,
                                tooltip: 'Younger',
                                onTap: () => setState(() => _age = (_age - 1).clamp(13, 90)),
                              ),
                              SizedBox(
                                width: 62,
                                child: Column(
                                  children: [
                                    Text('$_age', textAlign: TextAlign.center, style: VxType.numeric(c, size: 26)),
                                    Text('years', textAlign: TextAlign.center, style: context.t.bodySmall!.copyWith(fontSize: 10.5, color: c.textTertiary)),
                                  ],
                                ),
                              ),
                              _RoundStep(
                                icon: Icons.add_rounded,
                                enabled: _age < 90,
                                tooltip: 'Older',
                                onTap: () => setState(() => _age = (_age + 1).clamp(13, 90)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Experience ──
                    VxPanel(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('EXPERIENCE', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: c.limeInk)),
                          const SizedBox(height: 6),
                          Text('Where are you right now?', style: context.t.titleLarge!.copyWith(fontSize: 17)),
                          const SizedBox(height: 12),
                          for (final level in ExperienceLevel.values) ...[
                            _ExperienceOption(
                              level: level,
                              selected: _experience == level,
                              onTap: () => setState(() => _experience = level),
                            ),
                            if (level != ExperienceLevel.values.last) const SizedBox(height: 9),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Goals ──
                    VxPanel(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('GOALS', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: goalsInvalid ? c.danger : c.limeInk)),
                                    const SizedBox(height: 6),
                                    Text('What are you training for?', style: context.t.titleLarge!.copyWith(fontSize: 17)),
                                  ],
                                ),
                              ),
                              if (goalsInvalid)
                                Text('Pick at least one', style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.danger)),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text('Select all that apply — workouts are ranked around these.', style: context.t.bodySmall),
                          const SizedBox(height: 13),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final width = (constraints.maxWidth - 10) / 2;
                              return Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  for (final goal in FitnessGoal.values)
                                    SizedBox(
                                      width: width,
                                      child: _GoalOption(
                                        goal: goal,
                                        selected: _goals.contains(goal),
                                        onTap: () => setState(() {
                                          if (!_goals.add(goal)) _goals.remove(goal);
                                        }),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Preferred workouts ──
                    VxPanel(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('PREFERRED WORKOUTS', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: c.limeInk)),
                          const SizedBox(height: 6),
                          Text('Styles you enjoy most', style: context.t.titleLarge!.copyWith(fontSize: 17)),
                          const SizedBox(height: 5),
                          Text('Optional — tap any that sound fun and we will surface more of them.', style: context.t.bodySmall),
                          const SizedBox(height: 13),
                          Wrap(
                            spacing: 8,
                            runSpacing: 9,
                            children: [
                              for (final cat in WorkoutCategory.values)
                                VxPill(
                                  label: cat.shortLabel,
                                  icon: cat.icon,
                                  selected: _preferred.contains(cat),
                                  solid: _preferred.contains(cat),
                                  color: _preferred.contains(cat) ? categoryColor(c, cat) : null,
                                  onTap: () => setState(() {
                                    if (!_preferred.add(cat)) _preferred.remove(cat);
                                  }),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Equipment ──
                    VxPanel(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('EQUIPMENT', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: equipmentInvalid ? c.danger : c.limeInk)),
                                    const SizedBox(height: 6),
                                    Text('What can you train with?', style: context.t.titleLarge!.copyWith(fontSize: 17)),
                                  ],
                                ),
                              ),
                              if (equipmentInvalid)
                                Text('Select at least one', style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.danger)),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text('We prioritise workouts you can do without missing gear.', style: context.t.bodySmall),
                          const SizedBox(height: 13),
                          Wrap(
                            spacing: 8,
                            runSpacing: 9,
                            children: [
                              for (final eq in Equipment.values)
                                VxPill(
                                  label: eq.label,
                                  icon: eq.icon,
                                  selected: _equipment.contains(eq),
                                  solid: _equipment.contains(eq),
                                  onTap: () => setState(() {
                                    if (!_equipment.add(eq)) _equipment.remove(eq);
                                  }),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 14, color: c.textTertiary),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'Weight feeds model-based calorie estimates. To track weight over time, log a body check-in from Progress. Changing units is available in Settings.',
                            style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary, height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Sticky save ──
              Container(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + MediaQuery.paddingOf(context).bottom),
                decoration: BoxDecoration(
                  color: c.bgAlt.withValues(alpha: c.isDark ? 0.92 : 0.96),
                  border: Border(top: BorderSide(color: c.stroke)),
                ),
                child: GlowButton(label: 'Save changes', icon: Icons.check_rounded, height: 54, onPressed: _save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundStep extends StatelessWidget {
  const _RoundStep({required this.icon, required this.enabled, required this.onTap, required this.tooltip});

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: enabled ? onTap : null,
        scale: 0.9,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: c.surfaceHigh,
            shape: BoxShape.circle,
            border: Border.all(color: c.stroke),
          ),
          child: Icon(icon, size: 19, color: enabled ? c.textPrimary : c.textTertiary.withValues(alpha: 0.4)),
        ),
      ),
    );
  }
}

class _ExperienceOption extends StatelessWidget {
  const _ExperienceOption({required this.level, required this.selected, required this.onTap});

  final ExperienceLevel level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final accent = levelColor(c, level);
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: selected ? c.lime.withValues(alpha: c.isDark ? 0.10 : 0.15) : c.surfaceHigh.withValues(alpha: c.isDark ? 0.55 : 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? c.lime.withValues(alpha: 0.65) : c.stroke, width: selected ? 1.4 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected ? c.lime : accent.withValues(alpha: c.isDark ? 0.14 : 0.18),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(level.icon, size: 19, color: selected ? Vx.ink : accentInk(c, accent)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(level.label, style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(level.description, style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              size: 21,
              color: selected ? c.limeInk : c.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalOption extends StatelessWidget {
  const _GoalOption({required this.goal, required this.selected, required this.onTap});

  final FitnessGoal goal;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      scale: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
        decoration: BoxDecoration(
          color: selected ? c.lime.withValues(alpha: c.isDark ? 0.11 : 0.16) : c.surfaceHigh.withValues(alpha: c.isDark ? 0.55 : 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? c.lime.withValues(alpha: 0.65) : c.stroke, width: selected ? 1.4 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: selected ? c.lime : c.surfaceHigher,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(goal.icon, size: 17, color: selected ? Vx.ink : c.textSecondary),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                goal.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.t.titleSmall!.copyWith(
                  fontSize: 12.5,
                  color: selected ? c.textPrimary : c.textSecondary,
                ),
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 4),
              Icon(Icons.check_rounded, size: 16, color: c.limeInk),
            ],
          ],
        ),
      ),
    );
  }
}
