import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/ui_helpers.dart';
import '../../../core/widgets/vx_image.dart';
import '../../../data/models/workout.dart';

/// Horizontal list tile used in the library, saved list and history-style rows.
class WorkoutTile extends StatelessWidget {
  const WorkoutTile({
    super.key,
    required this.workout,
    required this.onTap,
    this.saved = false,
    this.onToggleSave,
    this.onDelete,
    this.trailing,
  });

  final Workout workout;
  final VoidCallback onTap;
  final bool saved;
  final VoidCallback? onToggleSave;
  final VoidCallback? onDelete;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final accent = categoryColor(c, workout.category);
    return Container(
      decoration: BoxDecoration(
        color: c.isDark ? const Color(0xFF12151F) : Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: c.isDark ? Colors.white.withValues(alpha: 0.07) : const Color(0x0D000000)),
        boxShadow: [
          BoxShadow(
            color: c.shadow.withValues(alpha: c.isDark ? 0.28 : 0.07),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: SizedBox(
                    width: 104,
                    height: 108,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        VxImage(workout.cover),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.schedule_rounded, size: 11, color: Colors.white.withValues(alpha: 0.85)),
                                const SizedBox(width: 3),
                                Text(
                                  '${workout.durationMinutes} min',
                                  style: const TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (workout.isCustom)
                          Positioned(
                            left: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: c.lime,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: const Text(
                                'CUSTOM',
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: Vx.ink,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              workout.category.label.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VxType.overline(c, size: 9.5, spacing: 1.3, color: accentInk(c, accent)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        workout.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.t.titleLarge!.copyWith(fontSize: 16.5, height: 1.18),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        workout.tagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.t.bodySmall,
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: _MetaChip(icon: Icons.local_fire_department_rounded, label: '${workout.estCalories} kcal'),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: _MetaChip(icon: Icons.signal_cellular_alt_rounded, label: workout.level.label),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (trailing != null) ...[const SizedBox(width: 6), trailing!],
                          if (onDelete != null) ...[
                            Pressable(
                              onTap: onDelete,
                              scale: 0.86,
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(color: c.surfaceHigh, shape: BoxShape.circle, border: Border.all(color: c.stroke)),
                                child: Icon(Icons.delete_outline_rounded, size: 17, color: c.danger),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          if (onToggleSave != null)
                            _BookmarkButton(saved: saved, onTap: onToggleSave!)
                          else if (onDelete == null)
                            Icon(Icons.chevron_right_rounded, color: c.textTertiary, size: 22),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: c.textTertiary),
        const SizedBox(width: 3),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _BookmarkButton extends StatelessWidget {
  const _BookmarkButton({required this.saved, required this.onTap});

  final bool saved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      scale: 0.86,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: saved ? c.lime.withValues(alpha: c.isDark ? 0.18 : 0.24) : c.surfaceHigh,
          shape: BoxShape.circle,
          border: Border.all(color: saved ? c.lime.withValues(alpha: 0.5) : c.stroke),
        ),
        child: Icon(
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          size: 17,
          color: saved ? c.limeInk : c.textSecondary,
        ),
      ),
    );
  }
}

/// Tall editorial poster card used in horizontal recommendation rails.
class WorkoutPosterCard extends StatelessWidget {
  const WorkoutPosterCard({
    super.key,
    required this.workout,
    required this.onTap,
    this.saved = false,
    this.onToggleSave,
    this.width = 236,
    this.height = 292,
  });

  final Workout workout;
  final VoidCallback onTap;
  final bool saved;
  final VoidCallback? onToggleSave;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      scale: 0.975,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: c.isDark ? 0.45 : 0.16),
              blurRadius: 26,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            fit: StackFit.expand,
            children: [
              VxImage(workout.cover),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.05),
                      Colors.black.withValues(alpha: 0.25),
                      Colors.black.withValues(alpha: 0.92),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
              // Neon rim.
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                ),
              ),
              Positioned(
                left: 16,
                top: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.42),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Vx.lime, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(
                        (workout.tag.isNotEmpty ? workout.tag : workout.category.shortLabel).toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (onToggleSave != null)
                Positioned(
                  right: 14,
                  top: 13,
                  child: Pressable(
                    onTap: onToggleSave,
                    scale: 0.86,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: saved ? Vx.lime : Colors.black.withValues(alpha: 0.42),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                      ),
                      child: Icon(
                        saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        size: 18,
                        color: saved ? Vx.ink : Colors.white,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 20,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      workout.tagline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.68),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _PosterMeta(icon: Icons.schedule_rounded, label: '${workout.durationMinutes} min'),
                        const SizedBox(width: 12),
                        _PosterMeta(icon: Icons.local_fire_department_rounded, label: '${workout.estCalories} kcal'),
                        const Spacer(),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            gradient: VxGradients.limeButton,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Vx.lime.withValues(alpha: 0.4), blurRadius: 14)],
                          ),
                          child: const Icon(Icons.arrow_forward_rounded, size: 17, color: Vx.ink),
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
}

class _PosterMeta extends StatelessWidget {
  const _PosterMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.white.withValues(alpha: 0.72)),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.86),
          ),
        ),
      ],
    );
  }
}

/// Small pill used to label demo/sample records clearly.
class SampleBadge extends StatelessWidget {
  const SampleBadge({super.key, this.dense = true});

  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 6 : 8, vertical: dense ? 2 : 4),
      decoration: BoxDecoration(
        color: c.cyan.withValues(alpha: c.isDark ? 0.14 : 0.16),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.cyan.withValues(alpha: 0.3)),
      ),
      child: Text(
        'SAMPLE',
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: dense ? 8.5 : 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: accentInk(c, c.cyan),
        ),
      ),
    );
  }
}
