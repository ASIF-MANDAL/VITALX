import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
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
import '../../state/actions.dart';
import '../../state/providers.dart';
import '../home/home_sheets.dart' show EstimateNote;
import '../workouts/widgets/workout_cards.dart' show SampleBadge;

enum _BodyMetric {
  weight('Weight', Icons.monitor_weight_outlined),
  bodyFat('Body fat', Icons.percent_rounded),
  waist('Waist', Icons.straighten_rounded);

  const _BodyMetric(this.label, this.icon);
  final String label;
  final IconData icon;
}

class BodyProgressScreen extends ConsumerStatefulWidget {
  const BodyProgressScreen({super.key});

  @override
  ConsumerState<BodyProgressScreen> createState() => _BodyProgressScreenState();
}

class _BodyProgressScreenState extends ConsumerState<BodyProgressScreen> {
  _BodyMetric _metric = _BodyMetric.weight;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final body = ref.watch(bodyProvider);
    final saved = ref.watch(savedProvider);
    final units = ref.watch(profileProvider.select((p) => p.units));
    final latest = body.isNotEmpty ? body.first : null;

    final available = <_BodyMetric>[
      _BodyMetric.weight,
      if (body.any((e) => e.bodyFatPct != null)) _BodyMetric.bodyFat,
      if (body.any((e) => e.waistCm != null)) _BodyMetric.waist,
    ];
    final metric = available.contains(_metric) ? _metric : _BodyMetric.weight;
    final hasSamples = body.any((e) => e.isSample);

    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              VxSubHeader(
                overline: 'Manual check-ins',
                title: 'Body & Records',
                trailing: VxIconButton(
                  icon: Icons.add_rounded,
                  tooltip: 'Log check-in',
                  filled: true,
                  onTap: () => _openCheckInSheet(context),
                ),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 36 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    // ── Latest measurements summary ──
                    Reveal(
                      child: VxPanel(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                        child: latest == null
                            ? _EmptyBody(onAdd: () => _openCheckInSheet(context))
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'CURRENT WEIGHT · ${formatRelativeDay(latest.date).toUpperCase()}',
                                              style: VxType.overline(c, size: 9.5, spacing: 1.4, color: c.limeInk),
                                            ),
                                            const SizedBox(height: 9),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.baseline,
                                              textBaseline: TextBaseline.alphabetic,
                                              children: [
                                                Text(
                                                  weightInUnit(latest.weightKg, units).toStringAsFixed(1),
                                                  style: VxType.numeric(c, size: 44),
                                                ),
                                                const SizedBox(width: 6),
                                                Padding(
                                                  padding: const EdgeInsets.only(bottom: 5),
                                                  child: Text(
                                                    weightUnitLabel(units),
                                                    style: context.t.titleMedium!.copyWith(color: c.textSecondary),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                _DeltaChip(body: body, units: units),
                                                if (latest.isSample) ...[
                                                  const SizedBox(width: 8),
                                                  const SampleBadge(dense: true),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const VxProp(type: VxPropType.kettlebell, size: 84, accent: Vx.cyan),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Container(height: 1, color: c.stroke),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _MiniMeasure(
                                          label: 'Body fat',
                                          value: latest.bodyFatPct == null ? '—' : '${latest.bodyFatPct!.toStringAsFixed(1)}%',
                                        ),
                                      ),
                                      Expanded(
                                        child: _MiniMeasure(
                                          label: 'Waist',
                                          value: latest.waistCm == null ? '—' : formatLength(latest.waistCm!, units),
                                        ),
                                      ),
                                      Expanded(
                                        child: _MiniMeasure(
                                          label: 'Chest',
                                          value: latest.chestCm == null ? '—' : formatLength(latest.chestCm!, units),
                                        ),
                                      ),
                                      Expanded(
                                        child: _MiniMeasure(
                                          label: 'Arm',
                                          value: latest.armCm == null ? '—' : formatLength(latest.armCm!, units),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Trend chart ──
                    Reveal(
                      index: 1,
                      child: VxPanel(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Trend', style: context.t.titleLarge!.copyWith(fontSize: 16.5)),
                                      const SizedBox(height: 3),
                                      Text('Your manual check-ins over time', style: context.t.bodySmall),
                                    ],
                                  ),
                                ),
                                VxPill(
                                  label: 'Log',
                                  icon: Icons.add_rounded,
                                  selected: true,
                                  dense: true,
                                  onTap: () => _openCheckInSheet(context),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final m in available)
                                  VxPill(
                                    label: m.label,
                                    icon: m.icon,
                                    dense: true,
                                    selected: metric == m,
                                    solid: metric == m,
                                    onTap: () => setState(() => _metric = m),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 214,
                              child: _TrendChart(entries: body, metric: metric, units: units),
                            ),
                            const SizedBox(height: 12),
                            const EstimateNote(
                              text: 'Manual entries stored only on this device. Weight and measurements are not captured from a scale, wearable or sensor.',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // ── Check-in history ──
                    SectionHeader(
                      title: 'Check-in history',
                      subtitle: '${body.length} ${pluralize(body.length, 'entry', 'entries')} · newest first',
                      actionLabel: 'Add',
                      actionIcon: Icons.add_rounded,
                      onAction: () => _openCheckInSheet(context),
                    ),
                    const SizedBox(height: 12),
                    if (hasSamples && saved.sampleSeeded) ...[
                      Row(
                        children: [
                          const SampleBadge(dense: true),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Demo check-ins from setup are labelled SAMPLE. New logs are marked as manual.',
                              style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (body.isEmpty)
                      VxPanel(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'No check-ins yet. Tap "Log" to record your first weight and measurements.',
                          style: context.t.bodyMedium,
                        ),
                      )
                    else
                      for (var i = 0; i < body.length; i++) ...[
                        _CheckInTile(
                          entry: body[i],
                          units: units,
                          onDelete: () => _confirmDeleteEntry(body[i]),
                        ),
                        if (i != body.length - 1) const SizedBox(height: 10),
                      ],
                    const SizedBox(height: 24),

                    // ── Personal records ──
                    SectionHeader(
                      title: 'Personal records',
                      subtitle: 'Strength & skill bests · manually logged',
                      actionLabel: 'Add PR',
                      actionIcon: Icons.add_rounded,
                      onAction: () => _openPrSheet(context),
                    ),
                    const SizedBox(height: 12),
                    if (saved.prs.isEmpty)
                      VxPanel(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            const VxProp(type: VxPropType.plate, size: 58, accent: Vx.amber),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'No personal records yet. Log your best lifts and skills to track progress over time.',
                                style: context.t.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      VxPanel(
                        padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                        child: Column(
                          children: [
                            for (var i = 0; i < saved.prs.length; i++) ...[
                              _PrRow(
                                pr: saved.prs[i],
                                units: units,
                                onDelete: () => _confirmDeletePr(saved.prs[i]),
                              ),
                              if (i != saved.prs.length - 1) Container(height: 1, color: c.stroke),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 14, color: c.textTertiary),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'Personal records are self-reported and never auto-detected from a workout. Use them as a simple training journal.',
                            style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary, height: 1.45),
                          ),
                        ),
                      ],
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

  Future<void> _openCheckInSheet(BuildContext context) {
    return showVxSheet(context, (_) => const _CheckInSheet());
  }

  Future<void> _openPrSheet(BuildContext context) {
    return showVxSheet(context, (_) => const _PrSheet());
  }

  Future<void> _confirmDeleteEntry(BodyEntry entry) async {
    final confirmed = await showVxConfirm(
      context,
      title: 'Delete this check-in?',
      message: '${formatDateLong(entry.date)} · ${formatWeight(entry.weightKg, ref.read(profileProvider).units)} will be removed from your trend and history.',
      confirmLabel: 'Delete',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed || !mounted) return;
    ref.read(bodyProvider.notifier).remove(entry.id);
    final remaining = ref.read(bodyProvider);
    if (remaining.isNotEmpty) {
      ref.read(profileProvider.notifier).setWeight(remaining.first.weightKg);
    }
    if (!mounted) return;
    showVxToast(context, 'Check-in deleted', icon: Icons.delete_sweep_rounded);
    syncAchievements(ref);
  }

  Future<void> _confirmDeletePr(PersonalRecord pr) async {
    final confirmed = await showVxConfirm(
      context,
      title: 'Delete "${pr.exercise}" PR?',
      message: 'This record and its progression history will be removed from this device.',
      confirmLabel: 'Delete',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed || !mounted) return;
    ref.read(savedProvider.notifier).deletePr(pr.id);
    showVxToast(context, 'Personal record deleted', icon: Icons.delete_sweep_rounded);
    syncAchievements(ref);
  }
}

// ───────────────────────── Trend chart ─────────────────────────

class _MetricPoint {
  const _MetricPoint(this.date, this.value);
  final DateTime date;
  final double value;
}

List<_MetricPoint> _pointsFor(List<BodyEntry> entries, _BodyMetric metric, UnitSystem units) {
  final chronological = entries.reversed.toList();
  final points = <_MetricPoint>[];
  for (final e in chronological) {
    switch (metric) {
      case _BodyMetric.weight:
        points.add(_MetricPoint(e.date, weightInUnit(e.weightKg, units)));
      case _BodyMetric.bodyFat:
        if (e.bodyFatPct != null) points.add(_MetricPoint(e.date, e.bodyFatPct!));
      case _BodyMetric.waist:
        if (e.waistCm != null) points.add(_MetricPoint(e.date, lengthInUnit(e.waistCm!, units)));
    }
  }
  if (points.length > 16) return points.sublist(points.length - 16);
  return points;
}

String _formatMetric(double value, _BodyMetric metric, UnitSystem units) {
  switch (metric) {
    case _BodyMetric.weight:
      return '${value.toStringAsFixed(1)} ${weightUnitLabel(units)}';
    case _BodyMetric.bodyFat:
      return '${value.toStringAsFixed(1)}%';
    case _BodyMetric.waist:
      return formatLength(lengthFromUnit(value, units), units);
  }
}

double _niceInterval(double raw) {
  const steps = [0.5, 1.0, 2.0, 2.5, 5.0, 10.0, 20.0, 25.0, 50.0, 100.0];
  for (final s in steps) {
    if (raw <= s) return s;
  }
  return 200.0;
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.entries, required this.metric, required this.units});

  final List<BodyEntry> entries;
  final _BodyMetric metric;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final points = _pointsFor(entries, metric, units);

    if (points.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const VxProp(type: VxPropType.plate, size: 62, accent: Vx.cyan),
            const SizedBox(height: 12),
            Text('No ${metric.label.toLowerCase()} data yet', style: context.t.titleSmall!.copyWith(color: c.textPrimary)),
            const SizedBox(height: 4),
            Text('Log a check-in with this measurement to plot it.', style: context.t.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      );
    }

    if (points.length == 1) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_formatMetric(points.first.value, metric, units), style: VxType.numeric(c, size: 36, color: c.limeInk)),
            const SizedBox(height: 6),
            Text('Logged ${formatMonthDay(points.first.date)}', style: context.t.bodySmall),
            const SizedBox(height: 10),
            Text('Log another check-in to see your trend line.', style: context.t.bodySmall!.copyWith(color: c.textTertiary)),
          ],
        ),
      );
    }

    final values = points.map((p) => p.value).toList();
    var minV = values.reduce(math.min);
    var maxV = values.reduce(math.max);
    final range = maxV - minV;
    if (range < 0.5) {
      final pad = math.max(0.8, maxV * 0.03);
      minV -= pad;
      maxV += pad;
    } else {
      final pad = range * 0.28;
      minV -= pad;
      maxV += pad;
    }
    final interval = _niceInterval((maxV - minV) / 3.2);
    final accent = switch (metric) {
      _BodyMetric.weight => c.lime,
      _BodyMetric.bodyFat => c.cyan,
      _BodyMetric.waist => c.violet,
    };
    final labelEvery = math.max(1, ((points.length - 1) / 3).ceil());
    final decimals = interval < 1 ? 1 : 0;

    return LineChart(
      LineChartData(
        minX: -0.35,
        maxX: (points.length - 1) + 0.35,
        minY: (minV / interval).floor() * interval,
        maxY: (maxV / interval).ceil() * interval,
        clipData: const FlClipData.none(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (_) => FlLine(color: c.stroke, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: interval,
              getTitlesWidget: (value, meta) {
                return SideTitleWidget(
                  meta: meta,
                  space: 8,
                  child: Text(
                    value.toStringAsFixed(decimals),
                    style: TextStyle(fontFamily: 'Manrope', fontSize: 10, fontWeight: FontWeight.w600, color: c.textTertiary),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= points.length) return const SizedBox.shrink();
                if ((value - index).abs() > 0.01) return const SizedBox.shrink();
                final isFirst = index == 0;
                final isLast = index == points.length - 1;
                if (!isFirst && !isLast && index % labelEvery != 0) return const SizedBox.shrink();
                return SideTitleWidget(
                  meta: meta,
                  space: 8,
                  child: Text(
                    formatMonthDay(points[index].date),
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10,
                      fontWeight: isLast ? FontWeight.w800 : FontWeight.w600,
                      color: isLast ? accentInk(c, accent) : c.textTertiary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          enabled: true,
          handleBuiltInTouches: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => c.isDark ? const Color(0xFF262C3D) : const Color(0xFF14171F),
            tooltipBorderRadius: BorderRadius.circular(12),
            tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            tooltipMargin: 12,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (spots) {
              return [
                for (final s in spots)
                  if (s.spotIndex >= 0 && s.spotIndex < points.length)
                    LineTooltipItem(
                      '${formatDateShort(points[s.spotIndex].date)}\n${_formatMetric(points[s.spotIndex].value, metric, units)}',
                      const TextStyle(fontFamily: 'Manrope', fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.white, height: 1.4),
                    )
                  else
                    null,
              ];
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [for (var i = 0; i < points.length; i++) FlSpot(i.toDouble(), points[i].value)],
            isCurved: true,
            curveSmoothness: 0.28,
            preventCurveOverShooting: true,
            color: accent,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: points.length <= 12,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 3.4,
                color: c.bg,
                strokeWidth: 2,
                strokeColor: accent,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [accent.withValues(alpha: c.isDark ? 0.26 : 0.30), accent.withValues(alpha: 0.0)],
              ),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeOutCubic,
    );
  }
}

// ───────────────────────── Small pieces ─────────────────────────

class _DeltaChip extends StatelessWidget {
  const _DeltaChip({required this.body, required this.units});

  final List<BodyEntry> body;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (body.length < 2) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: BorderRadius.circular(100), border: Border.all(color: c.stroke)),
        child: Text('Baseline logged', style: context.t.bodySmall!.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: c.textSecondary)),
      );
    }
    final latest = body.first.weightKg;
    final first = body.last.weightKg;
    final delta = weightInUnit(latest - first, units);
    final unchanged = delta.abs() < 0.05;
    final color = unchanged ? c.cyan : (delta < 0 ? c.limeInk : c.amber);
    final sign = delta > 0 ? '+' : '−';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: c.isDark ? 0.13 : 0.16), borderRadius: BorderRadius.circular(100)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(unchanged ? Icons.trending_flat_rounded : (delta < 0 ? Icons.trending_down_rounded : Icons.trending_up_rounded), size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            unchanged ? 'No change' : '$sign${delta.abs().toStringAsFixed(1)} ${weightUnitLabel(units)} since start',
            style: context.t.bodySmall!.copyWith(fontSize: 11, fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}

class _MiniMeasure extends StatelessWidget {
  const _MiniMeasure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: VxType.overline(c, size: 8.8, spacing: 1.1, color: c.textTertiary)),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: VxType.numeric(c, size: 16, weight: FontWeight.w700)),
        ),
      ],
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const VxProp(type: VxPropType.kettlebell, size: 72, accent: Vx.cyan),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Start your baseline', style: context.t.titleLarge!.copyWith(fontSize: 17)),
                  const SizedBox(height: 5),
                  Text('Log your weight and a few measurements to unlock trends and celebrate changes over time.', style: context.t.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GlowButton(label: 'Log first check-in', icon: Icons.add_rounded, height: 50, onPressed: onAdd),
      ],
    );
  }
}

