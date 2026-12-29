import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Thin, failure-tolerant wrapper around [FlutterTts].
///
/// Voice guidance must never interfere with workout timers or music, so every
/// platform call is guarded: on devices without a TTS engine (or in tests)
/// the service silently degrades to a no-op.
class VoiceService {
  FlutterTts? _tts;
  bool _disposed = false;
  bool _available = true;
  bool _speaking = false;

  /// True once a speak request has been issued and not yet finished.
  bool get isSpeaking => _speaking;

  /// False when the platform has no usable TTS implementation.
  bool get isAvailable => _available;

  Future<FlutterTts?> _ensure() async {
    if (_disposed || !_available) return null;
    final existing = _tts;
    if (existing != null) return existing;
    try {
      final tts = FlutterTts();
      await tts.setLanguage('en-US');
      await tts.setVolume(1.0);
      await tts.setPitch(1.0);
      try {
        await tts.awaitSpeakCompletion(false);
      } catch (_) {}
      try {
        tts.setCompletionHandler(() => _speaking = false);
        tts.setCancelHandler(() => _speaking = false);
        tts.setErrorHandler((dynamic _) => _speaking = false);
      } catch (_) {}
      _tts = tts;
      return tts;
    } on MissingPluginException {
      _available = false;
      return null;
    } catch (_) {
      _available = false;
      return null;
    }
  }

  /// Speaks [text] at [rate] (flutter_tts scale, 0.5 ≈ normal). When
  /// [interrupt] is true any current utterance is stopped first.
  Future<void> speak(String text, {required double rate, bool interrupt = true}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _disposed) return;
    final tts = await _ensure();
    if (tts == null) return;
    try {
      if (interrupt) await tts.stop();
      await tts.setSpeechRate(rate.clamp(0.1, 1.0));
      _speaking = true;
      await tts.speak(trimmed);
    } on MissingPluginException {
      _available = false;
      _speaking = false;
    } catch (_) {
      _speaking = false;
    }
  }

  Future<void> stop() async {
    _speaking = false;
    final tts = _tts;
    if (tts == null) return;
    try {
      await tts.stop();
    } on MissingPluginException {
      _available = false;
    } catch (_) {}
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _speaking = false;
    final tts = _tts;
    _tts = null;
    if (tts == null) return;
    try {
      await tts.stop();
    } catch (_) {}
  }
}

/// App-wide coach voice service. Disposed with the [ProviderScope] container.
final voiceServiceProvider = Provider<VoiceService>((ref) {
  final service = VoiceService();
  ref.onDispose(service.dispose);
  return service;
});
