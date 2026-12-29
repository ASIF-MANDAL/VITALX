import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/gamification.dart';
import '../core/utils/stats.dart';
import '../data/demo/demo_prefs.dart';
import '../data/demo/exercise_demo.dart';
import '../data/models/achievement.dart';
import '../data/models/body_entry.dart';
import '../data/models/enums.dart';
import '../data/models/saved_state.dart';
import '../data/models/user_profile.dart';
import '../data/models/workout.dart';
import '../data/models/workout_session.dart';
import '../data/seed/seed_gamification.dart' show dayKey;
import '../data/seed/seed_workouts.dart';
import '../data/services/local_store.dart';

/// Overridden in `main()` with the opened Hive-backed store.
final storeProvider = Provider<LocalStore>((ref) {
  throw UnimplementedError('storeProvider must be overridden with a LocalStore');
});

// ───────────────────────────── Profile ─────────────────────────────

final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(ProfileNotifier.new);

class ProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() => ref.read(storeProvider).readProfile();

  void _write(UserProfile next) {
    state = next;
    ref.read(storeProvider).writeProfile(next);
  }

  void complete(UserProfile profile) => _write(profile.copyWith(onboardingComplete: true));

  void update(UserProfile profile) => _write(profile);

  void setWeight(double weightKg) {
    if (weightKg <= 0) return;
    _write(state.copyWith(weightKg: weightKg));
  }

  void setTheme(ThemePref theme) => _write(state.copyWith(theme: theme));

  void setUnits(UnitSystem units) => _write(state.copyWith(units: units));

  void setNotification(String key, bool value) {
    final next = Map<String, bool>.from(state.notifications);
    next[key] = value;
    _write(state.copyWith(notifications: next));
  }

  void setReminderTime(String hhmm) => _write(state.copyWith(reminderTime: hhmm));

  void setPrivacy({bool? privateProfile, bool? shareStats, bool? analytics}) {
    _write(
      state.copyWith(
        privateProfile: privateProfile,
        shareStats: shareStats,
        analytics: analytics,
      ),
    );
  }

  void reset() {
    final fresh = UserProfile.initial();
    _write(fresh);
  }
}

// ───────────────────────────── Sessions ─────────────────────────────

final sessionsProvider = NotifierProvider<SessionsNotifier, List<WorkoutSession>>(SessionsNotifier.new);

class SessionsNotifier extends Notifier<List<WorkoutSession>> {
  @override
  List<WorkoutSession> build() => ref.read(storeProvider).readSessions();

  void add(WorkoutSession session) {
    final next = [...state, session]..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    state = next;
    ref.read(storeProvider).writeSession(session);
  }

  void replaceAll(List<WorkoutSession> sessions) {
    final next = [...sessions]..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    state = next;
    ref.read(storeProvider).replaceSessions(next);
  }

  void remove(String id) {
    state = state.where((s) => s.id != id).toList();
    ref.read(storeProvider).deleteSession(id);
  }

  void clearSamples() {
    final remaining = state.where((s) => !s.isSample).toList();
    state = remaining;
    ref.read(storeProvider).replaceSessions(remaining);
  }
}

// ───────────────────────────── Saved state ─────────────────────────────

final savedProvider = NotifierProvider<SavedNotifier, SavedState>(SavedNotifier.new);

class SavedNotifier extends Notifier<SavedState> {
  @override
  SavedState build() => ref.read(storeProvider).readSaved();

  void _write(SavedState next) {
    state = next;
    ref.read(storeProvider).writeSaved(next);
  }

  void toggleSavedWorkout(String workoutId) {
    final next = Set<String>.from(state.savedWorkoutIds);
    if (!next.add(workoutId)) next.remove(workoutId);
    _write(state.copyWith(savedWorkoutIds: next));
  }

  void toggleFavoriteExercise(String exerciseId) {
    final next = Set<String>.from(state.favoriteExerciseIds);
    if (!next.add(exerciseId)) next.remove(exerciseId);
    _write(state.copyWith(favoriteExerciseIds: next));
  }

  // ── Guided demonstration preferences ──

  void _writeDemoPrefs(DemoPrefs prefs) => _write(state.copyWith(demoPrefs: prefs));

  void setVoiceEnabled(bool enabled) =>
      _writeDemoPrefs(state.demoPrefs.copyWith(voiceEnabled: enabled));

