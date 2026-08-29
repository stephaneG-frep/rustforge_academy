import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typographies de RustForge Academy :
/// - Manrope pour l'interface (lisible, moderne, chaleureuse).
/// - JetBrains Mono pour le code (excellente lisibilité, chasse fixe).
abstract final class AppTypography {
  static TextTheme textTheme(TextTheme base, Color onSurface) {
    return GoogleFonts.manropeTextTheme(base).apply(
      bodyColor: onSurface,
      displayColor: onSurface,
    );
  }

  static TextStyle codeStyle({double fontSize = 14, Color? color}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      height: 1.5,
      color: color,
    );
  }
}
