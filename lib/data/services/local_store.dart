import 'package:hive_flutter/hive_flutter.dart';

import '../models/body_entry.dart';
import '../models/monetization_state.dart';
import '../models/saved_state.dart';
import '../models/user_profile.dart';
import '../models/workout_session.dart';

/// Thin persistence layer on top of Hive. All values are stored as plain JSON
/// maps so the schema is easy to evolve and can be synced to a backend later.
class LocalStore {
  LocalStore({
    required this._profileBox,
    required this._sessionsBox,
    required this._savedBox,
    required this._bodyBox,
    required this._monetizationBox,
  });

  static const _profileKey = 'profile';
  static const _savedKey = 'state';
  static const _monetizationKey = 'state';

  final Box<dynamic> _profileBox;
  final Box<dynamic> _sessionsBox;
  final Box<dynamic> _savedBox;
  final Box<dynamic> _bodyBox;
  final Box<dynamic> _monetizationBox;

  static Future<LocalStore> open() async {
    await Hive.initFlutter();
    final profileBox = await Hive.openBox<dynamic>('vitalx_profile');
    final sessionsBox = await Hive.openBox<dynamic>('vitalx_sessions');
    final savedBox = await Hive.openBox<dynamic>('vitalx_saved');
    final bodyBox = await Hive.openBox<dynamic>('vitalx_body');
    final monetizationBox = await Hive.openBox<dynamic>('vitalx_monetization');
    return LocalStore(
      profileBox: profileBox,
      sessionsBox: sessionsBox,
      savedBox: savedBox,
      bodyBox: bodyBox,
      monetizationBox: monetizationBox,
    );
  }

  static Map<String, dynamic>? _asMap(dynamic raw) {
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    return null;
  }

  // ───────────── Profile ─────────────
  UserProfile readProfile() {
    final map = _asMap(_profileBox.get(_profileKey));
    if (map == null) return UserProfile.initial();
    try {
      return UserProfile.fromJson(map);
    } catch (_) {
      return UserProfile.initial();
    }
  }

  Future<void> writeProfile(UserProfile profile) => _profileBox.put(_profileKey, profile.toJson());

  // ───────────── Sessions ─────────────
  List<WorkoutSession> readSessions() {
    final out = <WorkoutSession>[];
    for (final key in _sessionsBox.keys) {
      final map = _asMap(_sessionsBox.get(key));
      if (map == null) continue;
      try {
        out.add(WorkoutSession.fromJson(map));
      } catch (_) {
        // Ignore corrupt records rather than crashing the app.
      }
    }
    out.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return out;
  }

  Future<void> writeSession(WorkoutSession session) =>
      _sessionsBox.put(session.id, session.toJson());

  Future<void> deleteSession(String id) => _sessionsBox.delete(id);

  Future<void> replaceSessions(List<WorkoutSession> sessions) async {
    await _sessionsBox.clear();
    for (final s in sessions) {
      await _sessionsBox.put(s.id, s.toJson());
    }
  }

  // ───────────── Saved state ─────────────
  SavedState readSaved() {
    final map = _asMap(_savedBox.get(_savedKey));
    if (map == null) return SavedState.initial();
    try {
      return SavedState.fromJson(map);
    } catch (_) {
      return SavedState.initial();
    }
  }

  Future<void> writeSaved(SavedState state) => _savedBox.put(_savedKey, state.toJson());

  // ───────────── Body entries ─────────────
  List<BodyEntry> readBodyEntries() {
    final out = <BodyEntry>[];
    for (final key in _bodyBox.keys) {
      final map = _asMap(_bodyBox.get(key));
      if (map == null) continue;
      try {
        out.add(BodyEntry.fromJson(map));
      } catch (_) {
        // ignore
      }
    }
    out.sort((a, b) => b.date.compareTo(a.date));
    return out;
  }

  Future<void> writeBodyEntry(BodyEntry entry) => _bodyBox.put(entry.id, entry.toJson());

  Future<void> deleteBodyEntry(String id) => _bodyBox.delete(id);

  Future<void> replaceBodyEntries(List<BodyEntry> entries) async {
    await _bodyBox.clear();
    for (final e in entries) {
      await _bodyBox.put(e.id, e.toJson());
    }
  }

  // ───────────── Monetisation ─────────────
  MonetizationState readMonetization() {
    final map = _asMap(_monetizationBox.get(_monetizationKey));
    if (map == null) return MonetizationState.initial();
    try {
      return MonetizationState.fromJson(map);
    } catch (_) {
      return MonetizationState.initial();
    }
  }

  Future<void> writeMonetization(MonetizationState state) =>
      _monetizationBox.put(_monetizationKey, state.toJson());

  /// Wipes training data and profile answers. Deliberately keeps the
  /// monetisation box so a paid "Remove ads" entitlement (and the daily
  /// interstitial cap) survive a reset.
  Future<void> clearAll() async {
    await _profileBox.clear();
    await _sessionsBox.clear();
    await _savedBox.clear();
    await _bodyBox.clear();
  }
}
