import '../../../domain/models/exercise.dart';

final exercisesLevel19 = <Exercise>[
  Exercise(
    id: 'ex-l-19-1-1',
    type: ExerciseType.completerCode,
    levelId: 'niveau-19',
    title: 'Réutiliser une dépendance centralisée du workspace',
    prompt: 'Le workspace définit serde = { version = "1", features = ["derive"] } dans [workspace.dependencies]. Complétez le Cargo.toml du crate cli pour qu\'il utilise cette version centralisée sans la redéfinir.',
    codeSnippet: '# cli/Cargo.toml\n'
        '[package]\n'
        'name = "cli"\n'
        'version.workspace = true\n'
        'edition.workspace = true\n'
        '\n'
        '[dependencies]\n'
        'core = { path = "../core" }\n'
        'serde = ___________',
    choices: const [],
    orderedLines: const [],
    correctAnswer: '{ workspace = true }',
    explanation: 'serde = { workspace = true } indique à Cargo de réutiliser la version et les features définies dans [workspace.dependencies] du Cargo.toml racine.',
    detailedCorrection: 'La syntaxe { workspace = true } est le mécanisme d\'héritage de workspace introduit dans Cargo pour centraliser les versions : le crate cli récupère exactement la version et les features déclarées une seule fois au niveau racine. On pourrait techniquement écrire serde = { version = "1", features = ["derive"] } directement dans cli/Cargo.toml, et cela compilerait, mais cela duplique l\'information : si l\'équipe décide de passer à serde 2.x, il faudrait modifier chaque crate membre un par un, avec le risque que l\'un d\'eux soit oublié et diverge des autres. { workspace = true } élimine ce risque en gardant une seule source de vérité.',
  ),
  Exercise(
    id: 'ex-l-19-1-2',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-19',
    title: 'Comprendre une erreur de visibilité',
    prompt: 'Ce code se trouve dans un crate externe qui dépend de la bibliothèque mon_crate. La compilation échoue. Quel message d\'erreur du compilateur obtient-on, et pourquoi ?',
    codeSnippet: 'use mon_crate::User;\n'
        '\n'
        'fn afficher_score(u: &User) {\n'
        '    println!("{}", u.internal_score);\n'
        '}',
    choices: const [],
    orderedLines: const [],
    correctAnswer: 'error[E0616]: field `internal_score` of struct `User` is private',
    explanation: 'internal_score est déclaré pub(crate) dans mon_crate : il est visible dans mon_crate mais pas depuis un crate externe, qui ne voit qu\'un champ privé.',
    detailedCorrection: 'pub(crate) restreint la visibilité au crate où l\'élément est défini. Depuis un autre crate, pub(crate) se comporte exactement comme s\'il n\'y avait aucun modificateur pub : le compilateur renvoie l\'erreur E0616 « field is private », identique à celle qu\'on obtiendrait avec un champ totalement privé. Pour corriger, il faudrait soit rendre le champ pub (ce qui expose définitivement le détail interne), soit, mieux, ajouter une méthode publique comme pub fn score(&self) -> f64 qui expose une valeur en lecture seule sans exposer le champ brut ni permettre de le modifier directement depuis l\'extérieur.',
  ),
  Exercise(
    id: 'ex-l-19-2-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-19',
    title: 'Prédire le JSON produit par serde_json',
    prompt: 'Que va afficher ce programme sur la sortie standard ?',
    codeSnippet: 'use serde::{Deserialize, Serialize};\n'
        '\n'
        '#[derive(Serialize, Deserialize, Debug)]\n'
        'struct Produit {\n'
        '    nom: String,\n'
        '    prix: f64,\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let p = Produit { nom: "Clavier".to_string(), prix: 49.99 };\n'
        '    let json = serde_json::to_string(&p).unwrap();\n'
        '    println!("{}", json);\n'
        '}',
    choices: const [],
    orderedLines: const [],
    correctAnswer: '{"nom":"Clavier","prix":49.99}',
    explanation: 'serde_json::to_string produit un objet JSON avec les mêmes noms de champs que la struct, dans l\'ordre de déclaration, sans espaces superflus.',
    detailedCorrection: 'Par défaut, serde nomme les clés JSON exactement comme les champs Rust (nom, prix) et conserve l\'ordre de déclaration de la struct. Le résultat est compact, sans espace après les deux-points ou les virgules, car to_string produit du JSON minifié : pour un JSON indenté et lisible, il faudrait utiliser serde_json::to_string_pretty à la place. Une erreur fréquente serait d\'imaginer que to_string ajoute des espaces comme le ferait un formateur, ou que les champs seraient réordonnés alphabétiquement : ce n\'est pas le cas, l\'ordre suit la déclaration de la struct.',
  ),
  Exercise(
    id: 'ex-l-19-2-2',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-19',
    title: 'Un attribut serde mal utilisé',
    prompt: 'Ce code ne compile pas. Trouvez l\'erreur.',
    codeSnippet: 'use serde::{Deserialize, Serialize};\n'
        '\n'
        '#[derive(Serialize, Deserialize, Debug)]\n'
        'struct Configuration {\n'
        '    #[serde(default)]\n'
        '    port: u16,\n'
        '    #[serde(skip_serializing_if)]\n'
        '    hote: Option<String>,\n'
        '}',
    choices: const [],
    orderedLines: const [],
    correctAnswer: '#[serde(skip_serializing_if)] doit préciser une fonction, par exemple #[serde(skip_serializing_if = "Option::is_none")]',
    explanation: 'skip_serializing_if attend un chemin vers une fonction qui renvoie bool ; ici l\'attribut est utilisé sans valeur, ce qui est une erreur de syntaxe pour ce macro.',
    detailedCorrection: 'Contrairement à #[serde(default)] qui peut s\'utiliser seul, car il appelle alors Default::default() automatiquement, skip_serializing_if a toujours besoin d\'un argument explicite : le chemin d\'une fonction prenant une référence vers le champ et renvoyant bool, le plus souvent "Option::is_none". Écrire #[serde(skip_serializing_if)] sans valeur provoque une erreur de compilation du macro serde, car l\'attribut est malformé. La correction consiste à écrire #[serde(skip_serializing_if = "Option::is_none")], qui omettra la clé hote du JSON produit lorsque sa valeur est None.',
  ),
  Exercise(
    id: 'ex-l-19-3-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-19',
    title: 'Filtrage des logs par niveau',
    prompt: 'Une application définit RUST_LOG=warn avant de démarrer. Le code appelle successivement debug!("a"), warn!("b") et error!("c"). Combien de messages seront réellement affichés ?',
    codeSnippet: null,
    choices: const ['0', '1', '2', '3'],
    orderedLines: const [],
    correctAnswer: '2',
    explanation: 'RUST_LOG=warn n\'affiche que les niveaux warn et error, plus sévères ou égaux à warn ; debug! est filtré.',
    detailedCorrection: 'Les niveaux de log sont ordonnés par gravité croissante : trace < debug < info < warn < error. Fixer RUST_LOG=warn affiche uniquement les messages de niveau warn et error, soit ici warn!("b") et error!("c") : 2 messages. debug!("a") est filtré car moins sévère que warn. Répondre 3 reviendrait à oublier que RUST_LOG filtre réellement les messages émis ; répondre 0 ou 1 sous-estime ce que warn laisse passer, car warn n\'exclut pas error, il inclut au contraire tout ce qui est au moins aussi sévère que lui.',
  ),
  Exercise(
    id: 'ex-l-19-3-2',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-19',
    title: 'Choisir le bon type d\'erreur pour une bibliothèque',
    prompt: 'Vous développez un crate parsing qui doit exposer une erreur permettant à l\'appelant de distinguer un fichier manquant d\'un contenu mal formé, deux réactions différentes étant possibles côté appelant, comme ci-dessous. Quelle bibliothèque de gestion d\'erreur choisir pour le type d\'erreur public de ce crate, et pourquoi ?',
    codeSnippet: 'match parsing::charger(chemin) {\n'
        '    Ok(donnees) => traiter(donnees),\n'
        '    Err(parsing::ParsingError::Introuvable(_)) => creer_fichier_defaut(chemin),\n'
        '    Err(parsing::ParsingError::FormatInvalide { ligne }) => {\n'
        '        eprintln!("Erreur de syntaxe ligne {ligne}");\n'
        '    }\n'
        '}',
    choices: const [],
    orderedLines: const [],
    correctAnswer: 'thiserror, avec un enum ParsingError dont les variantes distinguent Introuvable et FormatInvalide',
    explanation: 'L\'appelant a besoin de faire un match précis sur le type d\'erreur : anyhow::Error ne permet pas ce genre de distinction typée, thiserror si.',
    detailedCorrection: 'anyhow::Error type-erase l\'erreur : elle devient une boîte noire qui implémente Display et Error, mais sans variantes exploitables directement par un match. C\'est parfait pour une application qui se contente d\'afficher l\'erreur, mais inutilisable ici puisque l\'appelant a besoin de réagir différemment selon le cas, en créant un fichier par défaut ou en affichant une ligne d\'erreur. thiserror permet de définir un enum ParsingError avec des variantes distinctes, Introuvable et FormatInvalide { ligne: usize } par exemple, chacune ayant un message Display généré via #[error("...")]. L\'appelant peut alors faire un match exhaustif sur parsing::ParsingError et adapter son comportement à chaque cas, ce qu\'anyhow ne permet pas nativement : il faudrait down-caster manuellement avec .downcast_ref, ce qui est plus verbeux et moins sûr.',
  ),
  Exercise(
    id: 'ex-l-19-4-1',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-19',
    title: 'Ordonner les sources de configuration',
    prompt: 'Remettez dans l\'ordre de priorité croissante (du plus faible au plus fort) ces sources de configuration, telles que fusionnées par le crate config.',
    codeSnippet: null,
    choices: const [],
    orderedLines: const [
      'Valeurs par défaut codées dans la struct (#[serde(default = ...)])',
      'Fichier config/default.toml versionné avec le code',
      'Variable d\'environnement APP_PORT définie sur le serveur',
      'Argument de ligne de commande --port passé au lancement',
    ],
    correctAnswer: 'Valeurs par défaut codées dans la struct (#[serde(default = ...)])|Fichier config/default.toml versionné avec le code|Variable d\'environnement APP_PORT définie sur le serveur|Argument de ligne de commande --port passé au lancement',
    explanation: 'Chaque source ajoutée plus tard dans la construction écrase la précédente : les valeurs par défaut sont la base, la ligne de commande a toujours le dernier mot.',
    detailedCorrection: 'L\'ordre de priorité usuel va du plus général au plus spécifique à l\'exécution : les valeurs par défaut codées dans la struct servent de filet de sécurité minimal ; le fichier config/default.toml, versionné avec le code, fixe les valeurs partagées par toute l\'équipe ; une variable d\'environnement comme APP_PORT permet à l\'infrastructure de production de surcharger une valeur sans toucher au fichier ; et un argument de ligne de commande comme --port, passé explicitement à chaque lancement, a la priorité la plus forte car c\'est la volonté la plus immédiate et la plus spécifique de l\'opérateur. Une erreur fréquente serait de croire que le fichier de config a toujours le dernier mot : en pratique, on construit la chaîne de sources justement pour que l\'environnement et la ligne de commande puissent la surcharger sans modifier le fichier versionné.',
  ),
  Exercise(
    id: 'ex-l-19-4-2',
    type: ExerciseType.choisirType,
    levelId: 'niveau-19',
    title: 'Éliminer un boolean trap',
    prompt: 'Vous refactorez fn planifier(tache: &str, urgent: bool, recurrente: bool) en clean code Rust, pour éliminer l\'ambiguïté à l\'appel. Quelle signature choisir ?',
    codeSnippet: null,
    choices: const [
      'fn planifier(tache: &str, urgent: bool, recurrente: bool)',
      'fn planifier(tache: &str, priorite: Priorite, frequence: Frequence)',
      'fn planifier(tache: &str, options: (bool, bool))',
      'fn planifier(tache: &str, flags: u8)',
    ],
    orderedLines: const [],
    correctAnswer: 'fn planifier(tache: &str, priorite: Priorite, frequence: Frequence)',
    explanation: 'Remplacer les deux booléens par deux enums nommés, Priorite et Frequence, rend chaque argument explicite à l\'appel, sans ambiguïté ni consultation de la signature.',
    detailedCorrection: 'fn planifier(tache: &str, priorite: Priorite, frequence: Frequence) élimine le boolean trap : l\'appel planifier("Rapport", Priorite::Urgente, Frequence::Recurrente) se lit sans ambiguïté. Garder (bool, bool) tel quel, ou le remplacer par un tuple (bool, bool), ne change rien au problème : le tuple est aussi peu explicite qu\'une liste de paramètres bool, l\'ambiguïté à l\'appel demeure entière. Un flags: u8 empaquetant des bits est encore pire pour la lisibilité : il faudrait connaître la signification de chaque bit et faire des opérations bit à bit pour le construire ou le lire, ce qui est l\'opposé du clean code, même si c\'est parfois justifié pour des raisons de performance extrême dans un contexte très spécifique, jamais le cas ici.',
  ),
];
