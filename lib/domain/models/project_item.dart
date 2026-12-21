/// Un mini-projet progressif (1. Hello Rust -> 20. Projet final).
class ProjectItem {
  const ProjectItem({
    required this.id,
    required this.index,
    required this.title,
    required this.difficulty,
    required this.recommendedLevel,
    required this.objective,
    required this.skills,
    required this.steps,
    required this.hints,
    required this.solutionCode,
    required this.explanation,
    required this.challenges,
  });

  /// Identifiant stable, utilisé pour enregistrer la progression : ne jamais
  /// le modifier, même si le projet change de place dans la liste.
  final String id;
  final int index;
  final String title;

  /// 1 (découverte) à 5 (professionnel).
  final int difficulty;

  /// Numéro du niveau du parcours après lequel le projet devient faisable.
  final int recommendedLevel;
  final String objective;
  final List<String> skills;
  final List<String> steps;
  final List<String> hints;
  final String solutionCode;
  final String explanation;

  /// Défis facultatifs « Pour aller plus loin ».
  final List<String> challenges;
}
