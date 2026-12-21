/// Une fiche de révision rapide (« X en 30 secondes »).
class RevisionCard {
  const RevisionCard({
    required this.id,
    required this.level,
    required this.title,
    required this.category,
    required this.summary,
    required this.keyPoints,
    this.miniExample,
  });

  final String id;

  /// Niveau du parcours (1 à 20) auquel la fiche se rattache.
  final int level;
  final String title;
  final String category;

  /// Résumé ultra-condensé, lisible en 30 secondes.
  final String summary;
  final List<String> keyPoints;
  final String? miniExample;
}
