import 'dart:collection';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/demo/demo_timeline.dart';
import '../../../data/demo/exercise_demo.dart';

/// A decoded trainer sprite sheet: an 8×6 grid of frames on a transparent
/// background.
///
/// Sheets are reference-counted so the cache can retire an evicted sheet
/// without ever disposing an image that a [TrainerStage] is still painting.
class TrainerSheet {
  TrainerSheet({required this.image, required this.columns, required this.rows, required this.path});

  final ui.Image image;
  final int columns;
  final int rows;
  final String path;

  int _refs = 0;
  bool _retired = false;
  bool _disposed = false;

  int get frameCount => columns * rows;

  void _retain() => _refs++;

  void _release() {
    if (_refs > 0) _refs--;
    _disposeIfUnused();
  }

  void _retire() {
    _retired = true;
    _disposeIfUnused();
  }

  void _disposeIfUnused() {
    if (_refs <= 0 && _retired && !_disposed) {
      _disposed = true;
      image.dispose();
    }
  }
}

/// Loads and decodes trainer sprite sheets, keeping a tiny LRU so only the
/// current camera (and the one being switched to) stays in memory.
class TrainerSprites {
  TrainerSprites._();

  static const int columns = 8;
  static const int rows = 6;
  static const int frameCount = columns * rows;

  static const int _maxDecoded = 2;
  static final LinkedHashMap<String, TrainerSheet> _ready = LinkedHashMap();
  static final Map<String, Future<TrainerSheet>> _pending = {};

  static String assetPath(String demoId, DemoCamera camera) =>
      'assets/trainer/${demoId}_${camera.name}.webp';

  static bool hasDecoded(String demoId, DemoCamera camera) =>
      _ready.containsKey(assetPath(demoId, camera));

  static Future<TrainerSheet> load(String demoId, DemoCamera camera) {
    final path = assetPath(demoId, camera);
    final cached = _ready.remove(path);
    if (cached != null) {
      _ready[path] = cached;
      return Future.value(cached);
    }
    final inFlight = _pending[path];
    if (inFlight != null) return inFlight;
    final future = _decode(path).then((sheet) {
      _pending.remove(path);
      _ready[path] = sheet;
      while (_ready.length > _maxDecoded) {
        final victim = _ready.remove(_ready.keys.first);
        victim?._retire();
      }
      return sheet;
    }, onError: (Object error, StackTrace stack) {
      _pending.remove(path);
      throw error;
    });
    _pending[path] = future;
    return future;
  }

  static Future<TrainerSheet> _decode(String path) async {
    final data = await rootBundle.load(path);
    final Uint8List bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      final frame = await codec.getNextFrame();
      return TrainerSheet(image: frame.image, columns: columns, rows: rows, path: path);
    } finally {
      codec.dispose();
    }
  }

  /// Drops decoded sheets (used by tests). Images still referenced by a
  /// mounted stage are disposed as soon as that stage releases them.
  @visibleForTesting
  static void clearCache() {
    for (final sheet in _ready.values) {
      sheet._retire();
    }
    _ready.clear();
    _pending.clear();
  }
}

/// Renders the looping 2D trainer animation for [demo] from [camera].
///
/// The stage is always dark charcoal with a soft lime glow, independent of
/// the app theme, so the athlete reads clearly on light and dark themes.
class TrainerStage extends StatefulWidget {
  const TrainerStage({
    super.key,
    required this.demo,
    required this.camera,
    this.playing = true,
    this.speed = 1.0,
    this.replayToken = 0,
    this.onPhaseChanged,
    this.stageBackground = true,
    this.showLoadingBadge = false,
    this.borderRadius = BorderRadius.zero,
  });

  final ExerciseDemo demo;
  final DemoCamera camera;
  final bool playing;
  final double speed;

  /// Increment to restart the loop from the first frame.
  final int replayToken;

  /// Fires whenever the active keyframe / hold phase changes.
  final ValueChanged<DemoPhase>? onPhaseChanged;

  /// Paints the charcoal + lime glow backdrop behind the athlete.
  final bool stageBackground;

