import '../../../domain/models/exercise.dart';
import 'exercise_builders.dart';

/// Exercices d'entraînement supplémentaires du niveau 1 (2 par leçon).
final exercisesLevel01Bis = <Exercise>[
  // l-1-1-1 — Qu'est-ce que Rust ?
  Exercise(
    id: 'ex-l-1-1-1-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-1',
    lessonId: 'l-1-1-1',
    title: "Compilé ou interprété ?",
    prompt: "Vrai ou faux ? Rust est un langage interprété : un interpréteur lit et exécute le code source ligne par ligne au moment où le programme tourne.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Rust est compilé : rustc transforme le code source en binaire natif avant toute exécution.",
    detailedCorrection:
        "C'est faux. Rust est un langage compilé : le compilateur rustc analyse tout le programme (types, règles d'ownership) puis produit un exécutable natif pour la machine cible. À l'exécution, il n'y a plus ni code source ni interpréteur, seulement des instructions machine. C'est ce qui donne à Rust des performances comparables au C et au C++, et c'est aussi pour cela que beaucoup d'erreurs sont détectées avant même de lancer le programme.",
  ),
  Exercise(
    id: 'ex-l-1-1-1-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-1',
    lessonId: 'l-1-1-1',
    title: "Une erreur détectée avant l'exécution",
    prompt: "Dans un langage dynamique, cette erreur n'apparaîtrait qu'au moment d'exécuter la ligne. Que signale le compilateur Rust ici, et à quel moment ?",
    codeSnippet: r'''fn main() {
    let age: u32 = "trente";
    println!("{}", age);
}''',
    correctAnswer: "error[E0308]: mismatched types — expected `u32`, found `&str`. L'erreur est signalée à la compilation : aucun binaire n'est produit.",
    explanation: "Rust est statiquement typé : une chaîne ne peut pas être rangée dans une variable u32, et le compilateur le vérifie avant toute exécution.",
    detailedCorrection:
        "La variable age est annotée u32 (entier non signé), mais on lui affecte \"trente\", un littéral de chaîne de type &str. Le compilateur refuse avec E0308 (mismatched types) et ne produit aucun exécutable. C'est l'un des intérêts du typage statique de Rust : l'erreur est attrapée pendant le développement, pas devant l'utilisateur. Pour corriger, il faut soit écrire let age: u32 = 30;, soit changer le type de la variable si l'on voulait vraiment une chaîne.",
  ),

  // l-1-1-2 — Dans quels domaines utilise-t-on Rust ?
  Exercise(
    id: 'ex-l-1-1-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-1',
    lessonId: 'l-1-1-2',
    title: "Un outil écrit en Rust",
    prompt: "Lequel de ces outils est écrit en Rust ?",
    choices: const [
      "Git, le gestionnaire de versions",
      "ripgrep, l'outil de recherche en ligne de commande",
      "CPython, l'interpréteur Python de référence",
      "Bash, le shell Unix",
    ],
    correctAnswer: "ripgrep, l'outil de recherche en ligne de commande",
    explanation: "ripgrep (commande rg) est un outil de recherche de texte écrit en Rust, réputé pour sa rapidité.",
    detailedCorrection:
        "ripgrep est un exemple emblématique d'outil en ligne de commande écrit en Rust : il recherche du texte dans des fichiers, plus vite que grep dans la plupart des cas, tout en restant sûr en mémoire. Git, CPython et Bash sont tous écrits en C. Les outils CLI sont l'un des domaines où Rust est le plus populaire : binaire unique, démarrage instantané et performances natives.",
  ),
  Exercise(
    id: 'ex-l-1-1-2-c',
    type: ExerciseType.choisirType,
    levelId: 'niveau-1',
    lessonId: 'l-1-1-2',
    title: "Rust dans le navigateur",
    prompt: "Vous voulez exécuter du code Rust dans un navigateur web, aux côtés de JavaScript. Vers quelle cible compilez-vous ?",
    choices: const ['WebAssembly', 'La JVM (bytecode Java)', 'Le bytecode Python', 'Un script shell'],
    correctAnswer: 'WebAssembly',
    explanation: "Rust se compile en WebAssembly, un format binaire que les navigateurs exécutent à vitesse quasi native.",
    detailedCorrection:
        "WebAssembly (Wasm) est un format d'instructions exécuté par tous les navigateurs modernes. Rust est l'un des langages les mieux outillés pour cette cible : on compile le code Rust en module .wasm, que JavaScript peut ensuite charger et appeler. La JVM, le bytecode Python et les scripts shell ne sont pas des cibles du compilateur Rust et ne s'exécutent pas dans un navigateur.",
  ),

  // l-1-2-1 — rustup, rustc et Cargo
  Exercise(
    id: 'ex-l-1-2-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-1',
    lessonId: 'l-1-2-1',
    title: "Le rôle de rustc",
    prompt: "Quel est le rôle de rustc ?",
    choices: const [
      "Gérer les versions de Rust installées sur la machine",
      "Compiler du code source Rust en binaire",
      "Télécharger les dépendances déclarées dans Cargo.toml",
      "Créer la structure d'un nouveau projet",
    ],
    correctAnswer: "Compiler du code source Rust en binaire",
    explanation: "rustc est le compilateur. rustup gère les versions, Cargo gère le projet et les dépendances.",
    detailedCorrection:
        "Chacun des trois outils a un rôle précis. rustc est le compilateur : il transforme les fichiers .rs en exécutable ou en bibliothèque. rustup installe et met à jour les toolchains (dont rustc et Cargo). Cargo orchestre le projet : il crée la structure (cargo new), télécharge les dépendances et appelle rustc pour vous. Au quotidien, on lance rarement rustc à la main : c'est Cargo qui s'en charge.",
  ),
  remettreEnOrdre(
    id: 'ex-l-1-2-1-c',
    levelId: 'niveau-1',
    lessonId: 'l-1-2-1',
    title: "Du projet vide au premier affichage",
    prompt: "Remettez ces commandes dans l'ordre pour créer un projet nommé bonjour, entrer dans son dossier, puis le compiler et l'exécuter.",
    lines: const [
      'cargo new bonjour',
      'cd bonjour',
      'cargo run',
    ],
    explanation: "On crée le projet, on se place dans son dossier, puis cargo run compile et exécute.",
    detailedCorrection:
        "cargo new bonjour crée le dossier bonjour avec Cargo.toml et src/main.rs (qui contient déjà un « Hello, world! »). Les commandes Cargo agissent sur le projet du dossier courant : il faut donc d'abord faire cd bonjour. Enfin, cargo run compile le projet puis lance l'exécutable. Lancer cargo run avant cd échouerait, faute de Cargo.toml dans le dossier courant.",
  ),

  // l-1-2-2 — Premier programme et structure Cargo
  Exercise(
    id: 'ex-l-1-2-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-1',
    lessonId: 'l-1-2-2',
    title: "print! ou println! ?",
    prompt: "Indice : print! fonctionne comme println!, mais sans passer à la ligne. Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    print!("Bon");
    print!("jour");
    println!(" Rust");
    println!("Fin");
}''',
    correctAnswer: "Bonjour Rust\nFin",
    explanation: "Les deux print! écrivent sur la même ligne ; println! ajoute le texte puis passe à la ligne.",
    detailedCorrection:
        "print!(\"Bon\") puis print!(\"jour\") écrivent « Bonjour » sans retour à la ligne. println!(\" Rust\") ajoute « Rust » (avec l'espace) puis termine la ligne. Le dernier println! écrit « Fin » sur la ligne suivante. La sortie tient donc sur deux lignes : « Bonjour Rust » puis « Fin ». Les deux sont des macros (d'où le !), pas des fonctions.",
  ),
  Exercise(
    id: 'ex-l-1-2-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-1',
    lessonId: 'l-1-2-2',
    title: "Où déclarer une dépendance ?",
    prompt: "Vrai ou faux ? Dans un projet Cargo, les bibliothèques externes (crates) dont dépend le projet se déclarent en haut de src/main.rs.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Les dépendances se déclarent dans la section [dependencies] de Cargo.toml.",
    detailedCorrection:
        "C'est faux. Cargo.toml décrit le projet : son nom, sa version, son édition et ses dépendances, listées dans la section [dependencies] (par exemple rand = \"0.8\"). src/main.rs contient uniquement le code source. Dans le code, on utilise ensuite la dépendance avec use, mais c'est Cargo.toml qui indique à Cargo quoi télécharger et compiler.",
  ),

  // l-1-2-3 — Installer Rust avec rustup
  Exercise(
    id: 'ex-l-1-2-3-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-1',
    lessonId: 'l-1-2-3',
    title: "cargo introuvable après l'installation",
    prompt: "Vrai ou faux ? Juste après l'installation avec rustup, si la commande cargo est introuvable dans le terminal resté ouvert, c'est forcément que l'installation a échoué.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Le terminal déjà ouvert n'a pas encore le PATH mis à jour : il suffit d'en ouvrir un nouveau.",
    detailedCorrection:
        "C'est faux. rustup ajoute le dossier des outils Rust (~/.cargo/bin) au PATH, mais un terminal déjà ouvert garde l'ancien PATH. Il suffit d'ouvrir un nouveau terminal (ou de recharger la configuration du shell) pour que cargo et rustc soient trouvés. C'est un piège classique : beaucoup de débutants réinstallent Rust inutilement.",
  ),
  Exercise(
    id: 'ex-l-1-2-3-c',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-1',
    lessonId: 'l-1-2-3',
    title: "Vérifier son installation",
    prompt: "Vous venez d'installer Rust. Écrivez les deux commandes qui vérifient que le compilateur et Cargo sont disponibles, puis celle qui mettra Rust à jour plus tard.",
    correctAnswer: "rustc --version et cargo --version pour vérifier ; rustup update pour mettre à jour.",
    explanation: "--version affiche la version installée de chaque outil ; rustup update met à jour toutes les toolchains.",
    detailedCorrection:
        "rustc --version et cargo --version affichent chacun leur numéro de version : si les deux répondent, l'installation est fonctionnelle. Pour la mise à jour, on passe toujours par rustup update, qui met à jour rustc, Cargo et la bibliothèque standard en une seule fois. rustup show complète utilement ces commandes en affichant la toolchain active.",
  ),

  // l-1-2-4 — Compiler puis exécuter : build, run et check
  Exercise(
    id: 'ex-l-1-2-4-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-1',
    lessonId: 'l-1-2-4',
    title: "Où est le binaire optimisé ?",
    prompt: "Après cargo build --release, dans quel dossier du projet se trouve l'exécutable optimisé ?",
    choices: const ['target/debug/', 'target/release/', 'src/release/', 'bin/'],
    correctAnswer: 'target/release/',
    explanation: "Cargo range les builds de release dans target/release/ et les builds de debug dans target/debug/.",
    detailedCorrection:
        "Cargo sépare les deux profils de compilation : cargo build (profil debug, sans optimisation, compilation rapide) produit l'exécutable dans target/debug/, tandis que cargo build --release (optimisé, compilation plus longue) le produit dans target/release/. Le dossier src/ ne contient que le code source, jamais de binaire. C'est l'exécutable de target/release/ que l'on distribue ou que l'on mesure en performance.",
  ),
  Exercise(
    id: 'ex-l-1-2-4-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-1',
    lessonId: 'l-1-2-4',
    title: "cargo run recompile-t-il tout ?",
    prompt: "Vrai ou faux ? Si aucun fichier n'a changé depuis la dernière compilation, cargo run ne recompile pas le projet : il relance directement l'exécutable existant.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Cargo détecte qu'aucune source n'a changé et réutilise le binaire déjà produit.",
    detailedCorrection:
        "C'est vrai. Cargo garde la trace de ce qu'il a compilé : si ni le code ni les dépendances n'ont changé, cargo run affiche directement « Finished » puis lance l'exécutable existant, ce qui est quasi instantané. Dès qu'un fichier source est modifié, Cargo recompile ce qui est nécessaire avant d'exécuter. C'est pour cela que le deuxième cargo run est beaucoup plus rapide que le premier.",
  ),
];
