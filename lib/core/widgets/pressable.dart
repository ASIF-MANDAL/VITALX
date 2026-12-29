import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// Wraps any widget with a tactile press-scale animation and optional haptic.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.965,
    this.haptic = true,
    this.behavior = HitTestBehavior.opaque,
    this.focusColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;
  final HitTestBehavior behavior;
  final Color? focusColor;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.lightImpact();
              widget.onTap!.call();
            },
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.mediumImpact();
              widget.onLongPress!.call();
            },
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.45,
          duration: const Duration(milliseconds: 150),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Circular glass icon button used in headers and overlays.
class VxIconButton extends StatelessWidget {
  const VxIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 46,
    this.iconSize,
    this.color,
    this.background,
    this.badge = false,
    this.tooltip,
    this.blur = 16,
    this.showBorder = true,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double? iconSize;
  final Color? color;
  final Color? background;
  final bool badge;
  final String? tooltip;
  final double blur;
  final bool showBorder;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = color ?? c.textPrimary;
    final bg = background ?? (filled ? c.lime : (c.isDark ? Colors.white.withValues(alpha: 0.07) : Colors.white));

    Widget button = SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? null : bg,
              gradient: filled ? VxGradients.limeButton : null,
              border: showBorder && !filled ? Border.all(color: c.isDark ? Colors.white.withValues(alpha: 0.12) : const Color(0x14000000)) : null,
              boxShadow: filled
                  ? [BoxShadow(color: Vx.lime.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 6))]
                  : null,
            ),
            child: Center(child: Icon(icon, size: iconSize ?? size * 0.48, color: filled ? Vx.ink : fg)),
          ),
          if (badge)
            Positioned(
              right: size * 0.16,
              top: size * 0.14,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: c.lime,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.bg, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );

    if (blur > 0 && !filled) {
      button = ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: button,
        ),
      );
    }

    button = Pressable(onTap: onTap, scale: 0.92, child: button);
    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Compact rounded label used for tags, categories and metadata chips.
class VxPill extends StatelessWidget {
  const VxPill({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.selected = false,
    this.onTap,
    this.dense = false,
    this.solid = false,
    this.leadingDot = false,
    this.textStyle,
  });

  final String label;
  final IconData? icon;
  final Color? color;
  final bool selected;
  final VoidCallback? onTap;
  final bool dense;
  final bool solid;
  final bool leadingDot;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final accent = color ?? c.lime;
    final fg = selected
        ? (solid ? c.onLime : accentInk(c, accent))
        : (color != null ? accentInk(c, accent) : c.textSecondary);

    final bg = selected
        ? (solid ? accent : accent.withValues(alpha: c.isDark ? 0.18 : 0.22))
        : (color != null ? accent.withValues(alpha: c.isDark ? 0.12 : 0.14) : c.surfaceHigh);
    final borderColor = selected
        ? (solid ? accent : accent.withValues(alpha: 0.55))
        : (color != null ? accent.withValues(alpha: 0.22) : c.stroke);

    final child = Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 10 : 13, vertical: dense ? 6 : 9),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 7),
          ],
          if (icon != null) ...[
            Icon(icon, size: dense ? 13 : 15, color: fg),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: (textStyle ?? TextStyle(fontFamily: 'Manrope', fontSize: dense ? 11.5 : 12.5, fontWeight: FontWeight.w700, letterSpacing: 0.1)).copyWith(color: fg),
          ),
        ],
      ),
    );

    if (onTap == null) return child;
    return Pressable(onTap: onTap, scale: 0.94, child: child);
  }
}

/// Returns a colour that is legible on the current theme for an accent hue.
Color accentInk(VxColors c, Color accent) {
  if (c.isDark) return accent;
  return Color.lerp(accent, Colors.black, 0.42)!;
}
