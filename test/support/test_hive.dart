import 'dart:io';

import 'package:hive_ce/hive.dart';
import 'package:rustforge_academy/core/storage/hive_boxes.dart';

/// Initialise des boîtes Hive isolées dans un dossier temporaire, pour que
/// les tests n'utilisent jamais les vraies données de l'utilisateur et
/// puissent s'exécuter sans dépendances de plateforme (pas de path_provider).
Future<Directory> initTestHive() async {
  final dir = Directory.systemTemp.createTempSync('rustforge_test_');
  Hive.init(dir.path);
  HiveBoxes.progressBox = await Hive.openBox<dynamic>('${HiveBoxes.progress}_test');
  HiveBoxes.settingsBox = await Hive.openBox<dynamic>('${HiveBoxes.settings}_test');
  HiveBoxes.snippetsBox = await Hive.openBox<dynamic>('${HiveBoxes.snippets}_test');
  return dir;
}

Future<void> tearDownTestHive(Directory dir) async {
  await Hive.deleteFromDisk();
  if (dir.existsSync()) {
    dir.deleteSync(recursive: true);
  }
}
