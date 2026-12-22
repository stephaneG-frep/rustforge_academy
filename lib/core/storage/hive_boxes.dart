import 'package:hive_ce_flutter/hive_flutter.dart';

import 'desktop_storage_dir.dart';

/// Points d'accès centralisés aux boîtes Hive utilisées par l'application.
///
/// RustForge Academy ne dépend d'aucun backend : toute la progression,
/// les favoris, les réglages et les snippets du Playground sont stockés
/// localement via Hive (clé/valeur, rapide, multiplateforme y compris web).
abstract final class HiveBoxes {
  static const progress = 'rustforge_progress';
  static const settings = 'rustforge_settings';
  static const snippets = 'rustforge_snippets';

  static late Box<dynamic> progressBox;
  static late Box<dynamic> settingsBox;
  static late Box<dynamic> snippetsBox;

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    final desktopDir = desktopStorageDir();
    if (desktopDir != null) {
      Hive.init(desktopDir);
    } else {
      await Hive.initFlutter();
    }
    progressBox = await Hive.openBox<dynamic>(progress);
    settingsBox = await Hive.openBox<dynamic>(settings);
    snippetsBox = await Hive.openBox<dynamic>(snippets);
    _initialized = true;
  }
}
