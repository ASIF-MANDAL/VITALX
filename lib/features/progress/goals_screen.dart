import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/activity_ring.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../data/models/user_profile.dart';
import '../../state/providers.dart';
import '../home/home_sheets.dart' show EstimateNote;

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  late int _weeklyDays;
  late int _minutes;
  late int _calories;
  late int _steps;

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileProvider);
    _weeklyDays = p.weeklyGoalDays.clamp(2, 7);
    _minutes = p.dailyMinutesGoal;
    _calories = p.dailyCalorieGoal;
    _steps = p.dailyStepsGoal;
  }

  bool _isDirty(UserProfile p) =>
      _weeklyDays != p.weeklyGoalDays ||
      _minutes != p.dailyMinutesGoal ||
      _calories != p.dailyCalorieGoal ||
      _steps != p.dailyStepsGoal;

  Map<String, int> _suggested(UserProfile p) => UserProfile.deriveTargets(
        weightKg: p.weightKg,
        experience: p.experience,
        goals: p.goals,
        weeklyGoalDays: _weeklyDays,
      );

  void _applySuggested(UserProfile p) {
    final s = _suggested(p);
    setState(() {
      _weeklyDays = (s['weeklyDays'] ?? 4).clamp(2, 7);
      _minutes = s['minutes'] ?? 40;
      _calories = s['calories'] ?? 500;
      _steps = s['steps'] ?? 8000;
    });
    showVxToast(context, 'Suggested targets applied — save to keep them', icon: Icons.auto_awesome_rounded);
  }

  void _save() {
    final profile = ref.read(profileProvider);
    ref.read(profileProvider.notifier).update(
          profile.copyWith(
            weeklyGoalDays: _weeklyDays,
            dailyMinutesGoal: _minutes,
            dailyCalorieGoal: _calories,
            dailyStepsGoal: _steps,
          ),
        );
    showVxToast(context, 'Goals updated', icon: Icons.flag_rounded);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/progress');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final profile = ref.watch(profileProvider);
    final stats = ref.watch(statsProvider);
    final dirty = _isDirty(profile);
    final remaining = (_weeklyDays - stats.sessionsThisWeek).clamp(0, _weeklyDays);
    final weekProgress = _weeklyDays <= 0 ? 0.0 : (stats.sessionsThisWeek / _weeklyDays).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              VxSubHeader(
                overline: 'Training targets',
                title: 'Goals',
                subtitle: 'Shape the rhythm you want to keep.',
                onBack: () => context.canPop() ? context.pop() : context.go('/progress'),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    // ── Weekly rhythm ──
                    Reveal(
                      child: VxPanel(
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
                                      Text('WEEKLY RHYTHM', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: c.limeInk)),
                                      const SizedBox(height: 6),
                                      Text('Training days per week', style: context.t.titleLarge!.copyWith(fontSize: 17)),
                                      const SizedBox(height: 4),
                                      Text('Rest days count toward your streak too.', style: context.t.bodySmall),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: c.lime.withValues(alpha: c.isDark ? 0.13 : 0.18),
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: Text(
                                    '${stats.sessionsThisWeek} done this week',
                                    style: TextStyle(fontFamily: 'Manrope', fontSize: 11, fontWeight: FontWeight.w800, color: accentInk(c, c.lime)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                _StepButton(
                                  icon: Icons.remove_rounded,
                                  tooltip: 'Fewer training days',
                                  enabled: _weeklyDays > 2,
                                  onTap: () => setState(() => _weeklyDays = (_weeklyDays - 1).clamp(2, 7)),
                                ),
                                Expanded(
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text('$_weeklyDays', style: VxType.numeric(c, size: 50)),
                                          const SizedBox(width: 6),
                                          Padding(
                                            padding: const EdgeInsets.only(bottom: 7),
                                            child: Text(
                                              _weeklyDays == 1 ? 'day / week' : 'days / week',
                                              style: context.t.titleSmall!.copyWith(color: c.textSecondary),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      ActivityRing(
                                        progress: weekProgress,
                                        size: 54,
                                        stroke: 6,
                                        color: c.lime,
                                        capDot: true,
                                        child: Text(
                                          '${stats.sessionsThisWeek}',
                                          style: VxType.numeric(c, size: 15),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        remaining == 0 ? 'This week\'s goal is complete.' : '$remaining more ${pluralize(remaining, 'session')} to hit your goal',
                                        textAlign: TextAlign.center,
                                        style: context.t.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                _StepButton(
                                  icon: Icons.add_rounded,
                                  tooltip: 'More training days',
                                  enabled: _weeklyDays < 7,
                                  onTap: () => setState(() => _weeklyDays = (_weeklyDays + 1).clamp(2, 7)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                for (var i = 0; i < 7; i++) ...[
                                  Expanded(
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 240),
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: i < _weeklyDays ? c.lime : c.surfaceHigher,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                  if (i != 6) const SizedBox(width: 6),
                                ],
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Text('Training days', style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary)),
                                const Spacer(),
                                Text('Recovery can fill the rest', style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Daily targets ──
                    Reveal(
                      index: 1,
                      child: VxPanel(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('DAILY TARGETS', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: c.limeInk)),
                                      const SizedBox(height: 6),
                                      Text('Your daily baseline', style: context.t.titleLarge!.copyWith(fontSize: 17)),
                                      const SizedBox(height: 4),
                                      Text('Small consistent wins compound.', style: context.t.bodySmall),
                                    ],
                                  ),
                                ),
                                VxLink(
                                  label: 'Suggest',
                                  icon: Icons.auto_awesome_rounded,
                                  onTap: () => _applySuggested(profile),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _TargetStepper(
                              icon: Icons.timer_rounded,
                              color: c.lime,
                              title: 'Active minutes',
                              subtitle: 'Training time logged each day',
                              valueLabel: '$_minutes',
                              unit: 'min',
                              onMinus: _minutes > 10 ? () => setState(() => _minutes -= 5) : null,
                              onPlus: _minutes < 180 ? () => setState(() => _minutes += 5) : null,
                            ),
                            Divider(height: 1, color: c.stroke),
                            _TargetStepper(
                              icon: Icons.local_fire_department_rounded,
                              color: Vx.ember,
                              title: 'Energy burn · est.',
                              subtitle: 'Model-based calorie goal — not a sensor reading',
                              valueLabel: '$_calories',
                              unit: 'kcal',
                              onMinus: _calories > 100 ? () => setState(() => _calories -= 50) : null,
                              onPlus: _calories < 1500 ? () => setState(() => _calories += 50) : null,
                            ),
                            Divider(height: 1, color: c.stroke),
                            _TargetStepper(
                              icon: Icons.directions_walk_rounded,
                              color: c.cyan,
                              title: 'Daily steps',
                              subtitle: 'Manually logged — VITALX has no step sensor',
                              valueLabel: formatNumber(_steps),
                              unit: 'steps',
                              onMinus: _steps > 2000 ? () => setState(() => _steps -= 500) : null,
                              onPlus: _steps < 20000 ? () => setState(() => _steps += 500) : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Today snapshot ──
                    Reveal(
                      index: 2,
                      child: VxPanel(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('TODAY AGAINST YOUR NEW TARGETS', style: VxType.overline(c, size: 9.5, spacing: 1.4)),
                            const SizedBox(height: 14),
                            _TodayRow(
                              label: 'Active minutes',
                              value: '${(stats.todaySeconds / 60).round()} / $_minutes min',
                              progress: _minutes <= 0 ? 0 : stats.todaySeconds / (_minutes * 60),
                              color: c.lime,
                            ),
                            const SizedBox(height: 12),
                            _TodayRow(
                              label: 'Energy · est.',
                              value: '${formatNumber(stats.todayCalories)} / ${formatNumber(_calories)} kcal',
                              progress: _calories <= 0 ? 0 : stats.todayCalories / _calories,
                              color: Vx.ember,
                            ),
                            const SizedBox(height: 12),
                            _TodayRow(
                              label: 'Steps · manual',
                              value: '${formatCompact(stats.todaySteps)} / ${formatCompact(_steps)}',
                              progress: _steps <= 0 ? 0 : stats.todaySteps / _steps,
                              color: c.cyan,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const EstimateNote(
                      text: 'Energy targets and burn numbers are model-based estimates. Goals are flexible — adjust them to how you feel and recover. Nothing here is medical advice.',
                    ),
                    if (profile.goals.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final g in profile.goals) VxPill(label: g.label, icon: g.icon, dense: true, color: c.violet),
                        ],
                      ),
                    ],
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
                child: Row(
                  children: [
                    if (dirty) ...[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: c.amber, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Text('Unsaved changes', style: context.t.bodySmall!.copyWith(color: c.amber, fontWeight: FontWeight.w700)),
                      const Spacer(),
                    ] else
                      Expanded(child: Text('You are all set.', style: context.t.bodySmall!.copyWith(color: c.textTertiary))),
                    GlowButton(
                      label: 'Save goals',
                      icon: Icons.check_rounded,
                      expanded: false,
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 26),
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

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap, required this.enabled, required this.tooltip});

  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: enabled ? onTap : null,
        scale: 0.9,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: enabled ? c.lime.withValues(alpha: c.isDark ? 0.15 : 0.2) : c.surfaceHigh,
            shape: BoxShape.circle,
            border: Border.all(color: enabled ? c.lime.withValues(alpha: 0.55) : c.stroke, width: 1.2),
          ),
          child: Icon(icon, size: 22, color: enabled ? accentInk(c, c.lime) : c.textTertiary),
        ),
      ),
    );
  }
}

class _TargetStepper extends StatelessWidget {
  const _TargetStepper({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.valueLabel,
    required this.unit,
    required this.onMinus,
    required this.onPlus,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String valueLabel;
  final String unit;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: color.withValues(alpha: c.isDark ? 0.14 : 0.18), borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, size: 20, color: accentInk(c, color)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _MiniStepper(icon: Icons.remove_rounded, onTap: onMinus, tooltip: 'Decrease $title'),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(valueLabel, style: VxType.numeric(c, size: 26)),
                        const SizedBox(width: 5),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(unit, style: context.t.bodySmall!.copyWith(fontWeight: FontWeight.w700, color: c.textSecondary)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _MiniStepper(icon: Icons.add_rounded, onTap: onPlus, tooltip: 'Increase $title'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStepper extends StatelessWidget {
  const _MiniStepper({required this.icon, required this.onTap, required this.tooltip});

  final IconData icon;
  final VoidCallback? onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onTap,
        scale: 0.9,
        child: Container(
          width: 44,
          height: 40,
          decoration: BoxDecoration(
            color: c.surfaceHigh,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.stroke),
          ),
          child: Icon(icon, size: 20, color: enabled ? c.textPrimary : c.textTertiary.withValues(alpha: 0.45)),
        ),
      ),
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({required this.label, required this.value, required this.progress, required this.color});

  final String label;
  final String value;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: context.t.bodySmall!.copyWith(color: c.textSecondary))),
            Text(value, style: context.t.bodySmall!.copyWith(fontWeight: FontWeight.w800, color: c.textPrimary)),
          ],
        ),
        const SizedBox(height: 7),
        VxProgressBar(value: progress, color: color, height: 6),
      ],
    );
  }
}
