/// Dossier de données sur ordinateur (null ailleurs : mobile et web gardent
/// l'emplacement par défaut de Hive).
library;

export 'desktop_storage_dir_stub.dart' if (dart.library.io) 'desktop_storage_dir_io.dart';
