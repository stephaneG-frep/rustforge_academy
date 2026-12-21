import 'package:flutter/material.dart';

/// Typographies de RustForge Academy, embarquées dans l'application
/// (`assets/fonts/`, licence SIL OFL 1.1) pour fonctionner 100 % hors ligne :
/// - Manrope pour l'interface (lisible, moderne, chaleureuse).
/// - JetBrains Mono pour le code (excellente lisibilité, chasse fixe).
abstract final class AppTypography {
  static const uiFontFamily = 'Manrope';
  static const codeFontFamily = 'JetBrains Mono';

  static TextTheme textTheme(TextTheme base, Color onSurface) {
    return base.apply(
      fontFamily: uiFontFamily,
      bodyColor: onSurface,
      displayColor: onSurface,
    );
  }

  static TextStyle codeStyle({double fontSize = 14, Color? color}) {
    return TextStyle(
      fontFamily: codeFontFamily,
      fontSize: fontSize,
      height: 1.5,
      color: color,
    );
  }
}
