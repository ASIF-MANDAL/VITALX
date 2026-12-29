import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vitalx/core/theme/app_theme.dart';
import 'package:vitalx/data/demo/demo_prefs.dart';
import 'package:vitalx/data/demo/exercise_demo.dart';
import 'package:vitalx/data/demo/exercise_demos.dart';
import 'package:vitalx/data/guides/exercise_guides.dart';
import 'package:vitalx/data/seed/seed_exercises.dart';
import 'package:vitalx/data/services/local_store.dart';
import 'package:vitalx/features/exercise_demo/exercise_demo_screen.dart';
import 'package:vitalx/features/exercise_demo/widgets/muscle_map_view.dart';
import 'package:vitalx/features/exercise_demo/widgets/trainer_stage.dart';
import 'package:vitalx/features/workouts/active_workout_screen.dart';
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

/// Lets transitions advance without relying on `pumpAndSettle`, which never
/// settles while the looping trainer ticker is running.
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

/// Sprite decoding needs real async work, so sheets are decoded before the
/// widget tree is pumped. Loading the last camera last keeps it in the LRU.
Future<void> _preloadSheets(WidgetTester tester, ExerciseDemo demo, List<DemoCamera> cameras) async {
  await tester.runAsync(() async {
    for (final camera in cameras) {
      await TrainerSprites.load(demo.id, camera);
    }
  });
}

ProviderContainer _containerFor(LocalStore store) =>
    ProviderContainer(overrides: [storeProvider.overrideWithValue(store)]);

/// The scrollable list of the currently visible demo tab.
Finder _tabList() => find.descendant(of: find.byType(TabBarView), matching: find.byType(ListView));

GoRouter _buildRouter(String initialLocation) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: '/', builder: (context, state) => const Scaffold(body: Text('home-stub'))),
      GoRoute(path: '/workouts', builder: (context, state) => const Scaffold(body: Text('workouts-stub'))),
      GoRoute(
        path: '/exercises/:id',
        builder: (context, state) => ExerciseDemoScreen(exerciseId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/workouts/:id/active',
        builder: (context, state) => ActiveWorkoutScreen(workoutId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/workouts/:id/complete',
        builder: (context, state) => const Scaffold(body: Text('complete-stub')),
      ),
      GoRoute(
        path: '/workouts/:id',
        builder: (context, state) => const Scaffold(body: Text('detail-stub')),
      ),
    ],
  );
}

Future<GoRouter> _pumpRouted(WidgetTester tester, ProviderContainer container, String initialLocation) async {
  final router = _buildRouter(initialLocation);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        routerConfig: router,
      ),
    ),
  );
  await _advance(tester, 2);
  return router;
}

/// Unmounts the app, stops any running timers and releases decoded images.
Future<void> _disposeApp(WidgetTester tester, ProviderContainer container, GoRouter router) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 50));
  container.read(activeWorkoutProvider.notifier).cancel();
  container.dispose();
  router.dispose();
  TrainerSprites.clearCache();
}

