/// Une entrée de l'aide-mémoire Rust (section Référence).
class ReferenceEntry {
  const ReferenceEntry({
    required this.id,
    required this.category,
    required this.title,
    required this.syntax,
    required this.description,
    required this.example,
  });

  final String id;
  final String category;
  final String title;

  /// Syntaxe générique (ex. `let mut nom: Type = valeur;`).
  final String syntax;
  final String description;
  final String example;
}
