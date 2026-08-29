import 'package:flutter/material.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.textScale = 1.0,
    this.animationsEnabled = true,
  });

  final ThemeMode themeMode;

  /// Échelle de texte additionnelle choisie par l'utilisateur (0.85 à 1.3).
  final double textScale;
  final bool animationsEnabled;

  static const double minTextScale = 0.85;
  static const double maxTextScale = 1.3;

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? textScale,
    bool? animationsEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      textScale: textScale ?? this.textScale,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
    );
  }
}
