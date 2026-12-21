# Architecture — RustForge Academy

## Vue d'ensemble

L'application suit une architecture en couches, inspirée d'une architecture propre simplifiée, adaptée à la taille du projet :

```
UI (features/*)  →  providers (Riverpod)  →  repositories  →  catalogues (données) / Hive (persistance)
                                            →  services (PlaygroundService)
```

Les widgets ne lisent **jamais** directement un catalogue ou une boîte Hive : ils passent systématiquement par un repository exposé via un provider Riverpod. Cela garde la couche présentation totalement découplée de la façon dont le contenu est stocké.

## Dossiers

### `lib/core/`
Code transverse, sans dépendance au contenu pédagogique :
- `theme/` — palette (`app_colors.dart`), typographies (`app_typography.dart`), `ThemeData` clair/sombre (`app_theme.dart`).
- `router/app_router.dart` — configuration go_router (`StatefulShellRoute.indexedStack` pour la barre de navigation).
- `storage/hive_boxes.dart` — initialisation et accès aux 3 boîtes Hive (`progress`, `settings`, `snippets`).
- `utils/progress_calculator.dart` — calculs de pourcentage de progression, purs et testables.

### `lib/domain/models/`
Modèles de données immuables, sans logique de présentation ni de persistance :
- `lesson.dart` — `LearningLevel`, `Chapter`, `Lesson`, `CodeExample`, `LineNote`.
- `exercise.dart` — `Exercise`, `ExerciseType` (9 formats).
- `rust_error_entry.dart`, `revision_card.dart`, `reference_entry.dart`, `project_item.dart`.
- `user_progress.dart` — état de progression utilisateur (immuable, `copyWith`), `RustGrade`.
- `app_settings.dart`, `playground_snippet.dart`.

### `lib/data/`
- `catalogs/` — **le contenu pédagogique lui-même**, en Dart pur (`final level01 = LearningLevel(...)`, etc.), un fichier par niveau (`catalogs/levels/levelNN.dart`) et par lot d'exercices (`catalogs/exercises/exercises_levelNN.dart`), agrégés dans `levels_catalog.dart` et `exercises_catalog.dart`. Les catalogues transverses (`errors_catalog.dart`, `revision_catalog.dart`, `reference_catalog.dart`, `projects_catalog.dart`, `playground_examples_catalog.dart`) suivent le même principe.

  *Choix technique* : le contenu est en Dart plutôt qu'en JSON/Markdown chargé en asset. Ce choix a été fait pour éviter tout risque de désérialisation silencieusement invalide sur un volume de contenu important (plus de 100 leçons et exercices) : toute erreur de structure est détectée par le compilateur Dart (donc par `flutter analyze`), pas seulement à l'exécution. Le contenu reste néanmoins strictement séparé de la couche présentation (aucun widget dans `catalogs/`), ce qui satisfait l'objectif de séparation données/interface tout en gardant une vraie garantie de fiabilité.

- `repositories/` — `ContentRepository` (lecture des catalogues, recherche), `ProgressRepository`, `SettingsRepository`, `SnippetRepository` (lecture/écriture Hive, sérialisées en `Map<String, dynamic>` pour éviter tout générateur de code).
- `services/playground_service.dart` — interface abstraite `PlaygroundService` ; `LocalPlaygroundService` en est l'implémentation par défaut : un interpréteur pédagogique minimal (variables, arithmétique, `println!`, boucles `for` sur intervalle), clairement étiqueté comme simulation. Cette abstraction permet de brancher plus tard un moteur externe (API de compilation) sans changer un seul écran.
- `providers/repository_providers.dart` — expose chaque repository/service comme `Provider` Riverpod.

### `lib/features/`
Un dossier par section fonctionnelle (`home`, `courses`, `exercises`, `playground`, `revision`, `reference`, `errors`, `progress`, `settings`, `more`), chacun avec un sous-dossier `presentation/` contenant les écrans et, le cas échéant, un `*_controller.dart` (`Notifier` Riverpod) :
- `progress/presentation/progress_controller.dart` — seul point d'écriture de la progression utilisateur.
- `settings/presentation/settings_controller.dart` — réglages (thème, taille de texte, animations).
- `playground/presentation/snippets_controller.dart` — CRUD des snippets sauvegardés.

### `lib/shared/`
Widgets réutilisables indépendants de tout contenu métier : `kit.dart` (`SectionCard`, `StatTile`, `CalloutBox`, `BadgeChip`, `EmptyState`, `LabeledProgressBar`, `confirmDialog`), `code_block.dart` (bloc de code avec numéros de ligne et coloration syntaxique légère par regex), `forge_logo.dart` (logo original en `CustomPainter`), et `presentation/app_shell.dart` (la coquille de navigation).

## Navigation

La barre de navigation principale (Material 3 `NavigationBar`) présente **5 destinations** : Accueil, Cours, Exercices, Playground, Plus. Les sections Révisions, Référence, Progression et Paramètres — ainsi que la bibliothèque d'erreurs — sont regroupées sous « Plus ».

*Pourquoi pas 8 onglets en bas ?* Le cahier des charges liste 8 sections, mais 8 icônes dans une barre de navigation mobile sont illisibles et pénibles à toucher avec le pouce. Le regroupement sous « Plus » (accessible en un tap) garde une UI confortable sur smartphone sans rien retirer fonctionnellement — chaque section reste à 1 ou 2 taps de n'importe quel écran, et l'accueil propose des raccourcis directs vers Révisions et Playground.

`go_router` est configuré avec `StatefulShellRoute.indexedStack` : chaque branche conserve son état de navigation (pile d'écrans, scroll) quand on change d'onglet.

## Gestion d'état

Riverpod (`NotifierProvider` pour l'état mutable, `Provider` pour les dépendances). Les écrans sont des `ConsumerWidget` / `ConsumerStatefulWidget`. Il n'y a pas de couche BLoC ou de gestion d'état supplémentaire : la taille de l'application ne le justifie pas.

## Persistance locale

Trois boîtes Hive, ouvertes une fois au démarrage (`HiveBoxes.init()` dans `main.dart`) :
- `rustforge_progress` — leçons terminées, résultats d'exercices, favoris, historique de révision, projets réalisés, série (streak).
- `rustforge_settings` — thème, échelle de texte, animations.
- `rustforge_snippets` — snippets du Playground.

Le stockage utilise Hive CE (`hive_ce`), fork maintenu de Hive dont le format de fichier est compatible : les données existantes sont relues telles quelles.

Aucune donnée ne quitte l'appareil : il n'y a aucun appel réseau dans l'application. Les polices (Manrope, JetBrains Mono) sont embarquées dans `assets/fonts/` et leurs licences OFL enregistrées au démarrage (`LicenseRegistry`, dans `main.dart`).

## Tests

- `test/domain/` — logique pure (calcul de progression, grades).
- `test/data/` — intégrité du contenu pédagogique (tous les catalogues, cohérence des références leçon → exercice, unicité des identifiants) et persistance Hive (round-trip complet, sur une boîte isolée dans un dossier temporaire).
- `test/widgets/` — navigation entre les 5 sections, bascule de thème, complétion d'une leçon (bout en bout, via `ProviderScope` réel).
