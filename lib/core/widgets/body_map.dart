import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Front and back stylised anatomy figures with targeted muscle groups glowing
/// in the accent colour.
class BodyMapPair extends StatelessWidget {
  const BodyMapPair({
    super.key,
    required this.active,
    this.height = 190,
    this.accent,
    this.showLabels = true,
  });

  final Iterable<MuscleGroup> active;
  final double height;
  final Color? accent;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final set = active.toSet();
    final glow = accent ?? (c.isDark ? c.lime : const Color(0xFF6CA400));
    final width = height * 0.5;
    final base = c.isDark ? const Color(0xFF242A39) : const Color(0xFFE0E5D8);
    final idle = c.isDark ? const Color(0xFF333B4D) : const Color(0xFFCBD2C2);
    final stroke = c.isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.05);

    Widget figure({required bool front}) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: width,
            height: height,
            child: CustomPaint(
              painter: _BodyPainter(
                front: front,
                active: set,
                accent: glow,
                base: base,
                idle: idle,
                stroke: stroke,
                isDark: c.isDark,
              ),
            ),
          ),
          if (showLabels) ...[
            const SizedBox(height: 6),
            Text(
              front ? 'FRONT' : 'BACK',
              style: VxType.overline(c, size: 9, spacing: 1.8, color: c.textTertiary),
            ),
          ],
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        figure(front: true),
        SizedBox(width: height * 0.14),
        figure(front: false),
      ],
    );
  }
}

class _BodyPainter extends CustomPainter {
  _BodyPainter({
    required this.front,
    required this.active,
    required this.accent,
    required this.base,
    required this.idle,
    required this.stroke,
    required this.isDark,
  });