  /// Shows a small buffering pill while switching cameras.
  final bool showLoadingBadge;

  final BorderRadius borderRadius;

  @override
  State<TrainerStage> createState() => TrainerStageState();
}

class TrainerStageState extends State<TrainerStage> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final ValueNotifier<DemoPhase> _phase = ValueNotifier<DemoPhase>(
    const DemoPhase(index: 0, label: '', cue: '', holding: true, total: 0),
  );

  double _elapsedMs = 0;
  Duration? _lastTick;
  TrainerSheet? _sheet;
  bool _loading = true;
  Object? _error;
  int _requestId = 0;
  String? _shownPath;

  /// Currently displayed frame index (0..47).
  int get currentFrame => _frame.value;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _phase.value = demoPhaseAt(widget.demo.animation, 0);
    _loadSheet();
    _syncTicker();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onPhaseChanged?.call(_phase.value);
    });
  }

  @override
  void didUpdateWidget(covariant TrainerStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.demo.id != widget.demo.id) {
      _elapsedMs = 0;
      _lastTick = null;
      _phase.value = demoPhaseAt(widget.demo.animation, 0);
      _loadSheet();
    } else if (oldWidget.camera != widget.camera) {
      _loadSheet();
    }
    if (oldWidget.replayToken != widget.replayToken) {
      _seek(0);
    }
    if (oldWidget.playing != widget.playing || oldWidget.speed != widget.speed) {
      _syncTicker();
    }
  }

  void _setSheet(TrainerSheet? next) {
    if (identical(_sheet, next)) return;
    _sheet?._release();
    next?._retain();
    _sheet = next;
  }

  @override
  void dispose() {
    _requestId++;
    _setSheet(null);
    _ticker.dispose();
    _frame.dispose();
    _phase.dispose();
    super.dispose();
  }

  void _syncTicker() {
    if (widget.playing && !_ticker.isActive) {
      _lastTick = null;
      _ticker.start();
    } else if (!widget.playing && _ticker.isActive) {
      _ticker.stop();
      _lastTick = null;
    }
  }

  void _loadSheet() {
    final path = TrainerSprites.assetPath(widget.demo.id, widget.camera);
    if (_shownPath == path && _sheet != null && _error == null) {
      _loading = false;
      return;
    }
    final request = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    TrainerSprites.load(widget.demo.id, widget.camera).then((sheet) {
      if (!mounted || request != _requestId) return;
      setState(() {
        _setSheet(sheet);
        _shownPath = path;
        _loading = false;
        _error = null;
      });
    }).catchError((Object error) {
      if (!mounted || request != _requestId) return;
      setState(() {
        _setSheet(null);
        _error = error;
        _loading = false;
        _shownPath = path;
      });
    });
  }

  void _onTick(Duration elapsed) {
    final cycle = widget.demo.animation.cycleMs;
    if (cycle <= 0) return;
    final last = _lastTick;
    _lastTick = elapsed;
    if (last == null) return;
    final dtMs = (elapsed - last).inMicroseconds / 1000.0;
    if (dtMs <= 0) return;
    _advance(dtMs * widget.speed);
  }

  void _advance(double deltaMs) {
    final animation = widget.demo.animation;
    final cycle = animation.cycleMs;
    if (cycle <= 0) return;
    _elapsedMs += deltaMs;
    if (_elapsedMs >= cycle) {
      _elapsedMs = _elapsedMs % cycle;
    }
    final progress = (_elapsedMs / cycle).clamp(0.0, 0.999999);
    final frame = (progress * TrainerSprites.frameCount).floor() % TrainerSprites.frameCount;
    if (frame != _frame.value) _frame.value = frame;
    final phase = demoPhaseAt(animation, _elapsedMs);
    if (phase != _phase.value) {
      _phase.value = phase;
      widget.onPhaseChanged?.call(phase);
    }
  }

  void _seek(double ms) {
    final cycle = widget.demo.animation.cycleMs;
    _elapsedMs = cycle > 0 ? ms % cycle : 0;
    _lastTick = null;
    final progress = cycle > 0 ? (_elapsedMs / cycle).clamp(0.0, 0.999999) : 0.0;
    _frame.value = (progress * TrainerSprites.frameCount).floor() % TrainerSprites.frameCount;
    final phase = demoPhaseAt(widget.demo.animation, _elapsedMs);
    _phase.value = phase;
    // _seek runs from didUpdateWidget while the parent is rebuilding, so the
    // reset phase is reported after the frame instead of calling setState
    // mid-build.
    if (widget.onPhaseChanged != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onPhaseChanged?.call(_phase.value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? constraints.maxWidth : 320.0;
        final height = constraints.maxHeight.isFinite ? constraints.maxHeight : width * 5 / 4;
        final error = _error;
        if (error != null) {
          return _StageMessage(
            icon: Icons.motion_photos_off_rounded,
            title: 'Trainer view unavailable',
            message: 'The animation for this camera could not be loaded. Check storage and try again.',
            actionLabel: 'Retry',
            onAction: _loadSheet,
          );
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            if (!TrainerSprites.hasDecoded(widget.demo.id, widget.camera) && _sheet == null)
              _StageMessage(
                icon: Icons.accessibility_new_rounded,
                title: 'Preparing trainer',
                message: 'Warming up the demonstration…',
                loading: true,
              ),
            RepaintBoundary(
              child: CustomPaint(
                painter: _SpritePainter(sheet: _sheet, frame: _frame),
                size: Size(width, height),
              ),
            ),
            if (widget.showLoadingBadge && _loading && _sheet != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 14,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xCC11141C),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0x22FFFFFF)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Vx.lime),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Loading view',
                          style: TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );

    final clipped = widget.borderRadius == BorderRadius.zero
        ? content
        : ClipRRect(borderRadius: widget.borderRadius, child: content);
    if (!widget.stageBackground) return clipped;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF14171E), Color(0xFF0D1015), Color(0xFF08090D)],
          stops: [0.0, 0.62, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Ambient green floor glow.
          Positioned(
            left: -40,
            right: -40,
            bottom: -90,
            height: 260,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [Vx.lime.withValues(alpha: 0.26), Vx.lime.withValues(alpha: 0.0)],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),
          ),
          // Soft top vignette.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 110,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.35), Colors.black.withValues(alpha: 0.0)],
                  ),
                ),
              ),
            ),
          ),
          clipped,
        ],
      ),
    );
  }
}

