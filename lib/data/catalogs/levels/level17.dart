import '../../../domain/models/lesson.dart';
import 'extra/level17_extra.dart';

final level17 = LearningLevel(
  id: 'niveau-17',
  index: 17,
  title: 'Cargo avancé',
  subtitle: 'Dépendances, features, profiles, workspaces, documentation et publication de crates.',
  chapters: [
    Chapter(
      id: 'n17-c1',
      levelId: 'niveau-17',
      title: 'Dépendances, features et profiles',
      description: 'Déclarer des dépendances, comprendre le versionnage sémantique, activer des fonctionnalités optionnelles et régler les profils de compilation.',
      lessons: [
        Lesson(
          id: 'l-17-1-1',
          chapterId: 'n17-c1',
          title: 'Cargo.toml et dépendances',
          objective: 'Lire et écrire un Cargo.toml, et comprendre le versionnage sémantique (semver) des dépendances.',
          estimatedMinutes: 7,
          introduction:
              'Cargo.toml est le fichier de configuration central d\'un projet Rust : il déclare le nom '
              'du crate, sa version, et toutes ses dépendances.',
          explanation: const [
            'Cargo.toml comporte plusieurs sections : [package] pour les métadonnées (nom, version, '
                'édition), [dependencies] pour les dépendances utilisées par le code de production, '
                '[dev-dependencies] pour celles qui ne servent qu\'aux tests et benchmarks, et '
                '[build-dependencies] pour un éventuel script build.rs.',
            'Rust suit le versionnage sémantique (semver) : major.minor.patch. Écrire serde = "1.4" '
                'équivaut par défaut à une contrainte caret ^1.4, qui accepte toute version compatible '
                '(>= 1.4.0, < 2.0.0) — un incrément de version majeure signale au contraire un changement '
                'potentiellement incompatible.',
            'Cargo.lock enregistre les versions exactes réellement utilisées lors d\'une compilation, pour '
                'garantir des builds reproductibles. Pour une application (binaire), on le commit dans le '
                'dépôt Git ; pour une bibliothèque destinée à être réutilisée, on le laisse généralement '
                'hors du dépôt afin de ne pas figer les choix de version des utilisateurs.',
            'Une dépendance peut aussi cibler un chemin local (path = "../autre_crate") ou un dépôt Git '
                '(git = "https://...") plutôt qu\'une version publiée sur crates.io, pratique en développement.',
          ],
          analogy:
              'Cargo.toml est comme la liste d\'ingrédients d\'une recette de cuisine : elle précise ce '
              'dont on a besoin et dans quelle fourchette acceptable (semver). Cargo.lock, lui, est le '
              'ticket de caisse listant exactement ce qui a été acheté au magasin ce jour-là.',
          codeExample: const CodeExample(
            caption: 'Un Cargo.toml typique avec dépendances et dépendances de développement',
            code:
                '[package]\n'
                'name = "mon_projet"\n'
                'version = "0.1.0"\n'
                'edition = "2021"\n'
                '\n'
                '[dependencies]\n'
                'serde = { version = "1.0", features = ["derive"] }\n'
                'rand = "0.8"\n'
                '\n'
                '[dev-dependencies]\n'
                'criterion = "0.5"',
            lineNotes: [
              LineNote(
                line: 7,
                explanation: 'serde active la feature "derive" pour utiliser #[derive(Serialize, Deserialize)].',
              ),
              LineNote(
                line: 10,
                explanation: '[dev-dependencies] : uniquement compilé pour les tests et benchmarks, jamais livré en production.',
              ),
            ],
          ),
          keyPoints: const [
            '[dependencies] pour le code de production, [dev-dependencies] pour les tests et benchmarks uniquement.',
            'Une version "1.4" est comprise comme ^1.4 : compatible jusqu\'à la prochaine version majeure exclue.',
            'Cargo.lock fige les versions exactes résolues, pour des builds reproductibles.',
          ],
          warnings: const [
            'Changer une dépendance vers sa version majeure suivante peut casser la compilation : lisez '
                'toujours le changelog avant de mettre à jour manuellement une contrainte au-delà de sa plage semver actuelle.',
          ],
          commonMistakes: const [
            'Oublier de committer Cargo.lock pour une application binaire, ce qui rend le build non reproductible d\'une machine à l\'autre.',
            'Placer une dépendance de test (comme criterion) dans [dependencies] au lieu de [dev-dependencies], ce qui l\'embarque inutilement dans le binaire de production.',
          ],
          devTip:
              'Utilisez cargo update -p <nom_crate> pour mettre à jour une seule dépendance dans les '
              'limites de sa contrainte semver, sans toucher au reste de Cargo.lock.',
          exerciseId: 'ex-l-17-1-1',
          correction:
              'La contrainte "1.4" équivaut à ^1.4 (>= 1.4.0, < 2.0.0) : Cargo ne choisira jamais '
              'automatiquement la version 2.0.0, un changement majeur nécessite une modification manuelle de Cargo.toml.',
          summary: 'Cargo.toml déclare le projet et ses dépendances ; les contraintes semver protègent des mises à jour majeures silencieuses.',
        ),
        Lesson(
          id: 'l-17-1-2',
          chapterId: 'n17-c1',
          title: 'Features et profiles de compilation',
          objective: 'Définir des fonctionnalités optionnelles (features) et personnaliser les profils de compilation (dev, release, custom).',
          estimatedMinutes: 8,
          introduction:
              'Les features permettent d\'activer du code conditionnellement, et les profiles règlent '
              'finement comment Cargo compile votre projet (optimisations, informations de débogage...).',
          explanation: const [
            'La section [features] déclare des noms de fonctionnalités optionnelles, chacune pouvant '
                'activer d\'autres features en cascade. default = [...] liste les features actives sans '
                'rien préciser. Dans le code, #[cfg(feature = "nom")] compile un bloc uniquement si la '
                'feature correspondante est active.',
            'Les profiles [profile.dev] et [profile.release] contrôlent des réglages comme opt-level '
                '(niveau d\'optimisation), debug (informations de débogage), overflow-checks ou lto (link-time '
                'optimization). On peut aussi définir des profils personnalisés qui héritent d\'un profil existant.',
            'cargo build compile en profil dev par défaut : compilation rapide, exécution plus lente, '
                'vérifications de dépassement d\'entier activées. cargo build --release utilise le profil '
                'release : compilation plus lente, mais binaire optimisé et bien plus rapide à l\'exécution.',
            'cargo run --features avance active une feature précise pour une compilation donnée, en plus '
                'de celles listées dans default.',
          ],
          analogy:
              'Les features sont comme les options cochées sur un bon de commande de voiture (sièges '
              'chauffants, toit ouvrant) : la voiture assemblée diffère selon les cases cochées. Les '
              'profiles, eux, sont comme choisir un mode « éco » ou « sport » : même véhicule, réglage '
              'moteur différent.',
          codeExample: const CodeExample(
            caption: 'Déclaration de features et d\'un profil release optimisé',
            code:
                '// Cargo.toml\n'
                '[features]\n'
                'default = ["couleurs"]\n'
                'couleurs = []\n'
                'avance = ["couleurs"]\n'
                '\n'
                '[profile.release]\n'
                'opt-level = 3\n'
                'lto = true\n'
                '\n'
                '// src/main.rs\n'
                '#[cfg(feature = "couleurs")]\n'
                'fn afficher_titre() {\n'
                '    println!("Titre en couleur");\n'
                '}\n'
                '\n'
                '#[cfg(not(feature = "couleurs"))]\n'
                'fn afficher_titre() {\n'
                '    println!("Titre");\n'
                '}',
            lineNotes: [
              LineNote(
                line: 3,
                explanation: 'default active automatiquement "couleurs" si rien n\'est précisé au build.',
              ),
              LineNote(
                line: 5,
                explanation: 'avance dépend de couleurs : activer avance active aussi couleurs en cascade.',
              ),
              LineNote(
                line: 12,
                explanation: '#[cfg(feature = "couleurs")] : ce bloc n\'est compilé que si la feature est active.',
              ),
            ],
          ),
          keyPoints: const [
            '#[cfg(feature = "nom")] compile conditionnellement du code selon les features activées.',
            'Une feature peut en activer d\'autres en cascade (comme avance qui active couleurs).',
            'cargo build --release utilise [profile.release] : plus lent à compiler, bien plus rapide à l\'exécution.',
          ],
          warnings: const [
            'Cargo suppose que les features sont additives (elles ne font qu\'ajouter du code, jamais en '
                'retirer) : deux crates dépendant du même crate avec des features différentes voient l\'union '
                'de toutes les features activées dans tout le graphe de dépendances.',
          ],
          commonMistakes: const [
            'Concevoir deux features qui s\'excluent mutuellement (une désactive ce que l\'autre active) : cela viole le principe d\'additivité et provoque des comportements incohérents selon l\'ordre de résolution.',
            'Comparer les performances d\'un programme compilé en mode dev (sans --release) : les résultats n\'ont aucune valeur, le mode dev n\'est pas optimisé.',
          ],
          devTip:
              'Utilisez toujours cargo build --release ou cargo run --release pour mesurer des performances '
              'réelles : les écarts avec le mode dev sont souvent de plusieurs ordres de grandeur.',
          exerciseId: 'ex-l-17-1-2',
          correction:
              'On déclare d\'abord la feature dans Cargo.toml, puis on conditionne le code avec '
              '#[cfg(feature = "...")], avant de compiler en l\'activant explicitement avec --features.',
          summary: 'Les features activent du code conditionnellement, les profiles réglent l\'optimisation de la compilation.',
        ),
      ],
    ),
    Chapter(
      id: 'n17-c2',
      levelId: 'niveau-17',
      title: 'Workspaces, documentation et publication',
      description: 'Organiser plusieurs crates dans un workspace, documenter son code, et publier une crate sur crates.io.',
      lessons: [
        Lesson(
          id: 'l-17-2-1',
          chapterId: 'n17-c2',
          title: 'Workspaces : organiser plusieurs crates',
          objective: 'Structurer un projet en plusieurs crates au sein d\'un workspace Cargo partageant un même Cargo.lock.',
          estimatedMinutes: 7,
          introduction:
              'Un workspace regroupe plusieurs crates liés entre eux (une bibliothèque, un CLI, des '
              'utilitaires) sous un Cargo.toml racine commun.',
          explanation: const [
            'Le Cargo.toml racine d\'un workspace contient une section [workspace] avec members = '
                '["core", "cli"], listant les sous-dossiers considérés comme des membres. Ce Cargo.toml '
                'racine n\'a généralement pas de section [package] : c\'est un « manifeste virtuel ».',
            'Tous les membres du workspace partagent un unique Cargo.lock et un unique dossier target/, '
                'ce qui garantit que toutes les versions de dépendances communes sont résolues de façon cohérente entre les membres.',
            'Chaque membre possède son propre Cargo.toml avec sa propre section [package], et peut '
                'dépendre d\'un autre membre via une dépendance de chemin : core = { path = "../core" }.',
            'cargo build et cargo test, lancés à la racine, s\'appliquent à tous les membres. On peut '
                'cibler un membre précis avec l\'option -p <nom_crate>, par exemple cargo test -p core.',
          ],
          analogy:
              'Un workspace est comme un immeuble de bureaux partagé par plusieurs petites entreprises '
              '(les crates) : elles partagent la même adresse, le même ascenseur et le même règlement '
              'intérieur (Cargo.lock), mais chacune a sa propre porte (Cargo.toml) et sa propre activité (code).',
          codeExample: const CodeExample(
            caption: 'Un workspace avec deux membres, core et cli',
            code:
                '# Cargo.toml (racine du workspace)\n'
                '[workspace]\n'
                'members = ["core", "cli"]\n'
                '\n'
                '# core/Cargo.toml\n'
                '[package]\n'
                'name = "core"\n'
                'version = "0.1.0"\n'
                'edition = "2021"\n'
                '\n'
                '# cli/Cargo.toml\n'
                '[package]\n'
                'name = "cli"\n'
                'version = "0.1.0"\n'
                'edition = "2021"\n'
                '\n'
                '[dependencies]\n'
                'core = { path = "../core" }',
            lineNotes: [
              LineNote(
                line: 3,
                explanation: 'members liste les dossiers considérés comme membres du workspace.',
              ),
              LineNote(
                line: 18,
                explanation: 'cli dépend de core via un chemin relatif, résolu localement dans le workspace.',
              ),
            ],
          ),
          keyPoints: const [
            'Un workspace partage un unique Cargo.lock et un unique dossier target/ entre tous ses membres.',
            'Chaque membre a son propre Cargo.toml avec [package], et peut dépendre des autres via path.',
            'cargo test -p <crate> cible un seul membre ; sans -p, la commande s\'applique à tout le workspace.',
          ],
          warnings: const [
            'Tous les membres partagent la résolution de dépendances communes : un conflit de version '
                'entre deux membres sur une même dépendance doit être résolu à l\'échelle du workspace entier.',
          ],
          commonMistakes: const [
            'Créer un nouveau crate sur le disque sans l\'ajouter à members dans le Cargo.toml racine : il n\'est alors reconnu par aucune commande cargo lancée à la racine.',
            'Utiliser un chemin absolu plutôt qu\'un chemin relatif (path = "../core") pour une dépendance entre membres, ce qui casse le projet dès qu\'il est déplacé ou cloné ailleurs.',
          ],
          devTip:
              'Lancez cargo test --workspace depuis la racine pour exécuter les tests de tous les membres '
              'en une seule commande, plutôt que de vous déplacer dans chaque sous-dossier.',
          exerciseId: 'ex-l-17-2-1',
          correction:
              'Le crate utils doit être ajouté à members = ["core", "cli", "utils"] dans le Cargo.toml '
              'racine : la simple présence d\'un Cargo.toml au bon endroit sur le disque ne suffit pas à en faire un membre du workspace.',
          summary: 'Un workspace regroupe plusieurs crates sous un Cargo.lock commun ; chaque membre doit figurer explicitement dans members.',
        ),
        Lesson(
          id: 'l-17-2-2',
          chapterId: 'n17-c2',
          title: 'Documentation avec cargo doc et publication sur crates.io',
          objective: 'Documenter son code avec des commentaires de doc et publier une crate sur crates.io.',
          estimatedMinutes: 8,
          introduction:
              'Rust traite la documentation comme un citoyen de première classe : cargo doc génère un '
              'site HTML directement depuis les commentaires du code source.',
          explanation: const [
            'Les commentaires /// documentent l\'élément qui suit immédiatement (une fonction, une '
                'struct...) et supportent le Markdown. Les commentaires //!, placés en tête de fichier, '
                'documentent le module ou le crate englobant lui-même.',
            'Un bloc de code à l\'intérieur d\'un commentaire /// (délimité par des ```) n\'est pas qu\'un '
                'exemple illustratif : il est réellement compilé ET exécuté par cargo test sous forme de '
                'doctest, ce qui garantit que la documentation ne devient jamais obsolète sans que les tests échouent.',
            'cargo doc --open génère la documentation HTML complète du projet (et de ses dépendances) et '
                'l\'ouvre dans le navigateur. Pour toute crate publiée, docs.rs génère et héberge '
                'automatiquement cette même documentation en ligne.',
            'Publier nécessite un compte crates.io relié via cargo login, un nom de crate unique, des '
                'métadonnées obligatoires (license, description) dans Cargo.toml, puis cargo publish. Les '
                'versions publiées sont immuables : impossible de les supprimer, seulement de les « yank » '
                '(cargo yank) pour empêcher de nouveaux projets de les adopter, sans casser ceux qui l\'utilisent déjà.',
          ],
          analogy:
              'Publier sur crates.io ressemble à l\'impression d\'un livre : une fois les exemplaires '
              'distribués (la version publiée), impossible de les reprendre aux lecteurs. On peut seulement '
              'coller un avertissement sur la couverture des futurs exemplaires (yank) recommandant l\'édition suivante.',
          codeExample: const CodeExample(
            caption: 'Documentation d\'une fonction avec un exemple compilé et testé (doctest)',
            code:
                '//! Utilitaires mathematiques simples pour RustForge.\n'
                '\n'
                '/// Additionne deux entiers.\n'
                '///\n'
                '/// # Exemples\n'
                '///\n'
                '/// ```\n'
                '/// let resultat = mon_projet::addition(2, 3);\n'
                '/// assert_eq!(resultat, 5);\n'
                '/// ```\n'
                'pub fn addition(a: i32, b: i32) -> i32 {\n'
                '    a + b\n'
                '}',
            lineNotes: [
              LineNote(
                line: 1,
                explanation: '//! documente le crate ou module englobant, pas l\'élément suivant.',
              ),
              LineNote(
                line: 3,
                explanation:
                    '/// documente pub fn addition, avec support du Markdown.',
              ),
              LineNote(
                line: 8,
                explanation: 'Ce bloc de code est un vrai doctest : compilé et exécuté par cargo test.',
              ),
            ],
          ),
          keyPoints: const [
            '/// documente l\'élément suivant, //! documente le module ou crate englobant.',
            'Un exemple de code dans un commentaire /// est réellement compilé et exécuté par cargo test (doctest).',
            'Une version publiée sur crates.io est immuable : cargo yank retire une version sans la supprimer.',
          ],
          warnings: const [
            'Ne committez jamais votre jeton d\'API crates.io dans Cargo.toml ou dans le dépôt Git : '
                'publier une crate est une action publique et pratiquement irréversible.',
          ],
          commonMistakes: const [
            'Oublier les champs license et description obligatoires dans Cargo.toml : cargo publish refuse alors la publication.',
            'Publier un changement cassant (breaking change) sans incrémenter la version majeure, ce qui casse silencieusement le build des utilisateurs suivant une contrainte semver par défaut.',
          ],
          devTip:
              'Lancez toujours cargo doc --open localement avant de publier, pour vérifier que vos '
              'commentaires /// se rendent correctement en HTML avant que le monde entier ne les voie.',
          exerciseId: 'ex-l-17-2-2',
          correction:
              'Renommer une fonction publique est un changement incompatible : selon semver, la prochaine '
              'version doit être 2.0.0, pas un simple incrément mineur ou patch.',
          summary: 'Les commentaires /// et //! génèrent une documentation vivante et testée ; crates.io impose des versions immuables et le respect strict du semver.',
        ),
      ],
    ),
    Chapter(
      id: 'n17-c3',
      levelId: 'niveau-17',
      title: 'Crates et publication en détail',
      description: 'Ce qu\'est un crate Rust (binaire ou bibliothèque), et le déroulé complet de la publication d\'une crate sur crates.io.',
      lessons: [
        Lesson(
          id: 'l-17-3-1',
          chapterId: 'n17-c3',
          title: 'Qu\'est-ce qu\'un crate ?',
          objective: 'Distinguer crate binaire et crate bibliothèque, comprendre la racine de crate, et savoir organiser plusieurs binaires dans un même paquet.',
          estimatedMinutes: 7,
          introduction:
              'En Rust, le mot « crate » désigne l\'unité de compilation la plus élémentaire : chaque fois '
              'que rustc compile quelque chose, il compile un crate.',
          explanation: const [
            'Un crate est soit un crate BINAIRE (il contient fn main() et produit un exécutable), soit un '
                'crate BIBLIOTHÈQUE (pas de main(), il expose des fonctionnalités destinées à être utilisées par '
                'd\'autres crates, compilées sous forme de .rlib).',
            'La racine de crate est le fichier de départ de son arbre de modules : src/main.rs est la racine '
                'du crate binaire, src/lib.rs est la racine du crate bibliothèque. Un même package Cargo peut '
                'contenir AU PLUS un crate bibliothèque, mais PLUSIEURS crates binaires : chaque fichier placé '
                'dans src/bin/ devient un crate binaire supplémentaire, indépendant, pouvant réutiliser le crate bibliothèque.',
            'Il ne faut pas confondre trois notions proches : le PACKAGE (ce que décrit Cargo.toml, avec ses '
                'métadonnées), le CRATE (une unité de compilation, l\'arbre de modules démarrant à une racine '
                'main.rs/lib.rs), et le MODULE (mod, un outil d\'organisation et de contrôle de visibilité À '
                'L\'INTÉRIEUR d\'un même crate). Cette distinction en trois niveaux est une source fréquente de confusion au début.',
            'crates.io est le registre public central où les crates sont publiées et peuvent être ajoutées '
                'comme dépendances par leur nom. Un nom de crate devient unique GLOBALEMENT dès sa première '
                'publication, contrairement à un nom de module, qui n\'a besoin d\'être unique qu\'à l\'intérieur de son propre crate.',
          ],
          analogy:
              'Un package Cargo est comme un immeuble ; les crates qu\'il contient (au plus une bibliothèque, '
              'éventuellement plusieurs binaires) sont les appartements de cet immeuble ; les modules, à '
              'l\'intérieur d\'un crate, sont les pièces de chaque appartement.',
          codeExample: const CodeExample(
            caption:
                'Un package avec un crate bibliothèque et deux crates binaires',
            code:
                '// Cargo.toml\n'
                '[package]\n'
                'name = "boite_a_outils"\n'
                'version = "0.1.0"\n'
                'edition = "2021"\n'
                '\n'
                '// src/lib.rs (racine du crate bibliotheque "boite_a_outils")\n'
                'pub fn saluer(nom: &str) -> String {\n'
                '    format!("Bonjour, {} !", nom)\n'
                '}\n'
                '\n'
                '// src/main.rs (racine du crate binaire principal)\n'
                'fn main() {\n'
                '    println!("{}", boite_a_outils::saluer("RustForge"));\n'
                '}\n'
                '\n'
                '// src/bin/second_outil.rs (un DEUXIEME crate binaire, independant)\n'
                'fn main() {\n'
                '    println!("{}", boite_a_outils::saluer("Deuxieme outil"));\n'
                '}',
            lineNotes: [
              LineNote(
                line: 7,
                explanation: 'src/lib.rs est la racine du crate bibliothèque : ses éléments pub forment l\'API du crate.',
              ),
              LineNote(
                line: 12,
                explanation: 'src/main.rs est la racine du crate binaire principal, il peut utiliser le crate bibliothèque par son nom de package.',
              ),
              LineNote(
                line: 17,
                explanation: 'Chaque fichier de src/bin/ est un crate binaire supplémentaire, compilé en un exécutable séparé.',
              ),
            ],
          ),
          keyPoints: const [
            'Un crate est l\'unité de compilation la plus élémentaire pour rustc : binaire (avec fn main) ou bibliothèque (src/lib.rs).',
            'src/main.rs et src/lib.rs sont les racines de crate ; src/bin/*.rs ajoute des crates binaires supplémentaires.',
            'Un package (décrit par Cargo.toml) peut contenir au plus UN crate bibliothèque, mais PLUSIEURS crates binaires.',
          ],
          warnings: const [
            'Ne confondez pas package, crate et module : un package est décrit par Cargo.toml, un crate est '
                'une racine de compilation (main.rs/lib.rs), un module (mod) organise le code À L\'INTÉRIEUR d\'un même crate.',
          ],
          commonMistakes: const [
            'Croire qu\'un projet Cargo est obligatoirement un seul crate : un même package peut contenir un crate bibliothèque ET plusieurs crates binaires dans src/bin/.',
            'Vouloir publier un crate sous un nom déjà pris sur crates.io : les noms de crates sont uniques globalement dès la première publication, contrairement aux noms de modules.',
          ],
          devTip:
              'Utilisez src/bin/ pour ajouter de petits utilitaires ou exemples exécutables qui partagent la '
              'logique de votre bibliothèque principale, sans avoir à créer un workspace complet.',
          exerciseId: 'ex-l-17-3-1',
          correction:
              'Un package Cargo peut contenir au plus un crate bibliothèque (src/lib.rs) et plusieurs crates '
              'binaires (src/main.rs plus tout fichier de src/bin/), tous pouvant réutiliser les fonctions publiques de la bibliothèque.',
          summary: 'Un crate est l\'unité de compilation de rustc (binaire ou bibliothèque) ; un package peut regrouper une bibliothèque et plusieurs binaires.',
        ),
        Lesson(
          id: 'l-17-3-2',
          chapterId: 'n17-c3',
          title: 'Publier une crate sur crates.io, étape par étape',
          objective: 'Dérouler l\'intégralité du processus de publication d\'une crate : préparation des métadonnées, jeton API, cargo publish, et gestion des versions publiées avec cargo yank.',
          estimatedMinutes: 8,
          introduction:
              'Publier une crate rend son code disponible au monde entier en une seule commande — ce qui '
              'impose de préparer soigneusement son Cargo.toml avant d\'appuyer sur Entrée.',
          explanation: const [
            'La publication nécessite un compte crates.io (connecté via GitHub), un jeton d\'API généré dans '
                'les paramètres du compte, puis cargo login <jeton> qui l\'enregistre localement. Ce jeton ne '
                'doit jamais être committé dans un dépôt Git : il faut le régénérer immédiatement s\'il fuite.',
            'crates.io exige au minimum les champs license (ou license-file) et description dans Cargo.toml '
                'avant d\'accepter une publication ; repository, keywords et categories sont fortement '
                'recommandés (mais non bloquants) pour la découvrabilité de la crate.',
            'cargo publish --dry-run simule la publication sans rien envoyer, ce qui permet de vérifier le '
                'contenu exact du paquet avant de s\'engager. cargo package --list affiche précisément la liste '
                'des fichiers qui seraient inclus, en tenant compte des règles d\'exclusion éventuelles.',
            'Une fois cargo publish exécuté avec succès, cette version précise devient permanente et '
                'immuable : impossible de la supprimer ou de l\'écraser. Si un bug sérieux est découvert, cargo '
                'yank --vers X.Y.Z empêche tout NOUVEAU projet de résoudre cette version, sans casser les '
                'projets qui la référencent déjà dans leur Cargo.lock ; cargo yank --undo annule cette opération.',
          ],
          analogy:
              'cargo publish, c\'est comme envoyer une lettre recommandée : une fois postée, impossible de la '
              'rappeler du système postal. cargo yank, c\'est prévenir la poste de ne plus jamais redistribuer '
              'CE pli précis à de nouveaux destinataires, sans toucher aux exemplaires déjà livrés.',
          codeExample: const CodeExample(
            caption: 'Métadonnées minimales et séquence de publication',
            code:
                '# Cargo.toml (metadonnees minimales requises)\n'
                '[package]\n'
                'name = "boite_a_outils_rustforge"\n'
                'version = "0.1.0"\n'
                'edition = "2021"\n'
                'license = "MIT"\n'
                'description = "Petits utilitaires pedagogiques pour RustForge Academy"\n'
                '\n'
                '# Terminal : sequence de publication\n'
                'cargo login VOTRE_JETON_API\n'
                'cargo publish --dry-run\n'
                'cargo publish\n'
                'cargo yank --vers 0.1.0',
            lineNotes: [
              LineNote(
                line: 6,
                explanation: 'license est un champ obligatoire : cargo publish refuse la publication sans lui.',
              ),
              LineNote(
                line: 7,
                explanation: 'description est également obligatoire, elle apparaît sur la page crates.io de la crate.',
              ),
              LineNote(
                line: 11,
                explanation: '--dry-run simule la publication sans rien envoyer, à utiliser systématiquement en premier.',
              ),
              LineNote(
                line: 13,
                explanation: 'cargo yank retire une version défectueuse de la résolution pour les NOUVEAUX projets, sans la supprimer.',
              ),
            ],
          ),
          keyPoints: const [
            'license et description sont des métadonnées obligatoires dans Cargo.toml pour que cargo publish accepte de publier.',
            'cargo publish --dry-run simule la publication sans rien envoyer : à utiliser systématiquement avant la vraie commande.',
            'Une version publiée est immuable ; cargo yank empêche son adoption par de nouveaux projets sans casser ceux qui l\'utilisent déjà.',
          ],
          warnings: const [
            'Ne committez jamais votre jeton API crates.io dans Cargo.toml, un fichier de config ou '
                'l\'historique Git : régénérez-le immédiatement sur crates.io s\'il a fuité.',
          ],
          commonMistakes: const [
            'Publier directement sans --dry-run ni cargo package --list, et découvrir après coup que des fichiers inutiles ou sensibles ont été embarqués dans le paquet publié.',
            'Croire que cargo yank supprime une version : elle reste installable par tout projet dont le Cargo.lock la référence déjà, seule la résolution de NOUVEAUX projets est bloquée.',
          ],
          devTip:
              'Réservez un nom de crate qui vous tient à cœur tôt, même avec un contenu minimal en version '
              '0.0.1, tant que le nom souhaité est encore disponible sur crates.io.',
          exerciseId: 'ex-l-17-3-2',
          correction:
              'cargo yank --vers 0.1.0 empêche tout NOUVEAU projet de résoudre cette version précise, sans la '
              'supprimer ni casser les projets qui la référencent déjà dans leur Cargo.lock.',
          summary: 'Publier exige des métadonnées minimales (license, description), un jeton API, et --dry-run avant cargo publish ; cargo yank retire une version défectueuse sans jamais la supprimer.',
        ),
      ],
    ),
    chapterN17C4,
  ],
);