class _CheckInTile extends StatelessWidget {
  const _CheckInTile({required this.entry, required this.units, required this.onDelete});

  final BodyEntry entry;
  final UnitSystem units;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final chips = <String>[
      if (entry.bodyFatPct != null) '${entry.bodyFatPct!.toStringAsFixed(1)}% fat',
      if (entry.waistCm != null) 'Waist ${formatLength(entry.waistCm!, units)}',
      if (entry.chestCm != null) 'Chest ${formatLength(entry.chestCm!, units)}',
      if (entry.hipsCm != null) 'Hips ${formatLength(entry.hipsCm!, units)}',
      if (entry.armCm != null) 'Arm ${formatLength(entry.armCm!, units)}',
      if (entry.thighCm != null) 'Thigh ${formatLength(entry.thighCm!, units)}',
    ];
    return VxPanel(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      radius: 22,
      shadow: false,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (entry.isSample ? c.violet : c.lime).withValues(alpha: c.isDark ? 0.14 : 0.18),
              borderRadius: BorderRadius.circular(15),
            ),
            alignment: Alignment.center,
            child: Icon(entry.isSample ? Icons.science_rounded : Icons.monitor_weight_outlined, size: 21, color: accentInk(c, entry.isSample ? c.violet : c.lime)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(formatRelativeDay(entry.date), style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 14)),
                    const SizedBox(width: 7),
                    Text(formatTime(entry.date), style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary)),
                    if (entry.isSample) ...[
                      const SizedBox(width: 7),
                      const SampleBadge(dense: true),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  chips.isEmpty ? 'Weight only' : chips.join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formatWeight(entry.weightKg, units), style: VxType.numeric(c, size: 17)),
              const SizedBox(height: 2),
              Text(entry.isSample ? 'sample' : 'manual', style: context.t.bodySmall!.copyWith(fontSize: 10, color: c.textTertiary)),
            ],
          ),
          const SizedBox(width: 2),
          VxIconButton(
            icon: Icons.close_rounded,
            tooltip: 'Delete check-in',
            size: 36,
            iconSize: 17,
            blur: 0,
            color: c.textTertiary,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}

