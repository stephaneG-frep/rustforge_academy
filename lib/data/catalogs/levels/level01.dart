import '../../../domain/models/lesson.dart';
import 'extra/level01_extra.dart';

final level01 = LearningLevel(
  id: 'niveau-1',
  index: 1,
  title: 'Premiers pas',
  subtitle: 'Découvrir Rust, installer les outils, écrire son premier programme.',
  chapters: [
    Chapter(
      id: 'n1-c1',
      levelId: 'niveau-1',
      title: 'Découvrir Rust',
      description: 'Ce qu\'est Rust, où il est utilisé, et comment l\'installer.',
      lessons: [
        Lesson(
          id: 'l-1-1-1',
          chapterId: 'n1-c1',
          title: 'Qu\'est-ce que Rust ?',
          objective: 'Comprendre ce qu\'est Rust et pourquoi il existe.',
          estimatedMinutes: 6,
          introduction:
              'Rust est un langage de programmation compilé, conçu pour être à la fois '
              'rapide comme le C/C++ et sûr comme un langage à garbage collector.',
          explanation: const [
            'Rust a été créé chez Mozilla puis développé par une fondation indépendante. '
                'Son objectif : éliminer des catégories entières de bugs (accès mémoire invalides, '
                'data races) directement à la compilation, sans ramasse-miettes.',
            'Pour cela, Rust introduit un système appelé « ownership » (propriété), vérifié par '
                'le compilateur (le « borrow checker »). Si votre code compile, il est déjà '
                'protégé contre une grande partie des bugs mémoire les plus fréquents en C/C++.',
            'Rust est aussi un langage à typage statique fort : les types sont vérifiés à la '
                'compilation, ce qui détecte énormément d\'erreurs avant même d\'exécuter le programme.',
          ],
          analogy:
              'Imaginez un chef de chantier (le compilateur) qui vérifie chaque plan avant de '
              'poser la première pierre. Il refuse tout plan risqué — mais une fois le feu vert '
              'donné, le bâtiment est d\'une solidité redoutable.',
          codeExample: const CodeExample(
            caption: 'Le programme Rust le plus simple qui soit',
            code: 'fn main() {\n    println!("Bonjour, RustForge !");\n}',
            lineNotes: [
              LineNote(line: 1, explanation: 'Déclare la fonction main, point d\'entrée obligatoire.'),
              LineNote(line: 2, explanation: 'println! est une macro qui affiche du texte suivi d\'un retour à la ligne.'),
              LineNote(line: 3, explanation: 'Accolade fermante qui termine le corps de main.'),
            ],
          ),
          keyPoints: const [
            'Rust est compilé : le code source devient un binaire natif.',
            'La sécurité mémoire est vérifiée à la compilation, sans garbage collector.',
            'Rust est statiquement typé : les erreurs de type sont détectées tôt.',
          ],
          warnings: const [
            'Rust a une réputation de langage « difficile » : c\'est surtout vrai les premières '
                'semaines, le temps de comprendre l\'ownership. Ça devient ensuite très naturel.',
          ],
          commonMistakes: const [
            'Confondre Rust avec un langage « comme le C mais avec une syntaxe moderne » : '
                'le vrai changement de paradigme, c\'est l\'ownership, pas la syntaxe.',
          ],
          devTip:
              'Ne cherchez pas à tout comprendre du système de types dès le premier jour. '
              'La pédagogie de cette formation vous y amène progressivement, niveau par niveau.',
          exerciseId: 'ex-l-1-1-1',
          correction:
              'Rust élimine les bugs mémoire à la compilation grâce à l\'ownership, sans '
              'ramasse-miettes, tout en restant aussi rapide que le C.',
          summary:
              'Rust = performance native + sécurité mémoire vérifiée à la compilation, '
              'sans garbage collector.',
        ),
        Lesson(
          id: 'l-1-1-2',
          chapterId: 'n1-c1',
          title: 'Dans quels domaines utilise-t-on Rust ?',
          objective: 'Situer les usages concrets de Rust dans l\'industrie.',
          estimatedMinutes: 5,
          introduction:
              'Rust est utilisé partout où la performance et la fiabilité comptent : '
              'systèmes, réseau, jeux vidéo, blockchain, outils en ligne de commande...',
          explanation: const [
            'Systèmes et infrastructure : des composants de Linux, Android et Windows utilisent '
                'du Rust pour remplacer du code C/C++ historiquement source de failles de sécurité.',
            'Web backend : des frameworks comme Actix ou Axum permettent de construire des API '
                'très performantes et économes en ressources.',
            'Outils en ligne de commande (CLI) : ripgrep, fd, bat sont des outils Rust devenus '
                'des références pour leur rapidité.',
            'WebAssembly, moteurs de jeux, blockchain (Solana), et bases de données modernes '
                '(TiKV) complètent la liste.',
          ],
          analogy:
              'Rust est comme un couteau suisse haut de gamme : on ne l\'utilise pas partout, '
              'mais partout où on l\'utilise, il tient des promesses fortes de fiabilité.',
          codeExample: const CodeExample(
            caption: 'Un petit outil CLI typique du monde Rust',
            code: 'fn main() {\n'
                '    let nom = "RustForge";\n'
                '    println!("Analyse de {} terminée avec succès.", nom);\n'
                '}',
            lineNotes: [
              LineNote(line: 2, explanation: 'Une variable texte, typique d\'un petit outil CLI.'),
              LineNote(line: 3, explanation: 'Les {} sont remplacés par la valeur de nom.'),
            ],
          ),
          keyPoints: const [
            'Systèmes, réseau, CLI, jeux, WebAssembly, blockchain : Rust est généraliste.',
            'Des géants (Microsoft, Google, Amazon, Meta) investissent massivement en Rust.',
          ],
          warnings: const [
            'Rust n\'est pas toujours le bon choix : pour un script rapide et jetable, '
                'un langage de script reste souvent plus efficace en temps de développement.',
          ],
          commonMistakes: const [
            'Penser que Rust est réservé aux systèmes bas niveau : il est aussi très utilisé côté web et CLI.',
          ],
          devTip: 'Regardez les projets « Awesome Rust » sur GitHub pour voir la diversité des usages réels.',
          exerciseId: 'ex-l-1-1-2',
          correction:
              'Rust est utilisé en systèmes, web backend, CLI, jeux, WebAssembly et blockchain, '
              'partout où performance et fiabilité sont critiques.',
          summary: 'Rust couvre un spectre large : du noyau système aux API web modernes.',
        ),
      ],
    ),
    Chapter(
      id: 'n1-c2',
      levelId: 'niveau-1',
      title: 'Installer et utiliser les outils',
      description: 'rustup, rustc, Cargo, et la structure d\'un projet.',
      lessons: [
        Lesson(
          id: 'l-1-2-1',
          chapterId: 'n1-c2',
          title: 'rustup, rustc et Cargo',
          objective: 'Comprendre le rôle des trois outils fondamentaux de l\'écosystème Rust.',
          estimatedMinutes: 7,
          introduction:
              'Trois outils suffisent pour tout faire en Rust : rustup installe et gère les '
              'versions, rustc compile, Cargo orchestre les projets.',
          explanation: const [
            'rustup est le gestionnaire de versions et de toolchains (stable, beta, nightly). '
                'Il s\'installe une fois et permet de mettre à jour Rust avec `rustup update`.',
            'rustc est le compilateur brut. On l\'utilise rarement à la main directement, '
                'mais c\'est lui qui, in fine, transforme le code source en binaire.',
            'Cargo est le gestionnaire de projet et de dépendances : il crée la structure '
                'du projet, télécharge les crates (bibliothèques), compile et lance le programme.',
          ],
          analogy:
              'rustup est le magasin d\'outils, rustc est le marteau, Cargo est le chef de chantier '
              'qui organise le travail et sait quel outil utiliser à quel moment.',
          codeExample: const CodeExample(
            caption: 'Les commandes à connaître dès le premier jour',
            code: 'rustup --version\n'
                'rustc --version\n'
                'cargo --version\n'
                'cargo new mon_projet\n'
                'cd mon_projet\n'
                'cargo run',
            lineNotes: [
              LineNote(line: 4, explanation: 'Crée un nouveau projet Cargo avec sa structure standard.'),
              LineNote(line: 6, explanation: 'Compile puis exécute le programme en une seule commande.'),
            ],
          ),
          keyPoints: const [
            'rustup gère les versions, rustc compile, Cargo orchestre le projet.',
            '`cargo new` crée un projet, `cargo run` le compile et l\'exécute.',
            '`cargo build` compile sans exécuter, `cargo check` vérifie sans produire de binaire (rapide).',
          ],
          warnings: const [
            'Ne compilez jamais avec `rustc fichier.rs` pour un vrai projet : utilisez Cargo, '
                'même pour un projet à un seul fichier, cela vous évitera des soucis plus tard.',
          ],
          commonMistakes: const [
            'Oublier `cargo check` : c\'est la commande la plus rapide pour valider que le code '
                'compile pendant qu\'on écrit, sans attendre la génération complète du binaire.',
          ],
          devTip: 'Prenez l\'habitude de lancer `cargo check` très régulièrement pendant que vous codez : c\'est quasi instantané.',
          exerciseId: 'ex-l-1-2-1',
          correction:
              'rustup gère les toolchains, rustc compile le code source, Cargo gère le projet '
              '(dépendances, build, exécution) — Cargo est l\'outil que l\'on utilise au quotidien.',
          summary: 'rustup = versions, rustc = compilateur, Cargo = chef d\'orchestre du projet.',
        ),
        Lesson(
          id: 'l-1-2-2',
          chapterId: 'n1-c2',
          title: 'Premier programme et structure Cargo',
          objective: 'Écrire, compiler et comprendre la structure d\'un projet Cargo.',
          estimatedMinutes: 8,
          introduction:
              '`cargo new` génère une arborescence standard que l\'on retrouve dans tous les projets Rust.',
          explanation: const [
            'Un projet Cargo contient un fichier `Cargo.toml` (métadonnées + dépendances) et un '
                'dossier `src/` avec au minimum `main.rs`.',
            'La fonction `fn main()` est le point d\'entrée : c\'est la première chose exécutée '
                'quand on lance le programme.',
            'La macro `println!` affiche du texte sur la sortie standard, suivi d\'un retour à '
                'la ligne. Le `!` indique que c\'est une macro, pas une fonction classique.',
            'Les commentaires commencent par `//` (ligne) ou `/* ... */` (bloc) et sont ignorés '
                'par le compilateur — ils servent uniquement les humains.',
          ],
          analogy:
              'Cargo.toml est la carte d\'identité du projet (nom, version, ingrédients/dépendances), '
              'src/main.rs est la recette elle-même.',
          codeExample: const CodeExample(
            caption: 'src/main.rs généré par cargo new',
            code: '// Point d\'entrée du programme\n'
                'fn main() {\n'
                '    // Affiche un message de bienvenue\n'
                '    println!("Hello, world!");\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: 'Commentaire de ligne : ignoré par le compilateur.'),
              LineNote(line: 2, explanation: 'main() : point d\'entrée, sans paramètre, sans valeur de retour ici.'),
              LineNote(line: 4, explanation: 'println! affiche le texte puis passe à la ligne suivante.'),
            ],
          ),
          keyPoints: const [
            'Cargo.toml = métadonnées et dépendances ; src/main.rs = code source.',
            'fn main() est le point d\'entrée obligatoire d\'un exécutable.',
            'println! est une macro (notez le `!`), pas une fonction.',
          ],
          warnings: const [
            'Oublier le `!` après println fait échouer la compilation : `println` seul n\'existe pas.',
          ],
          commonMistakes: const [
            'Oublier le point-virgule à la fin d\'une instruction comme println!(...);',
            'Mettre le code en dehors de fn main() en pensant qu\'il s\'exécutera quand même.',
          ],
          devTip: 'Utilisez `cargo run` en boucle pendant l\'apprentissage : voir le résultat immédiatement ancre mieux les concepts.',
          exerciseId: 'ex-l-1-2-2',
          correction:
              'Le point d\'entrée est fn main(). println!("Hello, world!"); affiche le texte suivi '
              'd\'un retour à la ligne. Le projet est organisé par Cargo.toml + src/main.rs.',
          summary: 'Un projet Cargo = Cargo.toml + src/main.rs, avec fn main() comme point d\'entrée.',
        ),
        Lesson(
          id: 'l-1-2-3',
          chapterId: 'n1-c2',
          title: 'Installer Rust avec rustup, étape par étape',
          objective: 'Savoir installer, vérifier et mettre à jour Rust sur sa machine.',
          estimatedMinutes: 6,
          introduction:
              'L\'installation officielle de Rust passe toujours par rustup, quel que soit le système '
              'd\'exploitation : c\'est le seul chemin d\'installation recommandé par l\'équipe Rust.',
          explanation: const [
            'Sur macOS et Linux, une seule commande shell (fournie sur rust-lang.org) télécharge et '
                'exécute le script d\'installation de rustup. Sur Windows, on installe l\'exécutable '
                'rustup-init.exe, qui vérifie au passage la présence des outils de compilation Visual '
                'Studio nécessaires (MSVC) ou propose la chaîne GNU alternative.',
            'Pendant l\'installation, rustup pose quelques questions (chaîne par défaut, modification '
                'du PATH...) : le choix « installation par défaut » convient dans l\'immense majorité '
                'des cas pour démarrer.',
            'Une fois installé, il faut généralement ouvrir un nouveau terminal (ou recharger le '
                'profil shell) pour que les commandes rustc, cargo et rustup soient reconnues, le temps '
                'que la variable PATH mise à jour soit prise en compte.',
            'rustup permet aussi d\'installer plusieurs toolchains en parallèle (stable, beta, nightly) '
                'et de basculer de l\'une à l\'autre par projet avec un fichier rust-toolchain.toml, ou '
                'globalement avec `rustup default nightly` par exemple.',
          ],
          analogy:
              'rustup est à Rust ce qu\'un gestionnaire de versions Node (comme nvm) est à JavaScript : '
              'il installe, mais surtout il permet de gérer plusieurs versions sans tout réinstaller à la main.',
          codeExample: const CodeExample(
            caption: 'Vérifier et maintenir son installation',
            code: 'rustup show\n'
                'rustup update\n'
                'rustc --version\n'
                'cargo --version',
            lineNotes: [
              LineNote(line: 1, explanation: 'Affiche la toolchain active et son état.'),
              LineNote(line: 2, explanation: 'Met à jour rustup lui-même ainsi que toutes les toolchains installées.'),
              LineNote(line: 3, explanation: 'Confirme la version du compilateur réellement utilisée.'),
            ],
          ),
          keyPoints: const [
            'rustup est l\'unique méthode d\'installation officiellement recommandée.',
            'Un nouveau terminal est parfois nécessaire après l\'installation pour que le PATH soit à jour.',
            '`rustup update` maintient Rust à jour ; `rustup show` affiche l\'état actuel.',
          ],
          warnings: const [
            'Installer Rust via le gestionnaire de paquets du système (apt, etc.) fonctionne, mais '
                'rend les mises à jour et la gestion multi-toolchain plus difficiles : rustup reste préférable.',
          ],
          commonMistakes: const [
            'Ne pas ouvrir un nouveau terminal après l\'installation, puis conclure à tort que « Rust ne s\'installe pas ».',
          ],
          devTip: 'En cas de doute sur votre installation, `rustup show` donne en une seule commande tout ce qu\'il faut savoir : toolchain active, cible, chemin.',
          exerciseId: 'ex-l-1-2-3',
          correction:
              'rustup est l\'outil officiel d\'installation et de gestion des versions de Rust ; '
              '`rustup update` maintient l\'installation à jour, `rustup show` affiche son état.',
          summary: 'Rust s\'installe toujours via rustup, qui gère aussi les mises à jour et les multiples toolchains.',
        ),
        Lesson(
          id: 'l-1-2-4',
          chapterId: 'n1-c2',
          title: 'Compiler puis exécuter : build, run et check',
          objective: 'Distinguer clairement compilation et exécution, et choisir la bonne commande Cargo selon le besoin.',
          estimatedMinutes: 6,
          introduction:
              'Compiler et exécuter sont deux étapes distinctes : Cargo propose plusieurs commandes '
              'selon que l\'on veut seulement vérifier, produire un binaire, ou l\'exécuter directement.',
          explanation: const [
            '`cargo build` COMPILE le projet et produit un binaire dans `target/debug/` (ou `target/release/` '
                'avec `--release`), mais ne l\'exécute pas. C\'est utile pour préparer un binaire à distribuer '
                'ou tester ailleurs.',
            '`cargo run` compile PUIS exécute immédiatement le binaire produit : c\'est la commande la '
                'plus utilisée au quotidien pendant le développement.',
            '`cargo check` va plus vite que les deux précédentes : il vérifie que le code compile '
                '(erreurs de types, de syntaxe, de borrow checker) SANS générer de binaire final. '
                'C\'est la commande à utiliser en boucle pendant que vous écrivez du code.',
            'Le mode `--release` active les optimisations du compilateur (code plus rapide, mais '
                'compilation plus longue) : à réserver au binaire final, pas au développement quotidien '
                'où la vitesse de compilation prime.',
          ],
          analogy:
              'cargo check, c\'est relire une lettre pour vérifier l\'orthographe sans l\'imprimer ; '
              'cargo build, c\'est l\'imprimer ; cargo run, c\'est l\'imprimer ET l\'envoyer aussitôt.',
          codeExample: const CodeExample(
            caption: 'Les trois commandes, du plus rapide au plus complet',
            code: 'cargo check   # vérifie sans rien produire : le plus rapide\n'
                'cargo build   # compile et produit target/debug/mon_projet\n'
                'cargo run     # compile (si besoin) puis exécute\n'
                'cargo build --release   # compile avec optimisations, plus lent',
            lineNotes: [
              LineNote(line: 1, explanation: 'Idéal en boucle pendant l\'écriture du code : quasi instantané.'),
              LineNote(line: 3, explanation: 'La commande la plus utilisée au quotidien pour tester son programme.'),
              LineNote(line: 4, explanation: 'Réservé à la version finale : optimisée mais plus longue à compiler.'),
            ],
          ),
          keyPoints: const [
            'cargo check = vérifie sans produire de binaire (le plus rapide).',
            'cargo build = compile et produit un binaire, sans l\'exécuter.',
            'cargo run = compile puis exécute immédiatement.',
            '--release active les optimisations, au prix d\'une compilation plus longue.',
          ],
          warnings: const [
            'Ne testez jamais les performances réelles d\'un programme Rust en mode debug (sans '
                '--release) : le code non optimisé peut être plusieurs fois plus lent.',
          ],
          commonMistakes: const [
            'Utiliser cargo run à chaque petite modification alors que cargo check suffirait et serait bien plus rapide.',
          ],
          devTip: 'Réservez cargo run pour quand vous avez réellement besoin de voir le programme s\'exécuter ; cargo check pour tout le reste.',
          exerciseId: 'ex-l-1-2-4',
          correction:
              'cargo check vérifie sans compiler de binaire complet (rapide), cargo build compile sans '
              'exécuter, cargo run compile puis exécute : trois commandes pour trois besoins différents.',
          summary: 'Compiler (build) et exécuter (run) sont deux étapes séparées ; check permet de vérifier sans payer le coût de la compilation complète.',
        ),
      ],
    ),
    chapterN1C3,
  ],
);
