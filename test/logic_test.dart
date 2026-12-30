import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vitalx/data/models/body_entry.dart';
import 'package:vitalx/data/services/local_store.dart';
import 'package:vitalx/core/utils/formatters.dart';
import 'package:vitalx/core/utils/gamification.dart';
import 'package:vitalx/core/utils/stats.dart';
import 'package:vitalx/data/models/enums.dart';
import 'package:vitalx/data/models/saved_state.dart';
import 'package:vitalx/data/models/user_profile.dart';
import 'package:vitalx/data/models/workout.dart';
import 'package:vitalx/data/models/workout_session.dart';
import 'package:vitalx/data/seed/seed_gamification.dart' show dayKey;
import 'package:vitalx/data/seed/seed_workouts.dart';
import 'package:vitalx/state/providers.dart';

import 'support.dart';

WorkoutSession _session({
  required String id,
  required DateTime at,
  int seconds = 1800,
  int kcal = 240,
  int xp = 80,
  WorkoutCategory category = WorkoutCategory.strength,
  bool isSample = false,
}) {
  return WorkoutSession(
    id: id,
    workoutId: 'w-$id',
    title: 'Session $id',
    category: category,
    cover: 'assets/images/img_pullup_back.jpg',
    completedAt: at,
    durationSeconds: seconds,
    caloriesEstimate: kcal,
    exercisesCompleted: 4,
    exercisesTotal: 4,
    setsCompleted: 12,
    setsTotal: 12,
    xpEarned: xp,
    isSample: isSample,
  );
}

