import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/prop_3d.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../core/widgets/vx_image.dart';
import '../../core/widgets/vx_logo.dart';
import '../../data/models/enums.dart';
import '../../data/models/user_profile.dart';
import '../../state/actions.dart';
import '../../state/providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _stepCount = 6;

  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _heightController = TextEditingController(text: '175');
  final TextEditingController _weightController = TextEditingController(text: '74');

  int _step = 0;
  int _age = 27;
  double _heightCm = 175;
  double _weightKg = 74;
  UnitSystem _units = UnitSystem.metric;
  ExperienceLevel _experience = ExperienceLevel.intermediate;
  final Set<FitnessGoal> _goals = {};
  final Set<WorkoutCategory> _preferred = {};
  final Set<Equipment> _equipment = {Equipment.bodyweight, Equipment.dumbbells};
  int _weeklyDays = 4;

  bool _building = false;
  String _buildStatus = 'Analyzing your goals';
  Timer? _buildTimer;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider);
    _units = profile.units;
    _syncInputControllers();
  }

  @override
  void dispose() {
    _buildTimer?.cancel();
    _pageController.dispose();
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _syncInputControllers() {
    if (_units == UnitSystem.metric) {
      _heightController.text = _heightCm.round().toString();
      _weightController.text = (_weightKg % 1 == 0) ? _weightKg.round().toString() : _weightKg.toStringAsFixed(1);
    } else {
      _heightController.text = cmToInches(_heightCm).round().toString();
      _weightController.text = kgToLbs(_weightKg).round().toString();
    }
  }

  void _setUnits(UnitSystem next) {
    if (next == _units) return;
    _readMeasurements();
    setState(() {
      _units = next;
      _syncInputControllers();
    });
  }

  void _readMeasurements() {
    final h = double.tryParse(_heightController.text.replaceAll(',', '.'));
    if (h != null) {
      final cm = lengthFromUnit(h, _units);
      if (cm >= 120 && cm <= 230) _heightCm = cm;
    }
    final w = double.tryParse(_weightController.text.replaceAll(',', '.'));
    if (w != null) {
      final kg = weightFromUnit(w, _units);
      if (kg >= 35 && kg <= 250) _weightKg = kg;
    }
  }

  bool get _canContinue {
    switch (_step) {
      case 0:
        return _nameController.text.trim().isNotEmpty && _heightController.text.isNotEmpty && _weightController.text.isNotEmpty;
      case 1:
        return _goals.isNotEmpty;
      case 2:
        return true;
      case 3:
        return true;
      case 4:
        return _equipment.isNotEmpty;
      default:
        return true;
    }
  }

  UserProfile _buildProfile() {
    _readMeasurements();
    final targets = UserProfile.deriveTargets(
      weightKg: _weightKg,
      experience: _experience,
      goals: _goals.toList(),
      weeklyGoalDays: _weeklyDays,
    );
    final base = ref.read(profileProvider);
    return base.copyWith(
      onboardingComplete: true,
      name: _nameController.text.trim(),
      age: _age,
      heightCm: _heightCm,
      weightKg: _weightKg,
      experience: _experience,
      goals: _goals.toList(),
      preferredWorkouts: _preferred.toList(),
      equipment: _equipment.toList(),
      weeklyGoalDays: targets['weeklyDays'] ?? _weeklyDays,
      dailyMinutesGoal: targets['minutes'] ?? base.dailyMinutesGoal,
      dailyCalorieGoal: targets['calories'] ?? base.dailyCalorieGoal,
      dailyStepsGoal: targets['steps'] ?? base.dailyStepsGoal,
      units: _units,
    );
  }

  void _next() {
    if (!_canContinue) return;
    if (_step == _stepCount - 1) {
      _finish();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step++);
    _pageController.animateToPage(_step, duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
  }

  void _back() {
    if (_step == 0) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step--);
    _pageController.animateToPage(_step, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  Future<void> _finish() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final profile = _buildProfile();
    setState(() {
      _building = true;
      _buildStatus = 'Analyzing your goals';
    });

    const messages = [
      'Analyzing your goals',
      'Matching your training style',
      'Calibrating daily targets',
      'Seeding your training plan',
      'Almost there',
    ];
    var messageIndex = 0;
    _buildTimer = Timer.periodic(const Duration(milliseconds: 520), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      messageIndex = (messageIndex + 1).clamp(0, messages.length - 1);
      setState(() => _buildStatus = messages[messageIndex]);
    });

    await Future<void>.delayed(const Duration(milliseconds: 2650));
    _buildTimer?.cancel();
    if (!mounted) return;
    seedNewUser(ref, profile);
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      body: VxBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  _buildHeader(c),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildIdentityStep(c),
                        _buildGoalsStep(c),
                        _buildExperienceStep(c),
                        _buildFocusStep(c),
                        _buildEquipmentStep(c),
                        _buildScheduleStep(c),
                      ],
                    ),
                  ),
                  _buildFooter(c),
                ],
              ),
            ),
            if (_building) _BuildOverlay(status: _buildStatus),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(VxColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: Row(
        children: [
          if (_step > 0)
            Pressable(
              onTap: _back,
              scale: 0.9,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: c.surfaceHigh,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.stroke),
                ),
                child: Icon(Icons.arrow_back_rounded, size: 20, color: c.textPrimary),
              ),
            )
          else
            const VxWordmark(fontSize: 18, markSize: 30),
          const Spacer(),
          if (_step > 0)
            Text(
              '${_step + 1}'.padLeft(2, '0'),
              style: VxType.numeric(c, size: 16, color: c.limeInk),
            ),
          if (_step > 0)
            Text(
              ' / ${_stepCount.toString().padLeft(2, '0')}',
              style: VxType.numeric(c, size: 16, color: c.textTertiary, weight: FontWeight.w600),
            ),
        ],
      ),
    );
  }

  Widget _stepTitle(VxColors c, {required String overline, required String title, String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(overline.toUpperCase(), style: VxType.overline(c, color: c.limeInk)),
        const SizedBox(height: 10),
        Text(title, style: context.t.headlineLarge!.copyWith(fontSize: 30, height: 1.08)),
        if (subtitle != null) ...[
          const SizedBox(height: 10),
          Text(subtitle, style: context.t.bodyMedium),
        ],
      ],
    );
  }

  Widget _pageWrap(VxColors c, {required List<Widget> children}) {
    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: children,
    );
  }

  // ───────────────────────── Step 0 · Identity ─────────────────────────

  Widget _buildIdentityStep(VxColors c) {
    return _pageWrap(
      c,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: 156,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const VxImage('assets/images/img_pullup_back.jpg', alignment: Alignment(0, -0.35)),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [const Color(0xF208090D), const Color(0x9908090D), Colors.transparent.withValues(alpha: 0.1)],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  top: 0,
                  bottom: 0,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('WELCOME TO VITALX', style: VxType.overline(c, color: Vx.lime, size: 9.5)),
                      const SizedBox(height: 8),
                      const Text(
                        'Train like\nit\'s personal.',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 25,
                          height: 1.06,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const Positioned(right: 12, bottom: 10, child: VxProp(type: VxPropType.dumbbell, size: 62)),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
        const SizedBox(height: 26),
        _stepTitle(c, overline: 'Step 1 · About you', title: 'What should we call you?', subtitle: 'We use a few basics to personalise workouts, targets and calorie estimates.'),
        const SizedBox(height: 22),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          maxLength: 24,
          onChanged: (_) => setState(() {}),
          style: context.t.titleMedium!.copyWith(fontSize: 16),
          decoration: const InputDecoration(
            hintText: 'Your first name',
            prefixIcon: Icon(Icons.person_rounded, size: 20),
            counterText: '',
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text('UNITS', style: VxType.overline(c, size: 9.5, spacing: 1.4)),
            const Spacer(),
            _UnitToggle(units: _units, onChanged: _setUnits),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MeasureField(
                label: 'HEIGHT',
                controller: _heightController,
                suffix: lengthUnitLabel(_units),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MeasureField(
                label: 'WEIGHT',
                controller: _weightController,
                suffix: weightUnitLabel(_units),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Text('AGE', style: VxType.overline(c, size: 9.5, spacing: 1.4)),
            const Spacer(),
            Text('$_age', style: VxType.numeric(c, size: 24, color: c.limeInk)),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('years', style: context.t.bodySmall),
            ),
          ],
        ),
        Slider(
          value: _age.toDouble(),
          min: 14,
          max: 80,
          divisions: 66,
          onChanged: (v) => setState(() => _age = v.round()),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('14', style: context.t.bodySmall),
            Text('80', style: context.t.bodySmall),
          ],
        ),
      ],
    );
  }

  // ───────────────────────── Step 1 · Goals ─────────────────────────

  Widget _buildGoalsStep(VxColors c) {
    return _pageWrap(
      c,
      children: [
        _stepTitle(c, overline: 'Step 2 · Your why', title: 'What are you training for?', subtitle: 'Choose up to 3 goals. Your plan, recommendations and daily targets adapt to them.'),
        const SizedBox(height: 20),
        for (var i = 0; i < FitnessGoal.values.length; i++) ...[
          _GoalCard(
            goal: FitnessGoal.values[i],
            selected: _goals.contains(FitnessGoal.values[i]),
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                final g = FitnessGoal.values[i];
                if (_goals.contains(g)) {
                  _goals.remove(g);
                } else if (_goals.length < 3) {
                  _goals.add(g);
                } else {
                  showVxToast(context, 'Pick up to 3 goals for now. You can change them later.', icon: Icons.info_rounded);
                }
              });
            },
          ).animate(delay: (i * 45).ms).fadeIn(duration: 380.ms).slideY(begin: 0.08, end: 0),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.tips_and_updates_rounded, size: 15, color: c.textTertiary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _goals.isEmpty ? 'Select at least one goal to continue.' : '${_goals.length} of 3 selected',
                style: context.t.bodySmall,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ───────────────────────── Step 2 · Experience ─────────────────────────

  Widget _buildExperienceStep(VxColors c) {
    return _pageWrap(
      c,
      children: [
        _stepTitle(c, overline: 'Step 3 · Experience', title: 'Where are you right now?', subtitle: 'Be honest — we use this to match workout difficulty and set your daily training target.'),
        const SizedBox(height: 22),
        for (var i = 0; i < ExperienceLevel.values.length; i++) ...[
          _ChoiceCard(
            selected: _experience == ExperienceLevel.values[i],
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _experience = ExperienceLevel.values[i]);
            },
            leading: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: _experience == ExperienceLevel.values[i] ? c.lime : c.surfaceHigh,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(
                ExperienceLevel.values[i].icon,
                color: _experience == ExperienceLevel.values[i] ? Vx.ink : c.textSecondary,
              ),
            ),
            title: ExperienceLevel.values[i].label,
            subtitle: ExperienceLevel.values[i].description,
            badge: switch (ExperienceLevel.values[i]) {
              ExperienceLevel.beginner => '30 min / day',
              ExperienceLevel.intermediate => '45 min / day',
              ExperienceLevel.advanced => '60 min / day',
            },
          ).animate(delay: (i * 70).ms).fadeIn(duration: 400.ms).slideY(begin: 0.07, end: 0),
          const SizedBox(height: 14),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.lime.withValues(alpha: c.isDark ? 0.08 : 0.14),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c.lime.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              const VxProp(type: VxPropType.plate, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Progression is built in', style: context.t.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Every session logs your sets and XP. Move up a level whenever you feel ready.',
                      style: context.t.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ───────────────────────── Step 3 · Preferred workouts ─────────────────────────

  Widget _buildFocusStep(VxColors c) {
    const options = [
      WorkoutCategory.strength,
      WorkoutCategory.muscleBuilding,
      WorkoutCategory.fatLoss,
      WorkoutCategory.hiit,
      WorkoutCategory.cardio,
      WorkoutCategory.yoga,
      WorkoutCategory.core,
      WorkoutCategory.flexibility,
    ];
    return _pageWrap(
      c,
      children: [
        _stepTitle(c, overline: 'Step 4 · Your style', title: 'What do you enjoy doing?', subtitle: 'Pick as many as you like. We will surface these styles first in your recommendations.'),
        const SizedBox(height: 22),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: options.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.55,
          ),
          itemBuilder: (context, index) {
            final option = options[index];
            final selected = _preferred.contains(option);
            final accent = categoryColor(c, option);
            return Pressable(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  if (!_preferred.add(option)) _preferred.remove(option);
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected ? accent.withValues(alpha: c.isDark ? 0.16 : 0.18) : c.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: selected ? accent.withValues(alpha: 0.7) : c.stroke,
                    width: selected ? 1.4 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: c.isDark ? 0.16 : 0.2),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(option.icon, size: 19, color: accentInk(c, accent)),
                        ),
                        const Spacer(),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: selected ? accent : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(color: selected ? accent : c.strokeStrong, width: 1.4),
                          ),
                          child: selected ? Icon(Icons.check_rounded, size: 14, color: c.isDark ? Vx.ink : Colors.white) : null,
                        ),
                      ],
                    ),
                    Text(option.label, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.t.titleMedium!.copyWith(fontSize: 14, height: 1.2)),
                  ],
                ),
              ),
            ).animate(delay: (index * 40).ms).fadeIn(duration: 380.ms).slideY(begin: 0.06, end: 0);
          },
        ),
        const SizedBox(height: 18),
        Text(
          _preferred.isEmpty ? 'Optional — skip ahead if you want us to decide.' : '${_preferred.length} style${_preferred.length == 1 ? '' : 's'} selected',
          style: context.t.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ───────────────────────── Step 4 · Equipment ─────────────────────────

  Widget _buildEquipmentStep(VxColors c) {
    return _pageWrap(
      c,
      children: [
        _stepTitle(c, overline: 'Step 5 · Equipment', title: 'What can you train with?', subtitle: 'We prioritise workouts you can actually do — no missing equipment, no excuses.'),
        const SizedBox(height: 22),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: Equipment.values.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
          ),
          itemBuilder: (context, index) {
            final option = Equipment.values[index];
            final selected = _equipment.contains(option);
            return Pressable(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  if (!_equipment.add(option)) _equipment.remove(option);
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected ? c.lime.withValues(alpha: c.isDark ? 0.13 : 0.2) : c.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: selected ? c.lime.withValues(alpha: 0.7) : c.stroke, width: selected ? 1.4 : 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(option.icon, size: 22, color: selected ? c.limeInk : c.textSecondary),
                        const Spacer(),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: selected ? c.lime : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(color: selected ? c.lime : c.strokeStrong, width: 1.4),
                          ),
                          child: selected ? const Icon(Icons.check_rounded, size: 14, color: Vx.ink) : null,
                        ),
                      ],
                    ),
                    Text(option.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleMedium!.copyWith(fontSize: 14)),
                  ],
                ),
              ),
            ).animate(delay: (index * 35).ms).fadeIn(duration: 380.ms).slideY(begin: 0.06, end: 0);
          },
        ),
      ],
    );
  }

  // ───────────────────────── Step 5 · Schedule & summary ─────────────────────────

  Widget _buildScheduleStep(VxColors c) {
    final targets = UserProfile.deriveTargets(
      weightKg: _weightKg,
      experience: _experience,
      goals: _goals.isEmpty ? const [FitnessGoal.generalFitness] : _goals.toList(),
      weeklyGoalDays: _weeklyDays,
    );
    final goalLabel = _goals.isEmpty ? 'General fitness' : _goals.map((g) => g.label).join(' · ');
    return _pageWrap(
      c,
      children: [
        _stepTitle(c, overline: 'Step 6 · Your plan', title: 'How many days a week?', subtitle: 'Rest days count toward your streak when you mark them — recovery is part of the plan.'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: c.isDark ? [const Color(0xFF1A202E), const Color(0xFF10131C)] : [Colors.white, const Color(0xFFF7F9F2)],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: c.stroke),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('$_weeklyDays', style: VxType.numeric(c, size: 64, color: c.isDark ? c.lime : c.limeInk)),
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('days / week', style: context.t.titleMedium!.copyWith(color: c.textSecondary)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 7; i++)
                    Container(
                      width: 26,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i < _weeklyDays ? c.lime : c.surfaceHigher,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              Slider(
                value: _weeklyDays.toDouble(),
                min: 2,
                max: 7,
                divisions: 5,
                onChanged: (v) => setState(() => _weeklyDays = v.round()),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('2 days', style: context.t.bodySmall),
                  Text('Every day', style: context.t.bodySmall),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text('YOUR DAILY TARGETS', style: VxType.overline(c, size: 9.5, spacing: 1.4)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _TargetTile(icon: Icons.schedule_rounded, value: '${targets['minutes']}', unit: 'min', label: 'Active time', color: c.lime)),
            const SizedBox(width: 10),
            Expanded(child: _TargetTile(icon: Icons.local_fire_department_rounded, value: '${targets['calories']}', unit: 'kcal', label: 'Energy est.', color: Vx.ember)),
            const SizedBox(width: 10),
            Expanded(child: _TargetTile(icon: Icons.directions_walk_rounded, value: formatCompact(targets['steps'] ?? 8000), unit: 'steps', label: 'Daily steps', color: Vx.cyan)),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: c.stroke)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const VxProp(type: VxPropType.orb, size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(firstNameOf(_nameController.text).isEmpty ? 'Your plan' : '${firstNameOf(_nameController.text)}\'s plan', style: context.t.titleLarge),
                        const SizedBox(height: 2),
                        Text('${_experience.label} · ${_weeklyDays}x per week', style: context.t.bodySmall),
                      ],
                    ),
                  ),
                  VxPill(label: 'PERSONALISED', dense: true, leadingDot: true, color: c.lime),
                ],
              ),
              const SizedBox(height: 14),
              Divider(color: c.stroke),
              const SizedBox(height: 14),
              _SummaryRow(icon: Icons.flag_rounded, label: 'Focus', value: goalLabel),
              const SizedBox(height: 10),
              _SummaryRow(
                icon: Icons.fitness_center_rounded,
                label: 'Equipment',
                value: _equipment.isEmpty ? 'Bodyweight' : _equipment.map((e) => e.shortLabel).join(', '),
              ),
              const SizedBox(height: 10),
              _SummaryRow(
                icon: Icons.straighten_rounded,
                label: 'Profile',
                value: '$_age yrs · ${_units == UnitSystem.metric ? '${_heightCm.round()} cm' : '${cmToInches(_heightCm).round()} in'} · ${_units == UnitSystem.metric ? '${_weightKg.toStringAsFixed(1)} kg' : '${kgToLbs(_weightKg).round()} lb'}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.auto_awesome_rounded, size: 15, color: c.textTertiary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'We\'ll pre-load four weeks of clearly labelled sample history so you can explore your dashboard, charts and achievements right away. Clear it anytime in Settings.',
                style: context.t.bodySmall,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ───────────────────────── Footer ─────────────────────────

  Widget _buildFooter(VxColors c) {
    final isLast = _step == _stepCount - 1;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 14 + MediaQuery.paddingOf(context).bottom * 0.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Step progress dots.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _stepCount; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOut,
                  width: i == _step ? 26 : 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i == _step ? c.lime : (i < _step ? c.lime.withValues(alpha: 0.4) : c.surfaceHigher),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          GlowButton(
            label: isLast ? 'Build My Plan' : 'Continue',
            icon: isLast ? Icons.auto_awesome_rounded : null,
            trailingIcon: isLast ? null : Icons.arrow_forward_rounded,
            onPressed: _canContinue ? _next : null,
          ),
          if (isLast) ...[
            const SizedBox(height: 6),
            Text('Free forever · No account needed · Data stays on device', style: context.t.bodySmall, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────── Supporting widgets ─────────────────────────

class _UnitToggle extends StatelessWidget {
  const _UnitToggle({required this.units, required this.onChanged});

  final UnitSystem units;
  final ValueChanged<UnitSystem> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: BorderRadius.circular(100), border: Border.all(color: c.stroke)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final u in UnitSystem.values)
            Pressable(
              onTap: () => onChanged(u),
              scale: 0.95,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: units == u ? c.lime : Colors.transparent,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  u == UnitSystem.metric ? 'Metric' : 'Imperial',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: units == u ? Vx.ink : c.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MeasureField extends StatelessWidget {
  const _MeasureField({required this.label, required this.controller, required this.suffix, required this.onChanged});

  final String label;
  final TextEditingController controller;
  final String suffix;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: VxType.overline(c, size: 9.5, spacing: 1.4)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          onChanged: onChanged,
          style: VxType.numeric(c, size: 20, weight: FontWeight.w700),
          decoration: InputDecoration(
            suffixText: suffix,
            suffixStyle: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w700, color: c.textTertiary),
          ),
        ),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.selected, required this.onTap});

  final FitnessGoal goal;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? c.lime.withValues(alpha: c.isDark ? 0.11 : 0.16) : c.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: selected ? c.lime.withValues(alpha: 0.65) : c.stroke, width: selected ? 1.4 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: selected ? c.lime : c.surfaceHigh,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(goal.icon, size: 24, color: selected ? Vx.ink : c.textSecondary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(goal.label, style: context.t.titleLarge!.copyWith(fontSize: 16)),
                  const SizedBox(height: 3),
                  Text(goal.description, style: context.t.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: selected ? c.lime : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: selected ? c.lime : c.strokeStrong, width: 1.5),
              ),
              child: selected ? const Icon(Icons.check_rounded, size: 15, color: Vx.ink) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.selected,
    required this.onTap,
    required this.leading,
    required this.title,
    required this.subtitle,
    this.badge,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget leading;
  final String title;
  final String subtitle;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? c.lime.withValues(alpha: c.isDark ? 0.10 : 0.15) : c.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: selected ? c.lime.withValues(alpha: 0.65) : c.stroke, width: selected ? 1.4 : 1),
        ),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(title, style: context.t.titleLarge!.copyWith(fontSize: 16.5))),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: selected ? c.lime : c.surfaceHigh,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            badge!,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: selected ? Vx.ink : c.textTertiary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: context.t.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetTile extends StatelessWidget {
  const _TargetTile({required this.icon, required this.value, required this.unit, required this.label, required this.color});

  final IconData icon;
  final String value;
  final String unit;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 10, 14),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: c.stroke)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: accentInk(c, color)),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value, style: VxType.numeric(c, size: 23)),
                const SizedBox(width: 3),
                Text(unit, style: context.t.bodySmall!.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodySmall!.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: c.textTertiary),
        const SizedBox(width: 10),
        SizedBox(width: 72, child: Text(label, style: context.t.bodySmall)),
        Expanded(
          child: Text(
            value,
            style: context.t.titleSmall!.copyWith(color: c.textPrimary, height: 1.4),
          ),
        ),
      ],
    );
  }
}

