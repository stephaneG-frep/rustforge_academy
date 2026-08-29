/// Un exemple de code commenté, avec explication ligne par ligne.
class CodeExample {
  const CodeExample({
    required this.code,
    this.caption,
    this.lineNotes = const [],
  });

  /// Code Rust affiché avec coloration et numéros de ligne.
  final String code;

  /// Légende courte au-dessus de l'exemple.
  final String? caption;

  /// Explications ligne par ligne (numéro de ligne 1-indexé -> explication).
  final List<LineNote> lineNotes;
}

class LineNote {
  const LineNote({required this.line, required this.explanation});

  final int line;
  final String explanation;
}

/// Une leçon complète, structurée selon la pédagogie RustForge :
/// objectif, introduction, explication, analogie, exemple commenté,
/// points clés, pièges, erreurs courantes, conseil pro, exercice, résumé.
class Lesson {
  const Lesson({
    required this.id,
    required this.chapterId,
    required this.title,
    required this.objective,
    required this.estimatedMinutes,
    required this.introduction,
    required this.explanation,
    required this.analogy,
    required this.codeExample,
    required this.keyPoints,
    required this.warnings,
    required this.commonMistakes,
    required this.devTip,
    required this.exerciseId,
    required this.correction,
    required this.summary,
    this.diagram,
  });

  final String id;
  final String chapterId;
  final String title;
  final String objective;
  final int estimatedMinutes;

  /// Introduction simple, en une à deux phrases.
  final String introduction;

  /// Explication détaillée, découpée en paragraphes courts.
  final List<String> explanation;

  /// Analogie pour ancrer le concept dans du concret.
  final String analogy;

  final CodeExample codeExample;

  /// Bloc « À retenir ».
  final List<String> keyPoints;

  /// Bloc « Attention ».
  final List<String> warnings;

  /// Erreurs courantes rencontrées par les débutants.
  final List<String> commonMistakes;

  /// Conseil de développeur expérimenté.
  final String devTip;

  /// Exercice associé (référence vers le catalogue d'exercices).
  final String exerciseId;

  /// Correction textuelle de l'exercice associé, en complément
  /// de l'explication déjà fournie sur la fiche exercice.
  final String correction;

  /// Mini résumé de fin de leçon.
  final String summary;

  /// Schéma textuel optionnel (ex. mouvement d'ownership).
  final String? diagram;
}

/// Un chapitre regroupe plusieurs leçons sur un même sous-thème.
class Chapter {
  const Chapter({
    required this.id,
    required this.levelId,
    required this.title,
    required this.description,
    required this.lessons,
  });

  final String id;
  final String levelId;
  final String title;
  final String description;
  final List<Lesson> lessons;

  int get lessonCount => lessons.length;
}

/// Un niveau de la formation (Niveau 1 à 20).
class LearningLevel {
  const LearningLevel({
    required this.id,
    required this.index,
    required this.title,
    required this.subtitle,
    required this.chapters,
  });

  final String id;
  final int index;
  final String title;
  final String subtitle;
  final List<Chapter> chapters;

  List<Lesson> get allLessons => chapters.expand((c) => c.lessons).toList();

  int get lessonCount => allLessons.length;
}