void main() {
  testWidgets('guided demo animates the trainer and persists camera, speed, voice, favourite and setup choices', (tester) async {
    await _setPhoneSurface(tester);
    final store = await _openStore(tester);
    final demo = demoForExercise('bodyweightSquat')!;
    await _preloadSheets(tester, demo, [DemoCamera.side, demo.defaultCamera]);
    final container = _containerFor(store);
    final router = await _pumpRouted(tester, container, '/exercises/bodyweightSquat');

    // Screen shell.
    expect(find.byType(ExerciseDemoScreen), findsOneWidget);
    expect(find.text('Bodyweight Squat'), findsOneWidget);
    expect(find.text('LOWER BODY'), findsOneWidget);
    expect(find.text('Demonstration'), findsOneWidget);
    expect(find.text('Muscles'), findsOneWidget);
    expect(find.text('How to Perform'), findsOneWidget);
    expect(find.text('Your setup'), findsOneWidget);
    expect(find.byType(TrainerStage), findsOneWidget);
    expect(find.text('Preparing trainer'), findsNothing);
    expect(find.text('Trainer view unavailable'), findsNothing);

    // The sprite animation plays on its own.
    final stage = tester.state<TrainerStageState>(find.byType(TrainerStage));
    expect(stage.currentFrame, greaterThan(0));

    // Pause freezes the trainer; the button flips to play.
    await tester.tap(find.byTooltip('Pause demonstration'));
    await tester.pump();
    expect(find.byTooltip('Play demonstration'), findsOneWidget);
    final frozen = stage.currentFrame;
    await _advance(tester, 2);
    expect(stage.currentFrame, frozen);

    // Replay restarts from frame zero and resumes playback.
    await tester.tap(find.byTooltip('Replay from start'));
    await tester.pump();
    expect(stage.currentFrame, 0);
    expect(find.byTooltip('Pause demonstration'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _advance(tester, 3);
    expect(stage.currentFrame, greaterThan(0));

    // Speed preference.
    await tester.tap(find.text('0.5×'));
    await tester.pump();
    expect(container.read(demoPrefsProvider).animationSpeed, 0.5);
    expect(tester.widget<TrainerStage>(find.byType(TrainerStage)).speed, 0.5);

    // Camera switch uses the cached second sheet without an error state.
    await tester.tap(find.text('Side'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(container.read(demoPrefsProvider).cameras[demo.id], 'side');
    expect(tester.widget<TrainerStage>(find.byType(TrainerStage)).camera, DemoCamera.side);
    expect(find.text('Trainer view unavailable'), findsNothing);
    expect(find.text('Preparing trainer'), findsNothing);
    await _advance(tester, 2);

    // Coach voice toggled from the stage.
    await tester.tap(find.byTooltip('Mute coach voice'));
    await tester.pump();
    expect(find.byTooltip('Enable coach voice'), findsOneWidget);
    expect(container.read(demoPrefsProvider).voiceEnabled, isFalse);

    // Favourite toggle.
    await tester.tap(find.byTooltip('Add to favourites'));
    await tester.pump();
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);
    expect(container.read(savedProvider).favoriteExerciseIds, contains('bodyweightSquat'));
    // Let the confirmation toast dismiss before continuing.
    await _advance(tester, 12);

    // Setup steppers: sets, reps and rest.
    final adds = find.byIcon(Icons.add_rounded);
    expect(adds, findsNWidgets(3));
    await tester.ensureVisible(adds.at(0));
    await tester.tap(adds.at(0));
    await tester.pump();
    await tester.ensureVisible(adds.at(1));
    await tester.tap(adds.at(1));
    await tester.pump();
    await tester.ensureVisible(adds.at(2));
    await tester.tap(adds.at(2));
    await tester.pump();

    final custom = container.read(demoPrefsProvider).setups[demo.id]!;
    expect(custom.sets, 4);
    expect(custom.reps, 16);
    expect(custom.restSeconds, 60);

    // Scroll back to the top of the tab to see the updated pills and reset.
    await tester.drag(_tabList(), const Offset(0, 600));
    await _advance(tester, 4);
    expect(find.text('60s rest'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);

    // Everything above is persisted to the saved-state box.
    await _flushPersistence(tester);
    final persisted = store.readSaved();
    expect(persisted.demoPrefs.setups[demo.id]!.sets, 4);
    expect(persisted.demoPrefs.setups[demo.id]!.reps, 16);
    expect(persisted.demoPrefs.setups[demo.id]!.restSeconds, 60);
    expect(persisted.demoPrefs.animationSpeed, 0.5);
    expect(persisted.demoPrefs.cameras[demo.id], 'side');
    expect(persisted.demoPrefs.voiceEnabled, isFalse);
    expect(persisted.demoPrefs.voicePace, VoicePace.normal);
    expect(persisted.favoriteExerciseIds, contains('bodyweightSquat'));

    // Reset restores the authored prescription and clears the override.
    await tester.ensureVisible(find.text('Reset'));
    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(container.read(demoPrefsProvider).setups.containsKey(demo.id), isFalse);
    expect(container.read(demoPrefsProvider).setupFor(demo), demo.setup);
    await tester.drag(_tabList(), const Offset(0, 400));
    await _advance(tester, 4);
    expect(find.text('60s rest'), findsNothing);
    expect(find.text('45s rest'), findsOneWidget);
    await _flushPersistence(tester);
    expect(store.readSaved().demoPrefs.setups.containsKey(demo.id), isFalse);

    await _disposeApp(tester, container, router);
  });

  testWidgets('muscle map switches front and rear views, highlights tiers and inspects tapped muscles', (tester) async {
    await _setPhoneSurface(tester);
    final store = await _openStore(tester);
    final demo = demoForExercise('bodyweightSquat')!;
    await _preloadSheets(tester, demo, [demo.defaultCamera]);
    final container = _containerFor(store);
    final router = await _pumpRouted(tester, container, '/exercises/bodyweightSquat');

    await tester.tap(find.text('Muscles'));
    await _advance(tester, 3);
    expect(find.text('Muscle activation'), findsOneWidget);
    expect(find.text('FRONT VIEW'), findsOneWidget);
    expect(find.text('REAR VIEW'), findsNothing);
    expect(find.text('Primary'), findsOneWidget);
    expect(find.text('Secondary'), findsOneWidget);
    expect(find.text('Stabilizer'), findsOneWidget);
    // The first primary muscle is pre-selected.
    expect(find.text('Quadriceps'), findsWidgets);

    // Toggle to the rear view and back (scoped to the map: the hero stage
    // also offers a "Front" camera).
    final map = find.byType(MuscleMapView);
    expect(map, findsOneWidget);
    await tester.tap(find.descendant(of: map, matching: find.text('Back')));
    await _advance(tester, 2);
    expect(find.text('REAR VIEW'), findsOneWidget);
    expect(find.text('FRONT VIEW'), findsNothing);

    await tester.tap(find.descendant(of: map, matching: find.text('Front')));
    await _advance(tester, 2);
    expect(find.text('FRONT VIEW'), findsOneWidget);
    expect(find.text('REAR VIEW'), findsNothing);

    // Tap the chest region (design coordinates 44.1, 52.4 in a 100 × 205 map).
    final layer = find.descendant(of: map, matching: find.byType(CustomPaint)).at(1);
    final rect = tester.getRect(layer);
    final scale = math.min(rect.width / 100, rect.height / 205);
    final dx = (rect.width - 100 * scale) / 2;
    final dy = (rect.height - 205 * scale) / 2;
    await tester.tapAt(Offset(rect.left + dx + 44.1 * scale, rect.top + dy + 52.4 * scale));
    await _advance(tester, 2);
    expect(find.text('Chest'), findsOneWidget);
    expect(find.text('Pectorals · not a main target here'), findsOneWidget);
    expect(find.textContaining('Pushes the arms forward'), findsOneWidget);

    // Tier panels break the activation profile down by role.
    expect(_tabList(), findsOneWidget);
    await tester.dragUntilVisible(find.text('Primary movers'), _tabList(), const Offset(0, -220));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Primary movers'), findsOneWidget);
    expect(find.text('Secondary'), findsWidgets);
    await tester.dragUntilVisible(find.text('Stabilizers'), _tabList(), const Offset(0, -180));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Stabilizers'), findsOneWidget);

    // How to Perform tab.
    await tester.tap(find.text('How to Perform'));
    await _advance(tester, 3);
    expect(find.text('Master the movement'), findsOneWidget);
    expect(find.text('STARTING POSITION'), findsOneWidget);
    expect(find.text('MOVEMENT'), findsOneWidget);
    expect(_tabList(), findsOneWidget);

    await tester.dragUntilVisible(find.text('Knees caving inward'), _tabList(), const Offset(0, -260));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Knees caving inward'), findsOneWidget);
    expect(find.textContaining('Push the knees out over the toes and spread the floor'), findsOneWidget);
    // Nudge the list back up so the section heading above the first mistake
    // card is inside the built viewport.
    await tester.drag(_tabList(), const Offset(0, 160));
    await _advance(tester, 3);
    expect(find.text('COMMON MISTAKES'), findsOneWidget);
    expect(find.text('Fix these before they stick'), findsOneWidget);

    await tester.dragUntilVisible(find.text('PROGRESSIONS'), _tabList(), const Offset(0, -260));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('EASIER'), findsOneWidget);
    expect(find.text('HARDER'), findsOneWidget);

    await _disposeApp(tester, container, router);
  });

  testWidgets('coach voice card controls pace, replay and in-workout guidance', (tester) async {
    await _setPhoneSurface(tester);
    final store = await _openStore(tester);
    final demo = demoForExercise('bodyweightSquat')!;
    await _preloadSheets(tester, demo, [demo.defaultCamera]);
    final container = _containerFor(store);
    final router = await _pumpRouted(tester, container, '/exercises/bodyweightSquat');

    final demoList = _tabList();
    await tester.dragUntilVisible(find.text('Spoken guidance is on'), demoList, const Offset(0, -280));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Coach voice'), findsWidgets);
    expect(find.text('Spoken guidance is on'), findsOneWidget);

    await tester.tap(find.text('Fast'));
    await tester.pump();
    expect(container.read(demoPrefsProvider).voicePace, VoicePace.fast);

    // Replaying the voice guide must stay safe even without a TTS engine.
    await tester.tap(find.text('Replay voice guide'));
    await _advance(tester, 2);
    expect(tester.takeException(), isNull);
    expect(container.read(demoPrefsProvider).voicePace, VoicePace.fast);

    // In-workout guidance switch.
    await tester.dragUntilVisible(find.text('Guide me during workouts'), demoList, const Offset(0, -200));
    await tester.pump(const Duration(milliseconds: 200));
    final workoutSwitch = find.descendant(
      of: find.ancestor(of: find.text('Guide me during workouts'), matching: find.byType(Row)).first,
      matching: find.byType(Switch),
    );
    await tester.tap(workoutSwitch);
    await tester.pump();
    expect(container.read(demoPrefsProvider).voiceInWorkout, isFalse);

    // Master voice switch (first switch in the card).
    final coachSwitch = find.byType(Switch).first;
    await tester.ensureVisible(coachSwitch);
    await tester.tap(coachSwitch);
    await _advance(tester, 2);
    expect(container.read(demoPrefsProvider).voiceEnabled, isFalse);
    expect(find.text('Spoken guidance is muted'), findsOneWidget);

    await _flushPersistence(tester);
    final persisted = store.readSaved().demoPrefs;
    expect(persisted.voiceEnabled, isFalse);
    expect(persisted.voiceInWorkout, isFalse);
    expect(persisted.voicePace, VoicePace.fast);

    await _disposeApp(tester, container, router);
  });

  testWidgets('unmapped exercises open a full written + video exercise guide', (tester) async {
    await _setPhoneSurface(tester);
    final store = await _openStore(tester);
    final container = _containerFor(store);
    final router = await _pumpRouted(tester, container, '/exercises/gobletSquat');

    // Guide shell: header, coming-soon badge for the trainer demo, no trainer.
    expect(find.text('EXERCISE GUIDE'), findsOneWidget);
    expect(find.text('Goblet Squat'), findsWidgets);
    expect(find.text('GUIDED DEMO COMING SOON'), findsOneWidget);
    expect(find.textContaining('Goblet Squat is in your workout'), findsOneWidget);
    expect(find.byType(TrainerStage), findsNothing);
    expect(find.byType(MuscleMapView), findsNothing);

    // Written steps come straight from the seed library.
    final exercise = exerciseSeedMap['gobletSquat']!;
    expect(exercise.steps, isNotEmpty);
    expect(find.text(exercise.steps.first), findsOneWidget);

    // Further down: the coach's tip, then video tutorials and written guides.
    final list = find.byType(ListView).first;
    await tester.dragUntilVisible(find.text('COACH\'S TIP'), list, const Offset(0, -200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(exercise.tip), findsOneWidget);

    await tester.dragUntilVisible(find.text('WATCH & LEARN'), list, const Offset(0, -260));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('WATCH & LEARN'), findsOneWidget);
    final guide = guideForExercise('gobletSquat', 'Goblet Squat');
    expect(guide.video, isNotNull);
    expect(guide.video!.watchUrl, startsWith('https://www.youtube.com/watch?v='));
    expect(find.text('VIDEO TUTORIAL · YOUTUBE'), findsOneWidget);
    expect(find.text('MORE VIDEOS'), findsOneWidget);
    expect(find.text('WRITTEN GUIDES'), findsOneWidget);

    // The sticky back button always returns to the workout.
    await tester.tap(find.text('Back to workout'));
    await _advance(tester, 2);
    expect(find.text('workouts-stub'), findsOneWidget);

    await _disposeApp(tester, container, router);
  });

  testWidgets('active workout shows the live trainer, pauses for the full demo and previews the next exercise during rest', (tester) async {
    await _setPhoneSurface(tester);
    final store = await _openStore(tester);
    final plank = demoForExercise('plank')!;
    final bicycle = demoForExercise('bicycleCrunch')!;
    await _preloadSheets(tester, plank, [plank.defaultCamera]);
    await _preloadSheets(tester, bicycle, [bicycle.defaultCamera]);
    final container = _containerFor(store);
    final router = await _pumpRouted(tester, container, '/workouts/core-forge/active');
    await _advance(tester, 2);

    final started = container.read(activeWorkoutProvider);
    expect(started, isNotNull);
    expect(started!.workout.id, 'core-forge');
    expect(started.phase, WorkoutPhase.exercise);
    expect(find.text('CORE FORGE'), findsOneWidget);
    expect(find.textContaining('EXERCISE 1 OF'), findsOneWidget);
    expect(find.text('Forearm Plank'), findsWidgets);
    expect(find.text('Complete Set 1'), findsOneWidget);
    expect(find.byType(TrainerStage), findsOneWidget);
    expect(find.text('Preparing trainer'), findsNothing);
    expect(find.text('Trainer view unavailable'), findsNothing);
    expect(find.byTooltip('Replay demonstration'), findsOneWidget);
    expect(find.byTooltip('Pause session'), findsOneWidget);
    expect(find.byTooltip('Open full guided demo'), findsOneWidget);

    // Hero trainer animation advances on its own.
    final heroStage = tester.state<TrainerStageState>(find.byType(TrainerStage));
    expect(heroStage.currentFrame, greaterThan(0));

    // Replay restarts the loop from frame zero.
    await tester.tap(find.byTooltip('Replay demonstration'));
    await tester.pump();
    expect(heroStage.currentFrame, 0);
    await _advance(tester, 3);
    expect(heroStage.currentFrame, greaterThan(0));

    // Pausing freezes the session timer and shows the pause overlay.
    await tester.tap(find.byTooltip('Pause session'));
    await _advance(tester, 2);
    expect(find.text('Session paused'), findsOneWidget);
    expect(find.text('Resume Workout'), findsOneWidget);
    final elapsedPaused = container.read(activeWorkoutProvider)!.elapsedSeconds;
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(activeWorkoutProvider)!.elapsedSeconds, elapsedPaused);

    await tester.tap(find.text('Resume Workout'));
    await _advance(tester, 2);
    expect(find.text('Session paused'), findsNothing);

    // Opening the guided demo pauses the session so timer and coach stay quiet.
    await tester.tap(find.byTooltip('Open full guided demo'));
    await _advance(tester, 3);
    expect(find.byType(ExerciseDemoScreen), findsOneWidget);
    expect(find.text('Demonstration'), findsOneWidget);
    expect(find.byType(TrainerStage), findsOneWidget);
    expect(find.text('Trainer view unavailable'), findsNothing);
    final onDemo = container.read(activeWorkoutProvider)!;
    expect(onDemo.isPaused, isTrue);
    expect(onDemo.phase, WorkoutPhase.exercise);
    expect(onDemo.completedSets.first, 0);

    // Returning from the demo keeps the session paused until resumed.
    await tester.tap(find.byTooltip('Back'));
    await _advance(tester, 3);
    expect(find.byType(ExerciseDemoScreen), findsNothing);
    expect(find.text('Session paused'), findsOneWidget);
    await tester.tap(find.text('Resume Workout'));
    await _advance(tester, 2);
    expect(find.text('Session paused'), findsNothing);

    // Completing a set manually starts rest with a trainer preview of what is next.
    await tester.tap(find.text('Complete Set 1'));
    await _advance(tester, 4);
    final resting = container.read(activeWorkoutProvider)!;
    expect(resting.phase, WorkoutPhase.rest);
    expect(resting.completedSets.first, 1);
    expect(resting.exerciseIndex, 0);
    expect(find.text('Set complete'), findsOneWidget);
    expect(find.textContaining('UP NEXT · EXERCISE 2 OF'), findsOneWidget);
    expect(find.text('Bicycle Crunch'), findsOneWidget);
    expect(find.text('Skip Rest'), findsOneWidget);
    expect(find.byType(TrainerStage), findsOneWidget);
    final restStage = tester.widget<TrainerStage>(find.byType(TrainerStage));
    expect(restStage.demo.id, bicycle.id);
    expect(find.text('Trainer view unavailable'), findsNothing);

    // Skipping rest returns to the same exercise with the next set queued.
    await tester.tap(find.text('Skip Rest'));
    await _advance(tester, 4);
    expect(container.read(activeWorkoutProvider)!.phase, WorkoutPhase.exercise);
    expect(find.text('Complete Set 2'), findsOneWidget);
    expect(find.text('Set complete'), findsNothing);
    expect(find.byType(TrainerStage), findsOneWidget);
    expect(tester.widget<TrainerStage>(find.byType(TrainerStage)).demo.id, plank.id);

    await _disposeApp(tester, container, router);
  });
}
