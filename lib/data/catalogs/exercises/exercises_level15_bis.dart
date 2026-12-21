import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 15 (2 par leçon).
final exercisesLevel15Bis = <Exercise>[
  // l-15-1-1 — Lire un fichier
  Exercise(
    id: 'ex-l-15-1-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-15',
    lessonId: 'l-15-1-1',
    title: "? dans un main qui ne renvoie rien",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''use std::fs;

fn main() {
    let contenu = fs::read_to_string("notes.txt")?;
    println!("{}", contenu);
}''',
    correctAnswer: "? ne peut s'utiliser que dans une fonction qui renvoie un Result (ou une Option). Il faut écrire fn main() -> std::io::Result<()> et terminer par Ok(()).",
    explanation: "? propage l'erreur à l'appelant : la fonction doit donc pouvoir renvoyer cette erreur.",
    detailedCorrection:
        "En cas d'échec, ? fait un return Err(e). Or main renvoie () ici : le compilateur refuse (error[E0277]: the `?` operator can only be used in a function that returns `Result` or `Option`). Avec fn main() -> std::io::Result<()>, l'erreur remonte jusqu'au runtime, qui l'affiche et termine le programme avec un code d'erreur. L'autre solution est de traiter le Result avec un match.",
  ),
  Exercise(
    id: 'ex-l-15-1-1-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-15',
    lessonId: 'l-15-1-1',
    title: "Distinguer les erreurs de lecture",
    prompt: "Le fichier config.toml n'existe pas dans le dossier courant. Quelle est la sortie exacte ?",
    codeSnippet: r'''use std::fs;
use std::io::ErrorKind;

fn main() {
    match fs::read_to_string("config.toml") {
        Ok(texte) => println!("{} octets", texte.len()),
        Err(e) if e.kind() == ErrorKind::NotFound => println!("absent, valeurs par défaut"),
        Err(e) => println!("autre erreur : {}", e),
    }
}''',
    correctAnswer: "absent, valeurs par défaut",
    explanation: "Le fichier manquant donne une io::Error de type ErrorKind::NotFound, captée par la deuxième branche.",
    detailedCorrection:
        "read_to_string renvoie Result<String, io::Error>. e.kind() classe l'erreur : NotFound pour un fichier absent, PermissionDenied pour un accès refusé, InvalidData si le contenu n'est pas de l'UTF-8 valide, etc. La garde if permet de traiter le cas « absent » comme normal (on prend des valeurs par défaut) tout en signalant les autres problèmes.",
  ),

  // l-15-1-2 — Écrire et manipuler des chemins
  Exercise(
    id: 'ex-l-15-1-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-15',
    lessonId: 'l-15-1-2',
    title: "Construire un chemin",
    prompt: "Sur Linux, quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use std::path::PathBuf;

fn main() {
    let mut p = PathBuf::from("donnees");
    p.push("2026");
    p.push("notes.txt");
    println!("{}", p.display());
    println!("{:?}", p.extension());
}''',
    correctAnswer: "donnees/2026/notes.txt\nSome(\"txt\")",
    explanation: "push ajoute un composant avec le séparateur du système ; extension() renvoie une Option<&OsStr>.",
    detailedCorrection:
        "PathBuf est au chemin ce que String est au texte : une version possédée et modifiable. push insère le séparateur adapté (/ sur Linux et macOS, \\ sur Windows), ce qui évite de concaténer des chaînes à la main. display() permet d'afficher le chemin avec {}. extension() renvoie Some(\"txt\"), ou None pour un fichier sans extension ; {:?} affiche l'OsStr entre guillemets.",
  ),
  Exercise(
    id: 'ex-l-15-1-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-15',
    lessonId: 'l-15-1-2',
    title: "Ce que fait fs::write",
    prompt: "Vrai ou faux ? fs::write(\"sortie.txt\", \"bonjour\") crée le fichier s'il n'existe pas, et remplace tout son contenu s'il existe déjà.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "fs::write crée ou tronque le fichier, puis écrit tout le contenu.",
    detailedCorrection:
        "C'est vrai : l'ancien contenu est perdu. Pour ajouter à la fin d'un fichier, on utilise OpenOptions::new().append(true).create(true).open(...), puis write_all. Attention aussi : fs::write ne crée pas les dossiers parents. S'ils manquent, il renvoie une erreur NotFound ; on les crée d'abord avec fs::create_dir_all.",
  ),

  // l-15-2-1 — Arguments de la ligne de commande
  Exercise(
    id: 'ex-l-15-2-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-15',
    lessonId: 'l-15-2-1',
    title: "Un programme lancé sans argument",
    prompt: "Ce programme compile, mais il plante quand on le lance avec cargo run sans argument. Trouvez le problème et corrigez-le.",
    codeSnippet: r'''use std::env;

fn main() {
    let args: Vec<String> = env::args().collect();
    let fichier = &args[1];
    println!("Ouverture de {}", fichier);
}''',
    correctAnswer: "Sans argument, args ne contient que le nom du programme : args[1] panique (index out of bounds: the len is 1 but the index is 1). Il faut utiliser args.get(1) et traiter le None, par exemple avec un match ou let Some(fichier) = args.get(1) else { ... }.",
    explanation: "L'indexation [] panique hors des bornes ; get() renvoie une Option.",
    detailedCorrection:
        "args[0] est toujours le chemin du programme ; les arguments de l'utilisateur commencent à l'indice 1. Avec cargo run seul, le Vec a une longueur de 1, et args[1] panique. args.get(1) renvoie None dans ce cas, ce qui permet d'afficher un message d'usage (« usage : programme <fichier> ») et de quitter proprement avec std::process::exit(1).",
  ),
  Exercise(
    id: 'ex-l-15-2-1-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-15',
    lessonId: 'l-15-2-1',
    title: "Un argument avec valeur par défaut",
    prompt: "Complétez la ligne pour récupérer le premier argument de l'utilisateur, ou « monde » s'il n'y en a pas. cargo run doit afficher « Bonjour, monde ! » et cargo run -- Ada « Bonjour, Ada ! ».",
    codeSnippet: r'''use std::env;

fn main() {
    let nom = ___;
    println!("Bonjour, {} !", nom);
}''',
    correctAnswer: "env::args().nth(1).unwrap_or(String::from(\"monde\"))",
    explanation: "nth(1) saute le nom du programme et renvoie une Option<String> ; unwrap_or fournit la valeur par défaut.",
    detailedCorrection:
        "env::args() est un itérateur de String. nth(1) renvoie le deuxième élément, c'est-à-dire le premier argument de l'utilisateur, ou None s'il n'existe pas. unwrap_or(String::from(\"monde\")) remplace None par la valeur par défaut. Avec cargo run, tout ce qui suit -- est transmis au programme, et non à cargo.",
  ),

  // l-15-2-2 — Variables d'environnement
  Exercise(
    id: 'ex-l-15-2-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-15',
    lessonId: 'l-15-2-2',
    title: "Le type renvoyé par env::var",
    prompt: "Quel est le type renvoyé par std::env::var(\"HOME\") ?",
    choices: const [
      "Result<String, VarError>",
      "Option<String>",
      "String",
      "Result<&str, io::Error>",
    ],
    correctAnswer: "Result<String, VarError>",
    explanation: "La variable peut être absente, ou contenir de l'Unicode invalide : VarError distingue les deux cas.",
    detailedCorrection:
        "env::var renvoie Err(VarError::NotPresent) si la variable n'est pas définie, et Err(VarError::NotUnicode(...)) si sa valeur n'est pas de l'UTF-8 valide. Comme la valeur est copiée depuis l'environnement du processus, on obtient une String possédée, et non une &str. Pour récupérer une valeur non UTF-8, il existe env::var_os, qui renvoie Option<OsString>.",
  ),
  Exercise(
    id: 'ex-l-15-2-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-15',
    lessonId: 'l-15-2-2',
    title: "Une variable absente",
    prompt: "La variable RUSTFORGE_NIVEAU n'est pas définie. Quelle est la sortie exacte ?",
    codeSnippet: r'''use std::env;

fn main() {
    let niveau = env::var("RUSTFORGE_NIVEAU").unwrap_or(String::from("debutant"));
    let mode = env::var("RUSTFORGE_NIVEAU").is_ok();
    println!("{} {}", niveau, mode);
}''',
    correctAnswer: "debutant false",
    explanation: "env::var renvoie Err pour une variable absente : unwrap_or donne la valeur par défaut, is_ok() vaut false.",
    detailedCorrection:
        "La variable n'existe pas : env::var renvoie Err(VarError::NotPresent). unwrap_or remplace cette erreur par « debutant », et is_ok() renvoie false. Si on lançait RUSTFORGE_NIVEAU=expert cargo run, la sortie deviendrait « expert true ». C'est la façon habituelle de rendre un programme configurable sans le recompiler.",
  ),

  // l-15-3-1 — Parcourir un dossier
  Exercise(
    id: 'ex-l-15-3-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-15',
    lessonId: 'l-15-3-1',
    title: "Ce que produit read_dir",
    prompt: "Que produit chaque tour de boucle de for entree in fs::read_dir(\".\")? { ... } ?",
    choices: const [
      "Un io::Result<DirEntry>, à traiter à son tour",
      "Un DirEntry directement utilisable",
      "Une String contenant le nom du fichier",
      "Un PathBuf absolu",
    ],
    correctAnswer: "Un io::Result<DirEntry>, à traiter à son tour",
    explanation: "Chaque entrée peut échouer à être lue : read_dir produit des Result, en plus de son propre Result.",
    detailedCorrection:
        "fs::read_dir renvoie d'abord un io::Result<ReadDir> : le ? traite l'échec de l'ouverture du dossier. Ensuite, chaque élément de ReadDir est lui aussi un io::Result<DirEntry>, car la lecture d'une entrée peut échouer en cours de route. On écrit donc let entree = entree?; avant d'appeler entree.path(), entree.file_name() ou entree.metadata().",
  ),
  Exercise(
    id: 'ex-l-15-3-1-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-15',
    lessonId: 'l-15-3-1',
    title: "Une entrée encore enveloppée",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''use std::fs;

fn main() -> std::io::Result<()> {
    for entree in fs::read_dir(".")? {
        println!("{}", entree.path().display());
    }
    Ok(())
}''',
    correctAnswer: "entree est un io::Result<DirEntry>, qui n'a pas de méthode path (error[E0599]). Il faut d'abord écrire let entree = entree?; dans la boucle.",
    explanation: "Le ? sur read_dir ne traite que l'ouverture du dossier ; chaque entrée garde son propre Result.",
    detailedCorrection:
        "Le compilateur indique no method named `path` found for enum `Result`. Les méthodes path(), file_name() ou metadata() appartiennent à DirEntry, enveloppé dans le Result de chaque itération. Avec let entree = entree?;, une erreur de lecture d'entrée est propagée, et la suite de la boucle travaille sur un vrai DirEntry. On peut aussi ignorer les entrées illisibles avec .flatten() sur l'itérateur.",
  ),

  // l-15-3-2 — Dossier courant, exécutable et dossier temporaire
  Exercise(
    id: 'ex-l-15-3-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-15',
    lessonId: 'l-15-3-2',
    title: "La fonction qui ne renvoie pas de Result",
    prompt: "Laquelle de ces fonctions de std::env renvoie directement un PathBuf, sans Result ?",
    choices: const [
      "env::temp_dir()",
      "env::current_dir()",
      "env::current_exe()",
      "Aucune : toutes renvoient un Result",
    ],
    correctAnswer: "env::temp_dir()",
    explanation: "temp_dir() renvoie toujours un chemin ; current_dir() et current_exe() peuvent échouer.",
    detailedCorrection:
        "env::temp_dir() renvoie un PathBuf, par exemple /tmp sur Linux, sans vérifier que le dossier existe. env::current_dir() renvoie io::Result<PathBuf> : le dossier courant a pu être supprimé, ou être inaccessible. env::current_exe() renvoie aussi un io::Result, car le système peut ne pas savoir retrouver le chemin de l'exécutable.",
  ),
  Exercise(
    id: 'ex-l-15-3-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-15',
    lessonId: 'l-15-3-2',
    title: "Afficher le dossier courant",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''use std::env;

fn main() {
    let dossier = env::current_dir();
    println!("Je travaille dans {}", dossier.display());
}''',
    correctAnswer: "current_dir() renvoie un io::Result<PathBuf>, et Result n'a pas de méthode display (error[E0599]). Il faut extraire le chemin, par exemple env::current_dir().unwrap(), ou ? dans une fonction qui renvoie un Result.",
    explanation: "display() appartient à Path et PathBuf, pas au Result qui les enveloppe.",
    detailedCorrection:
        "Le dossier courant peut avoir été supprimé, ou ne pas être accessible : current_dir le signale par un Result. Tant qu'on n'a pas traité ce Result, on ne peut pas utiliser le PathBuf. Dans un petit outil, .unwrap() ou .expect(\"dossier courant inaccessible\") suffit ; sinon, on déclare fn main() -> std::io::Result<()> et on écrit let dossier = env::current_dir()?;.",
  ),
];
