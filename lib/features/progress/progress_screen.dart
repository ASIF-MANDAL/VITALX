import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/stats.dart';
import '../../core/widgets/activity_ring.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/prop_3d.dart';
import '../../core/widgets/reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/ui_helpers.dart';
import '../../core/widgets/vx_background.dart';
import '../../data/models/body_entry.dart';
import '../../data/models/enums.dart';
import '../../data/models/saved_state.dart';
import '../../state/providers.dart';
import '../home/home_sheets.dart' show EstimateNote;
import '../workouts/widgets/workout_cards.dart' show SampleBadge;

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  bool _monthView = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final stats = ref.watch(statsProvider);
    final profile = ref.watch(profileProvider);
    final saved = ref.watch(savedProvider);
    final body = ref.watch(bodyProvider);
    final units = profile.units;
    final weekStart = startOfWeek(DateTime.now());
    final showWeeklyReport = profile.notifications['weeklyReport'] ?? true;

    return VxBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, kBottomNavSpace),
          children: [
            SectionHeader(
              overline: 'Your evolution',
              title: 'Progress',
              trailing: VxIconButton(
                icon: Icons.monitor_weight_outlined,
                tooltip: 'Body progress',
                onTap: () => context.push('/progress/body'),
              ),
            ),
            if (saved.sampleSeeded) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const SampleBadge(dense: true),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Charts include labelled sample history from setup.',
                      style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),

            // ── Overview panel ──
            Reveal(
              child: VxPanel(
                padding: const EdgeInsets.fromLTRB(18, 18, 14, 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('TOTAL TRAINING TIME', style: VxType.overline(c, size: 9.5, spacing: 1.4, color: c.limeInk)),
                              const SizedBox(height: 8),
                              AnimatedCounter(
                                value: stats.totalMinutes,
                                formatter: (v) => formatMinutes(v.round()),
                                style: VxType.numeric(c, size: 34),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Across ${stats.totalWorkouts} ${pluralize(stats.totalWorkouts, 'session')} · ${formatNumber(stats.totalCalories)} kcal est.',
                                style: context.t.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const VxProp(type: VxPropType.orb, size: 92),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(height: 1, color: c.stroke),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _OverlineStat(
                            label: 'Current streak',
                            value: '${stats.currentStreak}',
                            unit: stats.currentStreak == 1 ? 'day' : 'days',
                            color: Vx.ember,
                          ),
                        ),
                        Expanded(
                          child: _OverlineStat(
                            label: 'Best streak',
                            value: '${stats.bestStreak}',
                            unit: stats.bestStreak == 1 ? 'day' : 'days',
                            color: c.amber,
                          ),
                        ),
                        Expanded(
                          child: _OverlineStat(
                            label: 'Active days',
                            value: '${stats.activeDays}',
                            unit: 'total',
                            color: c.cyan,
                          ),
                        ),
                        Expanded(
                          child: _OverlineStat(
                            label: 'Avg session',
                            value: '${stats.avgDurationMinutes.round()}',
                            unit: 'min',
                            color: c.violet,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Weekly report (when enabled in settings) ──
            if (showWeeklyReport) ...[
              Container(
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [c.cyan.withValues(alpha: c.isDark ? 0.12 : 0.16), c.cyan.withValues(alpha: c.isDark ? 0.03 : 0.05)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: c.cyan.withValues(alpha: 0.25)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(color: c.cyan.withValues(alpha: c.isDark ? 0.16 : 0.2), borderRadius: BorderRadius.circular(13)),
                      child: Icon(Icons.insights_rounded, size: 19, color: accentInk(c, c.cyan)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WEEKLY REPORT · WEEK OF ${formatMonthDay(weekStart).toUpperCase()}',
                            style: VxType.overline(c, size: 9, spacing: 1.2, color: accentInk(c, c.cyan)),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${stats.sessionsThisWeek} of ${profile.weeklyGoalDays} sessions · ${stats.weeklyMinutes} active min · ${formatNumber(stats.weeklyCalories)} est. kcal · ${stats.activeDaysThisWeek} active ${pluralize(stats.activeDaysThisWeek, 'day')}',
                            style: context.t.bodySmall!.copyWith(color: c.textPrimary, height: 1.45),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // ── Activity chart ──
            Reveal(
              index: 1,
              child: VxPanel(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Training activity', style: context.t.titleLarge!.copyWith(fontSize: 16.5)),
                              const SizedBox(height: 3),
                              Text('Active minutes per day', style: context.t.bodySmall),
                            ],
                          ),
                        ),
                        _RangeToggle(
                          monthView: _monthView,
                          onChanged: (v) => setState(() => _monthView = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 196,
                      child: _ActivityChart(stats: stats, monthView: _monthView),
                    ),
                    const SizedBox(height: 16),
                    Container(height: 1, color: c.stroke),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _RangeSummary(
                            label: _monthView ? 'Sessions · 30 days' : 'Sessions · 7 days',
                            value: '${_rangeSessions(stats, _monthView)}',
                          ),
                        ),
                        Expanded(
                          child: _RangeSummary(
                            label: 'Active minutes',
                            value: '${_rangeMinutes(stats, _monthView)}',
                          ),
                        ),
                        Expanded(
                          child: _RangeSummary(
                            label: 'Est. kcal',
                            value: formatNumber(_rangeCalories(stats, _monthView)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const EstimateNote(
                      text: 'Active minutes come from completed training sessions. Energy burn is a model-based estimate, not a sensor measurement.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Weekly goal + daily targets ──
            Reveal(
              index: 2,
              child: VxPanel(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Goals', style: context.t.titleLarge!.copyWith(fontSize: 16.5)),
                              const SizedBox(height: 3),
                              Text('Your weekly rhythm and daily targets', style: context.t.bodySmall),
                            ],
                          ),
                        ),
                        VxLink(label: 'Adjust', icon: Icons.tune_rounded, onTap: () => context.push('/progress/goals')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        ActivityRing(
                          progress: stats.weekProgress(profile.weeklyGoalDays),
                          size: 92,
                          stroke: 9,
                          color: c.lime,
                          capDot: true,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${stats.sessionsThisWeek}/${profile.weeklyGoalDays}', style: VxType.numeric(c, size: 20)),
                              Text('sessions', style: context.t.bodySmall!.copyWith(fontSize: 9.5, color: c.textTertiary)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            children: [
                              _TargetRow(
                                icon: Icons.timer_rounded,
                                label: 'Daily training',
                                value: '${(stats.todaySeconds / 60).round()} / ${profile.dailyMinutesGoal} min',
                                progress: profile.dailyMinutesGoal <= 0 ? 0 : stats.todaySeconds / (profile.dailyMinutesGoal * 60),
                                color: c.lime,
                              ),
                              const SizedBox(height: 12),
                              _TargetRow(
                                icon: Icons.local_fire_department_rounded,
                                label: 'Daily energy · est.',
                                value: '${formatNumber(stats.todayCalories)} / ${formatNumber(profile.dailyCalorieGoal)} kcal',
                                progress: profile.dailyCalorieGoal <= 0 ? 0 : stats.todayCalories / profile.dailyCalorieGoal,
                                color: Vx.ember,
                              ),
                              const SizedBox(height: 12),
                              _TargetRow(
                                icon: Icons.directions_walk_rounded,
                                label: 'Daily steps · manual',
                                value: '${formatCompact(stats.todaySteps)} / ${formatCompact(profile.dailyStepsGoal)}',
                                progress: profile.dailyStepsGoal <= 0 ? 0 : stats.todaySteps / profile.dailyStepsGoal,
                                color: c.cyan,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Pressable(
                      onTap: () => context.push('/progress/goals'),
                      scale: 0.97,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                        decoration: BoxDecoration(
                          color: c.surfaceHigh,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: c.stroke),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.flag_rounded, size: 16, color: c.limeInk),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                stats.sessionsThisWeek >= profile.weeklyGoalDays
                                    ? 'Weekly goal complete — anything more is a bonus.'
                                    : '${profile.weeklyGoalDays - stats.sessionsThisWeek} more ${pluralize(profile.weeklyGoalDays - stats.sessionsThisWeek, 'session')} to hit this week\'s goal.',
                                style: context.t.bodySmall!.copyWith(color: c.textSecondary),
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded, size: 18, color: c.textTertiary),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Category split ──
            Reveal(
              index: 3,
              child: VxPanel(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Where your effort goes', style: context.t.titleLarge!.copyWith(fontSize: 16.5)),
                    const SizedBox(height: 3),
                    Text('Training minutes by category · all time', style: context.t.bodySmall),
                    const SizedBox(height: 16),
                    _CategorySplit(stats: stats),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Body weight preview ──
            Reveal(
              index: 4,
              child: VxPanel(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                onTap: () => context.push('/progress/body'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Body progress', style: context.t.titleLarge!.copyWith(fontSize: 16.5)),
                              const SizedBox(height: 3),
                              Text('Manual check-ins · weight trend', style: context.t.bodySmall),
                            ],
                          ),
                        ),
                        if (body.isNotEmpty) ...[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatWeight(body.first.weightKg, units),
                                style: VxType.numeric(c, size: 20),
                              ),
                              Text(
                                _weightDeltaLabel(body, units),
                                style: context.t.bodySmall!.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _weightDeltaColor(c, body),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (body.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            const VxProp(type: VxPropType.kettlebell, size: 54, accent: Vx.cyan),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'No check-ins yet. Log your weight and measurements to see how your body changes over time.',
                                style: context.t.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      SizedBox(
                        height: 104,
                        child: _WeightSparkline(body: body, units: units),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.info_outline_rounded, size: 13, color: c.textTertiary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('Manual entries stored on this device.', style: context.t.bodySmall!.copyWith(fontSize: 10.8, color: c.textTertiary)),
                        ),
                        Text('Body & records', style: TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.w800, color: c.limeInk)),
                        Icon(Icons.arrow_forward_rounded, size: 15, color: c.limeInk),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Records preview ──
            if (saved.prs.isNotEmpty) ...[
              const SizedBox(height: 16),
              Reveal(
                index: 5,
                child: VxPanel(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(color: c.amber.withValues(alpha: c.isDark ? 0.14 : 0.18), borderRadius: BorderRadius.circular(12)),
                            child: Icon(Icons.emoji_events_rounded, size: 19, color: accentInk(c, c.amber)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Personal records', style: context.t.titleLarge!.copyWith(fontSize: 16.5)),
                                const SizedBox(height: 2),
                                Text('${saved.prs.length} tracked ${pluralize(saved.prs.length, 'lift', 'lifts')} & skills · manual logs', style: context.t.bodySmall),
                              ],
                            ),
                          ),
                          VxLink(label: 'Manage', icon: Icons.tune_rounded, onTap: () => context.push('/progress/body')),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < saved.prs.length && i < 4; i++) ...[
                        _PrPreviewRow(pr: saved.prs[i], units: units),
                        if (i < saved.prs.length - 1 && i < 3) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Container(height: 1, color: c.stroke)),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

int _rangeSessions(FitnessStats stats, bool month) {
  if (!month) return stats.last7.fold(0, (s, d) => s + d.sessions);
  return stats.last30.fold(0, (s, d) => s + d.sessions);
}

int _rangeMinutes(FitnessStats stats, bool month) {
  if (!month) return stats.last7.fold(0, (s, d) => s + d.minutes);
  return stats.last30.fold(0, (s, d) => s + d.minutes);
}

int _rangeCalories(FitnessStats stats, bool month) {
  if (!month) return stats.last7.fold(0, (s, d) => s + d.calories);
  return stats.last30.fold(0, (s, d) => s + d.calories);
}

String _weightDeltaLabel(List<BodyEntry> body, UnitSystem units) {
  if (body.length < 2) return 'Baseline logged';
  final latest = body.first.weightKg;
  final first = body.last.weightKg;
  final delta = weightInUnit(latest - first, units);
  if (delta.abs() < 0.05) return 'No change';
  final sign = delta > 0 ? '+' : '−';
  return '$sign${delta.abs().toStringAsFixed(1)} ${weightUnitLabel(units)}';
}

Color _weightDeltaColor(VxColors c, List<BodyEntry> body) {
  if (body.length < 2) return c.textTertiary;
  final latest = body.first.weightKg;
  final first = body.last.weightKg;
  final delta = latest - first;
  if (delta.abs() < 0.05) return c.cyan;
  return delta < 0 ? c.limeInk : c.amber;
}

class _OverlineStat extends StatelessWidget {
  const _OverlineStat({required this.label, required this.value, required this.unit, required this.color});

  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 6, height: 6, decoration: BoxDecoration(color: accentInk(c, color), shape: BoxShape.circle)),
            const SizedBox(width: 5),
            Expanded(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodySmall!.copyWith(fontSize: 10.5, color: c.textTertiary)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: VxType.numeric(c, size: 21)),
              const SizedBox(width: 3),
              Text(unit, style: context.t.bodySmall!.copyWith(fontSize: 10.5, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    );
  }
}

class _RangeToggle extends StatelessWidget {
  const _RangeToggle({required this.monthView, required this.onChanged});

  final bool monthView;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget item(String label, bool value) {
      final selected = monthView == value;
      return Pressable(
        onTap: () => onChanged(value),
        scale: 0.95,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? c.lime : Colors.transparent,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: selected ? Vx.ink : c.textSecondary,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: BorderRadius.circular(100), border: Border.all(color: c.stroke)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [item('Week', false), item('Month', true)],
      ),
    );
  }
}

class _RangeSummary extends StatelessWidget {
  const _RangeSummary({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: VxType.numeric(c, size: 19)),
        const SizedBox(height: 3),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodySmall!.copyWith(fontSize: 10.5, color: c.textTertiary)),
      ],
    );
  }
}

class _ActivityChart extends StatelessWidget {
  const _ActivityChart({required this.stats, required this.monthView});

  final FitnessStats stats;
  final bool monthView;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final days = monthView ? stats.last30 : stats.last7;
    final peak = days.fold<int>(0, (m, d) => math.max(m, d.minutes));
    final step = peak <= 30
        ? 15
        : peak <= 60
            ? 20
            : peak <= 120
                ? 30
                : 60;
    final maxY = ((peak == 0 ? step : peak) / step).ceil() * step;

    return BarChart(
      BarChartData(
        maxY: maxY.toDouble(),
        minY: 0,
        alignment: BarChartAlignment.spaceBetween,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: step.toDouble(),
          getDrawingHorizontalLine: (_) => FlLine(color: c.stroke, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: step.toDouble(),
              getTitlesWidget: (value, meta) {
                if (value == 0) return const SizedBox.shrink();
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    value.round().toString(),
                    style: TextStyle(fontFamily: 'Manrope', fontSize: 10, fontWeight: FontWeight.w600, color: c.textTertiary),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= days.length) return const SizedBox.shrink();
                final day = days[index].day;
                final isLast = index == days.length - 1;
                if (monthView) {
                  final showLabel = isLast || index == 0 || index % 6 == 0;
                  if (!showLabel) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    space: 8,
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10,
                        fontWeight: isLast ? FontWeight.w800 : FontWeight.w600,
                        color: isLast ? c.limeInk : c.textTertiary,
                      ),
                    ),
                  );
                }
                return SideTitleWidget(
                  meta: meta,
                  space: 8,
                  child: Text(
                    isLast ? 'Today' : weekdayShort(day).substring(0, 1),
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10.5,
                      fontWeight: isLast ? FontWeight.w800 : FontWeight.w700,
                      color: isLast ? c.limeInk : c.textTertiary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => c.isDark ? const Color(0xFF262C3D) : const Color(0xFF14171F),
            tooltipBorderRadius: BorderRadius.circular(12),
            tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            tooltipMargin: 10,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              if (group.x < 0 || group.x >= days.length) return null;
              final a = days[group.x];
              return BarTooltipItem(
                '${formatDateShort(a.day)}\n${a.minutes} min · ${a.sessions} ${pluralize(a.sessions, 'session')}',
                const TextStyle(fontFamily: 'Manrope', fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.white, height: 1.4),
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < days.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: days[i].minutes.toDouble(),
                  width: monthView ? 6.5 : 20,
                  borderRadius: BorderRadius.circular(monthView ? 4 : 7),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: days[i].rest && days[i].sessions == 0
                        ? [c.violet.withValues(alpha: 0.35), c.violet.withValues(alpha: 0.65)]
                        : [Vx.limeDeep, i == days.length - 1 ? Vx.limeBright : c.lime],
                  ),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxY.toDouble(),
                    color: c.isDark ? Colors.white.withValues(alpha: 0.045) : Colors.black.withValues(alpha: 0.04),
                  ),
                ),
              ],
            ),
        ],
      ),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  final IconData icon;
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
            Icon(icon, size: 14, color: accentInk(c, color)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textSecondary)),
            ),
            const SizedBox(width: 6),
            Text(value, style: context.t.bodySmall!.copyWith(fontSize: 11, fontWeight: FontWeight.w800, color: c.textPrimary)),
          ],
        ),
        const SizedBox(height: 7),
        VxProgressBar(value: progress, color: color, height: 6),
      ],
    );
  }
}

class _CategorySplit extends StatelessWidget {
  const _CategorySplit({required this.stats});

  final FitnessStats stats;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final entries = stats.categoryMinutes.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            const VxProp(type: VxPropType.plate, size: 54),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Complete your first session and your training mix will appear here.',
                style: context.t.bodySmall,
              ),
            ),
          ],
        ),
      );
    }
    final total = entries.fold<int>(0, (s, e) => s + e.value);
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          Builder(
            builder: (context) {
              final e = entries[i];
              final accent = categoryColor(c, e.key);
              final pct = total == 0 ? 0.0 : e.value / total;
              return Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: accent.withValues(alpha: c.isDark ? 0.14 : 0.18), borderRadius: BorderRadius.circular(11)),
                        child: Icon(e.key.icon, size: 16, color: accentInk(c, accent)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(e.key.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 13.5)),
                      ),
                      Text(formatMinutes(e.value), style: VxType.numeric(c, size: 14.5)),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 38,
                        child: Text(
                          '${(pct * 100).round()}%',
                          textAlign: TextAlign.right,
                          style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  VxProgressBar(value: pct, color: accent, height: 6),
                ],
              );
            },
          ),
          if (i != entries.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _WeightSparkline extends StatelessWidget {
  const _WeightSparkline({required this.body, required this.units});

  final List<BodyEntry> body;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final chronological = body.reversed.toList();
    final recent = chronological.length > 14 ? chronological.sublist(chronological.length - 14) : chronological;
    final values = [for (final e in recent) weightInUnit(e.weightKg, units)];
    final spots = [for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i])];
    var minV = values.reduce(math.min);
    var maxV = values.reduce(math.max);
    if ((maxV - minV).abs() < 0.5) {
      minV -= 0.8;
      maxV += 0.8;
    } else {
      final pad = (maxV - minV) * 0.22;
      minV -= pad;
      maxV += pad;
    }

    return LineChart(
      LineChartData(
        minY: minV,
        maxY: maxV,
        minX: -0.25,
        maxX: (values.length - 1) + 0.25,
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            preventCurveOverShooting: true,
            color: c.lime,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: values.length <= 10,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 3,
                color: c.bg,
                strokeWidth: 2,
                strokeColor: c.lime,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [c.lime.withValues(alpha: c.isDark ? 0.26 : 0.32), c.lime.withValues(alpha: 0.0)],
              ),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }
}

class _PrPreviewRow extends StatelessWidget {
  const _PrPreviewRow({required this.pr, required this.units});

  final PersonalRecord pr;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final history = pr.history;
    final first = history.isEmpty ? null : history.first.value;
    final current = pr.value;
    final delta = first == null ? null : prValueInUnit(current - first, pr.unit, units);
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: BorderRadius.circular(11), border: Border.all(color: c.stroke)),
          child: Icon(Icons.fitness_center_rounded, size: 16, color: c.limeInk),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pr.exercise, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 13.5)),
              if (pr.achievedAt != null) ...[
                const SizedBox(height: 2),
                Text('Last logged ${formatMonthDay(pr.achievedAt!)}', style: context.t.bodySmall!.copyWith(fontSize: 10.8, color: c.textTertiary)),
              ],
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(formatPrValue(current, pr.unit, units), style: VxType.numeric(c, size: 16.5)),
            if (delta != null && delta.abs() > 0.001) ...[
              const SizedBox(height: 2),
              Text(
                '${delta > 0 ? '+' : '−'}${formatPrValue(delta.abs(), pr.unit, units)}',
                style: context.t.bodySmall!.copyWith(fontSize: 10.5, fontWeight: FontWeight.w800, color: c.limeInk),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
