import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/repository_providers.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/app_settings.dart';

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  late final SettingsRepository _repository;

  @override
  AppSettings build() {
    _repository = ref.read(settingsRepositoryProvider);
    return _repository.load();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _repository.save(state);
  }

  Future<void> setTextScale(double scale) async {
    final clamped = scale.clamp(AppSettings.minTextScale, AppSettings.maxTextScale);
    state = state.copyWith(textScale: clamped);
    await _repository.save(state);
  }

  Future<void> setAnimationsEnabled(bool enabled) async {
    state = state.copyWith(animationsEnabled: enabled);
    await _repository.save(state);
  }

  Future<void> resetToDefaults() async {
    await _repository.clear();
    state = const AppSettings();
  }
}
