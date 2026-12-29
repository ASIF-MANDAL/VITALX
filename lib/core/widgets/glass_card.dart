import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'pressable.dart';

/// Frosted glass surface with blur, gradient highlight and a hairline border.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 26,
    this.blur = 18,
    this.color,
    this.gradient,
    this.border = true,
    this.borderColor,
    this.onTap,
    this.onLongPress,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double blur;
  final Color? color;
  final Gradient? gradient;
  final bool border;
  final Color? borderColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final borderRadius = BorderRadius.circular(radius);
    final fillGradient = gradient ??
        (color != null
            ? LinearGradient(colors: [color!, color!])
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: c.isDark
                    ? [Colors.white.withValues(alpha: 0.085), Colors.white.withValues(alpha: 0.028)]
                    : [Colors.white.withValues(alpha: 0.90), Colors.white.withValues(alpha: 0.66)],
              ));

    Widget inner = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: fillGradient,
        border: border
            ? Border.all(color: borderColor ?? (c.isDark ? Colors.white.withValues(alpha: 0.11) : Colors.white), width: 1)
            : null,
      ),
      child: Padding(padding: padding, child: child),
    );

    if (blur > 0) {
      inner = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: inner,
        ),
      );
    }

    Widget outer = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: c.shadow.withValues(alpha: c.isDark ? 0.32 : 0.10),
                  blurRadius: 32,
                  offset: const Offset(0, 14),
                ),
              ]
            : null,
      ),
      child: inner,
    );

    if (onTap != null || onLongPress != null) {
      outer = Pressable(onTap: onTap, onLongPress: onLongPress, child: outer);
    }
    return outer;
  }
}

/// Solid elevated panel — cheaper than [GlassCard] and used for most content.
class VxPanel extends StatelessWidget {
  const VxPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 26,
    this.color,
    this.gradient,
    this.border = true,
    this.borderColor,
    this.onTap,
    this.onLongPress,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Gradient? gradient;
  final bool border;
  final Color? borderColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final borderRadius = BorderRadius.circular(radius);
    final fillGradient = gradient ??
        (color != null
            ? LinearGradient(colors: [color!, color!])
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: c.isDark
                    ? [const Color(0xFF171B27), const Color(0xFF0F121B)]
                    : [Colors.white, const Color(0xFFFBFCF8)],
              ));

    Widget box = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: fillGradient,
        border: border
            ? Border.all(color: borderColor ?? (c.isDark ? Colors.white.withValues(alpha: 0.075) : const Color(0x0F000000)), width: 1)
            : null,
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: c.shadow.withValues(alpha: c.isDark ? 0.30 : 0.07),
                  blurRadius: 26,
                  offset: const Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: Padding(padding: padding, child: child),
    );

    if (onTap != null || onLongPress != null) {
      box = Pressable(onTap: onTap, onLongPress: onLongPress, child: box);
    }
    return box;
  }
}
