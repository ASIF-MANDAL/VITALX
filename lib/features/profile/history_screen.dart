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
import '../../core/widgets/vx_image.dart';
import '../../data/models/enums.dart';
import '../../data/models/workout.dart';
import '../../data/models/workout_session.dart';
import '../../state/actions.dart';
import '../../state/providers.dart';
import '../workouts/widgets/workout_cards.dart' show SampleBadge;

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  WorkoutCategory? _category;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final sessions = ref.watch(sessionsProvider);
    final stats = ref.watch(statsProvider);
    final presentCategories = <WorkoutCategory>[
      for (final cat in WorkoutCategory.values)
        if (sessions.any((s) => s.category == cat)) cat,
    ];
    final activeCategory = _category != null && presentCategories.contains(_category) ? _category : null;
    final filtered = activeCategory == null ? sessions : sessions.where((s) => s.category == activeCategory).toList();
    final sampleCount = sessions.where((s) => s.isSample).length;
    final sampleSeeded = ref.watch(savedProvider.select((s) => s.sampleSeeded));

    // Group filtered sessions by calendar day (sessions are already newest-first).
    final groups = <DateTime, List<WorkoutSession>>{};
    for (final s in filtered) {
      final day = dateOnly(s.completedAt);
      groups.putIfAbsent(day, () => []).add(s);
    }
    final days = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: c.bg,
      body: VxBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              VxSubHeader(
                overline: 'Every session counts',
                title: 'Training history',
                subtitle: '${stats.totalWorkouts} ${pluralize(stats.totalWorkouts, 'session')} · ${formatNumber(stats.totalCalories)} kcal est.',
                onBack: () => context.canPop() ? context.pop() : context.go('/profile'),
                trailing: sampleCount > 0
                    ? VxIconButton(
                        icon: Icons.cleaning_services_rounded,
                        tooltip: 'Clear sample history',
                        onTap: _confirmClearSamples,
                      )
                    : null,
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 36 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    // ── Summary ──
                    Reveal(
                      child: VxPanel(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _HistoryStat(
                                    icon: Icons.fitness_center_rounded,
                                    color: c.lime,
                                    value: '${stats.totalWorkouts}',
                                    label: 'Sessions',
                                  ),
                                ),
                                Expanded(
                                  child: _HistoryStat(
                                    icon: Icons.timer_outlined,
                                    color: c.cyan,
                                    value: formatMinutes(stats.totalMinutes),
                                    label: 'Active time',
                                  ),
                                ),
                                Expanded(
                                  child: _HistoryStat(
                                    icon: Icons.local_fire_department_rounded,
                                    color: Vx.ember,
                                    value: formatCompact(stats.totalCalories),
                                    label: 'kcal est.',
                                  ),
                                ),
                                Expanded(
                                  child: _HistoryStat(
                                    icon: Icons.bolt_rounded,
                                    color: c.amber,
                                    value: stats.totalWorkouts == 0 ? '—' : '${stats.avgDurationMinutes.round()}m',
                                    label: 'Avg session',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 13),
                            Container(height: 1, color: c.stroke),
                            const SizedBox(height: 11),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.info_outline_rounded, size: 13, color: c.textTertiary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Completed sessions you finish are saved here. Energy burn is a model-based estimate, not a sensor reading.',
                                    style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Sample notice ──
                    if (sampleCount > 0 && sampleSeeded) ...[
                      Row(
                        children: [
                          const SampleBadge(dense: true),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '$sampleCount demo ${pluralize(sampleCount, 'session')} from setup are included and labelled SAMPLE.',
                              style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],

                    // ── Category filter ──
                    if (sessions.isNotEmpty) ...[
                      SizedBox(
                        height: 38,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          children: [
                            VxPill(
                              label: 'All',
                              icon: Icons.apps_rounded,
                              dense: true,
                              selected: activeCategory == null,
                              solid: activeCategory == null,
                              onTap: () => setState(() => _category = null),
                            ),
                            const SizedBox(width: 8),
                            for (final cat in presentCategories) ...[
                              VxPill(
                                label: cat.shortLabel,
                                icon: cat.icon,
                                dense: true,
                                selected: activeCategory == cat,
                                solid: activeCategory == cat,
                                color: activeCategory == cat ? categoryColor(c, cat) : null,
                                onTap: () => setState(() => _category = cat),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // ── Grouped sessions ──
                    if (filtered.isEmpty)
                      _EmptyHistory(
                        hasAny: sessions.isNotEmpty,
                        category: activeCategory,
                        onAction: () {
                          if (sessions.isNotEmpty) {
                            setState(() => _category = null);
                          } else {
                            context.go('/workouts');
                          }
                        },
                      )
                    else
                      for (var d = 0; d < days.length; d++) ...[
                        Reveal(
                          index: d % 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 0, 4, 9),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _dayTitle(days[d]).toUpperCase(),
                                        style: VxType.overline(c, size: 9.8, spacing: 1.4, color: c.textSecondary),
                                      ),
                                    ),
                                    Text(
                                      _groupSummary(groups[days[d]]!),
                                      style: context.t.bodySmall!.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: c.textTertiary),
                                    ),
                                  ],
                                ),
                              ),
                              VxPanel(
                                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                                radius: 24,
                                child: Column(
                                  children: [
                                    for (var i = 0; i < groups[days[d]]!.length; i++) ...[
                                      _SessionTile(
                                        session: groups[days[d]]![i],
                                        onTap: () => _openSession(groups[days[d]]![i]),
                                        onDelete: () => _confirmDelete(groups[days[d]]![i]),
                                      ),
                                      if (i != groups[days[d]]!.length - 1)
                                        Padding(
                                          padding: const EdgeInsets.only(left: 76),
                                          child: Container(height: 1, color: c.stroke),
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (d != days.length - 1) const SizedBox(height: 16),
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

  String _dayTitle(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today · ${weekdayShort(day)}, ${formatMonthDay(day)}';
    if (diff == 1) return 'Yesterday · ${formatMonthDay(day)}';
    if (day.year != today.year) return '${weekdayLong(day)}, ${formatMonthDay(day)}, ${day.year}';
    return '${weekdayLong(day)}, ${formatMonthDay(day)}';
  }

  String _groupSummary(List<WorkoutSession> sessions) {
    final seconds = sessions.fold<int>(0, (s, e) => s + e.durationSeconds);
    final calories = sessions.fold<int>(0, (s, e) => s + e.caloriesEstimate);
    return '${sessions.length} ${pluralize(sessions.length, 'session')} · ${formatSecondsAsDuration(seconds)} · ${formatNumber(calories)} kcal est.';
  }

  Future<void> _openSession(WorkoutSession session) {
    return showVxSheet(context, (_) => _SessionSheet(session: session, onDelete: () => _confirmDelete(session)));
  }

  Future<void> _confirmDelete(WorkoutSession session) async {
    final confirmed = await showVxConfirm(
      context,
      title: 'Delete this session?',
      message: '"${session.title}" from ${formatDateLong(session.completedAt)} will be removed from your history and stats${session.isSample ? ' (sample)' : ''}.',
      confirmLabel: 'Delete',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed || !mounted) return;
    ref.read(sessionsProvider.notifier).remove(session.id);
    syncAchievements(ref);
    if (!mounted) return;
    showVxToast(context, 'Session removed from history', icon: Icons.delete_sweep_rounded);
  }

  Future<void> _confirmClearSamples() async {
    final confirmed = await showVxConfirm(
      context,
      title: 'Clear sample history?',
      message: 'Demo sessions, rest days, step logs and check-in entries will be removed. Your real sessions, saved items and records stay.',
      confirmLabel: 'Clear samples',
      destructive: true,
      icon: Icons.cleaning_services_rounded,
    );
    if (!confirmed || !mounted) return;
    clearSampleHistory(ref);
    syncAchievements(ref);
    if (!mounted) return;
    showVxToast(context, 'Sample history cleared', icon: Icons.check_circle_rounded);
  }
}

class _HistoryStat extends StatelessWidget {
  const _HistoryStat({required this.icon, required this.color, required this.value, required this.label});

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: color.withValues(alpha: c.isDark ? 0.14 : 0.18), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 18, color: accentInk(c, color)),
        ),
        const SizedBox(height: 8),
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: VxType.numeric(c, size: 18))),
        const SizedBox(height: 3),
        FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: context.t.bodySmall!.copyWith(fontSize: 10.5, color: c.textTertiary))),
      ],
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session, required this.onTap, required this.onDelete});

  final WorkoutSession session;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final accent = categoryColor(c, session.category);
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 4, 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: SizedBox(
                width: 56,
                height: 56,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    VxImage(session.cover),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.45)],
                        ),
                      ),
                    ),
                    Center(
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(color: accent.withValues(alpha: 0.9), shape: BoxShape.circle),
                        child: const Icon(Icons.play_arrow_rounded, size: 16, color: Vx.ink),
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          session.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.t.titleSmall!.copyWith(color: c.textPrimary, fontSize: 14),
                        ),
                      ),
                      if (session.isSample) ...[
                        const SizedBox(width: 6),
                        const SampleBadge(dense: true),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          '${session.category.shortLabel} · ${formatTime(session.completedAt)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${formatSecondsAsDuration(session.durationSeconds)} · ${formatNumber(session.caloriesEstimate)} kcal est. · ${session.setsCompleted}/${session.setsTotal} sets · +${session.xpEarned} XP',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.t.bodySmall!.copyWith(fontSize: 11, color: c.textTertiary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 2),
            VxIconButton(
              icon: Icons.delete_outline_rounded,
              tooltip: 'Delete session',
              size: 36,
              iconSize: 18,
              blur: 0,
              color: c.textTertiary,
              onTap: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.hasAny, required this.category, required this.onAction});

  final bool hasAny;
  final WorkoutCategory? category;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final filteredOut = hasAny && category != null;
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        children: [
          SizedBox(
            height: 140,
            width: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [c.lime.withValues(alpha: c.isDark ? 0.16 : 0.26), c.lime.withValues(alpha: 0)]),
                  ),
                ),
                const VxProp(type: VxPropType.dumbbell, size: 116),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            filteredOut ? 'No ${category!.shortLabel.toLowerCase()} sessions yet' : 'No sessions logged yet',
            textAlign: TextAlign.center,
            style: context.t.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            filteredOut
                ? 'Try another category, or complete a ${category!.shortLabel.toLowerCase()} workout to see it here.'
                : 'Finish your first workout and it will appear here with duration, sets, estimated energy and XP earned.',
            textAlign: TextAlign.center,
            style: context.t.bodyMedium,
          ),
          const SizedBox(height: 20),
          GlowButton(
            label: filteredOut ? 'Show all sessions' : 'Find a workout',
            icon: filteredOut ? Icons.filter_alt_off_rounded : Icons.explore_rounded,
            expanded: false,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}

