import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../utils/formatters.dart' as fmt;

/// Staggered entrance animation (fade + rise) for content blocks.
class Reveal extends StatelessWidget {
  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 0.06,
    this.duration = const Duration(milliseconds: 520),
    this.delayStep = const Duration(milliseconds: 55),
    this.maxDelay = const Duration(milliseconds: 420),
  });

  final Widget child;
  final int index;
  final double offsetY;
  final Duration duration;
  final Duration delayStep;
  final Duration maxDelay;

  @override
  Widget build(BuildContext context) {
    final delayMs = (delayStep.inMilliseconds * index).clamp(0, maxDelay.inMilliseconds);
    return child
        .animate()
        .fadeIn(begin: 0, duration: duration, delay: Duration(milliseconds: delayMs), curve: Curves.easeOutCubic)
        .slideY(begin: offsetY, end: 0, duration: duration, delay: Duration(milliseconds: delayMs), curve: Curves.easeOutCubic);
  }
}

/// Numbers that count up smoothly whenever their value changes.
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.formatter,
    this.duration = const Duration(milliseconds: 1000),
    this.curve = Curves.easeOutCubic,
    this.textAlign,
    this.decimals,
  });

  final num value;
  final TextStyle? style;
  final String Function(num value)? formatter;
  final Duration duration;
  final Curve curve;
  final TextAlign? textAlign;
  final int? decimals;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: duration,
      curve: curve,
      builder: (context, v, _) {
        final String text;
        if (formatter != null) {
          text = formatter!(v);
        } else if (decimals != null) {
          text = fmt.formatNumber(double.parse(v.toStringAsFixed(decimals!)));
        } else {
          text = fmt.formatNumber(v);
        }
        return Text(text, style: style, textAlign: textAlign, maxLines: 1, overflow: TextOverflow.ellipsis);
      },
    );
  }
}
