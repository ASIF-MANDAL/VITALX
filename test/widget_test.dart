import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vitalx/data/models/enums.dart';
import 'package:vitalx/data/seed/seed_workouts.dart';
import 'package:vitalx/data/services/local_store.dart';
import 'package:vitalx/features/home/home_screen.dart';
import 'package:vitalx/main.dart';
import 'package:vitalx/state/actions.dart';
import 'package:vitalx/state/active_workout_provider.dart';
import 'package:vitalx/state/providers.dart';

import 'support.dart';

/// Opens a Hive-backed store outside the fake-async zone that `testWidgets`
/// runs in — real file I/O never completes inside it.
Future<LocalStore> _openStore(WidgetTester tester) async {
  final store = await tester.runAsync(openTestStore);
  return store!;
}

Future<void> _setPhoneSurface(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(412, 915));
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
    tester.view.resetDevicePixelRatio();
  });
}

/// Lets transitions and entrance animations advance without relying on
/// `pumpAndSettle`, which never settles while ambient background animations run.
Future<void> _advance(WidgetTester tester, [int frames = 6]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

/// Interleaves real event-loop time (for Hive disk writes started inside the
/// fake-async test zone) with frames (to drain the zone's microtasks).
Future<void> _flushPersistence(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await tester.pump();
  }
}

