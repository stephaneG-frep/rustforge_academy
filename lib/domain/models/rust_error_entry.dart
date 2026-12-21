/// Une entrée de la bibliothèque « Explique-moi cette erreur ».
class RustErrorEntry {
  const RustErrorEntry({
    required this.id,
    required this.code,
    required this.title,
    required this.category,
    required this.originalMessage,
    required this.pedagogicalTranslation,
    required this.cause,
    required this.wrongExample,
    required this.fix,
    required this.correctExample,
    required this.visualExplanation,
  });

  /// Identifiant stable, utilisé dans l'adresse de la fiche : ne jamais le changer.
  final String id;

  /// Code du compilateur (ex. « E0382 »), ou libellé court pour les erreurs
  /// sans code : « lifetime » ou « panic » pour une erreur à l'exécution.
  final String code;

  /// Titre court, en français, de la situation (ex. « Valeur utilisée après un déplacement »).
  final String title;

  /// Famille d'erreurs, pour le filtre de la liste.
  final String category;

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