class _PrRow extends StatelessWidget {
  const _PrRow({required this.pr, required this.units, required this.onDelete});

  final PersonalRecord pr;
  final UnitSystem units;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final history = pr.history;
    final first = history.isEmpty ? null : history.first.value;
    final current = pr.value;
    final delta = first == null ? null : prValueInUnit(current - first, pr.unit, units);
    final best = history.isEmpty ? current : history.map((p) => p.value).reduce(math.max);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: c.amber.withValues(alpha: c.isDark ? 0.13 : 0.17), borderRadius: BorderRadius.circular(14)),
            child: Icon(Icons.emoji_events_rounded, size: 19, color: accentInk(c, c.amber)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pr.exercise, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 14)),
                const SizedBox(height: 3),
                Text(
                  pr.achievedAt == null
                      ? '${history.length} ${pluralize(history.length, 'log')}'
                      : '${history.length} ${pluralize(history.length, 'log')} · best ${formatPrValue(best, pr.unit, units)} · ${formatMonthDay(pr.achievedAt!)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formatPrValue(current, pr.unit, units), style: VxType.numeric(c, size: 17)),
              if (delta != null && delta.abs() > 0.001) ...[
                const SizedBox(height: 2),
                Text(
                  '${delta > 0 ? '+' : '−'}${formatPrValue(delta.abs(), pr.unit, units)}',
                  style: context.t.bodySmall!.copyWith(fontSize: 10.5, fontWeight: FontWeight.w800, color: delta > 0 ? c.limeInk : c.amber),
                ),
              ],
            ],
          ),
          const SizedBox(width: 2),
          VxIconButton(
            icon: Icons.close_rounded,
            tooltip: 'Delete PR',
            size: 36,
            iconSize: 17,
            blur: 0,
            color: c.textTertiary,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Sheets ─────────────────────────

double? _parseNum(String raw) {
  final cleaned = raw.trim().replaceAll(',', '.');
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}

class _CheckInSheet extends ConsumerStatefulWidget {
  const _CheckInSheet();

  @override
  ConsumerState<_CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends ConsumerState<_CheckInSheet> {
  late final TextEditingController _weight;
  final TextEditingController _bodyFat = TextEditingController();
  final TextEditingController _waist = TextEditingController();
  final TextEditingController _chest = TextEditingController();
  final TextEditingController _hips = TextEditingController();
  final TextEditingController _arm = TextEditingController();
  final TextEditingController _thigh = TextEditingController();
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider);
    final units = profile.units;
    final body = ref.read(bodyProvider);
    final latest = body.isNotEmpty ? body.first : null;
    String fmt(double? v) => v == null ? '' : (v % 1 == 0 ? v.round().toString() : v.toStringAsFixed(1));

    final weightValue = weightInUnit(latest?.weightKg ?? profile.weightKg, units);
    _weight = TextEditingController(text: fmt(weightValue));
    _bodyFat.text = fmt(latest?.bodyFatPct);
    _waist.text = fmt(latest?.waistCm == null ? null : lengthInUnit(latest!.waistCm!, units));
    _chest.text = fmt(latest?.chestCm == null ? null : lengthInUnit(latest!.chestCm!, units));
    _hips.text = fmt(latest?.hipsCm == null ? null : lengthInUnit(latest!.hipsCm!, units));
    _arm.text = fmt(latest?.armCm == null ? null : lengthInUnit(latest!.armCm!, units));
    _thigh.text = fmt(latest?.thighCm == null ? null : lengthInUnit(latest!.thighCm!, units));
  }

  @override
  void dispose() {
    _weight.dispose();
    _bodyFat.dispose();
    _waist.dispose();
    _chest.dispose();
    _hips.dispose();
    _arm.dispose();
    _thigh.dispose();
    super.dispose();
  }

  double? _lengthKg(String raw, UnitSystem units) {
    final v = _parseNum(raw);
    if (v == null || v <= 0) return null;
    return lengthFromUnit(v, units);
  }

  void _save() {
    final units = ref.read(profileProvider).units;
    final weightInput = _parseNum(_weight.text);
    final weightKg = weightInput == null ? null : weightFromUnit(weightInput, units);
    final weightValid = weightKg != null && weightKg >= 25 && weightKg <= 400;
    final fat = _parseNum(_bodyFat.text);
    final fatValid = _bodyFat.text.trim().isEmpty || (fat != null && fat >= 2 && fat <= 70);
    final lengthsValid = [_waist, _chest, _hips, _arm, _thigh].every((c) {
      final t = c.text.trim();
      if (t.isEmpty) return true;
      final v = _parseNum(t);
      return v != null && v > 0 && v < 300;
    });

    if (!weightValid || !fatValid || !lengthsValid) {
      setState(() => _showErrors = true);
      if (!weightValid) {
        showVxToast(context, 'Enter a weight between ${weightInUnit(25, units).round()} and ${weightInUnit(400, units).round()} ${weightUnitLabel(units)}', error: true, icon: Icons.error_outline_rounded);
      } else if (!fatValid) {
        showVxToast(context, 'Body fat must be between 2% and 70%', error: true, icon: Icons.error_outline_rounded);
      } else {
        showVxToast(context, 'Measurements must be positive numbers', error: true, icon: Icons.error_outline_rounded);
      }
      return;
    }

    final now = DateTime.now();
    final entry = BodyEntry(
      id: 'body-${now.microsecondsSinceEpoch}',
      date: now,
      weightKg: weightKg,
      bodyFatPct: _bodyFat.text.trim().isEmpty ? null : fat,
      waistCm: _lengthKg(_waist.text, units),
      chestCm: _lengthKg(_chest.text, units),
      hipsCm: _lengthKg(_hips.text, units),
      armCm: _lengthKg(_arm.text, units),
      thighCm: _lengthKg(_thigh.text, units),
    );
    logBodyEntry(ref, entry);
    final hostContext = Navigator.of(context);
    hostContext.pop();
    showVxToast(context, 'Check-in logged · ${formatWeight(entry.weightKg, units)}', icon: Icons.monitor_weight_outlined);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final units = ref.watch(profileProvider.select((p) => p.units));
    final weightUnit = weightUnitLabel(units);
    final lengthUnit = lengthUnitLabel(units);
    final weightInvalid = _showErrors && !(() {
      final v = _parseNum(_weight.text);
      if (v == null) return false;
      final kg = weightFromUnit(v, units);
      return kg >= 25 && kg <= 400;
    })();

    return VxSheet(
      title: 'Log check-in',
      subtitle: 'Manually recorded today · stored only on this device.',
      trailing: VxIconButton(icon: Icons.close_rounded, size: 40, iconSize: 19, onTap: () => Navigator.of(context).pop()),
      footer: GlowButton(label: 'Save check-in', icon: Icons.check_rounded, onPressed: _save),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel(label: 'Weight', required: true, error: weightInvalid ? 'Enter a realistic weight in $weightUnit' : null),
          const SizedBox(height: 8),
          TextField(
            controller: _weight,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            onChanged: (_) => setState(() {}),
            style: VxType.numeric(c, size: 24, weight: FontWeight.w700),
            decoration: InputDecoration(
              suffixText: weightUnit,
              suffixStyle: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w700, color: c.textTertiary),
              prefixIcon: const Icon(Icons.monitor_weight_outlined, size: 20),
              enabledBorder: weightInvalid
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
                    const _FieldLabel(label: 'Body fat'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _bodyFat,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                      style: VxType.numeric(c, size: 19, weight: FontWeight.w700),
                      decoration: InputDecoration(
                        hintText: 'Optional',
                        suffixText: '%',
                        suffixStyle: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w700, color: c.textTertiary),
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
                    _FieldLabel(label: 'Waist ($lengthUnit)'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _waist,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                      style: VxType.numeric(c, size: 19, weight: FontWeight.w700),
                      decoration: const InputDecoration(hintText: 'Optional'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text('Other measurements · optional', style: VxType.overline(c, size: 9.5, spacing: 1.4)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _MeasureInput(controller: _chest, label: 'Chest', unit: lengthUnit)),
              const SizedBox(width: 10),
              Expanded(child: _MeasureInput(controller: _hips, label: 'Hips', unit: lengthUnit)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _MeasureInput(controller: _arm, label: 'Arm', unit: lengthUnit)),
              const SizedBox(width: 10),
              Expanded(child: _MeasureInput(controller: _thigh, label: 'Thigh', unit: lengthUnit)),
            ],
          ),
          const SizedBox(height: 16),
          const EstimateNote(
            text: 'Manual entry. Nothing is measured automatically — leave any field blank if you did not measure it.',
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, this.required = false, this.error});

  final String label;
  final bool required;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      children: [
        Text(label.toUpperCase(), style: VxType.overline(c, size: 9.5, spacing: 1.4, color: error != null ? c.danger : null)),
        if (required) Text(' *', style: VxType.overline(c, size: 9.5, color: c.limeInk)),
        if (error != null) ...[
          const SizedBox(width: 8),
          Expanded(child: Text(error!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.danger))),
        ],
      ],
    );
  }
}

