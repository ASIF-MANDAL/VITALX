import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/demo/anatomy.dart';

/// Normalized muscle blob (in a 100 × 205 design space) drawn as a rotated oval.
class _Blob {
  const _Blob(this.center, this.rx, this.ry, this.angle, {this.mirror = true});

  final Offset center;
  final double rx;
  final double ry;
  final double angle;
  final bool mirror;

  double get area => rx * ry;

  List<_Blob> expanded() {
    if (!mirror || (center.dx - 50).abs() < 0.01) return [this];
    return [
      this,
      _Blob(Offset(100 - center.dx, center.dy), rx, ry, -angle, mirror: false),
    ];
  }
}

class _MuscleBlobs {
  _MuscleBlobs(this.muscle, List<_Blob> blobs) : blobs = [for (final b in blobs) ...b.expanded()];
  final AnatomyMuscle muscle;
  final List<_Blob> blobs;
}

/// Front-view anatomy: left-side blobs are mirrored automatically.
final List<_MuscleBlobs> _frontMuscles = [
  _MuscleBlobs(AnatomyMuscle.shoulders, const [_Blob(Offset(34.2, 41.6), 5.3, 7.3, 0.36)]),
  _MuscleBlobs(AnatomyMuscle.chest, const [_Blob(Offset(44.1, 52.4), 8.4, 7.3, -0.08)]),
  _MuscleBlobs(AnatomyMuscle.biceps, const [_Blob(Offset(27.8, 59.5), 3.9, 10.8, 0.29)]),
  _MuscleBlobs(AnatomyMuscle.forearms, const [_Blob(Offset(22.9, 88.8), 3.2, 11.8, 0.16)]),
  _MuscleBlobs(AnatomyMuscle.abs, const [
    _Blob(Offset(46.2, 62.5), 3.3, 3.9, 0),
    _Blob(Offset(46.2, 71.2), 3.3, 3.9, 0),
    _Blob(Offset(46.2, 79.6), 3.0, 3.4, 0),
  ]),
  _MuscleBlobs(AnatomyMuscle.obliques, const [_Blob(Offset(39.4, 72.0), 3.0, 9.6, 0.10)]),
  _MuscleBlobs(AnatomyMuscle.hipFlexors, const [_Blob(Offset(43.8, 97.6), 3.5, 4.8, 0.32)]),
  _MuscleBlobs(AnatomyMuscle.quads, const [_Blob(Offset(42.4, 120.8), 5.5, 18.6, 0.04)]),
  _MuscleBlobs(AnatomyMuscle.adductors, const [_Blob(Offset(46.6, 110.6), 2.3, 11.8, 0.06)]),
];

/// Rear-view anatomy.
final List<_MuscleBlobs> _backMuscles = [
  _MuscleBlobs(AnatomyMuscle.shoulders, const [_Blob(Offset(34.2, 41.6), 5.4, 7.1, 0.36)]),
  _MuscleBlobs(AnatomyMuscle.upperBack, const [
    _Blob(Offset(50, 43.2), 6.4, 6.2, 0, mirror: false),
    _Blob(Offset(43.4, 48.6), 5.6, 5.4, 0.55),
  ]),
  _MuscleBlobs(AnatomyMuscle.lats, const [_Blob(Offset(38.8, 64.5), 4.7, 12.4, -0.30)]),
  _MuscleBlobs(AnatomyMuscle.lowerBack, const [_Blob(Offset(47.2, 77.8), 2.8, 8.2, 0.02)]),
  _MuscleBlobs(AnatomyMuscle.triceps, const [_Blob(Offset(27.8, 59.8), 3.9, 11.0, 0.29)]),
  _MuscleBlobs(AnatomyMuscle.forearms, const [_Blob(Offset(22.9, 88.8), 3.2, 11.8, 0.16)]),
  _MuscleBlobs(AnatomyMuscle.glutes, const [_Blob(Offset(44.0, 97.8), 6.8, 6.5, 0.16)]),
  _MuscleBlobs(AnatomyMuscle.hamstrings, const [_Blob(Offset(42.4, 121.4), 5.3, 17.8, 0.04)]),
  _MuscleBlobs(AnatomyMuscle.calves, const [_Blob(Offset(41.6, 160.0), 4.6, 12.4, 0.03)]),
];

