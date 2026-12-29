import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vitalx/data/demo/anatomy.dart';
import 'package:vitalx/data/demo/demo_prefs.dart';
import 'package:vitalx/data/demo/demo_timeline.dart';
import 'package:vitalx/data/demo/exercise_demo.dart';
import 'package:vitalx/data/demo/exercise_demos.dart';
import 'package:vitalx/data/models/saved_state.dart';
import 'package:vitalx/data/seed/seed_exercises.dart';

void main() {
  group('guided demo library', () {
    test('contains 28 unique demos across the four categories', () {
      expect(exerciseDemos, hasLength(28));
      expect(exerciseDemoById, hasLength(28));
      final ids = exerciseDemos.map((d) => d.id).toSet();
      final titles = exerciseDemos.map((d) => d.title).toSet();
      expect(ids, hasLength(28));
      expect(titles, hasLength(28));

      int count(DemoCategory category) => exerciseDemos.where((d) => d.category == category).length;
      expect(count(DemoCategory.lowerBody), 8);
      expect(count(DemoCategory.upperBody), 8);
      expect(count(DemoCategory.core), 7);
      expect(count(DemoCategory.fullBody), 5);

      for (final demo in exerciseDemos) {
        expect(demo.id.trim(), isNotEmpty);
        expect(demo.title.trim(), isNotEmpty);
        expect(demo.summary.trim(), isNotEmpty, reason: demo.id);
      }
    });

    test('every demo maps to real seed exercises one-to-one', () {
      expect(exerciseDemoIndex, hasLength(28));
      final mappedSeeds = <String>{};
      for (final demo in exerciseDemos) {
        expect(demo.exerciseIds, isNotEmpty, reason: demo.id);
        for (final seedId in demo.exerciseIds) {
          expect(exerciseSeedMap.containsKey(seedId), isTrue, reason: '${demo.id} -> $seedId missing from seed exercises');
          expect(mappedSeeds.add(seedId), isTrue, reason: '$seedId mapped by more than one demo');
          expect(exerciseDemoIndex[seedId], demo.id);
          expect(demoForExercise(seedId), same(demo));
        }
        expect(demoForExercise(demo.id), same(demo));
      }
      expect(exerciseDemoIndex, hasLength(mappedSeeds.length));

      // Unmapped seed exercises must resolve to null so the UI can flag them
      // explicitly as "demo coming soon" rather than showing a wrong movement.
      final unmapped = seedExercises.map((e) => e.id).where((id) => !mappedSeeds.contains(id)).toList();
      expect(unmapped, isNotEmpty);
      expect(unmapped, containsAll(['gobletSquat', 'pullUp', 'deadBug']));
      for (final seedId in unmapped) {
        expect(demoForExercise(seedId), isNull, reason: '$seedId should not reuse an unrelated demo');
      }
      expect(demoForExercise('does-not-exist'), isNull);

      // The exercises added for the trainer library are now first-class seeds.
      expect(exerciseSeedMap.containsKey('reverseLunge'), isTrue);
      expect(exerciseSeedMap.containsKey('widePushUp'), isTrue);
      expect(exerciseSeedMap.containsKey('crunch'), isTrue);
    });

    test('every demo carries complete coaching content', () {
      const requiredSteps = ['Starting Position', 'Movement', 'Bottom Position', 'Return', 'Breathing'];
      for (final demo in exerciseDemos) {
        final reason = demo.id;
        expect(demo.instructions.map((s) => s.label).toList(), requiredSteps, reason: reason);
        for (final step in demo.instructions) {
          expect(step.detail.trim(), isNotEmpty, reason: '$reason/${step.label}');
          expect(step.voice.trim(), isNotEmpty, reason: '$reason/${step.label} voice');
        }

        expect(demo.breathing.trim(), isNotEmpty, reason: reason);
        expect(demo.tempo.trim(), isNotEmpty, reason: reason);
        expect(demo.easier.trim(), isNotEmpty, reason: reason);
        expect(demo.harder.trim(), isNotEmpty, reason: reason);
        expect(demo.voiceIntro.trim(), isNotEmpty, reason: reason);
        expect(demo.coachCues.length, greaterThanOrEqualTo(3), reason: reason);
        for (final cue in demo.coachCues) {
          expect(cue.trim(), isNotEmpty, reason: reason);
        }

        final mistakes = demo.mistakes;
        expect(mistakes.length, greaterThanOrEqualTo(3), reason: reason);
        final titles = <String>{};
        for (final m in mistakes) {
          expect(m.title.trim(), isNotEmpty, reason: reason);
          expect(m.detail.trim(), isNotEmpty, reason: '$reason/${m.title}');
          expect(m.correction.trim(), isNotEmpty, reason: '$reason/${m.title} correction');
          expect(titles.add(m.title), isTrue, reason: '$reason duplicate mistake ${m.title}');
        }

        expect(demo.equipment, isNotEmpty, reason: reason);
        expect(demo.setup.sets, inInclusiveRange(1, 8), reason: reason);
        expect(demo.setup.reps, greaterThan(0), reason: reason);
        expect(demo.setup.restSeconds, inInclusiveRange(0, 300), reason: reason);
        expect(demo.setup.unit, anyOf('reps', 'sec'), reason: reason);
      }
    });

    test('muscle anatomy uses valid, non-overlapping tiers', () {
      for (final demo in exerciseDemos) {
        final m = demo.muscles;
        expect(m.primary, isNotEmpty, reason: demo.id);
        expect(m.secondary, isNotEmpty, reason: demo.id);
        expect(m.stabilizers, isNotEmpty, reason: demo.id);
        final all = m.all;
        expect(all.toSet().length, all.length, reason: '${demo.id} lists a muscle in two tiers');
        for (final muscle in all) {
          expect(muscle.description.trim(), isNotEmpty);
          expect(muscle.label.trim(), isNotEmpty);
        }
        expect(m.roleOf(m.primary.first), MuscleRole.primary);
        expect(m.roleOf(m.secondary.first), MuscleRole.secondary);
        expect(m.roleOf(m.stabilizers.first), MuscleRole.stabilizer);
      }
      // Every anatomy muscle belongs to at least one demo tier.
      final covered = {for (final demo in exerciseDemos) ...demo.muscles.all};
      expect(covered, containsAll(AnatomyMuscle.values));

      // Spot-check exercise-specific programming.
      final squat = exerciseDemoById['bodyweight-squat']!;
      expect(squat.muscles.primary, containsAll([AnatomyMuscle.quads, AnatomyMuscle.glutes]));
      final pushUp = exerciseDemoById['push-up']!;
      expect(pushUp.muscles.primary, containsAll([AnatomyMuscle.chest, AnatomyMuscle.triceps]));
      final row = exerciseDemoById['bent-over-dumbbell-row']!;
      expect(row.muscles.primary, containsAll([AnatomyMuscle.lats, AnatomyMuscle.upperBack]));
    });

    test('squat demos cover all required form faults with corrections', () {
      const required = [
        FaultKind.kneeCave,
        FaultKind.heelLift,
        FaultKind.forwardLean,
        FaultKind.lossOfControl,
        FaultKind.footPosition,
      ];
      final squats = exerciseDemos.where((d) => d.category == DemoCategory.lowerBody && d.id.contains('squat')).toList();
      expect(squats.map((d) => d.id), containsAll(['bodyweight-squat', 'barbell-back-squat']));
      for (final squat in squats) {
        final faults = squat.mistakes.map((m) => m.fault).toSet();
        for (final fault in required) {
          expect(faults.contains(fault), isTrue, reason: '${squat.id} is missing $fault');
        }
        for (final m in squat.mistakes) {
          expect(m.correction.trim().length, greaterThan(12), reason: '${squat.id}/${m.title} needs a concrete correction cue');
        }
      }
    });

    test('demos never reuse the same animation', () {
      String signature(ExerciseDemo demo) {
        final kfs = demo.animation.keyframes;
        return [
          demo.animation.cycleMs,
          for (final k in kfs) '${k.label}:${k.moveMs}:${k.holdMs}:${k.pose.bodyPitch}:${k.pose.bodyRoll}:${k.pose.bodyYaw}:${k.pose.torsoPitch}:${k.pose.torsoRoll}:${k.pose.torsoYaw}:${k.pose.leftArm.forward}:${k.pose.leftArm.out}:${k.pose.leftArm.elbow}:${k.pose.leftArm.twist}:${k.pose.rightArm.forward}:${k.pose.rightArm.out}:${k.pose.rightArm.elbow}:${k.pose.leftLeg.forward}:${k.pose.leftLeg.out}:${k.pose.leftLeg.knee}:${k.pose.leftLeg.ankle}:${k.pose.rightLeg.forward}:${k.pose.rightLeg.out}:${k.pose.rightLeg.knee}:${k.pose.air}:${k.pose.rootX}:${k.pose.rootY}:${k.pose.rootZ}',
        ].join('|');
      }

      final signatures = <String, String>{};
      for (final demo in exerciseDemos) {
        final sig = signature(demo);
        expect(signatures.containsKey(sig), isFalse, reason: '${demo.id} duplicates the animation of ${signatures[sig]}');
        signatures[sig] = demo.id;
      }
    });

    test('animation loops close cleanly with valid timing and cameras', () {
      for (final demo in exerciseDemos) {
        final anim = demo.animation;
        final kfs = anim.keyframes;
        final reason = demo.id;
        expect(anim.loop, isTrue, reason: reason);
        expect(kfs.length, greaterThanOrEqualTo(3), reason: reason);
        // High-cadence cardio drills (e.g. high-knees) cycle around ~960 ms.
        expect(anim.cycleMs, greaterThanOrEqualTo(900), reason: reason);
        expect(kfs.first.moveMs, 0, reason: '$reason first keyframe is the opening hold');
        expect(kfs.first.holdMs, greaterThan(0), reason: reason);

        var sum = kfs.first.holdMs;
        for (var i = 1; i < kfs.length; i++) {
          expect(kfs[i].moveMs, greaterThan(0), reason: '$reason kf $i');
          expect(kfs[i].holdMs, greaterThanOrEqualTo(0), reason: '$reason kf $i');
          expect(kfs[i].label.trim(), isNotEmpty, reason: '$reason kf $i');
          expect(kfs[i].cue.trim(), isNotEmpty, reason: '$reason kf $i');
          sum += kfs[i].moveMs + kfs[i].holdMs;
        }
        expect(anim.cycleMs, sum, reason: reason);

        // The final keyframe must return to the opening pose so the loop has
        // no visible pop.
        expect(
          kfs.last.pose.sameAs(kfs.first.pose),
          isTrue,
          reason: '$reason does not loop back to its opening pose',
        );

        expect(demo.cameras.toSet(), DemoCamera.values.toSet(), reason: '$reason should render all three cameras');
        expect(demo.cameras.toSet().length, demo.cameras.length, reason: '$reason duplicate cameras');
        expect(demo.cameras, contains(demo.defaultCamera), reason: reason);
        for (final camera in DemoCamera.values) {
          expect(camera.label.trim(), isNotEmpty);
        }
      }
    });

    test('demo timeline resolves phases and boundaries', () {
      final squats = exerciseDemoById['bodyweight-squat']!;
      final anim = squats.animation;
      final kfs = anim.keyframes;

      // Opening hold.
      final start = demoPhaseAt(anim, 0);
      expect(start.index, 0);
      expect(start.holding, isTrue);
      expect(start.label, kfs.first.label);
      expect(start.total, kfs.length);
      expect(start.isFirst, isTrue);
      expect(demoPhaseAt(anim, kfs.first.holdMs - 1).index, 0);
      expect(demoPhaseAt(anim, kfs.first.holdMs - 1).holding, isTrue);

      // Every keyframe's move phase and hold phase land on the right index.
      for (var i = 1; i < kfs.length; i++) {
        final from = demoPhaseStartMs(anim, i);
        expect(from, greaterThan(demoPhaseStartMs(anim, i - 1)), reason: 'start of kf $i');
        final moving = demoPhaseAt(anim, from + 0.01);
        expect(moving.index, i);
        expect(moving.label, kfs[i].label);
        expect(moving.cue, kfs[i].cue);
        expect(moving.holding, isFalse, reason: 'kf $i starts moving');
        if (kfs[i].holdMs > 0) {
          final holding = demoPhaseAt(anim, from + kfs[i].moveMs + 0.01);
          expect(holding.index, i);
          expect(holding.holding, isTrue, reason: 'kf $i hold');
        }
      }

      // Looping across the cycle boundary wraps to the opening hold.
      final wrap = demoPhaseAt(anim, anim.cycleMs + 1);
      expect(wrap.index, 0);
      expect(wrap.holding, isTrue);
      // Negative / large times are normalised (a negative time wraps to the
      // end of the previous loop, i.e. the final keyframe's hold).
      expect(demoPhaseAt(anim, -50).index, kfs.length - 1);
      expect(demoPhaseAt(anim, -50).index, demoPhaseAt(anim, anim.cycleMs - 50).index);
      expect(demoPhaseAt(anim, anim.cycleMs * 7 + 5).index, start.index);

      // Out-of-range indices clamp safely.
      expect(demoPhaseStartMs(anim, -3), 0);
      expect(demoPhaseStartMs(anim, 999), lessThanOrEqualTo(anim.cycleMs.toDouble()));

      // Empty animations are tolerated.
      const empty = DemoAnimation(keyframes: []);
      expect(empty.cycleMs, 0);
      final none = demoPhaseAt(empty, 100);
      expect(none.total, 0);
      expect(none.label, isEmpty);

      // Phase equality ignores label/cue (cheap ValueNotifier change checks).
      expect(
        const DemoPhase(index: 1, label: 'a', cue: 'x', holding: true, total: 3),
        const DemoPhase(index: 1, label: 'b', cue: 'y', holding: true, total: 3),
      );
      expect(
        const DemoPhase(index: 1, label: 'a', cue: 'x', holding: true, total: 3).hashCode,
        const DemoPhase(index: 1, label: 'b', cue: 'y', holding: true, total: 3).hashCode,
      );
      expect(const DemoPhase(index: 0, label: 'a', cue: 'x', holding: false, total: 3).isFirst, isTrue);
    });
  });

  group('DemoSetup', () {
    test('clamps every field to safe ranges', () {
      const wild = DemoSetup(sets: 99, reps: 400, restSeconds: 999, unit: 'reps');
      final clamped = wild.clamped();
      expect(clamped.sets, 8);
      expect(clamped.reps, 50);
      expect(clamped.restSeconds, 300);

      const low = DemoSetup(sets: -2, reps: -4, restSeconds: -30, unit: 'reps');
      expect(low.clamped().sets, 1);
      expect(low.clamped().reps, 1);
      expect(low.clamped().restSeconds, 0);

      const timed = DemoSetup(sets: 3, reps: 500, restSeconds: 60, unit: 'sec');
      expect(timed.isTimed, isTrue);
      expect(timed.clamped().reps, 180);
      expect(timed.clamped().targetLabel, '180 sec');
      const shortTimed = DemoSetup(sets: 3, reps: 2, restSeconds: 60, unit: 'sec');
      expect(shortTimed.clamped().reps, 10);

      const reps = DemoSetup(sets: 3, reps: 10, restSeconds: 60);
      expect(reps.isTimed, isFalse);
      expect(reps.targetLabel, '10 reps');
    });

    test('serialises and restores', () {
      const setup = DemoSetup(sets: 4, reps: 12, restSeconds: 90, unit: 'reps');
      final restored = DemoSetup.fromJson(jsonDecode(jsonEncode(setup.toJson())));
      expect(restored, setup);
      expect(restored!.note, isNull);
      expect(DemoSetup.fromJson('nope'), isNull);
      expect(DemoSetup.fromJson({'sets': 3}), isNull);
      expect(DemoSetup.fromJson({'sets': '3', 'reps': 10, 'rest': 60}), isNull);
      final clamped = DemoSetup.fromJson({'sets': 99, 'reps': 999, 'rest': 9999, 'unit': 'reps'});
      expect(clamped, const DemoSetup(sets: 8, reps: 50, restSeconds: 300));
      expect(setup.copyWith(sets: 5).sets, 5);
      expect(setup.copyWith(sets: 5).reps, 12);
    });
  });

  group('DemoPrefs', () {
    test('defaults are sensible', () {
      const prefs = DemoPrefs();
      expect(prefs.voiceEnabled, isTrue);
      expect(prefs.voiceInWorkout, isTrue);
      expect(prefs.voicePace, VoicePace.normal);
      expect(prefs.animationSpeed, 1.0);
      expect(prefs.cameras, isEmpty);
      expect(prefs.setups, isEmpty);
      expect(DemoPrefs.speedOptions, [0.5, 1.0, 1.5]);
    });

    test('voice paces are ordered and valid for flutter_tts', () {
      final rates = VoicePace.values.map((p) => p.rate).toList();
      expect(rates, orderedEquals([...rates]..sort()));
      expect(rates.toSet().length, rates.length);
      for (final pace in VoicePace.values) {
        expect(pace.rate, inInclusiveRange(0.1, 1.0));
        expect(pace.label.trim(), isNotEmpty);
        expect(VoicePace.fromName(pace.name), pace);
      }
      expect(VoicePace.fromName('warp-speed'), VoicePace.normal);
      expect(VoicePace.fromName(null), VoicePace.normal);
    });

    test('clamps playback speed', () {
      expect(DemoPrefs.clampSpeed(0.1), 0.5);
      expect(DemoPrefs.clampSpeed(0.5), 0.5);
      expect(DemoPrefs.clampSpeed(0.74), 1.0);
      expect(DemoPrefs.clampSpeed(1.0), 1.0);
      expect(DemoPrefs.clampSpeed(1.4), 1.5);
      expect(DemoPrefs.clampSpeed(9.0), 1.5);
      expect(const DemoPrefs().copyWith(animationSpeed: 3).animationSpeed, 1.5);
    });

    test('resolves cameras and setups with safe fallbacks', () {
      final demo = exerciseDemoById['bodyweight-squat']!;
      const base = DemoPrefs();
      expect(base.cameraFor(demo), demo.defaultCamera);
      expect(base.setupFor(demo), demo.setup);

      final custom = base.copyWith(
        cameras: {demo.id: 'side', 'other': 'bogus'},
        setups: {
          demo.id: const DemoSetup(sets: 99, reps: 12, restSeconds: 45, unit: 'sec'),
        },
      );
      expect(custom.cameraFor(demo), DemoCamera.side);
      final setup = custom.setupFor(demo);
      expect(setup.sets, 8);
      expect(setup.reps, 12);
      expect(setup.restSeconds, 45);
      // The authored unit and coaching note win over whatever was stored.
      expect(setup.unit, demo.setup.unit);
      expect(setup.note, demo.setup.note);
      expect(setup.isTimed, demo.setup.isTimed);

      // A stored camera that this demo doesn't offer falls back to default.
      final wrongCamera = base.copyWith(cameras: {demo.id: 'not-a-camera'});
      expect(wrongCamera.cameraFor(demo), demo.defaultCamera);
    });

    test('round-trips through JSON and SavedState', () {
      final squat = exerciseDemoById['bodyweight-squat']!;
      final pushUp = exerciseDemoById['push-up']!;
      final prefs = DemoPrefs(
        voiceEnabled: false,
        voicePace: VoicePace.fast,
        voiceInWorkout: false,
        animationSpeed: 0.5,
        cameras: {squat.id: DemoCamera.front.name, pushUp.id: 'side'},
        setups: {squat.id: const DemoSetup(sets: 4, reps: 12, restSeconds: 60, unit: 'reps')},
      );

      final decoded = DemoPrefs.fromJson(jsonDecode(jsonEncode(prefs.toJson())));
      expect(decoded.voiceEnabled, isFalse);
      expect(decoded.voicePace, VoicePace.fast);
      expect(decoded.voiceInWorkout, isFalse);
      expect(decoded.animationSpeed, 0.5);
      expect(decoded.cameras, prefs.cameras);
      expect(decoded.setups[squat.id], const DemoSetup(sets: 4, reps: 12, restSeconds: 60));
      expect(decoded.setups[squat.id]!.unit, 'reps');

      // Sanitises corrupt data.
      final dirty = DemoPrefs.fromJson({
        'voiceEnabled': 'yes',
        'voicePace': 42,
        'animationSpeed': 'fast',
        'cameras': {'a': 12, 'b': 'side', 'c': 'upsideDown'},
        'setups': {'a': 'bad', 'b': {'sets': 3, 'reps': 10, 'rest': 60}},
      });
      expect(dirty.voiceEnabled, isTrue);
      expect(dirty.voicePace, VoicePace.normal);
      expect(dirty.animationSpeed, 1.0);
      expect(dirty.cameras, {'b': 'side'});
      expect(dirty.setups.keys, ['b']);
      expect(DemoPrefs.fromJson(null).animationSpeed, 1.0);
      expect(DemoPrefs.fromJson([1, 2, 3]).voiceEnabled, isTrue);

      // Persisted inside SavedState alongside the rest of the user's data.
      final saved = SavedState.initial().copyWith(
        favoriteExerciseIds: {'bodyweightSquat'},
        demoPrefs: prefs,
      );
      final restored = SavedState.fromJson(jsonDecode(jsonEncode(saved.toJson())) as Map<String, dynamic>);
      expect(restored.demoPrefs.voiceEnabled, isFalse);
      expect(restored.demoPrefs.voicePace, VoicePace.fast);
      expect(restored.demoPrefs.animationSpeed, 0.5);
      expect(restored.demoPrefs.cameras[squat.id], DemoCamera.front.name);
      expect(restored.demoPrefs.setups[squat.id]!.sets, 4);
      expect(restored.favoriteExerciseIds, {'bodyweightSquat'});

      // Legacy saved state without demoPrefs falls back to defaults.
      final legacy = Map<String, dynamic>.from(saved.toJson())..remove('demoPrefs');
      final restoredLegacy = SavedState.fromJson(legacy);
      expect(restoredLegacy.demoPrefs.voiceEnabled, isTrue);
      expect(restoredLegacy.demoPrefs.animationSpeed, 1.0);
    });
  });

  group('trainer sprite assets', () {
    test('every demo and camera has an encoded WebP sprite sheet', () {
      const columns = 8;
      const rows = 6;
      expect(columns * rows, 48);
      final missing = <String>[];
      for (final demo in exerciseDemos) {
        for (final camera in DemoCamera.values) {
          final file = File('assets/trainer/${demo.id}_${camera.name}.webp');
          if (!file.existsSync()) {
            missing.add(file.path);
            continue;
          }
          final bytes = file.readAsBytesSync();
          // RIFF....WEBP header.
          expect(bytes.length, greaterThan(20 * 1024), reason: '${file.path} looks empty (${bytes.length} bytes)');
          expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF', reason: file.path);
          expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WEBP', reason: file.path);
        }
      }
      expect(missing, isEmpty, reason: 'Missing sprite sheets: ${missing.join(', ')}');
    });
  });
}