class _MeasureInput extends StatelessWidget {
  const _MeasureInput({required this.controller, required this.label, required this.unit});

  final TextEditingController controller;
  final String label;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      style: context.t.titleMedium!.copyWith(fontSize: 15),
      decoration: InputDecoration(
        hintText: '$label ($unit)',
      ),
    );
  }
}

class _PrSheet extends ConsumerStatefulWidget {
  const _PrSheet();

  @override
  ConsumerState<_PrSheet> createState() => _PrSheetState();
}

class _PrSheetState extends ConsumerState<_PrSheet> {
  final TextEditingController _exercise = TextEditingController();
  final TextEditingController _value = TextEditingController();
  String _unit = 'kg';
  bool _showErrors = false;

  @override
  void dispose() {
    _exercise.dispose();
    _value.dispose();
    super.dispose();
  }

  void _save() {
    final name = _exercise.text.trim();
    final raw = _parseNum(_value.text);
    if (name.isEmpty || raw == null || raw <= 0 || raw > 2000) {
      setState(() => _showErrors = true);
      showVxToast(context, 'Enter an exercise and a valid record value', error: true, icon: Icons.error_outline_rounded);
      return;
    }
    final units = ref.read(profileProvider).units;
    final stored = prValueFromUnit(raw, _unit, units);
    ref.read(savedProvider.notifier).upsertPr(exercise: name, value: stored, unit: _unit);
    Navigator.of(context).pop();
    showVxToast(context, 'PR saved · $name ${formatPrValue(stored, _unit, units)}', icon: Icons.emoji_events_rounded);
    syncAchievements(ref);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final units = ref.watch(profileProvider.select((p) => p.units));
    final nameInvalid = _showErrors && _exercise.text.trim().isEmpty;
    final valueInvalid = _showErrors && ((_parseNum(_value.text) ?? 0) <= 0);
    final displayUnit = _unit == 'kg' ? weightUnitLabel(units) : 'reps';

    return VxSheet(
      title: 'Log a personal record',
      subtitle: 'Self-reported best for a lift, rep test or skill.',
      trailing: VxIconButton(icon: Icons.close_rounded, size: 40, iconSize: 19, onTap: () => Navigator.of(context).pop()),
      footer: GlowButton(label: 'Save record', icon: Icons.emoji_events_rounded, onPressed: _save),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel(label: 'Exercise or skill', required: true, error: nameInvalid ? 'Required' : null),
          const SizedBox(height: 8),
          TextField(
            controller: _exercise,
            textCapitalization: TextCapitalization.words,
            maxLength: 32,
            onChanged: (_) => setState(() {}),
            style: context.t.titleMedium!.copyWith(fontSize: 15),
            decoration: InputDecoration(
              hintText: 'e.g. Back Squat',
              counterText: '',
              prefixIcon: const Icon(Icons.fitness_center_rounded, size: 19),
              enabledBorder: nameInvalid
                  ? OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c.danger, width: 1.3))
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          _FieldLabel(label: 'Record type', error: valueInvalid ? 'Enter a value above 0' : null),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final u in const ['kg', 'reps']) ...[
                Expanded(
                  child: Pressable(
                    onTap: () => setState(() => _unit = u),
                    scale: 0.97,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        color: _unit == u ? c.lime.withValues(alpha: c.isDark ? 0.16 : 0.2) : c.surfaceHigh,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _unit == u ? c.lime.withValues(alpha: 0.6) : c.stroke, width: _unit == u ? 1.4 : 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        u == 'kg' ? 'Weight lifted (${weightUnitLabel(units)})' : 'Max reps',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _unit == u ? accentInk(c, c.lime) : c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                if (u != 'reps') const SizedBox(width: 10),
              ],
            ],
          ),
          const SizedBox(height: 18),
          _FieldLabel(label: 'New best', required: true),
          const SizedBox(height: 8),
          TextField(
            controller: _value,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            onChanged: (_) => setState(() {}),
            style: VxType.numeric(c, size: 24, weight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: '0',
              suffixText: displayUnit,
              suffixStyle: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w700, color: c.textTertiary),
              enabledBorder: valueInvalid
                  ? OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c.danger, width: 1.3))
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          const EstimateNote(
            text: 'Records are manual logs. Logging the same exercise again today replaces today\'s value and keeps earlier history.',
          ),
        ],
      ),
    );
  }
}