/// Base silhouette primitives (design space 100 × 205). Mirrored where needed.
const List<_Blob> _silhouetteLimbBlobs = [
  // upper arm, forearm, hand
  _Blob(Offset(29.8, 59.5), 4.4, 16.5, 0.29),
  _Blob(Offset(22.9, 89.5), 3.6, 15.0, 0.16),
  _Blob(Offset(20.0, 106.5), 3.0, 4.8, 0.12),
  // thigh, shin, foot
  _Blob(Offset(42.6, 120.5), 6.8, 23.5, 0.03),
  _Blob(Offset(41.6, 162.0), 4.9, 22.0, 0.03),
  _Blob(Offset(41.4, 189.0), 6.0, 3.4, -0.06),
];

class _BodySilhouettePainter extends CustomPainter {
  _BodySilhouettePainter(this.fill);

  final Paint fill;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 100, size.height / 205);
    final dx = (size.width - 100 * scale) / 2;
    final dy = (size.height - 205 * scale) / 2;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);

    // head + neck
    canvas.drawOval(Rect.fromCenter(center: const Offset(50, 17), width: 17, height: 22), fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(50, 31), width: 8.8, height: 11), const Radius.circular(3)),
      fill,
    );

    // torso
    final torso = Path()
      ..moveTo(36.6, 37.2)
      ..quadraticBezierTo(50, 33.2, 63.4, 37.2)
      ..quadraticBezierTo(66.4, 41, 65.2, 50)
      ..quadraticBezierTo(63.8, 61, 61.4, 70)
      ..quadraticBezierTo(61.0, 82, 63.2, 90)
      ..quadraticBezierTo(65.4, 98.5, 61.6, 103)
      ..lineTo(50, 100.6)
      ..lineTo(38.4, 103)
      ..quadraticBezierTo(34.6, 98.5, 36.8, 90)
      ..quadraticBezierTo(39.0, 82, 38.6, 70)
      ..quadraticBezierTo(36.2, 61, 34.8, 50)
      ..quadraticBezierTo(33.6, 41, 36.6, 37.2)
      ..close();
    canvas.drawPath(torso, fill);

    for (final blob in _silhouetteLimbBlobs) {
      for (final b in blob.expanded()) {
        canvas.save();
        canvas.translate(b.center.dx, b.center.dy);
        canvas.rotate(b.angle);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: b.rx * 2, height: b.ry * 2), fill);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BodySilhouettePainter oldDelegate) => oldDelegate.fill != fill;
}

class _MuscleLayerPainter extends CustomPainter {
  _MuscleLayerPainter({required this.muscles, required this.showBack, required this.selected});

