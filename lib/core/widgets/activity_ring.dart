import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Animated circular progress ring with optional glow, sweep gradient and
/// custom centre content.
class ActivityRing extends StatelessWidget {
  const ActivityRing({
    super.key,
    required this.progress,
    required this.size,
    required this.stroke,
    required this.color,
    this.trackColor,
    this.child,
    this.glow = true,
    this.duration = const Duration(milliseconds: 1100),
    this.curve = Curves.easeOutCubic,
    this.capDot = false,
  });

  final double progress;
  final double size;
  final double stroke;
  final Color color;
  final Color? trackColor;
  final Widget? child;
  final bool glow;
  final Duration duration;
  final Curve curve;
  final bool capDot;

  @override
  Widget build(BuildContext context) {
    final target = progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: target),
        duration: duration,
        curve: curve,
        builder: (context, value, _) {
          return CustomPaint(
            painter: _RingPainter(
              value: value,
              color: color,
              trackColor: trackColor,
              stroke: stroke,
              glow: glow,
              capDot: capDot,
            ),
            child: Center(child: child),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.color,
    required this.stroke,
    required this.trackColor,
    required this.glow,
    required this.capDot,
  });

  final double value;
  final Color color;
  final Color? trackColor;
  final double stroke;
  final bool glow;
  final bool capDot;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const start = -math.pi / 2;

    // Track.
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = trackColor ?? color.withValues(alpha: 0.12);
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    if (value <= 0.0005) return;
    final sweep = math.pi * 2 * value;

    // Glow pass.
    if (glow) {
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 1.05
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * 0.85);
      canvas.drawArc(rect, start, sweep, false, glowPaint);
    }

    // Main gradient arc.
    final shader = SweepGradient(
      startAngle: 0,
      endAngle: math.pi * 2,
      colors: [color.withValues(alpha: 0.55), color, Color.lerp(color, Colors.white, 0.35)!],
      stops: const [0.0, 0.65, 1.0],
      transform: const GradientRotation(start),
    ).createShader(rect);

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = shader;
    canvas.drawArc(rect, start, sweep, false, arcPaint);

    if (capDot && value > 0.02) {
      final angle = start + sweep;
      final end = center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      canvas.drawCircle(
        end,
        stroke * 0.18,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.9)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.stroke != stroke ||
      oldDelegate.glow != glow ||
      oldDelegate.capDot != capDot;
}

/// Horizontal progress bar with gradient fill and optional leading dot.
class VxProgressBar extends StatelessWidget {
  const VxProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 8,
    this.trackColor,
    this.gradient,
  });

  final double value;
  final Color color;
  final double height;
  final Color? trackColor;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final target = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: trackColor ?? c.surfaceHigher)),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: target),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => FractionallySizedBox(
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: gradient == null ? color : null,
                    gradient: gradient ?? LinearGradient(colors: [color.withValues(alpha: 0.65), color]),
                    borderRadius: BorderRadius.circular(height),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
