import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:vitalx/data/demo/demos/demo_kit.dart';
import 'package:vitalx/data/demo/exercise_demos.dart';
import 'package:vitalx/features/exercise_demo/engine/pose_sampler.dart';
import 'package:vitalx/features/exercise_demo/engine/rig.dart';

/// Bakes every demo animation into per-frame targets for the Blender trainer
/// renderer. Run with:
///   flutter test test/tools/export_animation_data_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('export trainer animation targets', () {
    const frameCount = 48;
    final outDir = Directory('tool/trainer/cache');
    outDir.createSync(recursive: true);

    List<double> mp(Vec3 v) => [-v.x, -v.z, v.y];

    List<List<double>> matMul(List<List<double>> a, List<List<double>> b) {
      return List.generate(3, (i) => List.generate(3, (j) {
            var s = 0.0;
            for (var k = 0; k < 3; k++) {
              s += a[i][k] * b[k][j];
            }
            return s;
          }));
    }

    List<List<double>> transpose(List<List<double>> a) =>
        List.generate(3, (i) => List.generate(3, (j) => a[j][i]));

    const m = [
      [-1.0, 0.0, 0.0],
      [0.0, 0.0, -1.0],
      [0.0, 1.0, 0.0],
    ];
    final mt = transpose(m);

    final manifest = <Map<String, dynamic>>[];

    for (final demo in exerciseDemos) {
      final anim = demo.animation;
      final frames = <Map<String, dynamic>>[];
      for (var i = 0; i < frameCount; i++) {
        final t = anim.cycleMs * i / frameCount;
        final pose = sampleDemoAnimation(anim, t).pose;
        final rig = Rig.solve(pose);
        // Body delta relative to standing, expressed in Blender space. This
        // must be the pelvis frame only (no spine bend) so torsoPitch is not
        // applied twice.
        final bodyUp = Vec3.up.rotateX(pose.bodyPitch).rotateZ(pose.bodyRoll).rotateY(pose.bodyYaw);
        final dOurs = <List<double>>[
          [rig.bodySide.x, bodyUp.x, rig.bodyForward.x],
          [rig.bodySide.y, bodyUp.y, rig.bodyForward.y],
          [rig.bodySide.z, bodyUp.z, rig.bodyForward.z],
        ];
        final dMp = matMul(matMul(m, dOurs), mt);
        final rot = <double>[];
        for (var r = 0; r < 3; r++) {
          for (var c = 0; c < 3; c++) {
            rot.add(dMp[r][c]);
          }
        }
        Vec3 norm(Vec3 a, Vec3 b) => (b - a).normalized;
        frames.add({
          'root': mp(rig.pelvis),
          'rot': rot,
          'air': pose.air,
          'spine': mp(rig.spineUp),
          'head': mp(rig.headUp),
          'armL': mp(norm(rig.shoulderL, rig.elbowL)),
          'armR': mp(norm(rig.shoulderR, rig.elbowR)),
          'foreL': mp(norm(rig.elbowL, rig.wristL)),
          'foreR': mp(norm(rig.elbowR, rig.wristR)),
          'thighL': mp(norm(rig.hipL, rig.kneeL)),
          'thighR': mp(norm(rig.hipR, rig.kneeR)),
          'shinL': mp(norm(rig.kneeL, rig.ankleL)),
          'shinR': mp(norm(rig.kneeR, rig.ankleR)),
          'footL': mp(rig.toeL - rig.heelL),
          'footR': mp(rig.toeR - rig.heelR),
        });
      }
      final entry = {
        'id': demo.id,
        'title': demo.title,
        'frameCount': frameCount,
        'cycleMs': anim.cycleMs,
        'props': demo.props.map((p) => p.name).toList(),
        'defaultCamera': demo.defaultCamera.name,
        'frames': frames,
      };
      manifest.add(entry);
      File('${outDir.path}/${demo.id}.json').writeAsStringSync(jsonEncode(entry));
      // ignore: avoid_print
      print('EXPORTED ${demo.id} (${anim.cycleMs} ms, ${demo.animation.keyframes.length} keyframes)');
    }

    File('${outDir.path}/manifest.json').writeAsStringSync(jsonEncode(manifest));
    // ignore: avoid_print
    print('DONE ${exerciseDemos.length} demos');
  });

  test('debug scrape pose', () {
    // Quick human-readable dump used while tuning Blender retargeting.
    final demo = exerciseDemos.firstWhere((d) => d.id == 'bodyweight-squat');
    final pose = sampleDemoAnimation(demo.animation, demo.animation.cycleMs * 0.35).pose;
    final rig = Rig.solve(pose);
    // ignore: avoid_print
    print('SCRAPE pelvis=${rig.pelvis} kneeL=${rig.kneeL} ankleL=${rig.ankleL} wristL=${rig.wristL}');
    for (final c in rig.contacts.entries) {
      // ignore: avoid_print
      print('  ${c.key}: ${c.value}');
    }
    // Keep helper imports referenced.
    kf('x', 'y', pose, 0);
    // ignore: unused_local_variable
    final heading = math.pi;
  });
}
