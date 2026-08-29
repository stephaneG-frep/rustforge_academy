/// Résultat retourné par un [PlaygroundService].
class PlaygroundResult {
  const PlaygroundResult({
    required this.output,
    required this.isSimulated,
    required this.success,
  });

  /// Texte affiché dans la console du Playground.
  final String output;

  /// Toujours vrai pour le moteur local : aucun code n'est réellement
  /// compilé ni exécuté. L'UI doit afficher un avertissement clair.
  final bool isSimulated;

  final bool success;
}

/// Interface abstraite du moteur d'exécution du Playground.
///
/// RustForge Academy fonctionne hors ligne : par défaut, [LocalPlaygroundService]
/// fournit une simulation pédagogique (reconnaissance de motifs simples).
/// Une future implémentation pourrait déléguer à un moteur externe (API de
/// compilation en ligne) sans changer le reste de l'application.
abstract class PlaygroundService {
  Future<PlaygroundResult> run(String code);

  String get engineName;
}