class _SpritePainter extends CustomPainter {
  _SpritePainter({required this.sheet, required this.frame}) : super(repaint: frame);

  final TrainerSheet? sheet;
  final ValueNotifier<int> frame;

  @override
  void paint(Canvas canvas, Size size) {
    final s = sheet;
    if (s == null) return;
    final cellW = s.image.width / s.columns;
    final cellH = s.image.height / s.rows;
    if (cellW <= 0 || cellH <= 0) return;

    // Fit the 4:5 cell inside the canvas while preserving aspect ratio.
    final cellAspect = cellW / cellH;
    double destW = size.width;
    double destH = destW / cellAspect;
    if (destH > size.height) {
      destH = size.height;
      destW = destH * cellAspect;
    }
    final dest = Rect.fromCenter(center: size.center(Offset.zero), width: destW, height: destH);

    final index = frame.value % s.frameCount;
    final col = index % s.columns;
    final row = index ~/ s.columns;
    final src = Rect.fromLTWH(col * cellW, row * cellH, cellW, cellH);

    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..isAntiAlias = true;
    canvas.drawImageRect(s.image, src, dest, paint);
  }

  @override
  bool shouldRepaint(covariant _SpritePainter oldDelegate) => oldDelegate.sheet != sheet;
}

class _StageMessage extends StatelessWidget {
  const _StageMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.loading = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading)
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(strokeWidth: 2.4, color: Vx.lime),
              )
            else
              Icon(icon, color: Colors.white54, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 12.5, height: 1.4),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Vx.lime,
                  side: const BorderSide(color: Color(0x55C6FF4D)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
