import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Soft radial ambient light used behind hero sections and at the top of pages.
class GlowBlob extends StatelessWidget {
  const GlowBlob({
    super.key,
    required this.color,
    required this.size,
    this.opacity = 1.0,
  });

  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: opacity * 0.35),
              color.withValues(alpha: 0),
            ],
            stops: const [0.0, 0.45, 1.0],
          ),
        ),
      ),
    );
  }
}

/// Full-screen background with deep-black base and optional ambient lighting.
class VxBackground extends StatelessWidget {
  const VxBackground({
    super.key,
    required this.child,
    this.ambient = true,
    this.limeOpacity,
    this.cyanOpacity,
  });

  final Widget child;
  final bool ambient;
  final double? limeOpacity;
  final double? cyanOpacity;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: c.bg),
        if (ambient) ...[
          Positioned(
            top: -170,
            right: -120,
            child: GlowBlob(
              color: c.lime,
              size: 430,
              opacity: limeOpacity ?? (c.isDark ? 0.13 : 0.24),
            ),
          ),
          Positioned(
            top: 260,
            left: -200,
            child: GlowBlob(
              color: c.cyan,
              size: 460,
              opacity: cyanOpacity ?? (c.isDark ? 0.06 : 0.12),
            ),
          ),
        ],
        child,
      ],
    );
  }
}

/// Subtle dot matrix for futuristic surfaces.
class DotGrid extends StatelessWidget {
  const DotGrid({super.key, this.spacing = 22, this.color, this.radius = 1.0});

  final double spacing;
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return IgnorePointer(
      child: CustomPaint(
        painter: _DotGridPainter(
          spacing: spacing,
          color: color ?? c.textPrimary.withValues(alpha: c.isDark ? 0.07 : 0.06),
          radius: radius,
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  _DotGridPainter({required this.spacing, required this.color, required this.radius});

  final double spacing;
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.spacing != spacing || oldDelegate.radius != radius;
}

/// Thin decorative diagonal light streaks.
class LightStreaks extends StatelessWidget {
  const LightStreaks({super.key, this.color, this.opacity = 0.10});

  final Color? color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return IgnorePointer(
      child: CustomPaint(
        painter: _StreakPainter(color ?? c.lime, opacity),
      ),
    );
  }
}

class _StreakPainter extends CustomPainter {
  _StreakPainter(this.color, this.opacity);

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final x = size.width * (0.45 + i * 0.12);
      canvas.drawLine(
        Offset(x, -10),
        Offset(x - size.height * 0.35, size.height + 10),
        paint..color = color.withValues(alpha: opacity * (1 - i * 0.16)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StreakPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.opacity != opacity;
}

/// Slowly rotating dashed ring used as a futuristic accent behind hero art.
class OrbitRings extends StatefulWidget {
  const OrbitRings({super.key, required this.size, this.color, this.spin = true});

  final double size;
  final Color? color;
  final bool spin;

  @override
  State<OrbitRings> createState() => _OrbitRingsState();
}

class _OrbitRingsState extends State<OrbitRings> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  );

  @override
  void initState() {
    super.initState();
    if (widget.spin) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = widget.color ?? c.lime;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          size: Size.square(widget.size),
          painter: _OrbitPainter(angle: _controller.value * math.pi * 2, color: color),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter({required this.angle, required this.color});

  final double angle;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r1 = size.width * 0.46;
    final r2 = size.width * 0.36;

    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = color.withValues(alpha: 0.16);
    canvas.drawCircle(center, r1, base);
    canvas.drawCircle(center, r2, base..color = color.withValues(alpha: 0.10));

    // Dashed rotating arc.
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.75);
    for (var i = 0; i < 3; i++) {
      final start = angle + i * (math.pi * 2 / 3);
      canvas.drawArc(Rect.fromCircle(center: center, radius: r1), start, 0.42, false, arc);
    }

    // Satellites.
    final dot = Paint()..color = color;
    for (var i = 0; i < 2; i++) {
      final a = -angle * 1.4 + i * math.pi;
      canvas.drawCircle(center + Offset(math.cos(a) * r2, math.sin(a) * r2), 3.2, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) =>
      oldDelegate.angle != angle || oldDelegate.color != color;
}