  void setVoicePace(VoicePace pace) =>
      _writeDemoPrefs(state.demoPrefs.copyWith(voicePace: pace));

  void setVoiceInWorkout(bool enabled) =>
      _writeDemoPrefs(state.demoPrefs.copyWith(voiceInWorkout: enabled));

  void setAnimationSpeed(double speed) =>
      _writeDemoPrefs(state.demoPrefs.copyWith(animationSpeed: speed));

  void setDemoCamera(String demoId, String cameraName) {
    final cameras = Map<String, String>.from(state.demoPrefs.cameras);
    cameras[demoId] = cameraName;
    _writeDemoPrefs(state.demoPrefs.copyWith(cameras: cameras));
  }

  void setDemoSetup(String demoId, DemoSetup setup) {
    final setups = Map<String, DemoSetup>.from(state.demoPrefs.setups);
    setups[demoId] = setup.clamped();
    _writeDemoPrefs(state.demoPrefs.copyWith(setups: setups));
  }

  void resetDemoSetup(String demoId) {
    if (!state.demoPrefs.setups.containsKey(demoId)) return;
    final setups = Map<String, DemoSetup>.from(state.demoPrefs.setups)..remove(demoId);
    _writeDemoPrefs(state.demoPrefs.copyWith(setups: setups));
  }

  void addCustomWorkout(Workout workout) {
    _write(state.copyWith(customWorkouts: [...state.customWorkouts, workout]));
  }

  void deleteCustomWorkout(String id) {
    _write(
      state.copyWith(
        customWorkouts: state.customWorkouts.where((w) => w.id != id).toList(),
        savedWorkoutIds: state.savedWorkoutIds.where((sid) => sid != id).toSet(),
      ),
    );
  }

  void toggleRestDay(DateTime day) {
    final key = dayKey(day);
    final next = Set<String>.from(state.restDays);
    if (!next.add(key)) next.remove(key);
    _write(state.copyWith(restDays: next));
  }

  void addSteps(DateTime day, int delta) {
    final key = dayKey(day);
    final next = Map<String, int>.from(state.stepsLog);
    final value = ((next[key] ?? 0) + delta).clamp(0, 100000);
    next[key] = value;
    _write(state.copyWith(stepsLog: next));
  }

  void setSteps(DateTime day, int steps) {
    final key = dayKey(day);
    final next = Map<String, int>.from(state.stepsLog);
    next[key] = steps.clamp(0, 100000);
    _write(state.copyWith(stepsLog: next));
  }

  /// Seeds demo history and baseline records after onboarding.
  void applySampleSeed({
    required Set<String> restDays,
    required Map<String, int> stepsLog,
    required List<PersonalRecord> prs,
    required int welcomeXp,
  }) {
    _write(
      state.copyWith(
        restDays: {...state.restDays, ...restDays},
        stepsLog: {...state.stepsLog, ...stepsLog},
        prs: state.prs.isEmpty ? prs : state.prs,
        bonusXp: state.bonusXp + welcomeXp,
        sampleSeeded: true,
      ),
    );
  }

  /// Records newly unlocked achievements and grants their XP reward.
  void recordUnlocks(Map<String, DateTime> unlocked, int bonusXp) {
    if (unlocked.isEmpty) return;
    final merged = Map<String, DateTime>.from(state.unlockedAchievements)..addAll(unlocked);
    _write(state.copyWith(unlockedAchievements: merged, bonusXp: state.bonusXp + bonusXp));
  }

  void claimChallenge(WeeklyChallengeStatus status) {
    if (!status.complete || status.claimed) return;
    final next = Set<String>.from(state.claimedChallenges)..add(status.claimKey);
    _write(state.copyWith(claimedChallenges: next, bonusXp: state.bonusXp + status.def.xp));
  }

  /// Adds a new PR entry (or appends to an existing record's history).
  void upsertPr({required String exercise, required double value, required String unit}) {
    final existingIndex = state.prs.indexWhere((p) => p.exercise.toLowerCase() == exercise.toLowerCase());
    final now = DateTime.now();
    final prs = List<PersonalRecord>.from(state.prs);
    if (existingIndex >= 0) {
      final existing = prs[existingIndex];
      final history = List<PrPoint>.from(existing.history);
      if (history.isNotEmpty && history.last.date.year == now.year && history.last.date.month == now.month && history.last.date.day == now.day) {
        history[history.length - 1] = PrPoint(date: now, value: value);
      } else {
        history.add(PrPoint(date: now, value: value));
      }
      prs[existingIndex] = existing.copyWith(history: history);
    } else {
      prs.add(
        PersonalRecord(
          id: 'pr-${now.microsecondsSinceEpoch}',
          exercise: exercise,
          unit: unit,
          history: [PrPoint(date: now, value: value)],
        ),
      );
    }
    _write(state.copyWith(prs: prs));
  }

