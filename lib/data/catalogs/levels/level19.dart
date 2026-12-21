import '../../../domain/models/lesson.dart';
import 'extra/level19_extra.dart';

final level19 = LearningLevel(
  id: 'niveau-19',
  index: 19,
  title: 'Architecture professionnelle',
  subtitle: 'Organiser, sérialiser et fiabiliser un projet Rust comme en environnement professionnel.',
  chapters: [
    Chapter(
      id: 'n19-c1',
      levelId: 'niveau-19',
      title: 'Organiser un projet Rust à grande échelle',
      description: 'Workspaces Cargo, découpage en crates, modules et visibilité pour des projets qui dépassent le simple fichier main.rs.',
      lessons: [
        Lesson(
          id: 'l-19-1-1',
          chapterId: 'n19-c1',
          title: 'Workspaces Cargo : découper un projet en plusieurs crates',
          objective: 'Savoir structurer un projet Rust volumineux en workspace Cargo avec plusieurs crates.',
          estimatedMinutes: 10,
          introduction: 'Passé une certaine taille, un seul crate binaire devient ingérable : le workspace Cargo permet de le découper en plusieurs crates compilées ensemble.',
          explanation: const [
            'Un workspace est piloté par un Cargo.toml racine déclarant [workspace], qui liste des crates membres. Tous les membres partagent un seul Cargo.lock et un seul dossier target/, ce qui évite de recompiler les mêmes dépendances plusieurs fois.',
            'Le découpage le plus courant sépare un crate `core` (bibliothèque contenant la logique métier, testable indépendamment) d\'un crate `cli` ou `api` (le point d\'entrée qui dépend de core). Cette séparation clarifie les responsabilités : la logique ne dépend d\'aucun framework de livraison.',
            'La section [workspace.dependencies] centralise les numéros de version : chaque crate membre écrit ensuite `serde = { workspace = true }` au lieu de répéter la version, ce qui évite les divergences entre membres d\'un même projet.',
            'Un workspace apporte aussi des bénéfices pratiques : compilation en partie parallèle, tests du crate core sans avoir à démarrer le binaire complet, et possibilité d\'ajouter plus tard un second binaire (par exemple une API en plus de la CLI) sans dupliquer la logique.',
          ],
          analogy: 'Un workspace Cargo, c\'est comme un immeuble avec plusieurs appartements (les crates) qui partagent la même cage d\'escalier et les mêmes compteurs (le Cargo.lock, le dossier target/) : chaque appartement est indépendant, mais l\'ensemble est géré comme un seul bâtiment.',
          codeExample: const CodeExample(
            caption: 'Structure d\'un workspace à 3 crates',
            code: '[workspace]\n'
                'resolver = "2"\n'
                'members = ["core", "cli", "api"]\n'
                '\n'
                '[workspace.package]\n'
                'version = "0.4.0"\n'
                'edition = "2021"\n'
                '\n'
                '[workspace.dependencies]\n'
                'serde = { version = "1", features = ["derive"] }\n'
                'core = { path = "core" }',
            lineNotes: [
              LineNote(line: 1, explanation: '[workspace] indique que ce Cargo.toml pilote plusieurs crates au lieu d\'un seul projet.'),
              LineNote(line: 3, explanation: 'members liste les sous-crates : chacune a son propre dossier avec un Cargo.toml et un src/.'),
              LineNote(line: 5, explanation: 'workspace.package factorise version et edition pour éviter de les répéter dans chaque crate membre.'),
              LineNote(line: 9, explanation: 'workspace.dependencies centralise les versions ; chaque membre écrit ensuite serde = { workspace = true } au lieu de fixer un numéro de version.'),
            ],
          ),
          keyPoints: const [
            'Un workspace regroupe plusieurs crates sous un seul Cargo.lock et un seul dossier target/, ce qui accélère la compilation.',
            'Séparer un crate core (logique métier, testable) d\'un crate cli/api (point d\'entrée) clarifie les responsabilités.',
            'workspace.dependencies évite les versions divergentes entre crates d\'un même projet.',
          ],
          warnings: const [
            'Un workspace n\'est pas obligatoire dès le premier jour : le mettre en place trop tôt sur un petit projet ajoute de la complexité sans bénéfice réel.',
          ],
          commonMistakes: const [
            'Mettre toute la logique dans le crate binaire (main.rs) : impossible alors de la réutiliser ou de la tester facilement sans passer par le binaire entier.',
          ],
          devTip: 'Dans une équipe, créez un crate core sans aucune dépendance vers un framework web ou CLI : c\'est ce qui vous permettra de changer d\'interface (CLI, API, GUI) sans toucher à la logique métier.',
          exerciseId: 'ex-l-19-1-1',
          correction: 'Le crate cli référence la dépendance centralisée avec serde = { workspace = true }, qui réutilise la version et les features définies dans [workspace.dependencies] du Cargo.toml racine, sans dupliquer le numéro de version.',
          summary: 'Un workspace Cargo découpe un gros projet en crates indépendants (core, cli, api...) partageant un seul Cargo.lock, avec des versions de dépendances centralisées via workspace.dependencies.',
        ),
        Lesson(
          id: 'l-19-1-2',
          chapterId: 'n19-c1',
          title: 'Modules et visibilité : construire une API publique propre',
          objective: 'Maîtriser pub, pub(crate), pub(super) et l\'organisation en modules pour exposer une API claire.',
          estimatedMinutes: 9,
          introduction: 'Un module bien conçu n\'expose que ce qui doit l\'être : le reste est un détail d\'implémentation que l\'on peut faire évoluer librement.',
          explanation: const [
            'Par défaut en Rust, tout est privé au module qui le déclare. Les fichiers src/domain/user.rs, référencés par mod domain; puis mod user; dans le fichier parent, forment un arbre de modules dont la visibilité se contrôle finement.',
            'pub rend un élément visible à l\'extérieur du crate ; pub(crate) le rend visible dans tout le crate mais jamais depuis un crate externe ; pub(super) le rend visible seulement depuis le module parent. Ces nuances permettent de partager du code en interne sans l\'exposer publiquement.',
            'pub use permet de réexporter un élément à un autre endroit de l\'arbre : c\'est ce qui permet d\'avoir une organisation interne profonde (domain::user::User) tout en offrant une API plate et simple (mon_crate::User) à l\'extérieur.',
            'Le pattern prelude va plus loin : un module prelude regroupe les imports les plus courants d\'une bibliothèque, pour que les utilisateurs puissent écrire use mon_crate::prelude::*; plutôt que de multiplier les imports individuels.',
          ],
          analogy: 'Un module Rust bien pensé, c\'est comme un restaurant : les clients (le code externe) n\'ont accès qu\'à la salle et au menu (l\'API pub), jamais aux cuisines (les détails internes en pub(crate)).',
          codeExample: const CodeExample(
            caption: 'Exposer une API propre avec des re-exports',
            code: '// src/lib.rs\n'
                'mod repository;\n'
                'mod domain;\n'
                '\n'
                'pub use domain::user::User;\n'
                'pub use repository::UserRepository;\n'
                '\n'
                '// src/domain/user.rs\n'
                'pub struct User {\n'
                '    pub id: u64,\n'
                '    pub(crate) internal_score: f64,\n'
                '}\n'
                '\n'
                'impl User {\n'
                '    pub fn new(id: u64) -> Self {\n'
                '        User { id, internal_score: 0.0 }\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 2, explanation: 'mod repository; et mod domain; déclarent les sous-modules sans les rendre publics : ils restent des détails d\'implémentation.'),
              LineNote(line: 5, explanation: 'pub use remonte User au niveau racine du crate : l\'utilisateur écrit use mon_crate::User sans connaître le chemin interne domain::user::User.'),
              LineNote(line: 11, explanation: 'pub(crate) rend internal_score visible dans tout le crate, mais invisible pour un crate externe qui dépend de cette bibliothèque.'),
              LineNote(line: 15, explanation: 'new() est le seul moyen public de construire un User : le champ interne reste protégé par construction.'),
            ],
          ),
          keyPoints: const [
            'pub expose à l\'extérieur du crate ; pub(crate) expose seulement à l\'intérieur du crate ; sans rien, c\'est privé au module.',
            'pub use permet de réorganiser l\'arborescence interne sans exposer sa complexité aux utilisateurs de la bibliothèque.',
            'Une API publique minimale est plus facile à maintenir : moins on expose, plus on peut refactorer sans casser la compatibilité.',
          ],
          warnings: const [
            'Changer la visibilité d\'un champ ou d\'une fonction pub est un changement cassant pour les utilisateurs de votre crate : réfléchissez-y avant de publier.',
          ],
          commonMistakes: const [
            'Rendre tous les champs d\'une struct pub par facilité : cela empêche ensuite de faire respecter des invariants, comme un score qui doit rester entre 0 et 1.',
          ],
          devTip: 'Dans une bibliothèque destinée à être réutilisée, écrivez d\'abord les tests d\'intégration dans tests/ qui n\'utilisent que l\'API pub : si vous ne pouvez pas écrire un test sans passer par pub(crate), c\'est le signe que l\'API publique est incomplète.',
          exerciseId: 'ex-l-19-1-2',
          correction: 'Le compilateur renvoie error[E0616]: field `internal_score` of struct `User` is private, car pub(crate) rend le champ invisible depuis un crate externe, exactement comme s\'il n\'y avait aucun modificateur pub.',
          summary: 'pub, pub(crate) et pub use permettent de dessiner précisément la frontière entre API publique et détails internes d\'un crate.',
        ),
      ],
    ),
    Chapter(
      id: 'n19-c2',
      levelId: 'niveau-19',
      title: 'Sérialisation avec serde',
      description: 'Sérialiser et désérialiser des données Rust en JSON, et adapter le format produit avec les attributs serde.',
      lessons: [
        Lesson(
          id: 'l-19-2-1',
          chapterId: 'n19-c2',
          title: 'Serde et serde_json : sérialiser ses structures',
          objective: 'Utiliser #[derive(Serialize, Deserialize)] pour convertir des structures Rust en JSON et inversement.',
          estimatedMinutes: 9,
          introduction: 'serde est la bibliothèque de sérialisation de référence en Rust : un simple #[derive] suffit à rendre une struct sérialisable dans de nombreux formats.',
          explanation: const [
            'serde est un framework générique de sérialisation ; serde_json en est une implémentation concrète pour le JSON (il existe aussi serde_yaml, toml, bincode...). Le derive macro génère le code de conversion à la compilation, sans réflexion à l\'exécution : c\'est une abstraction sans coût.',
            'Pour l\'utiliser, on ajoute serde = { version = "1", features = ["derive"] } et serde_json = "1" dans les dépendances, puis on annote une struct avec #[derive(Serialize, Deserialize)].',
            'serde_json::to_string sérialise une valeur en String JSON, serde_json::from_str tente l\'opération inverse : les deux renvoient un Result, car une désérialisation peut échouer si le JSON reçu est malformé ou incomplet.',
            'Quand la structure du JSON n\'est pas connue à l\'avance (réponse d\'une API externe changeante), serde_json::Value permet de manipuler du JSON dynamique sans définir de struct rigide, quitte à en extraire ensuite les champs utiles.',
          ],
          analogy: 'serde est comme un traducteur universel : vous lui donnez le plan (la struct annotée), et il sait convertir vos données vers n\'importe quelle langue (JSON, YAML, TOML...) sans que vous ayez à réécrire le traducteur pour chaque langue.',
          codeExample: const CodeExample(
            caption: 'Sérialiser et désérialiser un utilisateur en JSON',
            code: 'use serde::{Deserialize, Serialize};\n'
                '\n'
                '#[derive(Serialize, Deserialize, Debug)]\n'
                'struct Utilisateur {\n'
                '    id: u64,\n'
                '    nom: String,\n'
                '    actif: bool,\n'
                '}\n'
                '\n'
                'fn main() -> Result<(), serde_json::Error> {\n'
                '    let u = Utilisateur { id: 1, nom: "Alice".to_string(), actif: true };\n'
                '\n'
                '    let json = serde_json::to_string(&u)?;\n'
                '    println!("{}", json);\n'
                '\n'
                '    let u2: Utilisateur = serde_json::from_str(&json)?;\n'
                '    println!("{:?}", u2);\n'
                '\n'
                '    Ok(())\n'
                '}',
            lineNotes: [
              LineNote(line: 3, explanation: 'Le derive macro génère à la compilation les implémentations de Serialize et Deserialize : aucune réflexion à l\'exécution, donc aucun coût de performance.'),
              LineNote(line: 13, explanation: 'to_string produit une String JSON ; le ? propage l\'erreur si un champ n\'est pas sérialisable (cas rare avec des types simples).'),
              LineNote(line: 16, explanation: 'from_str tente de reconstruire un Utilisateur à partir du JSON : le type annoté (: Utilisateur) guide serde sur la structure attendue.'),
            ],
          ),
          keyPoints: const [
            '#[derive(Serialize, Deserialize)] génère le code de conversion à la compilation, sans coût à l\'exécution.',
            'serde_json::to_string sérialise, serde_json::from_str désérialise ; les deux renvoient un Result.',
            'Le type cible de from_str doit être connu, via l\'annotation de type, pour que serde sache quoi construire.',
          ],
          warnings: const [
            'Une désérialisation peut échouer à l\'exécution, par exemple si le JSON est malformé ou incomplet, même si le code compile : ne jamais faire .unwrap() sur du JSON venant de l\'extérieur en production.',
          ],
          commonMistakes: const [
            'Oublier d\'ajouter la feature derive dans Cargo.toml (serde = { version = "1", features = ["derive"] }) : le derive macro n\'est pas activé par défaut.',
          ],
          devTip: 'Pour du JSON dont vous ne connaissez pas la structure exacte à l\'avance, utilisez serde_json::Value plutôt que de désérialiser directement dans une struct rigide, quitte à extraire ensuite les champs utiles.',
          exerciseId: 'ex-l-19-2-1',
          correction: 'to_string produit {"nom":"Clavier","prix":49.99} : les clés JSON reprennent exactement le nom des champs Rust, dans l\'ordre de déclaration de la struct, sans espaces superflus.',
          summary: 'serde + serde_json convertissent une struct annotée en JSON et inversement, avec un coût de performance nul grâce au derive macro.',
        ),
        Lesson(
          id: 'l-19-2-2',
          chapterId: 'n19-c2',
          title: 'Serde avancé : renommage, valeurs par défaut, enums',
          objective: 'Personnaliser la sérialisation serde avec rename, default et skip_serializing_if.',
          estimatedMinutes: 11,
          introduction: 'Les attributs serde permettent d\'adapter le JSON produit ou consommé à un format externe imposé, comme une convention camelCase ou des champs optionnels.',
          explanation: const [
            '#[serde(rename = "...")] et #[serde(rename_all = "camelCase")] permettent de faire correspondre les noms Rust en snake_case aux conventions d\'une API externe, sans renommer les champs eux-mêmes dans le code.',
            '#[serde(default)] tolère un champ JSON manquant lors de la désérialisation : le champ prend alors la valeur par défaut de son type, ou celle renvoyée par une fonction précisée avec default = "chemin::vers::fn".',
            '#[serde(skip_serializing_if = "Option::is_none")] omet complètement une clé du JSON produit quand sa valeur est None, plutôt que d\'écrire "champ": null, ce qui donne un JSON plus compact.',
            'Pour les enums, #[serde(tag = "type")] représente chaque variante avec un champ discriminant explicite dans le JSON, ce qui est souvent plus lisible qu\'un encodage implicite basé sur la structure.',
          ],
          analogy: 'Les attributs serde sont comme des instructions de traduction ajoutées en marge d\'un document : ils ne changent pas le contenu, mais indiquent au traducteur comment nommer ou omettre certains éléments selon le destinataire.',
          codeExample: const CodeExample(
            caption: 'Adapter le JSON à une API externe en camelCase',
            code: 'use serde::{Deserialize, Serialize};\n'
                '\n'
                '#[derive(Serialize, Deserialize, Debug)]\n'
                '#[serde(rename_all = "camelCase")]\n'
                'struct Commande {\n'
                '    id_commande: u64,\n'
                '    #[serde(default)]\n'
                '    remise_pourcentage: f64,\n'
                '    #[serde(skip_serializing_if = "Option::is_none")]\n'
                '    note_client: Option<String>,\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: 'rename_all = "camelCase" convertit automatiquement id_commande en idCommande côté JSON, sans renommer le champ Rust.'),
              LineNote(line: 7, explanation: 'Si remisePourcentage est absent du JSON reçu, le champ prend la valeur par défaut de son type (0.0 pour un f64) au lieu de faire échouer la désérialisation.'),
              LineNote(line: 9, explanation: 'skip_serializing_if omet complètement la clé noteClient du JSON produit quand sa valeur est None, plutôt que d\'écrire "noteClient": null.'),
            ],
          ),
          keyPoints: const [
            'rename et rename_all adaptent les noms JSON sans toucher aux noms des champs Rust.',
            'default évite qu\'un champ JSON manquant fasse échouer toute la désérialisation.',
            'skip_serializing_if permet de produire un JSON plus compact en omettant les valeurs absentes.',
          ],
          warnings: const [
            '#[serde(default)] masque silencieusement des champs manquants : utile pour la compatibilité ascendante d\'une API, mais peut cacher un vrai bug si le champ était censé être toujours présent.',
          ],
          commonMistakes: const [
            'Utiliser #[serde(default)] sur un champ Option<T> par réflexe : Option<T> gère déjà nativement l\'absence via None, default est surtout utile sur des types non-Option.',
          ],
          devTip: 'Quand vous consommez une API externe instable, ajoutez systématiquement #[serde(default)] sur les champs non critiques : cela évite qu\'une nouvelle version de l\'API tierce casse votre désérialisation en production.',
          exerciseId: 'ex-l-19-2-2',
          correction: 'skip_serializing_if attend obligatoirement un chemin vers une fonction, comme "Option::is_none" : l\'attribut utilisé seul, sans valeur, est une erreur de syntaxe pour ce macro. Il faut écrire #[serde(skip_serializing_if = "Option::is_none")].',
          summary: 'Les attributs serde (rename, default, skip_serializing_if) adaptent finement le format JSON produit ou accepté, sans changer la structure Rust interne.',
        ),
      ],
    ),
    Chapter(
      id: 'n19-c3',
      levelId: 'niveau-19',
      title: 'Logs, configuration et gestion d\'erreurs professionnelle',
      description: 'Structurer les logs par niveau et concevoir des erreurs adaptées à une bibliothèque ou une application de production.',
      lessons: [
        Lesson(
          id: 'l-19-3-1',
          chapterId: 'n19-c3',
          title: 'Logging structuré avec log et env_logger',
          objective: 'Mettre en place un système de logs avec niveaux plutôt que des println! de debug.',
          estimatedMinutes: 8,
          introduction: 'En production, println! ne suffit pas : un vrai système de logs permet de filtrer par niveau de gravité et de router les messages vers différentes sorties.',
          explanation: const [
            'Le crate log fournit une façade indépendante de l\'implémentation, avec les macros error!, warn!, info!, debug! et trace!. Un backend comme env_logger (ou tracing pour des besoins plus riches) décide ensuite où et comment afficher réellement ces messages.',
            'La variable d\'environnement RUST_LOG contrôle la verbosité sans recompiler : RUST_LOG=info n\'affiche que info et plus grave, RUST_LOG=mon_crate=debug cible un crate précis.',
            'Chaque niveau a un usage précis : error! pour ce qui empêche de continuer une opération, warn! pour un état anormal mais récupérable, info! pour des évènements notables, debug! et trace! réservés au développement et rarement activés en production.',
            'Contrairement à println!, les logs peuvent être filtrés sans toucher au code, et incluent souvent automatiquement un horodatage, le module d\'origine et le niveau de gravité.',
          ],
          analogy: 'Le système de logs est comme le tableau de bord d\'une voiture : le clignotant orange (warn) n\'arrête pas le moteur, le voyant rouge (error) signale un vrai problème, et l\'ordinateur de bord détaillé (debug/trace) n\'intéresse que le mécanicien, pas le conducteur au quotidien.',
          codeExample: const CodeExample(
            caption: 'Initialiser les logs et utiliser les différents niveaux',
            code: 'use log::{debug, error, info, warn};\n'
                '\n'
                'fn traiter_commande(id: u64, stock: i32) {\n'
                '    debug!("Traitement de la commande {id}, stock actuel: {stock}");\n'
                '\n'
                '    if stock < 0 {\n'
                '        error!("Stock négatif détecté pour la commande {id}");\n'
                '        return;\n'
                '    }\n'
                '    if stock < 5 {\n'
                '        warn!("Stock faible ({stock}) pour la commande {id}");\n'
                '    }\n'
                '    info!("Commande {id} traitée avec succès");\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    env_logger::init();\n'
                '    traiter_commande(42, 3);\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: 'log fournit uniquement les macros (la façade) : le crate ne décide pas où vont les messages, c\'est le rôle du backend.'),
              LineNote(line: 7, explanation: 'error! signale un problème bloquant pour cette opération ; ici on interrompt le traitement de la commande.'),
              LineNote(line: 11, explanation: 'warn! signale un état anormal mais non bloquant : le programme continue normalement.'),
              LineNote(line: 17, explanation: 'env_logger::init() lit la variable d\'environnement RUST_LOG pour savoir quel niveau afficher, par exemple RUST_LOG=info.'),
            ],
          ),
          keyPoints: const [
            'log fournit la façade (les macros), un backend comme env_logger ou tracing-subscriber décide où et comment afficher les messages.',
            'La variable RUST_LOG contrôle la verbosité sans recompiler.',
            'Chaque niveau a une sémantique précise : error > warn > info > debug > trace.',
          ],
          warnings: const [
            'Sans initialiser un backend comme env_logger::init(), les macros de log ne produisent aucune sortie : le code compile mais reste silencieux.',
          ],
          commonMistakes: const [
            'Tout logger en info! par facilité : à terme, les logs deviennent illisibles en production car on ne peut plus distinguer l\'important du bruit.',
          ],
          devTip: 'Pour une application plus complexe avec du contexte à propager entre fonctions asynchrones, préférez tracing à log dès le départ : il ajoute des spans contextuels très utiles pour suivre une requête bout en bout.',
          exerciseId: 'ex-l-19-3-1',
          correction: 'Avec RUST_LOG=warn, seuls les niveaux warn et error, plus sévères ou égaux à warn, sont affichés : sur debug!("a"), warn!("b") et error!("c"), exactement 2 messages apparaissent.',
          summary: 'log fournit des macros par niveau de gravité, filtrables sans recompiler via RUST_LOG, tandis qu\'un backend comme env_logger décide de l\'affichage réel.',
        ),
        Lesson(
          id: 'l-19-3-2',
          chapterId: 'n19-c3',
          title: 'Gestion d\'erreurs professionnelle : thiserror et anyhow',
          objective: 'Choisir entre thiserror, pour les bibliothèques, et anyhow, pour les applications, afin d\'obtenir des erreurs claires et exploitables.',
          estimatedMinutes: 12,
          introduction: 'Une gestion d\'erreur professionnelle distingue les erreurs qu\'une bibliothèque expose, avec des types précis, de celles qu\'une application binaire se contente de propager jusqu\'à l\'utilisateur.',
          explanation: const [
            'Dans une bibliothèque, on cible un type d\'erreur précis, souvent généré avec #[derive(Error)] de thiserror : les appelants peuvent alors matcher sur les variantes et réagir différemment selon le cas.',
            'Dans un binaire, on préfère souvent anyhow::Result<T>, équivalent à Result<T, anyhow::Error> : peu importe la source exacte de l\'erreur, on veut la propager avec du contexte via .context("...") jusqu\'au point où elle est affichée, avant de quitter.',
            'Le derive Error de thiserror génère automatiquement les traits std::error::Error et Display à partir d\'attributs #[error("...")], avec #[from] pour convertir automatiquement une erreur source (comme io::Error) en variante custom via l\'opérateur ?.',
            'Les deux se combinent naturellement : une bibliothèque expose des erreurs thiserror précises, et l\'application qui l\'utilise les enveloppe dans anyhow avec du contexte métier, par exemple « impossible de charger la configuration » plutôt que le seul message technique « No such file or directory ».',
          ],
          analogy: 'thiserror, c\'est un dossier médical précis avec un diagnostic codé pour chaque maladie, utile pour le spécialiste qui doit réagir différemment selon le diagnostic ; anyhow, c\'est le résumé donné au patient : peu importe le code exact, ce qui compte c\'est de comprendre ce qui s\'est passé, avec le contexte ajouté à chaque étape.',
          codeExample: const CodeExample(
            caption: 'Erreur de bibliothèque avec thiserror, consommée avec anyhow',
            code: 'use anyhow::Context;\n'
                'use thiserror::Error;\n'
                '\n'
                '#[derive(Error, Debug)]\n'
                'enum ConfigError {\n'
                '    #[error("fichier de configuration introuvable")]\n'
                '    Introuvable(#[from] std::io::Error),\n'
                '    #[error("format invalide à la ligne {ligne}")]\n'
                '    FormatInvalide { ligne: usize },\n'
                '}\n'
                '\n'
                'fn charger_config(chemin: &str) -> Result<String, ConfigError> {\n'
                '    let contenu = std::fs::read_to_string(chemin)?;\n'
                '    Ok(contenu)\n'
                '}\n'
                '\n'
                'fn main() -> anyhow::Result<()> {\n'
                '    let config = charger_config("app.toml")\n'
                '        .context("échec du chargement de la configuration au démarrage")?;\n'
                '    println!("{config}");\n'
                '    Ok(())\n'
                '}',
            lineNotes: [
              LineNote(line: 7, explanation: '#[from] génère automatiquement un From<std::io::Error> pour ConfigError : le ? de la ligne 13 convertit l\'erreur d\'I/O en ConfigError::Introuvable sans code supplémentaire.'),
              LineNote(line: 8, explanation: '#[error("...")] définit le message Display de chaque variante ; {ligne} est interpolé depuis le champ du même nom.'),
              LineNote(line: 17, explanation: 'anyhow::Result<()> équivaut à Result<(), anyhow::Error> : main peut propager n\'importe quelle erreur qui implémente std::error::Error, quelle que soit sa source.'),
              LineNote(line: 19, explanation: '.context(...) enrichit l\'erreur d\'origine avec un message métier, sans perdre l\'erreur initiale : les deux s\'affichent l\'un après l\'autre si le programme quitte sur cette erreur.'),
            ],
          ),
          keyPoints: const [
            'thiserror convient à une bibliothèque, où les appelants ont besoin de matcher sur des variantes d\'erreur précises.',
            'anyhow convient à une application, où l\'on veut propager l\'erreur avec du contexte jusqu\'au point d\'affichage.',
            '#[from] génère la conversion nécessaire pour que l\'opérateur ? fonctionne entre deux types d\'erreur différents.',
          ],
          warnings: const [
            'N\'utilisez pas anyhow::Error comme type d\'erreur public d\'une bibliothèque : cela oblige tous les appelants à faire du pattern matching sur du texte au lieu de variantes typées.',
          ],
          commonMistakes: const [
            'Utiliser .unwrap() ou .expect() sur des erreurs venant de l\'extérieur, comme un fichier ou une entrée utilisateur, au lieu de les propager avec ? : le programme plante brutalement plutôt que d\'afficher un message utile.',
          ],
          devTip: 'Dans une vraie base de code, exposez toujours vos erreurs de bibliothèque via thiserror et laissez l\'application, le crate binaire, choisir anyhow pour l\'agrégation finale : c\'est la combinaison recommandée par l\'écosystème Rust.',
          exerciseId: 'ex-l-19-3-2',
          correction: 'thiserror est le bon choix : un enum ParsingError avec des variantes distinctes comme Introuvable et FormatInvalide { ligne } permet à l\'appelant de faire un match exhaustif et de réagir différemment selon le cas, ce qu\'anyhow::Error ne permet pas nativement.',
          summary: 'thiserror structure des erreurs typées pour une bibliothèque ; anyhow agrège ces erreurs avec du contexte au niveau de l\'application.',
        ),
      ],
    ),
    Chapter(
      id: 'n19-c4',
      levelId: 'niveau-19',
      title: 'Configuration et clean code',
      description: 'Charger une configuration d\'application de façon robuste, et écrire du Rust lisible et idiomatique sur la durée.',
      lessons: [
        Lesson(
          id: 'l-19-4-1',
          chapterId: 'n19-c4',
          title: 'Gérer la configuration d\'une application',
          objective: 'Charger une configuration depuis un fichier et des variables d\'environnement, avec une hiérarchie de priorité claire.',
          estimatedMinutes: 10,
          introduction: 'Une application de production ne code jamais ses paramètres en dur : elle les charge depuis un fichier, des variables d\'environnement, ou les deux, selon un ordre de priorité défini.',
          explanation: const [
            'Externaliser la configuration permet de changer d\'environnement, développement, staging, production, sans recompiler, de ne jamais committer de secrets dans le code source, et de laisser l\'opérateur surcharger un paramètre sans toucher au binaire.',
            'L\'approche typique en Rust consiste à définir une struct Config annotée avec serde::Deserialize, chargée depuis un fichier TOML, ou via le crate config qui fusionne plusieurs sources, fichier, variables d\'environnement, valeurs par défaut, selon un ordre de priorité explicite.',
            'La hiérarchie de priorité usuelle va des valeurs par défaut codées en dur, vers le fichier de configuration, puis les variables d\'environnement, puis les arguments de ligne de commande : la source la plus spécifique et la plus proche de l\'exécution l\'emporte toujours sur la plus générale.',
            'Valider ne se limite pas à désérialiser : il faut aussi vérifier les valeurs obtenues, un port dans une plage valide, une URL bien formée, dès le démarrage, pour échouer vite plutôt que de laisser une configuration invalide provoquer un bug plus tard, en profondeur du programme.',
          ],
          analogy: 'Charger une configuration en couches, c\'est comme préparer une valise avec un ordre de priorité : la tenue prévue par défaut, puis les ajustements du plan de voyage (le fichier), puis les changements de dernière minute annoncés juste avant de partir (les variables d\'environnement) : le dernier message l\'emporte toujours sur le plan initial.',
          codeExample: const CodeExample(
            caption: 'Charger une config avec valeurs par défaut, fichier et override par variable d\'environnement',
            code: 'use serde::Deserialize;\n'
                '\n'
                '#[derive(Deserialize, Debug)]\n'
                'struct AppConfig {\n'
                '    #[serde(default = "port_par_defaut")]\n'
                '    port: u16,\n'
                '    hote: String,\n'
                '}\n'
                '\n'
                'fn port_par_defaut() -> u16 {\n'
                '    8080\n'
                '}\n'
                '\n'
                'fn charger() -> Result<AppConfig, config::ConfigError> {\n'
                '    let config = config::Config::builder()\n'
                '        .add_source(config::File::with_name("config/default"))\n'
                '        .add_source(config::Environment::with_prefix("APP"))\n'
                '        .build()?;\n'
                '\n'
                '    config.try_deserialize()\n'
                '}',
            lineNotes: [
              LineNote(line: 5, explanation: 'default = "port_par_defaut" fournit une valeur de repli si ni le fichier ni l\'environnement ne précisent le port.'),
              LineNote(line: 16, explanation: 'Le fichier config/default (ex. default.toml) fournit les valeurs de base, versionnées avec le code.'),
              LineNote(line: 17, explanation: 'Environment::with_prefix("APP") fait qu\'une variable APP_PORT=9090 écrase la valeur du fichier : les sources ajoutées en dernier ont la priorité la plus haute.'),
              LineNote(line: 20, explanation: 'try_deserialize convertit la configuration fusionnée en AppConfig fortement typé, avec une erreur explicite si un champ obligatoire comme hote est manquant.'),
            ],
          ),
          keyPoints: const [
            'Externaliser la configuration permet de changer d\'environnement sans recompiler et d\'éviter de committer des secrets.',
            'Une hiérarchie de sources, défauts puis fichier puis environnement puis ligne de commande, donne à l\'opérateur un contrôle fin sans toucher au code.',
            'Valider la configuration au démarrage échoue vite plutôt que de laisser une valeur invalide provoquer un bug plus tard.',
          ],
          warnings: const [
            'Ne jamais logger la configuration complète telle quelle si elle contient des secrets, mots de passe ou clés API : filtrez ou masquez ces champs avant tout affichage ou log.',
          ],
          commonMistakes: const [
            'Coder des valeurs de configuration en dur directement dans le code, comme une URL de base de données ou un port, au lieu de les externaliser : chaque changement d\'environnement nécessite alors une recompilation complète.',
          ],
          devTip: 'Committez toujours un fichier config/default.toml contenant des valeurs de développement sûres dans le dépôt, et documentez les variables d\'environnement qui permettent de le surcharger en production : c\'est souvent la première chose qu\'un nouvel arrivant dans l\'équipe cherche.',
          exerciseId: 'ex-l-19-4-1',
          correction: 'L\'ordre de priorité croissant est : valeurs par défaut codées dans la struct, fichier config/default.toml versionné, variable d\'environnement APP_PORT, puis argument de ligne de commande --port, qui a toujours le dernier mot.',
          summary: 'Une configuration robuste combine des valeurs par défaut sûres, un fichier versionné, et une surcharge par variables d\'environnement ou ligne de commande, validée dès le démarrage.',
        ),
        Lesson(
          id: 'l-19-4-2',
          chapterId: 'n19-c4',
          title: 'Clean code en Rust : lisibilité et conventions idiomatiques',
          objective: 'Appliquer des principes de clean code adaptés à Rust : nommage, fonctions courtes, types plutôt que primitifs bruts.',
          estimatedMinutes: 9,
          introduction: 'Un code Rust qui compile n\'est pas forcément un code Rust propre : la lisibilité à long terme dépend de conventions que le compilateur ne vérifie pas.',
          explanation: const [
            'Le nommage suit des conventions, snake_case pour fonctions et variables, PascalCase pour types et traits, SCREAMING_SNAKE_CASE pour constantes ; rustfmt et clippy signalent les écarts de forme, mais le sens des noms reste la responsabilité du développeur : un nom doit dire ce que fait le code, pas comment.',
            'Des fonctions courtes à responsabilité unique sont préférables : une fonction de cent cinquante lignes avec six niveaux d\'indentation est un signal d\'alerte. Extraire des sous-fonctions nommées rend le code auto-documenté et testable indépendamment.',
            'Préférer les types aux primitifs nus exprime mieux l\'intention : un enum StatutCommande avec des variantes nommées dit bien plus qu\'un i32 ou une chaîne magique, et le compilateur empêche par construction toute valeur invalide.',
            'Éviter les booléens multiples en paramètres de fonction, ce qu\'on appelle le boolean trap, lève une ambiguïté fréquente à l\'appel : creer_utilisateur("Alice", true, false) ne dit pas lequel des deux booléens est admin. Un enum ou une struct nommée à la place lève l\'ambiguïté.',
          ],
          analogy: 'Le clean code en Rust, c\'est comme ranger un atelier : le compilateur garantit que les outils fonctionnent, mais rien ne l\'empêche de les laisser en vrac. Un atelier bien rangé, noms clairs, fonctions courtes, outils bien étiquetés, permet à n\'importe qui de retrouver ce qu\'il cherche six mois plus tard.',
          codeExample: const CodeExample(
            caption: 'Remplacer des booléens ambigus par un type explicite',
            code: '// Avant : creer_utilisateur("Alice", true, false) - admin ou actif ?\n'
                'fn ancienne_version(nom: &str, admin: bool, actif: bool) {\n'
                '    println!("{nom} admin={admin} actif={actif}");\n'
                '}\n'
                '\n'
                'enum Role {\n'
                '    Standard,\n'
                '    Administrateur,\n'
                '}\n'
                '\n'
                'enum Statut {\n'
                '    Actif,\n'
                '    Suspendu,\n'
                '}\n'
                '\n'
                '// Après : l\'appel devient auto-documenté\n'
                'fn creer_utilisateur(nom: &str, role: Role, statut: Statut) {\n'
                '    match (role, statut) {\n'
                '        (Role::Administrateur, Statut::Actif) => println!("{nom}: admin actif"),\n'
                '        _ => println!("{nom}: autre profil"),\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 2, explanation: 'ancienne_version("Alice", true, false) est ambigu à la lecture de l\'appel : impossible de savoir sans consulter la signature lequel des deux booléens est admin.'),
              LineNote(line: 6, explanation: 'Role exprime un choix fermé et nommé : Administrateur est plus explicite que admin: bool = true.'),
              LineNote(line: 17, explanation: 'La nouvelle signature rend l\'appel auto-documenté : creer_utilisateur("Alice", Role::Administrateur, Statut::Actif) se lit sans ambiguïté, sans consulter la déclaration de la fonction.'),
              LineNote(line: 18, explanation: 'Le match exhaustif sur (role, statut) garantit, à la compilation, que tous les cas sont couverts.'),
            ],
          ),
          keyPoints: const [
            'Un nom doit exprimer l\'intention, ce que fait le code, pas les détails d\'implémentation.',
            'Des fonctions courtes à responsabilité unique sont plus lisibles, plus testables et plus faciles à revoir.',
            'Remplacer des booléens ou des primitifs nus par des enums ou des types dédiés lève les ambiguïtés à l\'appel et empêche des états invalides.',
          ],
          warnings: const [
            'Le clean code n\'est pas un objectif en soi : sur-découper une fonction simple en dix sous-fonctions d\'une ligne peut nuire à la lisibilité autant qu\'une fonction trop longue. L\'équilibre compte plus que la règle absolue.',
          ],
          commonMistakes: const [
            'Enchaîner plusieurs paramètres bool ou String dans une signature de fonction publique : à l\'appel, rien ne distingue visuellement leur rôle, ce qui multiplie les erreurs d\'inversion de paramètres.',
          ],
          devTip: 'Lors d\'une revue de code, si vous devez relire la signature d\'une fonction pour comprendre un appel qui l\'utilise, c\'est un signal que le nommage ou les types utilisés méritent d\'être retravaillés.',
          exerciseId: 'ex-l-19-4-2',
          correction: 'fn planifier(tache: &str, priorite: Priorite, frequence: Frequence) élimine le boolean trap : chaque argument devient explicite à l\'appel, contrairement à un tuple (bool, bool) ou à des flags: u8 qui restent tout aussi ambigus ou illisibles.',
          summary: 'Le clean code en Rust s\'appuie sur des noms qui expriment l\'intention, des fonctions courtes, et des types qui remplacent les primitifs et les booléens ambigus.',
        ),
      ],
    ),
    chapterN19C5,
  ],
);