  final MuscleMap muscles;
  final bool showBack;
  final AnatomyMuscle? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 100, size.height / 205);
    final dx = (size.width - 100 * scale) / 2;
    final dy = (size.height - 205 * scale) / 2;

    final groups = showBack ? _backMuscles : _frontMuscles;
    final ordered = [...groups]..sort((a, b) {
        int rank(AnatomyMuscle m) {
          final role = muscles.roleOf(m);
          if (role == MuscleRole.primary) return 2;
          if (role == MuscleRole.secondary) return 1;
          if (role == MuscleRole.stabilizer) return 0;
          return -1;
        }
        return rank(a.muscle).compareTo(rank(b.muscle));
      });

    for (final group in ordered) {
      final role = muscles.roleOf(group.muscle);
      final isSelected = selected == group.muscle;
      final Color color;
      final double strokeAlpha;
      switch (role) {
        case MuscleRole.primary:
          color = Vx.lime;
          strokeAlpha = 0.95;
        case MuscleRole.secondary:
          color = const Color(0xFFA6E637);
          strokeAlpha = 0.78;
        case MuscleRole.stabilizer:
          color = const Color(0xFF7FA83A);
          strokeAlpha = 0.52;
        case null:
          color = const Color(0xFF2D323E);
          strokeAlpha = 0.6;
      }

      final fillAlpha = switch (role) {
        MuscleRole.primary => isSelected ? 1.0 : 0.9,
        MuscleRole.secondary => isSelected ? 1.0 : 0.66,
        MuscleRole.stabilizer => isSelected ? 0.85 : 0.36,
        null => isSelected ? 0.95 : 0.72,
      };

      final fill = Paint()
        ..color = (role == null && isSelected ? const Color(0xFF4B5364) : color).withValues(alpha: fillAlpha)
        ..isAntiAlias = true;
      if (role == MuscleRole.primary || (isSelected && role != null)) {
        fill.maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.5);
      }

      canvas.save();
      canvas.translate(dx, dy);
      canvas.scale(scale);

      if (role == MuscleRole.primary || (isSelected && role != null)) {
        // Wide soft glow underneath the crisp shape.
        for (final blob in group.blobs) {
          canvas.save();
          canvas.translate(blob.center.dx, blob.center.dy);
          canvas.rotate(blob.angle);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: blob.rx * 2 + 2.4, height: blob.ry * 2 + 2.4),
            fill,
          );
          canvas.restore();
        }
      }

      final crisp = Paint()
        ..color = color.withValues(alpha: fillAlpha)
        ..isAntiAlias = true
        ..style = PaintingStyle.fill;
      for (final blob in group.blobs) {
        canvas.save();
        canvas.translate(blob.center.dx, blob.center.dy);
        canvas.rotate(blob.angle);
        final rect = Rect.fromCenter(center: Offset.zero, width: blob.rx * 2, height: blob.ry * 2);
        canvas.drawOval(rect, crisp);
        // Subtle top highlight for volume.
        final highlight = Paint()
          ..color = Colors.white.withValues(alpha: role == null ? 0.05 : 0.16)
          ..style = PaintingStyle.fill;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(0, -blob.ry * 0.32), width: blob.rx * 1.05, height: blob.ry * 0.72),
          highlight,
        );
        if (isSelected) {
          final outline = Paint()
            ..color = Colors.white.withValues(alpha: 0.92)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1 / math.max(scale, 0.6);
          canvas.drawOval(rect, outline);
        } else if (role != null) {
          final outline = Paint()
            ..color = Colors.white.withValues(alpha: strokeAlpha * 0.16)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.45 / math.max(scale, 0.6);
          canvas.drawOval(rect, outline);
        }
        canvas.restore();
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _MuscleLayerPainter oldDelegate) =>
      oldDelegate.showBack != showBack ||
      oldDelegate.selected != selected ||
      oldDelegate.muscles != muscles;
}

/// Interactive front/rear muscle anatomy for one exercise.
class MuscleMapView extends StatefulWidget {
  const MuscleMapView({
    super.key,
    required this.muscles,
    this.height = 330,
    this.showToggle = true,
  });

  final MuscleMap muscles;
  final double height;
  final bool showToggle;

  @override
  State<MuscleMapView> createState() => _MuscleMapViewState();
}