  void deletePr(String id) {
    _write(state.copyWith(prs: state.prs.where((p) => p.id != id).toList()));
  }

  /// Removes all demo records while keeping everything the user created.
  void clearSampleData() {
    final cleanedSteps = <String, int>{};
    state.stepsLog.forEach((key, value) {
      // Demo step logs were seeded for the seven days before the sample was
      // generated; simply keep today's log so the dashboard still has data.
      if (key == dayKey(DateTime.now())) cleanedSteps[key] = value;
    });
    final cleanedSaved = state.copyWith(
      restDays: const {},
      stepsLog: cleanedSteps,
      sampleSeeded: false,
    );
    _write(cleanedSaved);
    ref.read(sessionsProvider.notifier).clearSamples();
    ref.read(bodyProvider.notifier).removeSamples();
  }

  void reset() {
    _write(SavedState.initial());
  }
}

/// Persisted demonstration + coach-voice preferences.
final demoPrefsProvider = Provider<DemoPrefs>((ref) {
  return ref.watch(savedProvider.select((s) => s.demoPrefs));
});

// ───────────────────────────── Body entries ─────────────────────────────

final bodyProvider = NotifierProvider<BodyNotifier, List<BodyEntry>>(BodyNotifier.new);

class BodyNotifier extends Notifier<List<BodyEntry>> {
  @override
  List<BodyEntry> build() => ref.read(storeProvider).readBodyEntries();

  void add(BodyEntry entry) {
    final next = [entry, ...state.where((e) => e.id != entry.id)]
      ..sort((a, b) => b.date.compareTo(a.date));
    state = next;
    ref.read(storeProvider).writeBodyEntry(entry);
  }

  void remove(String id) {
    state = state.where((e) => e.id != id).toList();
    ref.read(storeProvider).deleteBodyEntry(id);
  }

  void replaceAll(List<BodyEntry> entries) {
    final next = [...entries]..sort((a, b) => b.date.compareTo(a.date));
    state = next;
    ref.read(storeProvider).replaceBodyEntries(next);
  }

  void removeSamples() {
    final remaining = state.where((e) => !e.isSample).toList();
    state = remaining;
    ref.read(storeProvider).replaceBodyEntries(remaining);
  }
}

// ───────────────────────────── Library & filtering ─────────────────────────────

final libraryProvider = Provider<List<Workout>>((ref) {
  final custom = ref.watch(savedProvider.select((s) => s.customWorkouts));
  return [...custom, ...seedWorkouts];
});

final workoutByIdProvider = Provider.family<Workout?, String>((ref, id) {
  final library = ref.watch(libraryProvider);
  for (final w in library) {
    if (w.id == id) return w;
  }
  return null;
});

class WorkoutFilter {
  const WorkoutFilter({
    this.query = '',
    this.category,
    this.level,
    this.duration = DurationBucket.any,
    this.muscle,
  });

  final String query;
  final WorkoutCategory? category;
  final ExperienceLevel? level;
  final DurationBucket duration;
  final MuscleGroup? muscle;

  int get activeFilterCount =>
      (category != null ? 1 : 0) +
      (level != null ? 1 : 0) +
      (duration != DurationBucket.any ? 1 : 0) +
      (muscle != null ? 1 : 0);

  bool get hasAny => query.trim().isNotEmpty || activeFilterCount > 0;

  WorkoutFilter copyWith({
    String? query,
    WorkoutCategory? category,
    ExperienceLevel? level,
    DurationBucket? duration,
    MuscleGroup? muscle,
    bool clearCategory = false,
    bool clearLevel = false,
    bool clearMuscle = false,
  }) {
    return WorkoutFilter(
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      level: clearLevel ? null : (level ?? this.level),
      duration: duration ?? this.duration,
      muscle: clearMuscle ? null : (muscle ?? this.muscle),
    );
  }
}