void main() {
  testWidgets('fresh install walks through onboarding into a personalised Home', (tester) async {
    await _setPhoneSurface(tester);
    final store = await _openStore(tester);
    expect(store.readProfile().onboardingComplete, isFalse);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [storeProvider.overrideWithValue(store)],
        child: const VitalxApp(),
      ),
    );
    await _advance(tester);

    // Step 1 · identity.
    expect(find.text('What should we call you?'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Asif');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Continue'));
    await _advance(tester);

    // Step 2 · goals (at least one required).
    expect(find.text('What are you training for?'), findsOneWidget);
    await tester.tap(find.text('Build muscle'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Continue'));
    await _advance(tester);

    // Step 3 · experience.
    expect(find.text('Where are you right now?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await _advance(tester);

    // Step 4 · preferred styles.
    expect(find.text('What do you enjoy doing?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await _advance(tester);

    // Step 5 · equipment (sensible defaults preselected).
    expect(find.text('What can you train with?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await _advance(tester);

    // Step 6 · schedule & plan build.
    expect(find.text('How many days a week?'), findsOneWidget);
    await tester.tap(find.text('Build My Plan'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 2700));
    await _advance(tester, 8);

    // Landed on Home inside the tab shell.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Workouts'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.textContaining('Asif'), findsWidgets);

    final profile = store.readProfile();
    expect(profile.onboardingComplete, isTrue);
    expect(profile.name, 'Asif');
    expect(profile.goals, [FitnessGoal.buildMuscle]);
    expect(profile.equipment, isNotEmpty);

    // Let Hive finish flushing the seeded writes (real disk I/O), then verify
    // demo history was persisted and flagged as sample data.
    await _flushPersistence(tester);
    expect(store.readSessions().length, greaterThanOrEqualTo(6));
    expect(store.readSessions().every((s) => s.xpEarned > 0 && s.caloriesEstimate > 0), isTrue);
    expect(store.readSessions().every((s) => s.isSample), isTrue);
    expect(store.readSaved().sampleSeeded, isTrue);
    expect(store.readSaved().prs, isNotEmpty);
    expect(store.readBodyEntries(), isNotEmpty);
  });

  testWidgets('tabs navigate between Home, Workouts, Progress and Profile', (tester) async {
    await _setPhoneSurface(tester);
    final store = await _openStore(tester);
    final profile = store.readProfile().copyWith(onboardingComplete: true, name: 'Asif');
    await tester.runAsync(() => store.writeProfile(profile));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [storeProvider.overrideWithValue(store)],
        child: const VitalxApp(),
      ),
    );
    await _advance(tester);

    // Home is the initial location.
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.fitness_center_outlined));
    await _advance(tester);
    expect(find.text('Workout Library'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await _advance(tester, 8);
    expect(find.text('YOUR EVOLUTION'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await _advance(tester);
    expect(find.text('YOUR CORNER'), findsOneWidget);
    expect(find.text('Training history'), findsOneWidget);

    // Back to Home.
    await tester.tap(find.byIcon(Icons.home_outlined));
    await _advance(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('light theme preference is applied from the stored profile', (tester) async {
    await _setPhoneSurface(tester);
    final store = await _openStore(tester);
    await tester.runAsync(
      () => store.writeProfile(
        store.readProfile().copyWith(onboardingComplete: true, name: 'Asif', theme: ThemePref.light),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [storeProvider.overrideWithValue(store)],
        child: const VitalxApp(),
      ),
    );
    await _advance(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('completing a workout persists history, XP, achievements and unlocks', (tester) async {
    final store = await _openStore(tester);
    final container = ProviderContainer(overrides: [storeProvider.overrideWithValue(store)]);
    addTearDown(container.dispose);

    // Run inside a real Consumer so we can exercise the same code paths the UI uses.
    SessionCompletion? completion;
    late WidgetRef capturedRef;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                return Center(
                  child: ElevatedButton(
                    onPressed: () {
                      final workout = seedWorkouts.first;
                      final notifier = ref.read(activeWorkoutProvider.notifier);
                      notifier.start(workout);
                      var guard = 0;
                      while (!ref.read(activeWorkoutProvider)!.completed && guard < 500) {
                        notifier.completeSet();
                        notifier.skipRest();
                        guard++;
                      }
                      final result = notifier.finish()!;
                      completion = commitSession(ref, result);
                    },
                    child: const Text('Finish workout'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    final xpBefore = container.read(totalXpProvider);
    final levelBefore = container.read(levelProvider);
    final streakBefore = container.read(statsProvider).currentStreak;
    expect(xpBefore, 0);
    expect(levelBefore.level, 1);
    expect(streakBefore, 0);

    await tester.tap(find.text('Finish workout'));
    await tester.pump();

    final done = completion;
    expect(done, isNotNull);
    final workout = seedWorkouts.first;
    expect(done!.result.setsCompleted, workout.totalSets);
    expect(done.result.finishedAll, isTrue);
    expect(done.result.caloriesEstimate, greaterThan(0));
    expect(done.result.xpEarned, greaterThan(60));
    expect(done.session.isSample, isFalse);
    expect(done.session.workoutId, workout.id);

    // History, XP and level moved forward.
    final sessions = container.read(sessionsProvider);
    expect(sessions, hasLength(1));
    expect(sessions.first.id, done.session.id);
    expect(container.read(totalXpProvider), greaterThan(xpBefore));
    expect(container.read(levelProvider).totalXp, greaterThanOrEqualTo(levelBefore.totalXp));
    final stats = container.read(statsProvider);
    expect(stats.totalWorkouts, 1);
    expect(stats.currentStreak, 1);
    expect(stats.sessionsThisWeek, 1);

    // Achievements unlocked and the level snapshot was captured.
    expect(done.newlyUnlocked, isNotEmpty);
    expect(container.read(savedProvider).unlockedAchievements.keys, containsAll(done.newlyUnlocked.map((a) => a.id)));
    expect(done.levelAfter.totalXp, container.read(totalXpProvider));

    // Persisted through Hive, not just held in memory.
    expect(store.readSessions(), hasLength(1));
    expect(store.readSessions().first.title, done.session.title);
    expect(store.readSaved().unlockedAchievements, isNotEmpty);

    // Partial session: finishing early still records what was completed.
    final partial = container.read(activeWorkoutProvider.notifier);
    partial.start(workout);
    partial.completeSet(); // one set, then bail out
    final partialResult = partial.finish()!;
    expect(partialResult.setsCompleted, 1);
    expect(partialResult.finishedAll, isFalse);
    expect(partialResult.caloriesEstimate, greaterThan(0));
    expect(partialResult.caloriesEstimate, lessThan(done.result.caloriesEstimate + 1));

    final second = commitSession(capturedRef, partialResult);
    expect(container.read(sessionsProvider), hasLength(2));
    expect(second.session.setsCompleted, 1);
    expect(store.readSessions(), hasLength(2));
  });
}
