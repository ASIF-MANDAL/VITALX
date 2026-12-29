import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'pressable.dart';

enum GlowButtonVariant { primary, dark, ghost, danger }

/// Primary call-to-action button with a soft neon glow and tactile press.
class GlowButton extends StatelessWidget {
  const GlowButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = GlowButtonVariant.primary,
    this.height = 58,
    this.expanded = true,
    this.loading = false,
    this.radius = 20,
    this.padding = const EdgeInsets.symmetric(horizontal: 22),
    this.fontSize = 15.5,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final GlowButtonVariant variant;
  final double height;
  final bool expanded;
  final bool loading;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final primary = variant == GlowButtonVariant.primary;
    final Color fg = switch (variant) {
      GlowButtonVariant.primary => Vx.ink,
      GlowButtonVariant.dark => c.textPrimary,
      GlowButtonVariant.ghost => c.textPrimary,
      GlowButtonVariant.danger => c.danger,
    };

    final Gradient? gradient = switch (variant) {
      GlowButtonVariant.primary => VxGradients.limeButton,
      GlowButtonVariant.dark => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: c.isDark ? [const Color(0xFF232838), const Color(0xFF151925)] : [Colors.white, const Color(0xFFF0F2EA)],
        ),
      GlowButtonVariant.ghost => null,
      GlowButtonVariant.danger => LinearGradient(colors: [c.danger.withValues(alpha: 0.20), c.danger.withValues(alpha: 0.12)]),
    };

    final Border border = switch (variant) {
      GlowButtonVariant.primary => Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1),
      GlowButtonVariant.dark => Border.all(color: c.isDark ? Colors.white.withValues(alpha: 0.14) : const Color(0x1A000000), width: 1),
      GlowButtonVariant.ghost => Border.all(color: c.strokeStrong, width: 1),
      GlowButtonVariant.danger => Border.all(color: c.danger.withValues(alpha: 0.45), width: 1),
    };

    final List<BoxShadow> shadows = primary
        ? [BoxShadow(color: Vx.lime.withValues(alpha: c.isDark ? 0.30 : 0.35), blurRadius: 26, offset: const Offset(0, 10), spreadRadius: -4)]
        : (variant == GlowButtonVariant.dark && c.isDark
            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 22, offset: const Offset(0, 10))]
            : const []);

    final content = Container(
      height: height,
      width: expanded ? double.infinity : null,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: gradient,
        color: variant == GlowButtonVariant.ghost ? Colors.transparent : null,
        border: border,
        boxShadow: shadows,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (loading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
            )
          else if (icon != null)
            Icon(icon, size: 20, color: fg),
          if (loading || icon != null) const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
                color: fg,
              ),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 8),
            Icon(trailingIcon, size: 19, color: fg),
          ],
        ],
      ),
    );

    return Pressable(
      onTap: onPressed != null && !loading ? onPressed : null,
      scale: 0.97,
      child: content,
    );
  }
}

/// Small inline text action (e.g. "See all").
class VxLink extends StatelessWidget {
  const VxLink({super.key, required this.label, this.onTap, this.color, this.icon = Icons.arrow_forward_rounded, this.fontSize = 13});

  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final IconData icon;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = color ?? c.limeInk;
    return Pressable(
      onTap: onTap,
      scale: 0.95,
      behavior: HitTestBehavior.translucent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(fontFamily: 'Manrope', fontSize: fontSize, fontWeight: FontWeight.w800, color: fg)),
            const SizedBox(width: 4),
            Icon(icon, size: fontSize + 3, color: fg),
          ],
        ),
      ),
    );
  }
}
