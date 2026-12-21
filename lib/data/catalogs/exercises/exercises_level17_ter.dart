import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 17 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel17Ter = <Exercise>[
  // l-17-4-1 — Les scripts de build
  Exercise(
    id: 'ex-l-17-4-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-17',
    lessonId: 'l-17-4-1',
    title: 'Où écrire le code généré ?',
    prompt: "Un script build.rs génère un fichier Rust à partir d'un fichier de données. Où doit-il l'écrire ?",
    choices: const [
      'Dans le dossier indiqué par la variable d\'environnement OUT_DIR',
      'Dans src/, à côté de main.rs',
      'À la racine du package, à côté de Cargo.toml',
      'Dans le dossier temporaire du système',
    ],
    correctAnswer: 'Dans le dossier indiqué par la variable d\'environnement OUT_DIR',
    explanation: "OUT_DIR est le dossier que Cargo réserve aux fichiers générés par le script de build.",
    detailedCorrection:
        "Cargo fournit OUT_DIR au script : un dossier situé dans target/, propre à ce package et à cette configuration de compilation. Le code l'inclut avec include!(concat!(env!(\"OUT_DIR\"), \"/fichier.rs\")). Écrire dans src/ ou à la racine modifierait les sources du projet, qui pourraient être publiées en lecture seule. Le dossier temporaire du système n'est pas lié à la compilation et peut être vidé à tout moment.",
  ),
  Exercise(
    id: 'ex-l-17-4-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-17',
    lessonId: 'l-17-4-1',
    title: 'Des données qui ne se mettent pas à jour',
    prompt: "Ce script génère une table à partir de data/pays.csv. Quand on modifie le CSV puis qu'on relance cargo build, le programme utilise toujours l'ancienne table. Quelle est l'erreur ?",
    codeSnippet: r'''use std::{env, fs, path::Path};

fn main() {
    println!("cargo::rerun-if-changed=build.rs");
    let csv = fs::read_to_string("data/pays.csv").unwrap();
    let nombre = csv.lines().count();
    let code = format!("pub const NB_PAYS: usize = {nombre};");
    let dossier = env::var("OUT_DIR").unwrap();
    fs::write(Path::new(&dossier).join("pays.rs"), code).unwrap();
}''',
    correctAnswer: "Avec une instruction rerun-if-changed, Cargo ne relance le script que si les fichiers listés changent, ici seulement build.rs. Il faut ajouter println!(\"cargo::rerun-if-changed=data/pays.csv\");.",
    explanation: "Dès qu'un rerun-if-changed est présent, Cargo ne surveille plus que les fichiers explicitement listés.",
    detailedCorrection:
        "Sans aucune instruction rerun-if-changed, Cargo relancerait le script à chaque modification d'un fichier du package, CSV compris. Mais dès qu'une instruction est présente, seule la liste déclarée compte : ici, seul build.rs. Le CSV est une entrée du script, il doit donc être déclaré lui aussi. Chaque fichier lu par le script de build doit apparaître dans un rerun-if-changed.",
  ),
  Exercise(
    id: 'ex-l-17-4-1-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-17',
    lessonId: 'l-17-4-1',
    title: 'Transmettre une valeur au programme',
    prompt: "Complétez l'instruction pour que le programme puisse lire la valeur avec env!(\"COMMIT\").",
    codeSnippet: r'''fn main() {
    let commit = "a1b2c3d";
    println!("cargo::___=COMMIT={commit}");
}''',
    correctAnswer: "rustc-env",
    explanation: "cargo::rustc-env=NOM=valeur définit une variable d'environnement pour la compilation du package.",
    detailedCorrection:
        "L'instruction cargo::rustc-env=COMMIT=a1b2c3d demande à Cargo de définir la variable COMMIT lors de la compilation du package. env!(\"COMMIT\") la lit à la compilation et l'intègre dans l'exécutable sous forme de &'static str. Si la variable n'était pas définie, env! provoquerait une erreur de compilation ; option_env! renverrait None.",
  ),

  // l-17-4-2 — Configurer les lints
  Exercise(
    id: 'ex-l-17-4-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-17',
    lessonId: 'l-17-4-2',
    title: 'allow ou expect ?',
    prompt: "Quelle est la différence entre #[allow(dead_code)] et #[expect(dead_code)] sur une fonction ?",
    choices: const [
      'expect signale un avertissement si le lint ne se déclenche plus',
      'expect transforme le lint en erreur',
      'allow ne fonctionne que sur les lints de clippy',
      'Aucune : ce sont deux noms pour le même attribut',
    ],
    correctAnswer: 'expect signale un avertissement si le lint ne se déclenche plus',
    explanation: "expect fait taire le lint comme allow, mais signale à son tour quand l'exception devient inutile.",
    detailedCorrection:
        "Les deux attributs font taire l'avertissement dead_code. Mais si la fonction finit par être utilisée, #[allow] reste dans le code sans raison, alors que #[expect] produit l'avertissement « this lint expectation is unfulfilled » : on sait qu'il faut le retirer. Aucun des deux ne transforme le lint en erreur (c'est deny), et les deux acceptent les lints de rustc comme ceux de clippy.",
  ),
  Exercise(
    id: 'ex-l-17-4-2-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-17',
    lessonId: 'l-17-4-2',
    title: 'Contourner forbid',
    prompt: "Vrai ou faux ? Si Cargo.toml contient unsafe_code = \"forbid\", un #[allow(unsafe_code)] sur une fonction permet quand même d'y écrire du code unsafe.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "forbid est le niveau le plus strict : il ne peut pas être rétabli localement par allow.",
    detailedCorrection:
        "C'est faux. deny fait d'un lint une erreur, mais un #[allow] local peut l'annuler. forbid va plus loin : tout #[allow] contraire provoque lui-même une erreur. C'est le bon niveau pour une règle qui ne doit souffrir aucune exception, comme l'interdiction du code unsafe dans une crate qui n'en a pas besoin.",
  ),
  Exercise(
    id: 'ex-l-17-4-2-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-17',
    lessonId: 'l-17-4-2',
    title: 'Interdire unwrap',
    prompt: "Complétez le nom de la section de Cargo.toml pour que l'utilisation de unwrap provoque une erreur lors de cargo clippy.",
    codeSnippet: r'''[lints.___]
unwrap_used = "deny"''',
    correctAnswer: "clippy",
    explanation: "Les lints de clippy se règlent dans [lints.clippy], ceux du compilateur dans [lints.rust].",
    detailedCorrection:
        "unwrap_used est un lint de clippy, désactivé par défaut. Dans [lints.clippy], le niveau deny en fait une erreur lors de cargo clippy : chaque unwrap doit alors être remplacé par une gestion d'erreur explicite, ou justifié localement avec #[expect(clippy::unwrap_used, reason = \"…\")]. Ce réglage ne concerne que clippy : cargo build ne le vérifie pas.",
  ),
];
