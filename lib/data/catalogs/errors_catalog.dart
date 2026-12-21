import '../../domain/models/rust_error_entry.dart';
import 'errors/errors_ownership.dart';
import 'errors/errors_runtime.dart';
import 'errors/errors_types.dart';

/// Bibliothèque « Explique-moi cette erreur » : les messages du compilateur
/// Rust les plus fréquents, et les paniques courantes à l'exécution,
/// traduits pédagogiquement. L'ordre des catégories suit celui du parcours.
final errorsCatalog = <RustErrorEntry>[
  ...errorsOwnership,
  ...errorsTypes,
  ...errorsRuntime,
];
