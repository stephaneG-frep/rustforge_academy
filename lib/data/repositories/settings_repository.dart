import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

import '../../domain/models/app_settings.dart';

class SettingsRepository {
  SettingsRepository(this._box);

  final Box<dynamic> _box;

  static const _kThemeMode = 'themeMode';
  static const _kTextScale = 'textScale';
  static const _kAnimations = 'animationsEnabled';

  AppSettings load() {
    // Lecture défensive : une valeur absente, d'un autre type ou hors bornes
    // (données corrompues) retombe sur la valeur par défaut au lieu de planter.
    final modeIndex = _box.get(_kThemeMode);
    return AppSettings(
      themeMode: modeIndex is int && modeIndex >= 0 && modeIndex < ThemeMode.values.length
          ? ThemeMode.values[modeIndex]
          : ThemeMode.system,
      textScale: switch (_box.get(_kTextScale)) {
        final num scale => scale
            .toDouble()
            .clamp(AppSettings.minTextScale, AppSettings.maxTextScale),
        _ => 1.0,
      },
      animationsEnabled: switch (_box.get(_kAnimations)) {
        final bool enabled => enabled,
        _ => true,
      },
    );
  }

  Future<void> save(AppSettings settings) async {
    await _box.putAll({
      _kThemeMode: settings.themeMode.index,
      _kTextScale: settings.textScale,
      _kAnimations: settings.animationsEnabled,
    });
  }

  Future<void> clear() async {
    await _box.clear();
  }
}
