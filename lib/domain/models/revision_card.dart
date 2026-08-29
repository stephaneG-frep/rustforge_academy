/// Une fiche de révision rapide (« X en 30 secondes »).
class RevisionCard {
  const RevisionCard({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.keyPoints,
    this.miniExample,
  });

  final String id;
  final String title;
  final String category;

  /// Résumé ultra-condensé, lisible en 30 secondes.
  final String summary;
  final List<String> keyPoints;
  final String? miniExample;
}
