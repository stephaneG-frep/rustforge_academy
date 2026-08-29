/// Une entrée de la bibliothèque « Explique-moi cette erreur ».
class RustErrorEntry {
  const RustErrorEntry({
    required this.id,
    required this.originalMessage,
    required this.pedagogicalTranslation,
    required this.cause,
    required this.wrongExample,
    required this.fix,
    required this.correctExample,
    required this.visualExplanation,
  });

  final String id;

  /// Message d'erreur original tel qu'affiché par rustc.
  final String originalMessage;

  /// Traduction pédagogique en français simple.
  final String pedagogicalTranslation;

  /// Cause profonde de l'erreur.
  final String cause;

  /// Exemple de code qui déclenche l'erreur.
  final String wrongExample;

  /// Comment corriger, en une phrase.
  final String fix;

  /// Exemple de code corrigé.
  final String correctExample;

  /// Explication visuelle (schéma texte) du problème.
  final String visualExplanation;
}