class _MuscleMapViewState extends State<MuscleMapView> {
  bool _showBack = false;
  AnatomyMuscle? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.muscles.primary.isNotEmpty
        ? widget.muscles.primary.first
        : (widget.muscles.all.isNotEmpty ? widget.muscles.all.first : null);
    if (_selected != null) {
      _showBack = !_selected!.onFront && _selected!.onBack;
    }
  }

  AnatomyMuscle? _hitTest(Offset local, Size size) {
    final scale = math.min(size.width / 100, size.height / 205);
    final dx = (size.width - 100 * scale) / 2;
    final dy = (size.height - 205 * scale) / 2;
    final nx = (local.dx - dx) / scale;
    final ny = (local.dy - dy) / scale;
    final groups = _showBack ? _backMuscles : _frontMuscles;
    final hits = <_MuscleBlobs>[];
    for (final group in groups) {
      for (final blob in group.blobs) {
        final ox = nx - blob.center.dx;
        final oy = ny - blob.center.dy;
        final cosA = math.cos(blob.angle);
        final sinA = math.sin(blob.angle);
        final lx = ox * cosA + oy * sinA;
        final ly = -ox * sinA + oy * cosA;
        if ((lx * lx) / (blob.rx * blob.rx) + (ly * ly) / (blob.ry * blob.ry) <= 1.12) {
          hits.add(group);
          break;
        }
      }
    }
    if (hits.isEmpty) return null;
    // Prefer involved muscles, then smaller (more specific) shapes.
    hits.sort((a, b) {
      final ra = widget.muscles.roleOf(a.muscle) == null ? 1 : 0;
      final rb = widget.muscles.roleOf(b.muscle) == null ? 1 : 0;
      if (ra != rb) return ra.compareTo(rb);
      final aa = a.blobs.map((b) => b.area).reduce(math.min);
      final ab = b.blobs.map((b) => b.area).reduce(math.min);
      return aa.compareTo(ab);
    });
    return hits.first.muscle;
  }

  void _select(AnatomyMuscle muscle) {
    setState(() {
      _selected = _selected == muscle ? null : muscle;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final selected = _selected;
    final role = selected == null ? null : widget.muscles.roleOf(selected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF14171E), Color(0xFF0B0D12)],
            ),
            border: Border.all(color: const Color(0x14FFFFFF)),
            boxShadow: [
              BoxShadow(
                color: Vx.lime.withValues(alpha: 0.08),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.accessibility_new_rounded, size: 16, color: Colors.white60),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Muscle activation',
                      style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700, letterSpacing: 0.2),
                    ),
                  ),
                  if (widget.showToggle)
                    _ViewToggle(
                      showBack: _showBack,
                      onChanged: (back) => setState(() => _showBack = back),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: widget.height,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = Size(constraints.maxWidth, constraints.maxHeight);
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        final hit = _hitTest(details.localPosition, size);
                        if (hit != null) {
                          _select(hit);
                        } else if (_selected != null) {
                          setState(() => _selected = null);
                        }
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Ambient lime back-glow behind the figure.
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 10,
                            height: 130,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  colors: [Vx.lime.withValues(alpha: 0.10), Vx.lime.withValues(alpha: 0.0)],
                                ),
                              ),
                            ),
                          ),
                          CustomPaint(
                            painter: _BodySilhouettePainter(
                              Paint()
                                ..shader = const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFF2B303D), Color(0xFF171A22)],
                                ).createShader(Offset.zero & size),
                            ),
                          ),
                          CustomPaint(
                            painter: _MuscleLayerPainter(
                              muscles: widget.muscles,
                              showBack: _showBack,
                              selected: _selected,
                            ),
                          ),
                          Positioned(
                            left: 4,
                            bottom: 2,
                            child: Text(
                              _showBack ? 'REAR VIEW' : 'FRONT VIEW',
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 14,
                runSpacing: 6,
                children: const [
                  _LegendDot(color: Vx.lime, label: 'Primary'),
                  _LegendDot(color: Color(0xFFA6E637), label: 'Secondary', alpha: 0.72),
                  _LegendDot(color: Color(0xFF7FA83A), label: 'Stabilizer', alpha: 0.42, outlined: true),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: selected == null
              ? Container(
                  key: const ValueKey('empty'),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: c.stroke),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.touch_app_rounded, size: 18, color: c.textSecondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tap a highlighted muscle on the body to see what it does in this exercise.',
                          style: TextStyle(color: c.textSecondary, fontSize: 12.8, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                )
              : Container(
                  key: ValueKey(selected.name),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: c.stroke),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: role == null
                                  ? c.surfaceHigh
                                  : Vx.lime.withValues(
                                      alpha: switch (role) {
                                        MuscleRole.primary => 0.22,
                                        MuscleRole.secondary => 0.14,
                                        MuscleRole.stabilizer => 0.08,
                                      },
                                    ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: role == null ? c.stroke : Vx.lime.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Icon(
                              role == null ? Icons.info_outline_rounded : Icons.bolt_rounded,
                              size: 18,
                              color: role == null ? c.textSecondary : Vx.lime,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selected.label,
                                  style: TextStyle(color: c.textPrimary, fontSize: 15.5, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  role == null
                                      ? '${selected.shortLabel} · not a main target here'
                                      : '${selected.shortLabel} · ${role.label}',
                                  style: TextStyle(
                                    color: role == null ? c.textSecondary : (c.isDark ? Vx.lime : c.limeInk),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        selected.description,
                        style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.45),
                      ),
                      if (role != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          role.description,
                          style: TextStyle(color: c.textTertiary, fontSize: 12, height: 1.4),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _ViewToggle extends StatelessWidget {
  const _ViewToggle({required this.showBack, required this.onChanged});

  final bool showBack;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1E28),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x14FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _toggle('Front', !showBack, () => onChanged(false)),
          _toggle('Back', showBack, () => onChanged(true)),
        ],
      ),
    );
  }

  Widget _toggle(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Vx.lime : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Vx.ink : Colors.white60,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label, this.alpha = 1.0, this.outlined = false});

  final Color color;
  final String label;
  final double alpha;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: outlined ? Colors.transparent : color.withValues(alpha: alpha),
            border: outlined ? Border.all(color: color.withValues(alpha: 0.7), width: 1.4) : null,
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
