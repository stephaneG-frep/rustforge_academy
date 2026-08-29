import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../../domain/models/app_settings.dart';

class SettingsRepository {
  SettingsRepository(this._box);

  final Box<dynamic> _box;

  static const _kThemeMode = 'themeMode';
  static const _kTextScale = 'textScale';
  static const _kAnimations = 'animationsEnabled';

  AppSettings load() {
    final modeIndex = _box.get(_kThemeMode) as int?;
    return AppSettings(
      themeMode: modeIndex != null
          ? ThemeMode.values[modeIndex]
          : ThemeMode.system,
      textScale: (_box.get(_kTextScale) as num?)?.toDouble() ?? 1.0,
      animationsEnabled: (_box.get(_kAnimations) as bool?) ?? true,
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
