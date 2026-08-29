import '../../../domain/models/exercise.dart';

final exercisesLevel01 = <Exercise>[
  Exercise(
    id: 'ex-l-1-1-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-1',
    title: 'Ce qui distingue vraiment Rust',
    prompt: 'Quel est le principal mécanisme qui permet à Rust d\'être sûr en mémoire SANS garbage collector ?',
    choices: const [
      'Un ramasse-miettes très rapide',
      'Le système d\'ownership vérifié à la compilation',
      'Le typage dynamique',
      'La compilation vers WebAssembly',
    ],
    correctAnswer: 'Le système d\'ownership vérifié à la compilation',
    explanation: 'L\'ownership et le borrow checker vérifient les règles mémoire à la compilation, sans aucun coût à l\'exécution.',
    detailedCorrection:
        'Rust n\'a pas de garbage collector : c\'est le système d\'ownership (chaque valeur a un propriétaire unique) associé au borrow checker qui garantit, dès la compilation, l\'absence d\'accès mémoire invalides. Le typage dynamique est même l\'inverse de l\'approche Rust (statiquement typé), et WebAssembly est une cible de compilation possible mais sans rapport avec la sécurité mémoire.',
  ),
  Exercise(
    id: 'ex-l-1-1-2',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-1',
    title: 'Les domaines d\'usage de Rust',
    prompt: 'Rust n\'est utilisé que pour la programmation système bas niveau (noyaux, drivers).',
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: 'Rust est aussi très utilisé en web backend, CLI, WebAssembly, jeux vidéo et blockchain.',
    detailedCorrection:
        'C\'est faux : si Rust est effectivement excellent pour la programmation système, il est tout autant utilisé pour des API web backend (Axum, Actix), des outils CLI (ripgrep, fd), le WebAssembly, les moteurs de jeux, et même la blockchain. Réduire Rust au bas niveau serait une idée reçue fréquente mais erronée.',
  ),
  Exercise(
    id: 'ex-l-1-2-1',
    type: ExerciseType.choisirType,
    levelId: 'niveau-1',
    title: 'Quel outil pour quelle tâche ?',
    prompt: 'Quel outil utilisez-vous pour créer un nouveau projet Rust avec sa structure standard ?',
    choices: const ['rustup new', 'rustc new', 'cargo new', 'cargo init --force'],
    correctAnswer: 'cargo new',
    explanation: 'cargo new crée un dossier de projet complet avec Cargo.toml et src/main.rs.',
    detailedCorrection:
        'cargo new mon_projet est la commande standard : elle crée un dossier avec Cargo.toml (métadonnées et dépendances) et src/main.rs (le point d\'entrée). rustup ne gère que les versions du compilateur, pas les projets. rustc est le compilateur brut, sans notion de projet. cargo init existe mais initialise un projet dans un dossier déjà existant, ce qui n\'est pas ce qui est demandé ici.',
  ),
  Exercise(
    id: 'ex-l-1-2-2',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-1',
    title: 'Un programme qui ne compile pas',
    prompt: 'Ce programme ne compile pas. Identifiez l\'erreur.',
    codeSnippet: 'fn main() {\n'
        '    println("Bonjour, RustForge !");\n'
        '}',
    correctAnswer: 'Il manque le point d\'exclamation après println : ce doit être println!(...).',
    explanation: 'println est une macro, pas une fonction : son nom doit toujours être suivi de !.',
    detailedCorrection:
        'En Rust, println! est une macro (notez le !), pas une fonction classique. Écrire println(...) sans le point d\'exclamation provoque une erreur de compilation du type "cannot find function println in this scope" ou "help: use ! to invoke macro". La correction consiste simplement à ajouter le ! : println!("Bonjour, RustForge !");',
  ),
  Exercise(
    id: 'ex-l-1-2-3',
    type: ExerciseType.qcm,
    levelId: 'niveau-1',
    title: 'Installer et maintenir Rust',
    prompt: 'Quelle commande met à jour rustup et toutes les toolchains Rust installées ?',
    choices: const ['rustc --update', 'cargo update', 'rustup update', 'cargo upgrade'],
    correctAnswer: 'rustup update',
    explanation: 'rustup gère les toolchains : c\'est donc lui, et non cargo ou rustc, qui les met à jour.',
    detailedCorrection:
        'rustup update est la commande correcte : elle met à jour rustup lui-même ainsi que toutes les toolchains Rust installées (stable, beta, nightly...). cargo update existe bien mais met à jour les DÉPENDANCES d\'un projet (dans Cargo.lock), pas le compilateur. rustc --update et cargo upgrade n\'existent pas.',
  ),
  Exercise(
    id: 'ex-l-1-2-4',
    type: ExerciseType.choisirType,
    levelId: 'niveau-1',
    title: 'Choisir la bonne commande Cargo',
    prompt: 'Vous voulez juste vérifier que votre code compile, le plus vite possible, sans produire de binaire ni l\'exécuter. Quelle commande utilisez-vous ?',
    choices: const ['cargo run', 'cargo build', 'cargo check', 'cargo build --release'],
    correctAnswer: 'cargo check',
    explanation: 'cargo check vérifie la compilation sans générer de binaire final : c\'est la commande la plus rapide pour ce besoin.',
    detailedCorrection:
        'cargo check est fait exactement pour ce cas : il fait tourner l\'analyse du compilateur (types, borrow checker, syntaxe) mais s\'arrête avant de générer le binaire final, ce qui le rend nettement plus rapide. cargo build produit un binaire (plus lent, inutile ici), cargo run compile ET exécute (encore plus de travail), et cargo build --release ajoute en plus des optimisations coûteuses en temps de compilation.',
  ),
];
