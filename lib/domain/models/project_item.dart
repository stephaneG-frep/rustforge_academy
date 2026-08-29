/// Un mini-projet progressif (1. Hello Rust -> 15. Projet final).
class ProjectItem {
  const ProjectItem({
    required this.id,
    required this.index,
    required this.title,
    required this.difficulty,
    required this.objective,
    required this.skills,
    required this.steps,
    required this.hints,
    required this.solutionCode,
    required this.explanation,
  });

  final String id;
  final int index;
  final String title;

  /// 1 (découverte) à 5 (professionnel).
  final int difficulty;
  final String objective;
  final List<String> skills;
  final List<String> steps;
  final List<String> hints;
  final String solutionCode;
  final String explanation;
}