void main() {
  group('formatters', () {
    test('weight and length conversions round-trip', () {
      expect(weightInUnit(100, UnitSystem.metric), 100);
      expect(weightInUnit(100, UnitSystem.imperial), closeTo(220.46, 0.01));
      expect(weightFromUnit(weightInUnit(82.5, UnitSystem.imperial), UnitSystem.imperial), closeTo(82.5, 0.0001));
      expect(lengthInUnit(175, UnitSystem.metric), 175);
      expect(lengthFromUnit(lengthInUnit(180, UnitSystem.imperial), UnitSystem.imperial), closeTo(180, 0.0001));
      expect(weightUnitLabel(UnitSystem.imperial), 'lb');
      expect(lengthUnitLabel(UnitSystem.imperial), 'in');
    });

    test('clock, duration and reminder formatting', () {
      expect(formatClock(0), '00:00');
      expect(formatClock(65), '01:05');
      expect(formatClock(3725), '1:02:05');
      expect(formatMinutes(45), '45m');
      expect(formatMinutes(130), '2h 10m');
      expect(formatMinutes(120), '2h');
      expect(formatSecondsAsDuration(1800), '30m');
      expect(formatSecondsAsDuration(5400), '1h 30m');
      expect(formatSecondsAsDuration(20), '20s');
      expect(formatReminderTime('18:05'), '6:05 PM');
      expect(formatReminderTime('00:00'), '12:00 AM');
      expect(minutesOfDay('18:30'), 1110);
      expect(pluralize(0, 'session'), 'sessions');
      expect(pluralize(1, 'session'), 'session');
      expect(pluralize(3, 'session'), 'sessions');
      expect(pluralize(2, 'entry', 'entries'), 'entries');
    });
  });

  group('gamification levels', () {
    test('XP thresholds increase monotonically and level 1 starts at zero', () {
      final l1 = levelFromXp(0);
      expect(l1.level, 1);
      expect(l1.title, 'Rookie');
      expect(l1.xpIntoLevel, 0);
      expect(l1.xpForLevel, xpThresholdForLevel(2));
      expect(l1.progress, 0);
      expect(l1.xpToNext, l1.xpForLevel);

      var previous = 0;
      for (var level = 2; level <= 12; level++) {
        final threshold = xpThresholdForLevel(level);
        expect(threshold, greaterThan(previous));
        previous = threshold;
        final info = levelFromXp(threshold);
        expect(info.level, level);
        expect(info.xpIntoLevel, 0);
        expect(info.progress, 0);

        final justBefore = levelFromXp(threshold - 1);
        expect(justBefore.level, level - 1);
        expect(justBefore.xpToNext, 1);
      }
    });

    test('negative XP is clamped safely', () {
      final info = levelFromXp(-250);
      expect(info.level, 1);
      expect(info.totalXp, 0);
    });

    test('week key follows the Monday-based week start', () {
      // Wednesday 18 Mar 2026 and Sunday 22 Mar 2026 share a week key.
      final wed = DateTime(2026, 3, 18);
      final sun = DateTime(2026, 3, 22);
      final mon = DateTime(2026, 3, 23);
      expect(weekKeyFor(wed), weekKeyFor(sun));
      expect(weekKeyFor(wed), dayKey(DateTime(2026, 3, 16)));
      expect(weekKeyFor(mon), isNot(weekKeyFor(sun)));
    });
  });

  group('stats', () {
    test('computeStats aggregates totals, week window and streaks', () {
      final ref = DateTime(2026, 3, 18, 10); // Wednesday
      final profile = UserProfile.initial();
      final saved = SavedState.initial().copyWith(
        restDays: {
          dayKey(DateTime(2026, 3, 15)), // Sunday -> bridges the streak
          dayKey(DateTime(2026, 3, 18)),
        },
        stepsLog: {dayKey(ref): 6420},
      );
      final sessions = [
        _session(id: 'a', at: DateTime(2026, 3, 13, 7)),
        _session(id: 'b', at: DateTime(2026, 3, 16, 8), seconds: 2400, kcal: 300),
        _session(id: 'c', at: DateTime(2026, 3, 17, 9), seconds: 1200, kcal: 150, category: WorkoutCategory.cardio),
        _session(id: 'd', at: DateTime(2026, 3, 18, 6), seconds: 1800, kcal: 220),
      ];
      final stats = computeStats(sessions: sessions, saved: saved, profile: profile, reference: ref);

      expect(stats.totalWorkouts, 4);
      expect(stats.totalSeconds, 1800 + 2400 + 1200 + 1800);
      expect(stats.totalMinutes, 120);
      expect(stats.totalCalories, 240 + 300 + 150 + 220);
      expect(stats.avgDurationMinutes, closeTo(30, 0.001));
      // Mon 16 -> Wed 18 (week starts Monday), Friday 13 is excluded.
      expect(stats.sessionsThisWeek, 3);
      expect(stats.weeklyStrengthSessions, 2);
      expect(stats.activeDaysThisWeek, 3);
      expect(stats.todaySessions, 1);
      expect(stats.todaySeconds, 1800);
      expect(stats.todayCalories, 220);
      expect(stats.todaySteps, 6420);
      // Streak: Thu 12? no. Fri 13 session, Sat 14 gap -> current run = Sun 15 (rest),
      // Mon 16, Tue 17, Wed 18 => 4 days.
      expect(stats.currentStreak, 4);
      expect(stats.bestStreak, 4);
      expect(stats.categoryCounts[WorkoutCategory.strength], 3);
      expect(stats.categoryCounts[WorkoutCategory.cardio], 1);
      expect(stats.last7.length, 7);
      expect(stats.last30.length, 30);
      expect(stats.last7.last.sessions, 1);
      expect(stats.last7.last.rest, isTrue);
    });

    test('streak survives until the end of today when yesterday was active', () {
      final ref = DateTime(2026, 3, 18, 21);
      final sessions = [
        _session(id: 'a', at: DateTime(2026, 3, 16, 18)),
        _session(id: 'b', at: DateTime(2026, 3, 17, 18)),
      ];
      final stats = computeStats(
        sessions: sessions,
        saved: SavedState.initial(),
        profile: UserProfile.initial(),
        reference: ref,
      );
      expect(stats.todaySessions, 0);
      expect(stats.currentStreak, 2);
    });

    test('empty history produces zeroed stats', () {
      final stats = computeStats(
        sessions: const [],
        saved: SavedState.initial(),
        profile: UserProfile.initial(),
        reference: DateTime(2026, 3, 18),
      );
      expect(stats.totalWorkouts, 0);
      expect(stats.currentStreak, 0);
      expect(stats.avgDurationMinutes, 0);
      expect(stats.last7.every((d) => d.sessions == 0), isTrue);
    });
  });

  group('recommendations', () {
    test('beginner with bodyweight gear gets accessible, goal-aligned sessions', () {
      final profile = UserProfile.initial().copyWith(
        name: 'Sam',
        experience: ExperienceLevel.beginner,
        goals: const [FitnessGoal.flexibility],
        preferredWorkouts: const [WorkoutCategory.yoga],
        equipment: const [Equipment.bodyweight, Equipment.mat],
      );
      final recs = recommendWorkouts(profile: profile, library: seedWorkouts, limit: 5);
      expect(recs.length, 5);
      final top = recs.first;
      expect(
        top.category == WorkoutCategory.yoga || top.category == WorkoutCategory.flexibility,
        isTrue,
        reason: 'Top recommendation should match the selected goal/preference, got ${top.category}',
      );
      expect(top.level, isNot(ExperienceLevel.advanced));
      // Deterministic ordering.
      final again = recommendWorkouts(profile: profile, library: seedWorkouts, limit: 5);
      expect(again.map((w) => w.id).toList(), recs.map((w) => w.id).toList());
    });

    test('missing equipment lowers a workout score versus an owned setup', () {
      Workout requiresGym(Equipment e) => Workout(
            id: 'synthetic',
            title: 'Synthetic',
            tagline: 'test',
            description: 'test',
            category: WorkoutCategory.strength,
            level: ExperienceLevel.beginner,
            durationMinutes: 30,
            estCalories: 250,
            cover: 'assets/images/img_pullup_back.jpg',
            exercises: const [],
            muscles: const [],
            equipment: [e],
            isFeatured: false,
            tag: '',
          );
      final library = [requiresGym(Equipment.barbell), requiresGym(Equipment.dumbbells)];
      final withDumbbells = UserProfile.initial().copyWith(equipment: const [Equipment.dumbbells]);
      final ranked = recommendWorkouts(profile: withDumbbells, library: library, limit: 2);
      expect(ranked.first.equipment, [Equipment.dumbbells]);
    });
  });

  group('workout library filtering', () {
    test('seeded library has rich, valid content', () {
      expect(seedWorkouts.length, greaterThanOrEqualTo(20));
      final ids = seedWorkouts.map((w) => w.id).toSet();
      expect(ids.length, seedWorkouts.length, reason: 'workout ids must be unique');
      for (final w in seedWorkouts) {
        expect(w.exercises, isNotEmpty, reason: '${w.id} should have exercises');
        expect(w.durationMinutes, greaterThan(0));
        expect(w.estCalories, greaterThan(0));
        expect(w.exercises.map((e) => e.exerciseId).toSet().length, w.exercises.length,
            reason: '${w.id} has duplicate exercises');
      }
    });

    test('filters by category, level, duration, muscle and free-text query', () async {
      final store = await openTestStore();
      final container = ProviderContainer(overrides: [storeProvider.overrideWithValue(store)]);
      addTearDown(container.dispose);

      expect(container.read(filteredWorkoutsProvider).length, seedWorkouts.length);

      final notifier = container.read(workoutFilterProvider.notifier);
      notifier.setCategory(WorkoutCategory.yoga);
      final yoga = container.read(filteredWorkoutsProvider);
      expect(yoga, isNotEmpty);
      expect(yoga.every((w) => w.category == WorkoutCategory.yoga), isTrue);
      expect(container.read(workoutFilterProvider).activeFilterCount, 1);

      notifier.setDuration(DurationBucket.short);
      final shortYoga = container.read(filteredWorkoutsProvider);
      expect(shortYoga.every((w) => w.durationMinutes < 20), isTrue);

      notifier.clear();
      notifier.setLevel(ExperienceLevel.advanced);
      final advanced = container.read(filteredWorkoutsProvider);
      expect(advanced, isNotEmpty);
      expect(advanced.every((w) => w.level == ExperienceLevel.advanced), isTrue);

      notifier.clear();
      notifier.setMuscle(MuscleGroup.glutes);
      final glutes = container.read(filteredWorkoutsProvider);
      expect(glutes, isNotEmpty);
      expect(glutes.every((w) => w.muscles.contains(MuscleGroup.glutes)), isTrue);

      notifier.clear();
      notifier.setQuery('kettlebell');
      final kettlebell = container.read(filteredWorkoutsProvider);
      expect(kettlebell, isNotEmpty);
      expect(
        kettlebell.every((w) =>
            w.title.toLowerCase().contains('kettlebell') ||
            w.tagline.toLowerCase().contains('kettlebell') ||
            w.description.toLowerCase().contains('kettlebell') ||
            w.tag.toLowerCase().contains('kettlebell') ||
            w.equipment.any((e) => e.label.toLowerCase().contains('kettlebell'))),
        isTrue,
      );

      notifier.clear();
      expect(container.read(workoutFilterProvider).hasAny, isFalse);
      expect(container.read(filteredWorkoutsProvider).length, seedWorkouts.length);
    });

    test('custom workouts surface first and can be deleted', () async {
      final store = await openTestStore();
      final container = ProviderContainer(overrides: [storeProvider.overrideWithValue(store)]);
      addTearDown(container.dispose);

      final custom = Workout(
        id: 'custom-1',
        title: 'My Lunch Express',
        tagline: 'Quick custom session',
        description: 'Built in the studio',
        category: WorkoutCategory.fullBody,
        level: ExperienceLevel.beginner,
        durationMinutes: 15,
        estCalories: 140,
        cover: 'assets/images/img_dumbbells_floor.jpg',
        exercises: const [],
        muscles: const [MuscleGroup.core],
        equipment: const [Equipment.bodyweight],
        isFeatured: false,
        tag: 'CUSTOM',
        isCustom: true,
      );
      final notifier = container.read(savedProvider.notifier);
      notifier.addCustomWorkout(custom);
      notifier.toggleSavedWorkout(custom.id);

      final filtered = container.read(filteredWorkoutsProvider);
      expect(filtered.first.id, custom.id);
      expect(container.read(workoutByIdProvider(custom.id))?.title, 'My Lunch Express');
      expect(container.read(libraryProvider).length, seedWorkouts.length + 1);

      notifier.deleteCustomWorkout(custom.id);
      expect(container.read(workoutByIdProvider(custom.id)), isNull);
      expect(container.read(savedProvider).savedWorkoutIds, isNot(contains(custom.id)));
    });
  });

  group('local persistence', () {
    test('profile, saved state, sessions and body entries round-trip through Hive', () async {
      final store = await openTestStore();
      expect(store.readProfile().onboardingComplete, isFalse);
      expect(store.readSessions(), isEmpty);

      final profile = UserProfile.initial().copyWith(
        onboardingComplete: true,
        name: 'Asif',
        units: UnitSystem.imperial,
        theme: ThemePref.light,
        goals: const [FitnessGoal.buildMuscle, FitnessGoal.gainStrength],
      );
      await store.writeProfile(profile);

      final session = _session(id: 's1', at: DateTime(2026, 3, 18, 7, 30));
      await store.writeSession(session);
      final saved = SavedState.initial().copyWith(
        savedWorkoutIds: {'w1'},
        favoriteExerciseIds: {'ex1'},
        restDays: {'2026-03-17'},
        stepsLog: {'2026-03-18': 5123},
        sampleSeeded: true,
      );
      await store.writeSaved(saved);
      final entry = BodyEntry(
        id: 'body-1',
        date: DateTime(2026, 3, 18, 8),
        weightKg: 81.2,
        waistCm: 84,
        isSample: false,
      );
      await store.writeBodyEntry(entry);

      // Simulate a cold start by reading everything back.
      final reloadedProfile = store.readProfile();
      expect(reloadedProfile.onboardingComplete, isTrue);
      expect(reloadedProfile.name, 'Asif');
      expect(reloadedProfile.units, UnitSystem.imperial);
      expect(reloadedProfile.theme, ThemePref.light);
      expect(reloadedProfile.goals, [FitnessGoal.buildMuscle, FitnessGoal.gainStrength]);

      final sessions = store.readSessions();
      expect(sessions, hasLength(1));
      expect(sessions.first.title, 'Session s1');
      expect(sessions.first.completedAt, DateTime(2026, 3, 18, 7, 30));
      expect(sessions.first.isSample, isFalse);

      final reloadedSaved = store.readSaved();
      expect(reloadedSaved.savedWorkoutIds, {'w1'});
      expect(reloadedSaved.favoriteExerciseIds, {'ex1'});
      expect(reloadedSaved.restDays, {'2026-03-17'});
      expect(reloadedSaved.stepsLog['2026-03-18'], 5123);
      expect(reloadedSaved.sampleSeeded, isTrue);

      final entries = store.readBodyEntries();
      expect(entries, hasLength(1));
      expect(entries.first.weightKg, closeTo(81.2, 0.0001));
      expect(entries.first.waistCm, 84);

      // Deleting and clearing work as expected.
      await store.deleteSession('s1');
      expect(store.readSessions(), isEmpty);
      await store.clearAll();
      expect(store.readProfile().onboardingComplete, isFalse);
      expect(store.readSaved().savedWorkoutIds, isEmpty);
      expect(store.readBodyEntries(), isEmpty);
    });

    test('corrupt records are skipped instead of crashing', () async {
      await initTestHive();
      final profileBox = await Hive.openBox<dynamic>('corrupt_profile');
      final sessionsBox = await Hive.openBox<dynamic>('corrupt_sessions');
      final savedBox = await Hive.openBox<dynamic>('corrupt_saved');
      final bodyBox = await Hive.openBox<dynamic>('corrupt_body');
      final store = LocalStore(
        profileBox: profileBox,
        sessionsBox: sessionsBox,
        savedBox: savedBox,
        bodyBox: bodyBox,
        monetizationBox: await Hive.openBox<dynamic>('corrupt_monetization'),
      );

      await profileBox.put('profile', {'name': 123, 'goals': 'nope'});
      final profile = store.readProfile();
      expect(profile.name, isEmpty);
      expect(profile.onboardingComplete, isFalse);

      await sessionsBox.put('bad', 'garbage');
      await sessionsBox.put('also-bad', {'completedAt': 42, 'id': 'x'});
      await store.writeSession(_session(id: 'good', at: DateTime(2026, 3, 18)));
      final sessions = store.readSessions();
      expect(sessions.map((s) => s.id), ['good']);
    });
  });
}