/// Animated plan-building overlay shown while the profile and sample history
/// are being generated.
class _BuildOverlay extends StatelessWidget {
  const _BuildOverlay({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Positioned.fill(
      child: ColoredBox(
        color: c.bg.withValues(alpha: 0.96),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    const SizedBox(
                      width: 190,
                      height: 190,
                      child: CustomPaint(painter: _OrbitSweepPainter()),
                    ),
                    OrbitRings(size: 230, color: c.lime),
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: VxGradients.lime,
                        boxShadow: [BoxShadow(color: Vx.lime.withValues(alpha: 0.45), blurRadius: 40, spreadRadius: 2)],
                      ),
                      child: const Center(child: VxMark(size: 54)),
                    ),
                  ],
                ).animate(onPlay: (controller) => controller.repeat()).shimmer(duration: 1700.ms, color: Colors.white.withValues(alpha: 0.45)),
                const SizedBox(height: 34),
                Text('Building your plan', style: context.t.headlineMedium),
                const SizedBox(height: 12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: Text(
                    status,
                    key: ValueKey(status),
                    style: context.t.bodyMedium!.copyWith(color: c.limeInk, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 22),
                const SizedBox(
                  width: 160,
                  child: LinearProgressIndicator(minHeight: 4, borderRadius: BorderRadius.all(Radius.circular(4))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitSweepPainter extends CustomPainter {
  const _OrbitSweepPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: size.width / 2 - 3);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [Vx.lime.withValues(alpha: 0), Vx.lime, Colors.white],
        stops: const [0.0, 0.85, 1.0],
      ).createShader(rect);
    canvas.drawArc(rect, 0, 5.76, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
