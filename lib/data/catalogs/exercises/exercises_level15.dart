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
    correctAnswer: 'Result<String, std::io::Error>',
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
    correctAnswer: 'fs::write échoue avec une erreur d\'I/O car les dossiers parents n\'existent pas ; il faut les créer avant, par exemple avec fs::create_dir_all.',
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
  Exercise(
    id: 'ex-l-15-3-1',
    type: ExerciseType.completerCode,
    levelId: 'niveau-15',
    title: "La méthode manquante sur DirEntry",
    codeSnippet: 'use std::fs;\n'
        '\n'
        'fn main() -> std::io::Result<()> {\n'
        '    for entree in fs::read_dir(".")? {\n'
        '        let entree = entree?;\n'
        '        if entree.____()?.is_dir() {\n'
        '            println!("{} est un dossier", entree.file_name().to_string_lossy());\n'
        '        }\n'
        '    }\n'
        '    Ok(())\n'
        '}',
    prompt:
        "Complétez le nom de la méthode manquante (____) sur DirEntry qui permet d'obtenir ses "
        "informations (type, taille...) sous la forme d'un Result<Metadata>.",
    correctAnswer: "metadata",
    explanation:
        "entree.metadata() retourne un Result<Metadata>, qui expose ensuite is_dir(), is_file(), "
        "len()...",
    detailedCorrection:
        "La méthode attendue est metadata(). DirEntry::metadata() retourne un "
        "Result<std::fs::Metadata, io::Error> décrivant l'entrée (fichier, dossier ou lien "
        "symbolique), sa taille, ses dates de modification, etc. Une fois ce Metadata obtenu (ici "
        "propagé avec ?), on peut appeler is_dir() dessus pour savoir si l'entrée est un dossier. "
        "D'autres noms auraient semblé plausibles mais sont incorrects : file_type() existe aussi "
        "sur DirEntry mais retourne un Result<FileType> plus léger (sans taille ni dates), pas "
        "directement compatible avec la chaîne .is_dir() telle qu'écrite ici sans changement, et "
        "info() ou stats() ne font simplement pas partie de l'API de DirEntry.",
  ),
  Exercise(
    id: 'ex-l-15-3-2',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-15',
    title: "Afficher le dossier courant et le dossier temporaire",
    prompt:
        "Remettez ces lignes dans l'ordre pour obtenir un programme qui affiche le dossier de "
        "travail courant, puis le dossier temporaire du système.",
    orderedLines: const [
      'use std::env;',
      'fn main() -> std::io::Result<()> {',
      '    let dossier_courant = env::current_dir()?;',
      '    println!("Dossier courant : {}", dossier_courant.display());',
      '    println!("Dossier temporaire : {}", env::temp_dir().display());',
      '    Ok(())',
      '}',
    ],
    correctAnswer: 'use std::env;|fn main() -> std::io::Result<()> {|    let dossier_courant = '
        'env::current_dir()?;|    println!("Dossier courant : {}", dossier_courant.display());'
        '|    println!("Dossier temporaire : {}", env::temp_dir().display());|    Ok(())|}',
    explanation:
        "L'import précède la déclaration de main, puis on récupère et affiche le dossier courant "
        "avant le dossier temporaire, et on termine par Ok(()) avant la dernière accolade.",
    detailedCorrection:
        "use std::env; doit être la toute première ligne pour importer le module. Vient ensuite "
        "la signature fn main() -> std::io::Result<()> {, qui permet d'utiliser l'opérateur ? sur "
        "current_dir(). La variable dossier_courant doit être obtenue avant d'être affichée dans "
        "le println! suivant : l'ordre logique lecture-puis-affichage doit être respecté. L'appel "
        "à env::temp_dir() n'a pas besoin d'être stocké dans une variable au préalable puisqu'il "
        "ne peut pas échouer (pas de Result), il peut donc être utilisé directement dans son "
        "println!. Enfin, Ok(()) doit être la dernière expression du corps de la fonction, avant "
        "l'accolade fermante qui termine main.",
  ),
];