final workoutFilterProvider =
    NotifierProvider<WorkoutFilterNotifier, WorkoutFilter>(WorkoutFilterNotifier.new);

class WorkoutFilterNotifier extends Notifier<WorkoutFilter> {
  @override
  WorkoutFilter build() => const WorkoutFilter();

  void setQuery(String query) => state = state.copyWith(query: query);

  void setCategory(WorkoutCategory? category) =>
      state = category == null ? state.copyWith(clearCategory: true) : state.copyWith(category: category);

  void setLevel(ExperienceLevel? level) =>
      state = level == null ? state.copyWith(clearLevel: true) : state.copyWith(level: level);

  void setDuration(DurationBucket duration) => state = state.copyWith(duration: duration);

  void setMuscle(MuscleGroup? muscle) =>
      state = muscle == null ? state.copyWith(clearMuscle: true) : state.copyWith(muscle: muscle);

  void clear() => state = const WorkoutFilter();
}

bool _matchesQuery(Workout w, String rawQuery) {
  final q = rawQuery.trim().toLowerCase();
  if (q.isEmpty) return true;
  final haystack = <String>[
    w.title,
    w.tagline,
    w.category.label,
    w.level.label,
    w.tag,
    ...w.muscles.map((m) => m.label),
    ...w.equipment.map((e) => e.label),
  ].join(' ').toLowerCase();
  return q.split(RegExp(r'\s+')).every(haystack.contains);
}

final filteredWorkoutsProvider = Provider<List<Workout>>((ref) {
  final library = ref.watch(libraryProvider);
  final filter = ref.watch(workoutFilterProvider);
  final result = library.where((w) {
    if (!_matchesQuery(w, filter.query)) return false;
    if (filter.category != null && w.category != filter.category) return false;
    if (filter.level != null && w.level != filter.level) return false;
    if (!filter.duration.matches(w.durationMinutes)) return false;
    if (filter.muscle != null && !w.muscles.contains(filter.muscle)) return false;
    return true;
  }).toList();
  // Featured programs surface first, custom workouts appear right after.
  result.sort((a, b) {
    if (a.isCustom != b.isCustom) return a.isCustom ? -1 : 1;
    if (a.isFeatured != b.isFeatured) return a.isFeatured ? -1 : 1;
    return 0;
  });
  return result;
});

// ───────────────────────────── Derived analytics ─────────────────────────────

final statsProvider = Provider<FitnessStats>((ref) {
  final sessions = ref.watch(sessionsProvider);
  final saved = ref.watch(savedProvider);
  final profile = ref.watch(profileProvider);
  return computeStats(sessions: sessions, saved: saved, profile: profile);
});

final recommendationsProvider = Provider<List<Workout>>((ref) {
  final profile = ref.watch(profileProvider);
  final library = ref.watch(libraryProvider);
  return recommendWorkouts(profile: profile, library: library, limit: 10);
});

final todayWorkoutProvider = Provider<Workout>((ref) {
  final recs = ref.watch(recommendationsProvider);
  return recs.isNotEmpty ? recs.first : seedWorkouts.first;
});

final totalXpProvider = Provider<int>((ref) {
  return totalXpFor(
    sessions: ref.watch(sessionsProvider),
    saved: ref.watch(savedProvider),
  );
});

final levelProvider = Provider<LevelInfo>((ref) => levelFromXp(ref.watch(totalXpProvider)));

final metricContextProvider = Provider<MetricContext>((ref) {
  return MetricContext(
    stats: ref.watch(statsProvider),
    saved: ref.watch(savedProvider),
    profile: ref.watch(profileProvider),
    sessions: ref.watch(sessionsProvider),
    totalXp: ref.watch(totalXpProvider),
    bodyEntryCount: ref.watch(bodyProvider).length,
  );
});

final achievementStatusesProvider = Provider<List<AchievementStatus>>((ref) {
  return evaluateAchievements(ref.watch(metricContextProvider));
});

final unlockedAchievementsProvider = Provider<List<AchievementStatus>>((ref) {
  return ref.watch(achievementStatusesProvider).where((a) => a.unlocked).toList()
    ..sort((a, b) => (b.unlockedAt ?? DateTime(2000)).compareTo(a.unlockedAt ?? DateTime(2000)));
});

final challengeStatusesProvider = Provider<List<WeeklyChallengeStatus>>((ref) {
  return evaluateChallenges(ref.watch(metricContextProvider));
});
