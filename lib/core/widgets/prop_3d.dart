import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum VxPropType { dumbbell, kettlebell, plate, orb }

/// Vector-rendered 3D props (dumbbell, kettlebell, weight plate, energy orb)
/// with layered gradients, specular highlights and accent rim lighting.
class VxProp extends StatelessWidget {
  const VxProp({super.key, required this.type, this.size = 64, this.accent});

  final VxPropType type;
  final double size;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _PropPainter(type: type, accent: accent ?? Vx.lime)),
    );
  }
}

class _PropPainter extends CustomPainter {
  _PropPainter({required this.type, required this.accent});

  final VxPropType type;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100.0, size.height / 100.0);
    switch (type) {
      case VxPropType.dumbbell:
        _paintDumbbell(canvas);
      case VxPropType.kettlebell:
        _paintKettlebell(canvas);
      case VxPropType.plate:
        _paintPlate(canvas);
      case VxPropType.orb:
        _paintOrb(canvas);
    }
    canvas.restore();
  }

  Paint _glow(Color color, double sigma) => Paint()
    ..color = color
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

  void _shadow(Canvas canvas, Offset center, double width, double height, {double alpha = 0.38}) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1, height / width);
    final r = width / 2;
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = Colors.black.withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.restore();
  }

  Paint _metal(Rect rect, {bool dark = false}) {
    return Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: dark
            ? const [Color(0xFFC9D0DA), Color(0xFF6B7583), Color(0xFF1D222B)]
            : const [Color(0xFFF7F9FC), Color(0xFFB5BDC9), Color(0xFF3D4552)],
        stops: const [0.0, 0.38, 1.0],
      ).createShader(rect);
  }

  void _paintDumbbell(Canvas canvas) {
    _shadow(canvas, const Offset(50, 84), 78, 14);
    canvas.save();
    canvas.translate(50, 48);
    canvas.rotate(-0.46);
    canvas.scale(0.82);

    // Handle.
    final handleRect = Rect.fromCenter(center: Offset.zero, width: 64, height: 13);
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, const Radius.circular(6.5)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3F4754), Color(0xFFE9EDF3), Color(0xFF8B94A2), Color(0xFF343B46)],
          stops: [0.0, 0.32, 0.65, 1.0],
        ).createShader(handleRect),
    );
    // Handle highlight.
    canvas.drawLine(
      const Offset(-24, -3.8),
      const Offset(24, -3.8),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );

    // Collars, inner and outer plates.
    for (final sign in [-1.0, 1.0]) {
      final collar = Rect.fromCenter(center: Offset(sign * 21, 0), width: 7, height: 26);
      canvas.drawRRect(RRect.fromRectAndRadius(collar, const Radius.circular(2.5)), _metal(collar, dark: true));

      final inner = Rect.fromCenter(center: Offset(sign * 30.5, 0), width: 14, height: 52);
      canvas.drawRRect(RRect.fromRectAndRadius(inner, const Radius.circular(5.5)), _metal(inner));
      canvas.drawRRect(
        RRect.fromRectAndRadius(inner.deflate(0.6), const Radius.circular(5.0)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = Colors.white.withValues(alpha: 0.35),
      );

      final outer = Rect.fromCenter(center: Offset(sign * 42.5, 0), width: 11, height: 66);
      canvas.drawRRect(RRect.fromRectAndRadius(outer, const Radius.circular(4.5)), _metal(outer, dark: true));

      // Accent rim strip on the outer edge.
      final rim = Rect.fromCenter(center: Offset(sign * 47.4, 0), width: 2.6, height: 46);
      canvas.drawRRect(RRect.fromRectAndRadius(rim, const Radius.circular(1.3)), _glow(accent.withValues(alpha: 0.55), 3));
      canvas.drawRRect(
        RRect.fromRectAndRadius(rim, const Radius.circular(1.3)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(accent, Colors.white, 0.5)!, accent, Color.lerp(accent, Colors.black, 0.35)!],
          ).createShader(rim),
      );
    }
    canvas.restore();
  }

  void _paintKettlebell(Canvas canvas) {
    _shadow(canvas, const Offset(50, 88), 56, 12);

    // Handle (upside-down U).
    final handleRect = Rect.fromCircle(center: const Offset(50, 38), radius: 17);
    canvas.drawArc(
      handleRect,
      math.pi * 1.04,
      math.pi * 0.92,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF8B94A2), Color(0xFFF3F5F9), Color(0xFFA9B2C0), Color(0xFF4D5562)],
          stops: [0.0, 0.35, 0.65, 1.0],
        ).createShader(const Rect.fromLTWH(28, 18, 44, 40)),
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(50, 38), radius: 14.3),
      math.pi * 1.08,
      math.pi * 0.84,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.35),
    );

    // Ball.
    const center = Offset(50, 61);
    final ballRect = Rect.fromCircle(center: center, radius: 25.5);
    canvas.drawCircle(
      center,
      25.5,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.42, -0.5),
          radius: 1.0,
          colors: [Color(0xFF7A8595), Color(0xFF2C3340), Color(0xFF0A0D13)],
          stops: [0.0, 0.45, 1.0],
        ).createShader(ballRect),
    );

    // Accent rim light along the lower right.
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 23.6),
      0.05,
      1.55,
      false,
      _glow(accent.withValues(alpha: 0.55), 3.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 23.6),
      0.05,
      1.55,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..color = accent,
    );

    // Specular highlight.
    canvas.save();
    canvas.translate(41, 50);
    canvas.rotate(-0.6);
    final specRect = Rect.fromCenter(center: Offset.zero, width: 14, height: 7);
    canvas.drawOval(
      specRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.38)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    canvas.restore();

    // Top-left fill light.
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 24),
      math.pi * 1.05,
      math.pi * 0.4,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.30),
    );
  }

  void _paintPlate(Canvas canvas) {
    _shadow(canvas, const Offset(50, 89), 70, 11);
    const center = Offset(50, 50);

    // Outer body.
    final outerRect = Rect.fromCircle(center: center, radius: 39);
    canvas.drawCircle(
      center,
      39,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.38, -0.42),
          radius: 1.05,
          colors: [Color(0xFFF4F6FA), Color(0xFFB3BBC7), Color(0xFF5A6371), Color(0xFF1D222B)],
          stops: [0.0, 0.28, 0.72, 1.0],
        ).createShader(outerRect),
    );

    // Grooves.
    Paint ring(double radius, Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    canvas.drawCircle(center, 34.5, ring(34.5, Colors.black.withValues(alpha: 0.30), 2.2));
    canvas.drawCircle(center, 32.2, ring(32.2, Colors.white.withValues(alpha: 0.30), 1.0));

    // Accent arc on the rim.
    canvas.drawArc(
      outerRect.deflate(2.2),
      -2.75,
      1.15,
      false,
      _glow(accent.withValues(alpha: 0.6), 3.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      outerRect.deflate(2.2),
      -2.75,
      1.15,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = accent,
    );
    canvas.drawArc(
      outerRect.deflate(2.6),
      0.35,
      0.85,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.45),
    );

    // Inner hub.
    final hubRect = Rect.fromCircle(center: center, radius: 24);
    canvas.drawCircle(
      center,
      24,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.4, -0.45),
          colors: [Color(0xFF454D5C), Color(0xFF191E27)],
        ).createShader(hubRect),
    );
    canvas.drawCircle(
      center,
      24,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = accent.withValues(alpha: 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );
    canvas.drawCircle(center, 24, ring(24, accent, 2.0));

    // Centre hole.
    canvas.drawCircle(center, 8.5, Paint()..color = const Color(0xFF08090D));
    canvas.drawCircle(center, 8.5, ring(8.5, Colors.white.withValues(alpha: 0.22), 1.2));
    canvas.drawCircle(center, 5.5, Paint()..color = Colors.black.withValues(alpha: 0.55));

    // Bolt marks around the hub.
    for (var i = 0; i < 3; i++) {
      final a = -math.pi / 2 + i * (math.pi * 2 / 3);
      canvas.drawCircle(center + Offset(math.cos(a) * 16, math.sin(a) * 16), 1.5, Paint()..color = Colors.white.withValues(alpha: 0.35));
    }
  }

  void _paintOrb(Canvas canvas) {
    _shadow(canvas, const Offset(50, 88), 62, 11, alpha: 0.35);
    const center = Offset(50, 49);

    // Ambient glow.
    canvas.drawCircle(center, 31, _glow(accent.withValues(alpha: 0.45), 16));

    // Sphere.
    final sphereRect = Rect.fromCircle(center: center, radius: 31);
    canvas.drawCircle(
      center,
      31,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.45),
          radius: 1.0,
          colors: [
            Color.lerp(accent, Colors.white, 0.72)!,
            accent,
            Color.lerp(accent, const Color(0xFF0A1A00), 0.62)!,
            const Color(0xFF060B02),
          ],
          stops: const [0.0, 0.24, 0.72, 1.0],
        ).createShader(sphereRect),
    );

    // Rim light bottom-right.
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 29.2),
      0.2,
      1.1,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = Color.lerp(accent, Colors.white, 0.55)!.withValues(alpha: 0.85),
    );

    // Specular.
    canvas.save();
    canvas.translate(39.5, 36.5);
    canvas.rotate(-0.6);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 15, height: 8),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4),
    );
    canvas.restore();

    // Orbit ring.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.48);
    final orbit = Rect.fromCenter(center: Offset.zero, width: 96, height: 28);
    canvas.drawOval(
      orbit,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.32),
    );
    canvas.drawArc(
      orbit,
      -0.5,
      1.1,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..color = accent,
    );
    canvas.drawCircle(const Offset(45, -7), 2.6, Paint()..color = Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PropPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.accent != accent;
}
