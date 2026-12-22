import 'dart:io';

/// Sous Linux, les données vont dans `$XDG_DATA_HOME/rustforge_academy`
/// (par défaut `~/.local/share/rustforge_academy`) plutôt que dans
/// `~/Documents`, où Hive les placerait sinon.
///
/// Renvoie null sur les autres plateformes : Android et iOS gardent
/// l'emplacement historique, pour ne pas perdre la progression existante.
String? desktopStorageDir() {
  if (!Platform.isLinux) return null;
  final env = Platform.environment;
  final xdg = env['XDG_DATA_HOME'];
  final home = env['HOME'];
  final base = (xdg != null && xdg.isNotEmpty) ? xdg : (home == null ? null : '$home/.local/share');
  if (base == null) return null;
  final dir = Directory('$base/rustforge_academy')..createSync(recursive: true);
  return dir.path;
}
