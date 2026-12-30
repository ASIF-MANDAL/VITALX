import 'dart:io';

import 'package:hive/hive.dart';
import 'package:vitalx/data/services/local_store.dart';

int _boxCounter = 0;
bool _hiveReady = false;
Directory? _tempDir;

/// Points Hive at a throwaway directory once per test file.
Future<void> initTestHive() async {
  if (_hiveReady) return;
  _tempDir = await Directory.systemTemp.createTemp('vitalx_test_');
  Hive.init(_tempDir!.path);
  _hiveReady = true;
}

/// Opens an isolated, empty [LocalStore] backed by real Hive boxes.
Future<LocalStore> openTestStore() async {
  await initTestHive();
  final n = _boxCounter++;
  return LocalStore(
    profileBox: await Hive.openBox<dynamic>('profile_$n'),
    sessionsBox: await Hive.openBox<dynamic>('sessions_$n'),
    savedBox: await Hive.openBox<dynamic>('saved_$n'),
    bodyBox: await Hive.openBox<dynamic>('body_$n'),
    monetizationBox: await Hive.openBox<dynamic>('monetization_$n'),
  );
}
