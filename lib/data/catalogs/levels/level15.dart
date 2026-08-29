import '../../../domain/models/lesson.dart';

final level15 = LearningLevel(
  id: 'niveau-15',
  index: 15,
  title: "Fichiers et système",
  subtitle:
      "Lire et écrire des fichiers, manipuler des chemins, et interagir avec l'environnement système.",
  chapters: [
    Chapter(
      id: 'n15-c1',
      levelId: 'niveau-15',
      title: "Lire et écrire des fichiers",
      description:
          "std::fs pour lire et écrire des fichiers, Path et PathBuf pour manipuler des chemins.",
      lessons: [
        Lesson(
          id: 'l-15-1-1',
          chapterId: 'n15-c1',
          title: "Lire un fichier avec std::fs",
          objective: "Savoir lire le contenu d'un fichier texte et gérer l'échec éventuel de la lecture.",
          estimatedMinutes: 6,
          introduction:
              "std::fs regroupe les fonctions de manipulation du système de fichiers, à commencer "
              "par la lecture d'un fichier entier.",
          explanation: const [
            "std::fs regroupe les fonctions de manipulation du système de fichiers : lecture, "
                "écriture, création de dossiers, suppression, métadonnées...",
            "fs::read_to_string(chemin) est le moyen le plus simple de lire un fichier texte entier "
                ": elle ouvre le fichier, lit tout son contenu en une String, le referme "
                "automatiquement, et retourne un Result<String, std::io::Error>.",
            "Toute opération d'entrée/sortie (I/O) en Rust peut échouer (fichier absent, "
                "permissions refusées, disque plein...) : c'est pourquoi ces fonctions retournent "
                "systématiquement un Result plutôt qu'une valeur brute, forçant à gérer "
                "explicitement l'échec.",
            "Pour lire des données binaires, pas nécessairement du texte UTF-8 valide, on utilise "
                "plutôt fs::read, qui retourne un Result<Vec<u8>, std::io::Error>.",
          ],
          analogy:
              "fs::read_to_string, c'est demander à un bibliothécaire d'aller chercher un livre "
              "entier et de vous le lire d'une traite ; s'il n'existe pas ou que l'accès est "
              "refusé, il vous prévient (Err) plutôt que de vous tendre un livre vide en silence.",
          codeExample: const CodeExample(
            caption: "Lire un fichier texte et gérer l'échec",
            code: 'use std::fs;\n'
                '\n'
                'fn main() {\n'
                '    match fs::read_to_string("notes.txt") {\n'
                '        Ok(contenu) => println!("Contenu :\\n{}", contenu),\n'
                '        Err(erreur) => eprintln!("Impossible de lire le fichier : {}", erreur),\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "Importe le module de manipulation du système de fichiers."),
              LineNote(
                line: 4,
                explanation: "fs::read_to_string ouvre le fichier, lit tout son contenu et retourne un Result<String, io::Error>.",
              ),
              LineNote(line: 5, explanation: "Ok(contenu) : cas de succès, le contenu texte du fichier."),
              LineNote(line: 6, explanation: "Err(erreur) : cas d'échec (fichier absent, permissions...) ; eprintln! écrit sur la sortie d'erreur."),
            ],
          ),
          keyPoints: const [
            "fs::read_to_string lit un fichier texte entier en une String, dans un "
                "Result<String, io::Error>.",
            "fs::read fait l'équivalent pour des données binaires, en Vec<u8>.",
            "Toute I/O peut échouer : Rust force la gestion explicite via Result, pas d'exception "
                "silencieuse.",
          ],
          warnings: const [
            "read_to_string échoue si le fichier n'est pas de l'UTF-8 valide : utilisez fs::read "
                "pour des données binaires ou un autre encodage.",
            "Le chemin est relatif au répertoire courant d'exécution (souvent la racine du projet "
                "avec cargo run), pas forcément à l'emplacement du fichier source.",
          ],
          commonMistakes: const [
            "Utiliser .unwrap() systématiquement sur un Result de lecture de fichier en "
                "développement, puis être surpris par un panic en production sur un fichier "
                "manquant, au lieu de gérer l'erreur proprement.",
            "Confondre le chemin relatif au dossier d'exécution avec un chemin relatif au fichier "
                ".rs source.",
          ],
          devTip:
              "Pendant le développement, utilisez match ou if let Err(..) pour afficher des "
              "messages d'erreur clairs plutôt que .unwrap(), qui masque la cause réelle derrière "
              "un message générique de panic.",
          exerciseId: 'ex-l-15-1-1',
          correction:
              "fs::read_to_string tente de lire notes.txt en entier ; le match distingue le cas de "
              "succès (Ok, affichage du contenu) du cas d'échec (Err, message d'erreur détaillé sur "
              "la sortie d'erreur standard), sans jamais paniquer.",
          summary:
              "fs::read_to_string lit un fichier texte en une String via un Result, à gérer "
              "explicitement (Ok/Err) plutôt qu'avec un unwrap aveugle.",
        ),
        Lesson(
          id: 'l-15-1-2',
          chapterId: 'n15-c1',
          title: "Écrire des fichiers, Path et PathBuf",
          objective: "Savoir écrire un fichier et manipuler des chemins de façon portable avec Path et PathBuf.",
          estimatedMinutes: 8,
          introduction:
              "Path et PathBuf modélisent des chemins de fichiers de façon portable, et fs::write "
              "permet d'écrire un fichier en un seul appel.",
          explanation: const [
            "Path (emprunté, comme &str) et PathBuf (possédé, comme String) représentent des "
                "chemins de fichiers de façon portable entre systèmes d'exploitation, avec gestion "
                "transparente du séparateur / ou \\.",
            "fs::write(chemin, contenu) est le pendant en écriture de read_to_string : elle crée le "
                "fichier s'il n'existe pas, l'écrase s'il existe déjà, et retourne un "
                "Result<(), io::Error>.",
            "fs::create_dir_all crée un dossier ainsi que tous ses parents manquants ; fs::write ne "
                "crée jamais les dossiers parents automatiquement, un fichier ciblant un dossier "
                "inexistant provoque une erreur.",
            "push() sur un PathBuf ajoute un composant de chemin de façon portable, en insérant "
                "automatiquement le bon séparateur selon l'OS, bien plus sûr que de concaténer des "
                "String avec un slash.",
          ],
          analogy:
              "PathBuf est à Path ce que String est à &str : une version possédée et modifiable, "
              "alors que Path représente un emprunt en lecture seule vers un chemin déjà construit.",
          codeExample: const CodeExample(
            caption: "Créer un dossier puis y écrire un fichier",
            code: 'use std::fs;\n'
                'use std::path::{Path, PathBuf};\n'
                '\n'
                'fn main() -> std::io::Result<()> {\n'
                '    let mut chemin: PathBuf = PathBuf::from("rapports");\n'
                '    fs::create_dir_all(&chemin)?;\n'
                '    chemin.push("resume.txt");\n'
                '\n'
                '    fs::write(&chemin, "Rapport généré avec succès.\\n")?;\n'
                '\n'
                '    let chemin_ref: &Path = chemin.as_path();\n'
                '    println!("Fichier écrit : {}", chemin_ref.display());\n'
                '\n'
                '    Ok(())\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: "main() -> std::io::Result<()> permet d'utiliser l'opérateur ? directement dans main."),
              LineNote(line: 6, explanation: "fs::create_dir_all crée le dossier rapports (et ses parents éventuels) avant d'y écrire."),
              LineNote(line: 9, explanation: "fs::write crée (ou écrase) le fichier et y écrit le contenu en un seul appel ; ? propage l'erreur."),
              LineNote(line: 11, explanation: "as_path() emprunte une référence &Path à partir du PathBuf possédé."),
            ],
          ),
          keyPoints: const [
            "Path est emprunté (&Path), PathBuf est possédé et modifiable, même relation que "
                "&str/String.",
            "fs::write crée ou écrase un fichier ; il ne crée pas les dossiers parents "
                "(fs::create_dir_all le fait).",
            "PathBuf::push ajoute un composant de chemin de façon portable entre systèmes "
                "d'exploitation.",
          ],
          warnings: const [
            "Écrire avec fs::write dans un dossier inexistant échoue avec une erreur d'I/O : "
                "créez le dossier au préalable.",
            "fs::write écrase silencieusement un fichier existant sans confirmation.",
          ],
          commonMistakes: const [
            "Construire des chemins par concaténation de String au lieu d'utiliser PathBuf::push, "
                "ce qui casse la portabilité entre Windows et Unix.",
            "Oublier le ? ou une gestion d'erreur après fs::write, alors que l'écriture peut "
                "échouer (permissions, disque plein, dossier absent).",
          ],
          devTip:
              "Préférez toujours Path/PathBuf aux String pour manipuler des chemins : le code reste "
              "portable et le compilateur vous aide à ne pas mélanger un chemin avec du texte "
              "arbitraire.",
          exerciseId: 'ex-l-15-1-2',
          correction:
              "fs::create_dir_all garantit que le dossier rapports existe avant l'écriture ; "
              "chemin.push ajoute ensuite resume.txt au chemin de façon portable, et fs::write "
              "crée le fichier avec son contenu, le tout protégé par l'opérateur ?.",
          summary:
              "PathBuf (possédé) et Path (emprunté) modélisent des chemins portables ; fs::write "
              "écrit un fichier mais ne crée pas les dossiers parents, à faire avec "
              "create_dir_all.",
        ),
      ],
    ),
    Chapter(
      id: 'n15-c2',
      levelId: 'niveau-15',
      title: "Arguments CLI et variables d'environnement",
      description:
          "Récupérer les arguments de la ligne de commande et lire/écrire des variables "
          "d'environnement avec std::env.",
      lessons: [
        Lesson(
          id: 'l-15-2-1',
          chapterId: 'n15-c2',
          title: "Arguments de ligne de commande avec std::env::args",
          objective: "Récupérer et utiliser en toute sécurité les arguments passés à un programme.",
          estimatedMinutes: 7,
          introduction:
              "std::env::args() donne accès aux arguments avec lesquels le programme a été lancé "
              "depuis la ligne de commande.",
          explanation: const [
            "std::env::args() retourne un itérateur de String contenant les arguments avec "
                "lesquels le programme a été lancé, le tout premier élément étant conventionnellement "
                "le nom (ou chemin) de l'exécutable lui-même.",
            "Avec cargo run, on passe les arguments après un double tiret : cargo run -- Alice "
                "transmet Alice comme deuxième élément (index 1) au programme.",
            "env::args() panique si un argument n'est pas de l'UTF-8 valide ; pour un programme "
                "robuste face à des arguments arbitraires, on préfère env::args_os(), qui retourne "
                "des OsString.",
            "Accéder directement à un index de Vec panique si l'index n'existe pas : il faut "
                "toujours vérifier la longueur du vecteur, ou utiliser .get(i), avant d'y accéder, "
                "surtout pour des arguments fournis par l'utilisateur.",
          ],
          analogy:
              "env::args() est comme la liste des instructions tapées sur un standard téléphonique "
              "avant de composer un numéro : le tout premier mot est toujours le nom du standard "
              "lui-même, les suivants sont les vraies instructions de l'appelant.",
          codeExample: const CodeExample(
            caption: "Lire les arguments passés au programme",
            code: 'use std::env;\n'
                '\n'
                'fn main() {\n'
                '    let arguments: Vec<String> = env::args().collect();\n'
                '\n'
                '    if arguments.len() < 2 {\n'
                '        eprintln!("Usage : {} <nom>", arguments[0]);\n'
                '        return;\n'
                '    }\n'
                '\n'
                '    let nom = &arguments[1];\n'
                '    println!("Bonjour, {} !", nom);\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: "env::args() retourne un itérateur de String ; collect() le transforme en Vec<String>."),
              LineNote(line: 6, explanation: "Vérifie qu'au moins un argument utilisateur a été fourni avant d'y accéder."),
              LineNote(line: 8, explanation: "return sort immédiatement de main() si aucun argument n'a été fourni."),
              LineNote(line: 11, explanation: "arguments[0] est le nom du programme ; arguments[1] est le premier véritable argument."),
            ],
          ),
          keyPoints: const [
            "env::args() retourne un itérateur de String ; le premier élément est le nom du "
                "programme, pas un argument utilisateur.",
            "Avec cargo run -- arg1 arg2, les arguments après le double tiret sont transmis au "
                "programme.",
            "Préférez .get(i) à l'indexation directe [i] pour éviter un panic sur un argument "
                "manquant.",
          ],
          warnings: const [
            "env::args() panique si un argument contient des données non UTF-8 : utilisez "
                "env::args_os() si vous devez être robuste face à ce cas.",
            "Oublier de vérifier arguments.len() avant d'indexer provoque un panic index out of "
                "bounds si l'utilisateur ne fournit pas assez d'arguments.",
          ],
          commonMistakes: const [
            "Croire que arguments[0] est le premier argument utilisateur, alors que c'est le nom "
                "du programme : le premier vrai argument est à l'index 1.",
            "Utiliser cargo run Alice au lieu de cargo run -- Alice, ce qui fait que Cargo "
                "interprète Alice comme une option de cargo lui-même plutôt qu'un argument du "
                "programme.",
          ],
          devTip:
              "Pour une CLI avec plusieurs options et une aide générée automatiquement, l'analyse "
              "manuelle de env::args() devient vite limitée : la crate externe clap est le standard "
              "de facto de l'écosystème Rust pour cela.",
          exerciseId: 'ex-l-15-2-1',
          correction:
              "Le programme vérifie d'abord qu'au moins un argument utilisateur a été fourni "
              "(arguments.len() < 2 compare au nom du programme inclus), sinon il affiche un "
              "message d'usage et retourne ; sinon il affiche un message personnalisé avec "
              "arguments[1].",
          summary:
              "env::args() donne accès aux arguments CLI, le premier étant le nom du programme ; "
              "toujours vérifier la longueur avant d'indexer pour éviter un panic.",
        ),
        Lesson(
          id: 'l-15-2-2',
          chapterId: 'n15-c2',
          title: "Variables d'environnement avec std::env",
          objective: "Lire et définir des variables d'environnement, et comprendre pourquoi set_var est unsafe.",
          estimatedMinutes: 8,
          introduction:
              "Les variables d'environnement permettent de configurer un programme sans le "
              "recompiler, via std::env.",
          explanation: const [
            "env::var(nom) lit une variable d'environnement et retourne un Result<String, "
                "env::VarError> : Err si la variable n'existe pas, ou si sa valeur n'est pas de "
                "l'UTF-8 valide.",
            "Les variables d'environnement sont un moyen classique de configurer un programme sans "
                "recompiler (mode debug/prod, clés d'API, chemins...), généralement lues une fois "
                "au démarrage.",
            "Depuis l'édition 2024 de Rust, env::set_var et env::remove_var sont des fonctions "
                "unsafe fn : modifier l'environnement du processus peut créer des data races si un "
                "autre thread le lit en parallèle, un comportement hérité des API du système "
                "d'exploitation, pas une garantie que Rust peut vérifier statiquement. Il faut donc "
                "explicitement les entourer d'un bloc unsafe, en s'assurant soi-même qu'aucune "
                "lecture concurrente problématique n'a lieu.",
            "env::vars() retourne un itérateur sur toutes les paires clé/valeur de l'environnement "
                "courant ; on peut le filtrer comme n'importe quel itérateur, par exemple pour "
                "n'afficher que les variables préfixées par le nom de son application.",
          ],
          analogy:
              "Les variables d'environnement sont comme des post-it collés sur le bureau du "
              "processus avant qu'il ne démarre : le programme peut les lire à tout moment, mais "
              "les modifier en cours de route revient à changer un post-it partagé pendant que "
              "quelqu'un d'autre pourrait être en train de le lire, d'où le bloc unsafe qui vous "
              "rend responsable de cette prudence.",
          codeExample: const CodeExample(
            caption: "Lire, définir et lister des variables d'environnement",
            code: 'use std::env;\n'
                '\n'
                'fn main() {\n'
                '    match env::var("RUSTFORGE_MODE") {\n'
                '        Ok(valeur) => println!("Mode configuré : {}", valeur),\n'
                '        Err(_) => println!("Mode par défaut : développement"),\n'
                '    }\n'
                '\n'
                '    unsafe {\n'
                '        env::set_var("RUSTFORGE_SESSION", "active");\n'
                '    }\n'
                '\n'
                '    for (cle, valeur) in env::vars() {\n'
                '        if cle.starts_with("RUSTFORGE_") {\n'
                '            println!("{} = {}", cle, valeur);\n'
                '        }\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: "env::var lit une variable d'environnement et retourne un Result<String, VarError>."),
              LineNote(
                line: 9,
                explanation: "env::set_var est unsafe depuis l'édition 2024 : modifier l'environnement n'est pas garanti thread-safe.",
              ),
              LineNote(line: 13, explanation: "env::vars() itère sur toutes les variables d'environnement du processus."),
            ],
          ),
          keyPoints: const [
            "env::var lit une variable d'environnement et retourne un Result<String, VarError>.",
            "Depuis l'édition 2024, env::set_var et env::remove_var sont unsafe : à entourer d'un "
                "bloc unsafe.",
            "env::vars() permet d'itérer sur toutes les variables d'environnement du processus.",
          ],
          warnings: const [
            "Ne stockez jamais de secrets sensibles en clair dans des variables d'environnement "
                "lisibles par tout processus enfant sans réflexion sur la sécurité.",
            "unsafe autour de set_var ne rend pas l'appel sûr par magie : c'est vous qui garantissez "
                "qu'aucune data race ne peut se produire dans votre programme.",
          ],
          commonMistakes: const [
            "Oublier le bloc unsafe autour de env::set_var avec les éditions récentes de Rust, ce "
                "qui provoque une erreur de compilation.",
            "Utiliser .unwrap() sur env::var(...) pour une variable optionnelle, provoquant un "
                "panic si elle n'est pas définie, au lieu de fournir une valeur par défaut avec "
                "unwrap_or_else ou un match.",
          ],
          devTip:
              "Pour charger un fichier .env en développement (variables non exportées globalement), "
              "utilisez la crate externe dotenvy, très répandue dans l'écosystème Rust.",
          exerciseId: 'ex-l-15-2-2',
          correction:
              "env::var lit RUSTFORGE_MODE et gère son absence avec un match ; env::set_var, "
              "entourée d'un bloc unsafe car c'est requis depuis l'édition 2024, définit "
              "RUSTFORGE_SESSION ; enfin env::vars() liste toutes les variables préfixées par "
              "RUSTFORGE_.",
          summary:
              "env::var lit une variable (Result<String, VarError>) ; set_var/remove_var sont "
              "unsafe depuis l'édition 2024 car ils ne sont pas garantis thread-safe.",
        ),
      ],
    ),
  ],
);
