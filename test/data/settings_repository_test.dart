import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/core/storage/hive_boxes.dart';
import 'package:rustforge_academy/data/repositories/settings_repository.dart';
import 'package:rustforge_academy/domain/models/app_settings.dart';

import '../support/test_hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await initTestHive();
  });

  tearDown(() async {
    await tearDownTestHive(tempDir);
  });

  test('save() puis load() restitue les réglages', () async {
    final repository = SettingsRepository(HiveBoxes.settingsBox);
    await repository.save(const AppSettings(themeMode: ThemeMode.dark, textScale: 1.2, animationsEnabled: false));
    final settings = repository.load();
    expect(settings.themeMode, ThemeMode.dark);
    expect(settings.textScale, 1.2);
    expect(settings.animationsEnabled, isFalse);
  });

  test('des valeurs corrompues retombent sur les valeurs par défaut sans planter', () async {
    await HiveBoxes.settingsBox.putAll({
      'themeMode': 42,
      'textScale': 'énorme',
      'animationsEnabled': 'oui',
    });
    final settings = SettingsRepository(HiveBoxes.settingsBox).load();
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.textScale, 1.0);
    expect(settings.animationsEnabled, isTrue);
  });

  test('une taille de texte hors bornes est ramenée dans l\'intervalle autorisé', () async {
    await HiveBoxes.settingsBox.put('textScale', 9.0);
    expect(SettingsRepository(HiveBoxes.settingsBox).load().textScale, AppSettings.maxTextScale);
  });
}
