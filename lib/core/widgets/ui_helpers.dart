import 'package:flutter/material.dart';

import '../../data/models/enums.dart';
import '../theme/app_colors.dart';
import 'buttons.dart';

/// Brand accent per workout category.
Color categoryColor(VxColors c, WorkoutCategory category) {
  switch (category) {
    case WorkoutCategory.strength:
      return c.lime;
    case WorkoutCategory.muscleBuilding:
      return const Color(0xFFB39CFF);
    case WorkoutCategory.fatLoss:
      return const Color(0xFFFF8A3D);
    case WorkoutCategory.cardio:
      return const Color(0xFF5CE1FF);
    case WorkoutCategory.hiit:
      return const Color(0xFFFFD24D);
    case WorkoutCategory.yoga:
      return const Color(0xFF7BE0B8);
    case WorkoutCategory.core:
      return const Color(0xFFFF9E7A);
    case WorkoutCategory.fullBody:
      return const Color(0xFF9FB4FF);
    case WorkoutCategory.flexibility:
      return const Color(0xFF8FE3DC);
    case WorkoutCategory.beginner:
      return const Color(0xFFD7F59A);
  }
}

Color levelColor(VxColors c, ExperienceLevel level) {
  switch (level) {
    case ExperienceLevel.beginner:
      return const Color(0xFF7BE0B8);
    case ExperienceLevel.intermediate:
      return const Color(0xFFFFD24D);
    case ExperienceLevel.advanced:
      return const Color(0xFFFF7A7A);
  }
}

/// Accent for the three achievement tiers.
Color tierColor(int tier) {
  switch (tier) {
    case 1:
      return Vx.lime;
    case 2:
      return const Color(0xFF5CE1FF);
    default:
      return const Color(0xFFFFC857);
  }
}

IconData categoryForGoalIcon(WorkoutCategory category) => category.icon;

/// Consistent bottom sheet presentation with rounded top corners.
Future<T?> showVxSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.68),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: builder(ctx),
    ),
  );
}

/// Styled sheet shell: grab handle, title, scrollable body and pinned footer.
class VxSheet extends StatelessWidget {
  const VxSheet({
    super.key,
    this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.footer,
    this.contentPadding = const EdgeInsets.fromLTRB(22, 4, 22, 22),
    this.maxHeightFactor = 0.88,
  });

  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final Widget? footer;
  final EdgeInsetsGeometry contentPadding;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor),
      decoration: BoxDecoration(
        color: c.bgAlt,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: c.strokeStrong)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: c.isDark ? 0.55 : 0.18), blurRadius: 40, offset: const Offset(0, -10)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 6),
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: c.strokeStrong,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 14, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title!, style: context.t.headlineMedium),
                          if (subtitle != null) ...[
                            const SizedBox(height: 5),
                            Text(subtitle!, style: context.t.bodySmall),
                          ],
                        ],
                      ),
                    ),
                    ?trailing,
                  ],
                ),
              ),
            Flexible(
              child: SingleChildScrollView(
                padding: contentPadding,
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                child: child,
              ),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
                child: footer!,
              ),
          ],
        ),
      ),
    );
  }
}

Future<bool> showVxConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = false,
  IconData? icon,
}) async {
  final c = context.c;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: c.bgAlt,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: c.strokeStrong),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: (destructive ? c.danger : c.lime).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: destructive ? c.danger : c.limeInk),
              ),
              const SizedBox(height: 16),
            ],
            Text(title, style: ctx.t.headlineMedium),
            const SizedBox(height: 8),
            Text(message, style: ctx.t.bodyMedium),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: GlowButton(
                    label: cancelLabel,
                    variant: GlowButtonVariant.ghost,
                    height: 50,
                    onPressed: () => Navigator.of(ctx).pop(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlowButton(
                    label: confirmLabel,
                    variant: destructive ? GlowButtonVariant.danger : GlowButtonVariant.primary,
                    height: 50,
                    onPressed: () => Navigator.of(ctx).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

/// Lightweight branded toast.
void showVxToast(
  BuildContext context,
  String message, {
  IconData icon = Icons.check_circle_rounded,
  bool error = false,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final c = context.c;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(milliseconds: 2400),
      content: Row(
        children: [
          Icon(icon, color: error ? Vx.rose : Vx.lime, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: c.isDark ? const Color(0xFF1E2331) : const Color(0xFF14171F),
    ),
  );
}

/// Standard horizontal page padding.
const EdgeInsets kPagePadding = EdgeInsets.symmetric(horizontal: 20);
const double kBottomNavSpace = 128;