class _SessionSheet extends ConsumerWidget {
  const _SessionSheet({required this.session, required this.onDelete});

  final WorkoutSession session;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final Workout? workout = ref.watch(workoutByIdProvider(session.workoutId));
    final accent = categoryColor(c, session.category);
    final completion = session.setsTotal == 0 ? 0.0 : session.setsCompleted / session.setsTotal;

    return VxSheet(
      title: session.title,
      subtitle: '${formatDateLong(session.completedAt)} · ${formatTime(session.completedAt)}',
      trailing: VxIconButton(icon: Icons.close_rounded, size: 40, iconSize: 19, onTap: () => Navigator.of(context).pop()),
      footer: Row(
        children: [
          Expanded(
            child: GlowButton(
              label: 'Delete',
              icon: Icons.delete_outline_rounded,
              variant: GlowButtonVariant.danger,
              height: 52,
              onPressed: () {
                Navigator.of(context).pop();
                onDelete();
              },
            ),
          ),
          if (workout != null) ...[
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: GlowButton(
                label: 'View workout',
                icon: Icons.play_arrow_rounded,
                height: 52,
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.of(context).pop();
                  router.push('/workouts/${workout.id}');
                },
              ),
            ),
          ],
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: 150,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VxImage(session.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.78)],
                        stops: const [0.35, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    bottom: 12,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        VxPill(label: session.category.label, icon: session.category.icon, color: accent, dense: true, selected: true),
                        if (session.isSample) const SampleBadge(),
                        if (workout == null) VxPill(label: 'Custom workout removed', icon: Icons.info_outline_rounded, dense: true, color: Vx.amber),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _SheetStat(label: 'Duration', value: formatSecondsAsDuration(session.durationSeconds), icon: Icons.timer_outlined, color: c.cyan),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SheetStat(label: 'Energy · est.', value: '${formatNumber(session.caloriesEstimate)} kcal', icon: Icons.local_fire_department_rounded, color: Vx.ember),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _SheetStat(label: 'Exercises', value: '${session.exercisesCompleted}/${session.exercisesTotal}', icon: Icons.fitness_center_rounded, color: c.lime),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SheetStat(label: 'XP earned', value: '+${session.xpEarned} XP', icon: Icons.bolt_rounded, color: c.amber),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Text('SETS COMPLETED', style: VxType.overline(c, size: 9.5, spacing: 1.4)),
              const Spacer(),
              Text('${session.setsCompleted} of ${session.setsTotal}', style: context.t.bodySmall!.copyWith(fontWeight: FontWeight.w800, color: c.textPrimary)),
            ],
          ),
          const SizedBox(height: 9),
          VxProgressBar(value: completion, color: accent, height: 8),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 14, color: c.textTertiary),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  session.isSample
                      ? 'This is sample history created during setup so analytics can be explored from day one. It is not a workout you completed.'
                      : 'Recorded on this device. Duration is measured by the in-app session timer; calories are a model-based estimate, not a sensor measurement.',
                  style: context.t.bodySmall!.copyWith(fontSize: 11.5, color: c.textTertiary, height: 1.45),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SheetStat extends StatelessWidget {
  const _SheetStat({required this.label, required this.value, required this.icon, required this.color});

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: c.surfaceHigh.withValues(alpha: c.isDark ? 0.6 : 0.7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.stroke),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: color.withValues(alpha: c.isDark ? 0.14 : 0.18), borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 17, color: accentInk(c, color)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: VxType.overline(c, size: 8.5, spacing: 1.1, color: c.textTertiary)),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value, style: VxType.numeric(c, size: 15.5, weight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