  final bool front;
  final Set<MuscleGroup> active;
  final Color accent;
  final Color base;
  final Color idle;
  final Color stroke;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100.0, size.height / 200.0);

    final glowAll = active.contains(MuscleGroup.cardio) || active.contains(MuscleGroup.mobility);

    // Ground shadow.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 193), width: 56, height: 8),
      Paint()
        ..color = Colors.black.withValues(alpha: isDark ? 0.35 : 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Whole-body energy halo for cardio / mobility sessions.
    if (glowAll) {
      final rect = Rect.fromCircle(center: const Offset(50, 100), radius: 80);
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [accent.withValues(alpha: 0.26), accent.withValues(alpha: 0)],
          ).createShader(rect),
      );
    }

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(base, Colors.white, isDark ? 0.10 : 0.35)!,
          base,
          Color.lerp(base, Colors.black, isDark ? 0.22 : 0.04)!,
        ],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 200));

    _drawSilhouette(canvas, bodyPaint, glowAll);

    // Inactive muscle shading.
    _drawMuscles(canvas, Paint()..color = idle, activePass: false);

    // Active muscles: glow pass, then crisp fill, then inner highlight.
    _drawMuscles(
      canvas,
      Paint()
        ..color = accent.withValues(alpha: 0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.2),
      activePass: true,
    );
    _drawMuscles(canvas, Paint()..color = accent, activePass: true);
    _drawMuscles(
      canvas,
      Paint()
        ..color = Color.lerp(accent, Colors.white, 0.45)!.withValues(alpha: 0.38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
      activePass: true,
      outline: true,
    );

    canvas.restore();
  }

  // ───────────── Silhouette ─────────────

  void _drawSilhouette(Canvas canvas, Paint fill, bool glowAll) {
    final strokePaint = Paint()
      ..shader = fill.shader
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Head and neck.
    final headRect = Rect.fromCenter(center: const Offset(50, 13), width: 15, height: 19.5);
    canvas.drawOval(headRect, fill);
    _rrect(canvas, 50, 26.5, 8.5, 12, 3.2, fill);

    // Torso.
    final torso = Path()
      ..moveTo(50, 29)
      ..cubicTo(42, 29, 33, 31, 30, 37)
      ..cubicTo(30, 45, 34, 55, 37, 64)
      ..cubicTo(39, 70, 38.5, 78, 36.5, 84)
      ..quadraticBezierTo(42, 92, 50, 92)
      ..quadraticBezierTo(58, 92, 63.5, 84)
      ..cubicTo(61.5, 78, 61, 70, 63, 64)
      ..cubicTo(66, 55, 70, 45, 70, 37)
      ..cubicTo(67, 31, 58, 29, 50, 29)
      ..close();
    canvas.drawPath(torso, fill);

    // Arms.
    for (final sign in [-1.0, 1.0]) {
      double x(double v) => 50 + sign * (50 - v);
      _capsule(canvas, Offset(x(33.5), 41), Offset(x(23.5), 66), 10.5, strokePaint);
      _capsule(canvas, Offset(x(23.5), 66), Offset(x(17.5), 90), 8.2, strokePaint);
      _oval(canvas, x(15.6), 96.2, 6.8, 9.4, sign * 0.16, fill);

      // Legs.
      _capsule(canvas, Offset(x(42.5), 88), Offset(x(40.5), 128), 14.5, strokePaint);
      _capsule(canvas, Offset(x(40.5), 128), Offset(x(41.5), 164), 10.2, strokePaint);
      _capsule(canvas, Offset(x(41.5), 164), Offset(x(41.5), 180), 6.6, strokePaint);
      _oval(canvas, x(40.3), 184.6, 13, 6.8, 0, fill);
    }

    // Soft chest / shoulder highlight on the mannequin.
    if (!glowAll) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(50, 40), width: 34, height: 14),
        Paint()
          ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.035)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }

    // Subtle outline for definition.
    canvas.drawPath(
      torso,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = stroke,
    );
    canvas.drawOval(
      headRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = stroke,
    );
  }

  // ───────────── Muscles ─────────────

  void _drawMuscles(Canvas canvas, Paint paint, {required bool activePass, bool outline = false}) {
    bool on(MuscleGroup g) => active.contains(g) == activePass;

    final frontMuscles = <MuscleGroup>{
      MuscleGroup.chest,
      MuscleGroup.shoulders,
      MuscleGroup.biceps,
      MuscleGroup.forearms,
      MuscleGroup.core,
      MuscleGroup.quads,
      MuscleGroup.hamstrings,
      MuscleGroup.glutes,
      MuscleGroup.back,
    };
    final backMuscles = <MuscleGroup>{
      MuscleGroup.back,
      MuscleGroup.shoulders,
      MuscleGroup.triceps,
      MuscleGroup.forearms,
      MuscleGroup.glutes,
      MuscleGroup.hamstrings,
      MuscleGroup.calves,
    };
    final skip = front ? backMuscles.difference(frontMuscles) : frontMuscles.difference(backMuscles);
    if (skip.isNotEmpty && !activePass) {
      // Allow shared groups to be drawn on both views; exclusive ones are
      // naturally filtered by the branches below.
    }

    for (final sign in [-1.0, 1.0]) {
      double x(double v) => 50 + sign * (50 - v);

      if (front) {
        if (on(MuscleGroup.shoulders)) {
          _oval(canvas, x(31.2), 40.2, 10.6, 10.2, sign * 0.1, paint);
        }
        if (on(MuscleGroup.chest)) {
          _oval(canvas, x(42.2), 48.4, 13.2, 11.2, -sign * 0.14, paint);
        }
        if (on(MuscleGroup.biceps)) {
          _oval(canvas, x(28.3), 53.6, 6.4, 15.5, sign * 0.37, paint);
        }
        if (on(MuscleGroup.core)) {
          for (final y in [62.2, 69.8, 77.4]) {
            _rrect(canvas, x(46.5), y, 6.6, 6.6, 2.6, paint);
          }
        }
        if (on(MuscleGroup.quads)) {
          _oval(canvas, x(41.4), 108.5, 10.4, 31, sign * 0.05, paint);
        }
      } else {
        if (on(MuscleGroup.shoulders)) {
          _oval(canvas, x(31.2), 40.2, 10.6, 10.2, sign * 0.1, paint);
        }
        if (on(MuscleGroup.back)) {
          _oval(canvas, x(41.2), 53.5, 12.5, 23, sign * 0.12, paint);
        }
        if (on(MuscleGroup.triceps)) {
          _oval(canvas, x(28.3), 53.8, 6.4, 15.5, sign * 0.37, paint);
        }
        if (on(MuscleGroup.glutes)) {
          _oval(canvas, x(43.9), 86.6, 12.2, 12.4, sign * 0.06, paint);
        }
        if (on(MuscleGroup.hamstrings)) {
          _oval(canvas, x(41.7), 109, 10.8, 27, sign * 0.05, paint);
        }
        if (on(MuscleGroup.calves)) {
          _oval(canvas, x(41), 148, 7.2, 23, sign * 0.02, paint);
        }
      }

      // Shared muscles.
      if (on(MuscleGroup.forearms)) {
        _oval(canvas, x(20.3), 78.5, 5.6, 15.5, sign * 0.25, paint);
      }
    }

    // Centred muscles.
    if (front) {
      if (on(MuscleGroup.core)) {
        _rrect(canvas, 50, 85, 8.5, 4.5, 2, paint);
      }
    } else {
      if (on(MuscleGroup.back)) {
        _oval(canvas, 50, 37.6, 20, 10.5, 0, paint);
        _orient(canvas, 50, 71.5, 9.2, 16, 0, paint);
      }
    }
  }

  // ───────────── Shape helpers ─────────────

  void _oval(Canvas canvas, double cx, double cy, double w, double h, double angle, Paint paint) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(angle);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: w, height: h), paint);
    canvas.restore();
  }

  void _orient(Canvas canvas, double cx, double cy, double w, double h, double angle, Paint paint) {
    _rrect(canvas, cx, cy, w, h, w / 2.4, paint);
  }

  void _rrect(Canvas canvas, double cx, double cy, double w, double h, double radius, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy), width: w, height: h), Radius.circular(radius)),
      paint,
    );
  }

  void _capsule(Canvas canvas, Offset a, Offset b, double width, Paint strokePaint) {
    strokePaint.strokeWidth = width;
    canvas.drawLine(a, b, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _BodyPainter oldDelegate) =>
      oldDelegate.front != front ||
      oldDelegate.active.length != active.length ||
      !oldDelegate.active.containsAll(active) ||
      oldDelegate.accent != accent ||
      oldDelegate.base != base ||
      oldDelegate.idle != idle ||
      oldDelegate.isDark != isDark;
}

/// Small helper for rotating painter math without importing in callers.
double degToRad(double degrees) => degrees * math.pi / 180;
