/// Les différents formats d'exercice proposés par RustForge Academy.
enum ExerciseType {
  qcm('QCM'),
  vraiFaux('Vrai / Faux'),
  predireSortie('Prédire la sortie'),
  completerCode('Compléter le code'),
  trouverErreur('Trouver l\'erreur'),
  remettreOrdre('Remettre en ordre'),
  choisirType('Choisir le bon type'),
  comprendreErreur('Comprendre une erreur du compilateur'),
  miniProbleme('Mini-problème');

  const ExerciseType(this.label);
  final String label;
}

/// Un exercice, quel que soit son format.
///
/// Selon [type], seuls certains champs sont pertinents :
/// - [choices] pour qcm / vraiFaux / choisirType,
/// - [orderedLines] + [shuffledLines] pour remettreOrdre,
/// - [codeSnippet] pour predireSortie / trouverErreur / completerCode /
///   comprendreErreur / miniProbleme.
class Exercise {
  const Exercise({
    required this.id,
    required this.type,
    required this.levelId,
    required this.title,
    required this.prompt,
    required this.correctAnswer,
    required this.explanation,
    required this.detailedCorrection,
    this.codeSnippet,
    this.choices = const [],
    this.orderedLines = const [],
    this.lessonId,
  });

  final String id;
  final ExerciseType type;

  /// Identifiant du niveau auquel se rattache l'exercice.
  final String levelId;

  /// Leçon d'un exercice d'entraînement supplémentaire. `null` pour
  /// l'exercice principal d'une leçon, déjà désigné par [Lesson.exerciseId].
  final String? lessonId;

  final String title;

  /// Énoncé de l'exercice.
  final String prompt;

  /// Code affiché avec l'énoncé (le cas échéant).
  final String? codeSnippet;

  /// Propositions pour QCM / vrai-faux / choix de type.
  final List<String> choices;

  /// Lignes dans le bon ordre, pour l'exercice « remettre en ordre ».
  /// Elles seront mélangées à l'affichage.
  final List<String> orderedLines;

  /// Réponse correcte :
  /// - qcm / vraiFaux / choisirType : le texte exact de l'un des [choices]
  ///   (pas son index) ;
  /// - remettreOrdre : les [orderedLines] jointes par « | » ;
  /// - autres formats : le texte de la réponse attendue.
  final String correctAnswer;

  /// Explication courte affichée immédiatement après la réponse.
  final String explanation;

  /// Correction détaillée : pourquoi c'est juste, pourquoi les autres
  /// options sont fausses, ce qu'il faut en retenir.
  final String detailedCorrection;
}
