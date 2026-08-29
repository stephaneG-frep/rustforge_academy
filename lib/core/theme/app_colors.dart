import 'package:flutter/material.dart';

/// Palette originale de RustForge Academy : forge, métal et cuivre.
/// Volontairement distincte du branding officiel de Rust.
abstract final class AppColors {
  // Cuivre / braise — couleur de marque.
  static const copper = Color(0xFFC96A3C);
  static const copperLight = Color(0xFFE08A5B);
  static const copperDark = Color(0xFF9C4E28);

  // Orange brûlé — accents d'action et de progression.
  static const ember = Color(0xFFE0682A);
  static const emberLight = Color(0xFFFF9B57);

  // Charbon / acier — surfaces sombres.
  static const charcoal = Color(0xFF1B1B1F);
  static const charcoalDeep = Color(0xFF121215);
  static const steel = Color(0xFF2C2D33);
  static const steelLight = Color(0xFF3F4149);

  // Crème — surfaces claires.
  static const cream = Color(0xFFFBF6EF);
  static const creamDeep = Color(0xFFF2EAD9);

  // États sémantiques.
  static const success = Color(0xFF4C9A6A);
  static const warning = Color(0xFFD8A036);
  static const danger = Color(0xFFC94F4F);
  static const info = Color(0xFF4A8FBF);

  // Grades de progression (Apprenti → Maître Rust).
  static const gradeApprenti = Color(0xFF8A8F98);
  static const gradeForgeron = Color(0xFFA9673A);
  static const gradeArtisan = Color(0xFFC96A3C);
  static const gradeIngenieur = Color(0xFF4A8FBF);
  static const gradeMaitre = Color(0xFFE0682A);
}
