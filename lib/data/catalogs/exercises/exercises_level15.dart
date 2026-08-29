import '../../../domain/models/exercise.dart';

final exercisesLevel15 = <Exercise>[
  Exercise(
    id: 'ex-l-15-1-1',
    type: ExerciseType.choisirType,
    levelId: 'niveau-15',
    title: "Le type de retour de read_to_string",
    prompt: "Quel est le type exact retourné par fs::read_to_string(\"fichier.txt\") ?",
    choices: const [
      "String",
      "Result<String, std::io::Error>",
      "Option<String>",
      "Vec<u8>",
    ],
    correctAnswer: '1',
    explanation:
        "La lecture d'un fichier peut échouer, donc le résultat est encapsulé dans un Result, pas "
        "retourné directement.",
    detailedCorrection:
        "La bonne réponse est Result<String, std::io::Error> : toute lecture de fichier peut "
        "échouer (fichier absent, permissions, encodage invalide...), donc l'API retourne un "
        "Result plutôt qu'une String brute. La proposition String serait vraie seulement après "
        "avoir géré/déballé le Result, par exemple avec ? ou .unwrap(). Option<String> est "
        "incorrecte : Option ne transporte aucune information sur la cause d'un échec, "
        "contrairement à Result qui inclut une std::io::Error. Vec<u8> correspond au type "
        "retourné par fs::read (lecture binaire), pas par read_to_string qui retourne du texte.",
  ),
  Exercise(
    id: 'ex-l-15-1-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-15',
    title: "fs::write et les dossiers parents",
    prompt:
        "Vous appelez fs::write(\"rapports/2026/resume.txt\", contenu) alors que le dossier "
        "rapports/2026 n'existe pas encore. Que se passe-t-il ?",
    choices: const [
      "fs::write crée automatiquement tous les dossiers parents manquants, comme mkdir -p.",
      "fs::write échoue avec une erreur d'I/O car les dossiers parents n'existent pas ; il faut "
          "les créer avant, par exemple avec fs::create_dir_all.",
      "fs::write écrit le fichier directement dans le dossier courant en ignorant le chemin des "
          "dossiers manquants.",
      "Le programme ne compile pas.",
    ],
    correctAnswer: '1',
    explanation:
        "fs::write ne crée jamais les dossiers parents : il faut les créer explicitement avec "
        "fs::create_dir_all avant d'écrire.",
    detailedCorrection:
        "La bonne réponse est la 2e proposition : fs::write se contente d'ouvrir/créer le fichier "
        "final, mais échoue si un des dossiers du chemin n'existe pas encore ; il faut appeler "
        "fs::create_dir_all(\"rapports/2026\")? au préalable. La proposition 1 est fausse : "
        "contrairement à des outils shell comme mkdir -p, l'API fs::write ne crée pas les dossiers "
        "intermédiaires automatiquement. La proposition 3 est fausse : fs::write respecte le "
        "chemin donné, il n'écrit jamais ailleurs silencieusement. La proposition 4 est fausse : "
        "ceci est une erreur d'exécution, à gérer via le Result retourné, pas une erreur de "
        "compilation — le code compile très bien.",
  ),
  Exercise(
    id: 'ex-l-15-2-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-15',
    title: "Simuler des arguments CLI",
    codeSnippet: 'fn main() {\n'
        '    let arguments = vec![\n'
        '        "programme".to_string(),\n'
        '        "Alice".to_string(),\n'
        '        "Paris".to_string(),\n'
        '    ];\n'
        '\n'
        '    println!("Bonjour {} de {} !", arguments[1], arguments[2]);\n'
        '    println!("Arguments utilisateur : {}", arguments.len() - 1);\n'
        '}',
    prompt:
        "Ce code simule ce que produirait env::args().collect() pour un programme lancé avec deux "
        "arguments. Quelle est la sortie exacte du programme ?",
    correctAnswer: "Bonjour Alice de Paris !\nArguments utilisateur : 2",
    explanation:
        "arguments[0] est le nom du programme ; arguments[1] et arguments[2] sont les deux "
        "arguments utilisateur, Alice et Paris.",
    detailedCorrection:
        "arguments[0] vaut programme (jamais affiché ici), arguments[1] vaut Alice et "
        "arguments[2] vaut Paris, donc la première ligne affiche exactement : Bonjour Alice de "
        "Paris ! La deuxième ligne calcule arguments.len() - 1 : le vecteur contient 3 éléments au "
        "total (len() = 3), moins 1 pour exclure le nom du programme, ce qui donne 2, soit le "
        "nombre réel d'arguments fournis par l'utilisateur. C'est exactement le même calcul qu'on "
        "ferait avec le résultat réel de env::args().collect() dans un vrai programme CLI.",
  ),
  Exercise(
    id: 'ex-l-15-2-2',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-15',
    title: "set_var sans bloc unsafe",
    codeSnippet: 'use std::env;\n'
        '\n'
        'fn main() {\n'
        '    env::set_var("MODE", "test");\n'
        '    println!("Mode = {}", env::var("MODE").unwrap());\n'
        '}',
    prompt:
        "Avec une édition récente de Rust (2024+), ce code ne compile pas. Quelle est l'erreur et "
        "comment la corriger ?",
    correctAnswer:
        "Depuis l'édition 2024, env::set_var est une fonction unsafe fn (modifier l'environnement "
        "du processus n'est pas garanti thread-safe). Il faut l'entourer d'un bloc unsafe : "
        "unsafe { env::set_var(\"MODE\", \"test\"); }",
    explanation:
        "env::set_var est unsafe depuis l'édition 2024 ; tout appel doit être entouré d'un bloc "
        "unsafe.",
    detailedCorrection:
        "Le compilateur refuse ce code car env::set_var (comme env::remove_var) est désormais une "
        "fonction unsafe fn depuis l'édition 2024 de Rust : modifier les variables d'environnement "
        "du processus n'est pas garanti sans data race si un autre thread les lit simultanément, "
        "une limitation du système d'exploitation sous-jacent, pas de Rust. La correction consiste "
        "à entourer l'appel d'un bloc unsafe : unsafe { env::set_var(\"MODE\", \"test\"); }. Notez "
        "que env::var (lecture) reste une fonction sûre (safe) : seules les fonctions qui modifient "
        "l'environnement (set_var, remove_var) nécessitent unsafe.",
  ),
];
