import '../../../domain/models/exercise.dart';
import 'exercise_builders.dart';

/// Exercices d'entraînement supplémentaires du niveau 17 (2 par leçon).
final exercisesLevel17Bis = <Exercise>[
  // l-17-1-1 — Cargo.toml et dépendances
  Exercise(
    id: 'ex-l-17-1-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-17',
    lessonId: 'l-17-1-1',
    title: "Les versions acceptées par \"1.4\"",
    prompt: "Avec regex = \"1.4\" dans [dependencies], laquelle de ces versions Cargo peut-il choisir ?",
    choices: const [
      "1.9.3",
      "1.3.9",
      "2.0.0",
      "Uniquement 1.4.0, exactement",
    ],
    correctAnswer: "1.9.3",
    explanation: "\"1.4\" signifie ^1.4 : toute version à partir de 1.4.0 et strictement inférieure à 2.0.0.",
    detailedCorrection:
        "Selon le versionnage sémantique, une version mineure plus récente (1.5, 1.9…) reste compatible : Cargo peut donc prendre 1.9.3. 1.3.9 est trop ancienne, car elle peut manquer de fonctions apparues en 1.4. 2.0.0 est une version majeure, susceptible de casser l'API : elle n'est jamais choisie automatiquement. Pour imposer une version exacte, on écrirait \"=1.4.0\", ce qui est rarement souhaitable.",
  ),
  Exercise(
    id: 'ex-l-17-1-1-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-17',
    lessonId: 'l-17-1-1',
    title: "Une dépendance au mauvais endroit",
    prompt: "criterion ne sert qu'aux benchmarks de ce projet. Qu'est-ce qui ne va pas dans ce Cargo.toml ?",
    codeSnippet: r'''[package]
name = "convertisseur"
version = "0.1.0"
edition = "2021"

[dependencies]
serde = "1"
criterion = "0.5"''',
    correctAnswer: "criterion est dans [dependencies] : il est compilé avec le code de production. Il doit aller dans [dev-dependencies], qui ne sert qu'aux tests, exemples et benchmarks.",
    explanation: "[dev-dependencies] n'est utilisé que par cargo test et cargo bench, jamais par le binaire final.",
    detailedCorrection:
        "Le fichier est valide, mais mal organisé : tout ce qui est dans [dependencies] est compilé et lié au crate, et devient une dépendance pour quiconque l'utilise. criterion alourdit donc la compilation et la chaîne de dépendances sans rien apporter au programme. On déplace la ligne sous une section [dev-dependencies] : les benchmarks y ont toujours accès, mais le build de production l'ignore.",
  ),

  // l-17-1-2 — Features et profiles
  Exercise(
    id: 'ex-l-17-1-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-17',
    lessonId: 'l-17-1-2',
    title: "Activer une feature",
    prompt: "Le code contient #[cfg(feature = \"couleurs\")] fn colorer() { ... }. Quelle commande compile le binaire en incluant cette fonction ?",
    choices: const [
      "cargo build --features couleurs",
      "cargo build --release",
      "cargo build --cfg couleurs",
      "cargo build -- couleurs",
    ],
    correctAnswer: "cargo build --features couleurs",
    explanation: "--features active une ou plusieurs features déclarées dans la section [features] du Cargo.toml.",
    detailedCorrection:
        "La feature doit être déclarée dans Cargo.toml, par exemple couleurs = []. cargo build --features couleurs l'active, et le code marqué #[cfg(feature = \"couleurs\")] est alors compilé ; sinon il est purement absent du binaire. --release change le profil d'optimisation, pas les features. Pour l'activer par défaut, on écrit default = [\"couleurs\"] dans [features].",
  ),
  Exercise(
    id: 'ex-l-17-1-2-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-17',
    lessonId: 'l-17-1-2',
    title: "Une feature qui en active une autre",
    prompt: "Complétez la ligne pour que la feature avance active automatiquement la feature couleurs.",
    codeSnippet: r'''[features]
couleurs = []
avance = ___''',
    correctAnswer: "avance = [\"couleurs\"]",
    explanation: "La liste d'une feature énumère les autres features (ou dépendances optionnelles) qu'elle active.",
    detailedCorrection:
        "couleurs = [] déclare une feature qui n'active rien d'autre. avance = [\"couleurs\"] signifie : activer avance active aussi couleurs. cargo build --features avance compile donc le code des deux features. Les features doivent rester additives : en activer une ne doit jamais retirer une fonctionnalité, car Cargo fusionne les features demandées par tous les crates qui dépendent du vôtre.",
  ),

  // l-17-2-1 — Workspaces
  Exercise(
    id: 'ex-l-17-2-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-17',
    lessonId: 'l-17-2-1',
    title: "Déclarer les membres d'un workspace",
    prompt: "Le dossier racine contient core/ et cli/, chacun avec son Cargo.toml. Complétez le Cargo.toml racine.",
    codeSnippet: r'''[workspace]
resolver = "2"
members = ___''',
    correctAnswer: "members = [\"core\", \"cli\"]",
    explanation: "members liste les dossiers des crates du workspace, relativement au Cargo.toml racine.",
    detailedCorrection:
        "Le Cargo.toml racine d'un workspace virtuel n'a pas de section [package] : il déclare seulement [workspace]. members = [\"core\", \"cli\"] indique à Cargo quels crates en font partie. Ils partagent alors un Cargo.lock et un dossier target/ uniques, et cargo build à la racine compile les deux. On peut aussi utiliser un motif, comme members = [\"crates/*\"].",
  ),
  Exercise(
    id: 'ex-l-17-2-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-17',
    lessonId: 'l-17-2-1',
    title: "Tester un seul membre",
    prompt: "Dans un workspace contenant les crates core et cli, comment lancer uniquement les tests de core depuis la racine ?",
    choices: const [
      "cargo test -p core",
      "cargo test core",
      "cargo test --workspace",
      "cargo test --lib",
    ],
    correctAnswer: "cargo test -p core",
    explanation: "-p (ou --package) cible un membre précis du workspace.",
    detailedCorrection:
        "cargo test -p core compile et teste seulement le crate core, et ses dépendances si besoin. cargo test core filtre les tests par nom dans tout le workspace : ce n'est pas la même chose. --workspace teste tous les membres. --lib se limite aux tests de bibliothèque, mais pour tous les crates sélectionnés.",
  ),

  // l-17-2-2 — Documentation et publication
  Exercise(
    id: 'ex-l-17-2-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-17',
    lessonId: 'l-17-2-2',
    title: "/// ou //! ?",
    prompt: "En tout début de src/lib.rs, on veut écrire la page d'accueil de la documentation du crate. Quelle forme de commentaire utiliser ?",
    choices: const [
      "//! Ce crate convertit des unités de mesure.",
      "/// Ce crate convertit des unités de mesure.",
      "// Ce crate convertit des unités de mesure.",
      "/* Ce crate convertit des unités de mesure. */",
    ],
    correctAnswer: "//! Ce crate convertit des unités de mesure.",
    explanation: "//! documente l'élément qui CONTIENT le commentaire : ici, le crate entier.",
    detailedCorrection:
        "/// documente l'élément qui suit (une fonction, une struct…). //! documente l'élément englobant : placé en tête de lib.rs, il devient la page d'accueil générée par cargo doc. Les commentaires // et /* */ ordinaires sont ignorés par cargo doc. Les deux formes de documentation acceptent le Markdown et les exemples de code.",
  ),
  Exercise(
    id: 'ex-l-17-2-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-17',
    lessonId: 'l-17-2-2',
    title: "Les exemples de la documentation",
    prompt: "Vrai ou faux ? Un exemple de code placé dans un commentaire /// d'une bibliothèque est compilé et exécuté par cargo test.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Ce sont les doctests : la documentation reste vérifiée à chaque cargo test.",
    detailedCorrection:
        "C'est vrai. cargo test extrait chaque bloc de code des commentaires de documentation, le compile comme un petit programme et l'exécute ; un assert_eq! qui échoue fait échouer le doctest. Une documentation obsolète est ainsi détectée immédiatement. On peut marquer un bloc ```ignore pour ne pas l'exécuter, ou ```no_run pour le compiler sans le lancer.",
  ),

  // l-17-3-1 — Qu'est-ce qu'un crate ?
  Exercise(
    id: 'ex-l-17-3-1-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-17',
    lessonId: 'l-17-3-1',
    title: "Deux bibliothèques dans un package",
    prompt: "Vrai ou faux ? Un même package Cargo peut contenir deux crates bibliothèques.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Un package contient au plus un crate bibliothèque, mais autant de crates binaires que l'on veut.",
    detailedCorrection:
        "C'est faux. Un package a au plus une racine de bibliothèque, src/lib.rs. Il peut en revanche avoir plusieurs binaires : src/main.rs, plus un par fichier de src/bin/. Pour avoir deux bibliothèques, on crée deux packages, souvent réunis dans un workspace.",
  ),
  Exercise(
    id: 'ex-l-17-3-1-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-17',
    lessonId: 'l-17-3-1',
    title: "Un binaire sans point d'entrée",
    prompt: "Le fichier src/bin/nettoyer.rs fait échouer cargo build. Trouvez l'erreur.",
    codeSnippet: r'''// src/bin/nettoyer.rs
use mon_outil::supprimer_temporaires;

pub fn lancer() {
    supprimer_temporaires();
}''',
    correctAnswer: "Chaque fichier de src/bin/ est un crate binaire et doit avoir une fonction main (error[E0601]: `main` function not found in crate `nettoyer`). Il faut renommer lancer en fn main().",
    explanation: "Un crate binaire commence toujours son exécution par fn main.",
    detailedCorrection:
        "Cargo compile src/bin/nettoyer.rs comme un binaire séparé, nommé nettoyer, qu'on lance avec cargo run --bin nettoyer. Sans fn main, il n'a pas de point d'entrée. Le use mon_outil::... est correct : chaque binaire du package peut utiliser la bibliothèque src/lib.rs par le nom du package. Si ce fichier ne devait être qu'un module, il faudrait le placer ailleurs, par exemple dans src/nettoyer.rs.",
  ),

  // l-17-3-2 — Publier une crate
  remettreEnOrdre(
    id: 'ex-l-17-3-2-b',
    levelId: 'niveau-17',
    lessonId: 'l-17-3-2',
    title: "Les étapes d'une publication",
    prompt: "Remettez dans l'ordre ces étapes pour publier une nouvelle version d'une crate, puis réagir à un bug grave découvert ensuite.",
    lines: const [
      "Renseigner license, description et la nouvelle version dans Cargo.toml",
      "cargo package --list pour vérifier les fichiers embarqués",
      "cargo publish --dry-run pour simuler la publication",
      "cargo publish pour envoyer la version sur crates.io",
      "cargo yank --version x.y.z si un bug grave est découvert",
    ],
    explanation: "On prépare les métadonnées, on vérifie le contenu, on simule, on publie ; le yank n'intervient qu'après coup.",
    detailedCorrection:
        "Sans license et description, cargo publish refuse. cargo package --list montre les fichiers qui partiront dans l'archive : c'est le moment de repérer un fichier sensible ou inutile. --dry-run construit et vérifie le paquet sans rien envoyer. Une fois publiée, une version est immuable : en cas de problème, cargo yank empêche les nouveaux projets de la choisir, sans casser ceux qui l'ont déjà dans leur Cargo.lock.",
  ),
  Exercise(
    id: 'ex-l-17-3-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-17',
    lessonId: 'l-17-3-2',
    title: "L'effet de cargo yank",
    prompt: "Vous avez « yanké » la version 1.2.0 de votre crate. Que se passe-t-il ?",
    choices: const [
      "Les nouveaux projets ne la choisissent plus, mais ceux dont le Cargo.lock la référence peuvent toujours la télécharger",
      "La version est définitivement supprimée de crates.io",
      "Tous les projets qui l'utilisent cessent de compiler",
      "Le numéro 1.2.0 peut être réutilisé pour une nouvelle publication",
    ],
    correctAnswer: "Les nouveaux projets ne la choisissent plus, mais ceux dont le Cargo.lock la référence peuvent toujours la télécharger",
    explanation: "yank retire la version de la résolution, sans la supprimer.",
    detailedCorrection:
        "crates.io ne supprime jamais une version publiée, afin de ne casser aucun build existant. Une version yankée est ignorée quand Cargo choisit une version pour un nouveau projet ou une mise à jour, mais reste téléchargeable pour un Cargo.lock qui la mentionne déjà. Le numéro ne peut jamais être réutilisé : on publie une correction en 1.2.1. cargo yank --undo annule un yank.",
  ),
];
