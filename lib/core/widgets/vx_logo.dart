import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// VITALX brand mark: a lime squircle with a bold chevron cut-out.
class VxMark extends StatelessWidget {
  const VxMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _VxMarkPainter(),
    );
  }
}

class _VxMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(s * 0.30));

    // Ambient lime glow.
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Vx.lime.withValues(alpha: 0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.14),
    );

    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEBFFB5), Vx.lime, Color(0xFF9FDF24)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(rect),
    );

    canvas.drawRRect(
      rrect.deflate(s * 0.045),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.03
        ..color = Colors.white.withValues(alpha: 0.40),
    );

    // Chevron "V".
    final path = Path()
      ..moveTo(s * 0.27, s * 0.28)
      ..lineTo(s * 0.50, s * 0.67)
      ..lineTo(s * 0.72, s * 0.28);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.135
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Vx.ink,
    );

    // Accent spark.
    canvas.drawCircle(Offset(s * 0.74, s * 0.225), s * 0.052, Paint()..color = Vx.ink);
  }

  @override
  bool shouldRepaint(covariant _VxMarkPainter oldDelegate) => false;
}

class VxWordmark extends StatelessWidget {
  const VxWordmark({super.key, this.fontSize = 20, this.showMark = true, this.markSize = 32});

  final double fontSize;
  final bool showMark;
  final double markSize;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final style = TextStyle(
      fontFamily: 'Sora',
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: fontSize * 0.14,
      color: c.textPrimary,
      height: 1.0,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showMark) ...[VxMark(size: markSize), SizedBox(width: markSize * 0.30)],
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('VITAL', style: style),
            Text('X', style: style.copyWith(color: c.isDark ? c.lime : c.limeInk)),
          ],
        ),
      ],
    );
  }
}
