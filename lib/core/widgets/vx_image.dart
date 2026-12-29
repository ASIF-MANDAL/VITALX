import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Bundled image with graceful fade-in and a branded fallback.
class VxImage extends StatelessWidget {
  const VxImage(
    this.asset, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.color,
    this.colorBlendMode,
  });

  final String asset;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;
  final Color? color;
  final BlendMode? colorBlendMode;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Image.asset(
      asset,
      fit: fit,
      alignment: alignment,
      width: width,
      height: height,
      color: color,
      colorBlendMode: colorBlendMode,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOut,
          child: child,
        );
      },
      errorBuilder: (context, error, stack) {
        return Container(
          width: width,
          height: height,
          color: c.surfaceHigh,
          alignment: Alignment.center,
          child: Icon(Icons.image_not_supported_rounded, color: c.textTertiary, size: 28),
        );
      },
    );
  }
}

/// Cinematic dark gradient layered on photographs so white text always reads.
class PhotoScrim extends StatelessWidget {
  const PhotoScrim({
    super.key,
    this.bottom = 0.92,
    this.top = 0.35,
    this.left,
    this.color = const Color(0xFF07080C),
  });

  final double bottom;
  final double top;
  final double? left;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: left != null ? Alignment.centerLeft : Alignment.topCenter,
            end: left != null ? Alignment.centerRight : Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: top),
              color.withValues(alpha: (top + bottom) / 2),
              color.withValues(alpha: bottom),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
      ),
    );
  }
}
