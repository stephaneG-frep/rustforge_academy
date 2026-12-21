import '../../../domain/models/exercise.dart';
import 'exercise_builders.dart';

/// Exercices d'entraînement supplémentaires du niveau 19 (2 par leçon).
final exercisesLevel19Bis = <Exercise>[
  // l-19-1-1 — Workspaces Cargo
  Exercise(
    id: 'ex-l-19-1-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-19',
    lessonId: 'l-19-1-1',
    title: "Pourquoi un crate core ?",
    prompt: "Dans un workspace, quel est le principal intérêt de placer la logique métier dans un crate bibliothèque core, séparé du crate binaire cli ?",
    choices: const [
      "La logique devient testable et réutilisable sans passer par le binaire, par exemple depuis une future API web",
      "Le binaire final est automatiquement deux fois plus rapide",
      "Cela évite d'avoir à écrire des tests",
      "Cargo l'exige dès qu'un projet dépasse 1 000 lignes",
    ],
    correctAnswer: "La logique devient testable et réutilisable sans passer par le binaire, par exemple depuis une future API web",
    explanation: "core porte la logique ; cli ne fait que lire les arguments et afficher les résultats.",
    detailedCorrection:
        "Une logique enfermée dans main.rs ne peut être testée qu'en lançant le programme entier. Dans un crate bibliothèque, elle se teste fonction par fonction, et un second point d'entrée (une API, une interface graphique) peut la réutiliser sans copier de code. Le découpage n'a pas d'effet direct sur la vitesse du programme, et Cargo n'impose aucune taille limite.",
  ),
  Exercise(
    id: 'ex-l-19-1-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-19',
    lessonId: 'l-19-1-1',
    title: "Hériter des dépendances du workspace",
    prompt: "Vrai ou faux ? Une dépendance déclarée dans [workspace.dependencies] est automatiquement disponible dans tous les crates du workspace, sans rien écrire dans leur Cargo.toml.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Chaque crate doit déclarer la dépendance, avec serde = { workspace = true } (ou serde.workspace = true).",
    detailedCorrection:
        "C'est faux. [workspace.dependencies] centralise seulement la version et les features d'une dépendance. Un crate qui en a besoin l'ajoute à son propre [dependencies] avec workspace = true : il reprend alors exactement la version définie à la racine. Les crates qui ne la déclarent pas ne la voient pas. Ainsi, chaque crate garde des dépendances explicites, sans risque de versions divergentes.",
  ),

  // l-19-1-2 — Modules et visibilité
  Exercise(
    id: 'ex-l-19-1-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-19',
    lessonId: 'l-19-1-2',
    title: "La portée de pub(crate)",
    prompt: "Dans la bibliothèque facturation, une fonction est déclarée pub(crate) fn arrondir(x: f64) -> f64. Qui peut l'appeler ?",
    choices: const [
      "N'importe quel module du crate facturation, mais aucun crate qui l'utilise",
      "Uniquement le module où elle est définie",
      "Tout crate qui dépend de facturation",
      "Uniquement les tests d'intégration",
    ],
    correctAnswer: "N'importe quel module du crate facturation, mais aucun crate qui l'utilise",
    explanation: "pub(crate) rend l'élément visible dans tout le crate, sans l'ajouter à l'API publique.",
    detailedCorrection:
        "Sans modificateur, arrondir serait privée à son module (et à ses sous-modules). pub l'exposerait à tous les utilisateurs de la bibliothèque, ce qui en ferait un engagement de compatibilité. pub(crate) est le juste milieu pour un utilitaire interne partagé entre plusieurs modules. Les tests d'intégration, qui sont des crates externes, ne la voient pas.",
  ),
  Exercise(
    id: 'ex-l-19-1-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-19',
    lessonId: 'l-19-1-2',
    title: "Une fonction cachée dans son module",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''mod calcul {
    pub fn total_ttc(ht: f64) -> f64 {
        ht + taxe(ht)
    }

    fn taxe(ht: f64) -> f64 {
        ht * 0.2
    }
}

fn main() {
    println!("{}", calcul::total_ttc(100.0));
    println!("{}", calcul::taxe(100.0));
}''',
    correctAnswer: "taxe est privée au module calcul (error[E0603]: function `taxe` is private). Il faut la déclarer pub (ou pub(crate)) si main doit l'appeler, ou ne pas l'appeler depuis main.",
    explanation: "Par défaut, tout élément est privé à son module ; total_ttc peut l'utiliser, main non.",
    detailedCorrection:
        "total_ttc et taxe sont dans le même module : l'appel interne est permis. main, à l'extérieur, ne voit que ce qui est marqué pub. Avant de rendre taxe publique, demandez-vous si elle doit vraiment faire partie de l'interface : une API minimale laisse plus de liberté pour réorganiser le code plus tard.",
  ),

  // l-19-2-1 — Serde et serde_json
  Exercise(
    id: 'ex-l-19-2-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-19',
    lessonId: 'l-19-2-1',
    title: "Désérialiser vers quoi ?",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''use serde::Deserialize;

#[derive(Debug, Deserialize)]
struct Livre {
    titre: String,
    pages: u32,
}

fn main() {
    let json = r#"{"titre":"Dune","pages":412}"#;
    let livre = serde_json::from_str(json).unwrap();
    println!("{:?}", livre);
}''',
    correctAnswer: "from_str est générique : rien n'indique qu'on veut un Livre (error[E0282]: type annotations needed). Il faut écrire let livre: Livre = serde_json::from_str(json).unwrap(); (ou from_str::<Livre>).",
    explanation: "serde doit connaître le type cible pour savoir quels champs attendre.",
    detailedCorrection:
        "serde_json::from_str peut produire n'importe quel type qui implémente Deserialize. Ici, la variable livre n'est utilisée qu'avec {:?} : le compilateur n'a aucun indice sur son type. Avec l'annotation : Livre, serde lit les champs titre et pages, vérifie leurs types, et le programme affiche Livre { titre: \"Dune\", pages: 412 }.",
  ),
  Exercise(
    id: 'ex-l-19-2-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-19',
    lessonId: 'l-19-2-1',
    title: "La feature derive de serde",
    prompt: "Vrai ou faux ? Avec seulement serde = \"1\" dans Cargo.toml, on peut écrire #[derive(Serialize, Deserialize)].",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Les macros derive de serde sont derrière la feature derive, désactivée par défaut.",
    detailedCorrection:
        "C'est faux. Il faut écrire serde = { version = \"1\", features = [\"derive\"] }. Sans cette feature, le compilateur ne trouve pas les macros derive Serialize et Deserialize. serde les garde optionnelles pour les crates qui implémentent ces traits à la main et ne veulent pas compiler la machinerie des macros procédurales.",
  ),

  // l-19-2-2 — Serde avancé
  Exercise(
    id: 'ex-l-19-2-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-19',
    lessonId: 'l-19-2-2',
    title: "Renommer et omettre",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use serde::Serialize;

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
struct Profil {
    nom_complet: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    surnom: Option<String>,
    est_admin: bool,
}

fn main() {
    let p = Profil {
        nom_complet: String::from("Ada Lovelace"),
        surnom: None,
        est_admin: false,
    };
    println!("{}", serde_json::to_string(&p).unwrap());
}''',
    correctAnswer: "{\"nomComplet\":\"Ada Lovelace\",\"estAdmin\":false}",
    explanation: "rename_all passe les noms en camelCase ; surnom vaut None et est donc omis.",
    detailedCorrection:
        "rename_all = \"camelCase\" transforme nom_complet en nomComplet et est_admin en estAdmin, sans changer les noms Rust. skip_serializing_if = \"Option::is_none\" appelle cette fonction sur le champ : comme surnom vaut None, il disparaît du JSON au lieu de produire \"surnom\":null. to_string produit un JSON compact, sans espaces, dans l'ordre des champs.",
  ),
  Exercise(
    id: 'ex-l-19-2-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-19',
    lessonId: 'l-19-2-2',
    title: "Un champ manquant avec default",
    prompt: "La struct Serveur { hote: String, #[serde(default)] port: u16 } est désérialisée depuis {\"hote\":\"localhost\"}. Que se passe-t-il ?",
    choices: const [
      "La désérialisation réussit, avec port = 0",
      "La désérialisation échoue : missing field `port`",
      "La désérialisation réussit, avec port = 8080",
      "Le programme ne compile pas",
    ],
    correctAnswer: "La désérialisation réussit, avec port = 0",
    explanation: "#[serde(default)] utilise Default::default() quand le champ est absent ; pour u16, c'est 0.",
    detailedCorrection:
        "Sans l'attribut, l'absence de port ferait échouer toute la désérialisation avec missing field `port`. #[serde(default)] la remplace par la valeur par défaut du type, 0 pour un entier. Pour une autre valeur, on écrit #[serde(default = \"port_par_defaut\")] avec une fonction fn port_par_defaut() -> u16 { 8080 }. Pour un Option<T>, l'absence donne déjà None sans attribut.",
  ),

  // l-19-3-1 — log et env_logger
  Exercise(
    id: 'ex-l-19-3-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-19',
    lessonId: 'l-19-3-1',
    title: "Des logs qui n'apparaissent jamais",
    prompt: "Ce programme compile, mais même avec RUST_LOG=info, aucun message de log ne s'affiche. Trouvez pourquoi.",
    codeSnippet: r'''use log::{info, warn};

fn main() {
    info!("démarrage");
    warn!("espace disque faible");
    println!("terminé");
}''',
    correctAnswer: "Aucun backend de log n'est initialisé : il faut appeler env_logger::init(); au début de main (et ajouter env_logger aux dépendances).",
    explanation: "Le crate log n'est qu'une façade : sans logger installé, les messages sont ignorés.",
    detailedCorrection:
        "info! et warn! transmettent les messages au logger global. Tant qu'aucun n'est installé, ils sont jetés silencieusement : seul « terminé » s'affiche. env_logger::init() installe un logger qui lit RUST_LOG et écrit sur la sortie d'erreur. Cette séparation permet à une bibliothèque d'émettre des logs sans imposer de backend : c'est l'application qui choisit env_logger, tracing-subscriber ou un autre.",
  ),
  remettreEnOrdre(
    id: 'ex-l-19-3-1-c',
    levelId: 'niveau-19',
    lessonId: 'l-19-3-1',
    title: "Les niveaux de log",
    prompt: "Remettez les niveaux de log dans l'ordre, du plus grave au plus détaillé.",
    lines: const [
      "error!",
      "warn!",
      "info!",
      "debug!",
      "trace!",
    ],
    explanation: "error > warn > info > debug > trace : un filtre laisse passer son niveau et tous les niveaux plus graves.",
    detailedCorrection:
        "error! signale un échec, warn! une situation anormale mais gérée, info! les grandes étapes du programme, debug! des détails utiles au développement, trace! le suivi le plus fin. Avec RUST_LOG=info, on voit error, warn et info ; debug et trace sont filtrés. Choisir le bon niveau pour chaque message garde des logs de production lisibles.",
  ),

  // l-19-3-2 — thiserror et anyhow
  Exercise(
    id: 'ex-l-19-3-2-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-19',
    lessonId: 'l-19-3-2',
    title: "Rendre ? possible avec thiserror",
    prompt: "Complétez l'attribut manquant pour que ? convertisse automatiquement une std::io::Error en ErreurConfig::Lecture.",
    codeSnippet: r'''use thiserror::Error;

#[derive(Debug, Error)]
enum ErreurConfig {
    #[error("lecture du fichier impossible")]
    Lecture(___ std::io::Error),
    #[error("format invalide à la ligne {0}")]
    Format(usize),
}

fn charger() -> Result<String, ErreurConfig> {
    let texte = std::fs::read_to_string("app.toml")?;
    Ok(texte)
}''',
    correctAnswer: "#[from]",
    explanation: "#[from] génère impl From<std::io::Error> for ErreurConfig, ce dont ? a besoin.",
    detailedCorrection:
        "Quand ? rencontre une erreur d'un autre type que celle de la fonction, il appelle From::from pour la convertir. Lecture(#[from] std::io::Error) demande à thiserror de générer cette conversion ; l'erreur d'origine est aussi conservée comme source. #[error(...)] génère l'implémentation de Display. L'appelant peut ensuite faire un match sur Lecture ou Format.",
  ),
  Exercise(
    id: 'ex-l-19-3-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-19',
    lessonId: 'l-19-3-2',
    title: "Le main d'une application",
    prompt: "Vous écrivez un outil en ligne de commande. Quelle signature de main permet de propager avec ? des erreurs de types variés (io, serde_json, parse…), avec un message clair à la fin ?",
    choices: const [
      "fn main() -> anyhow::Result<()>",
      "fn main() -> Result<(), std::io::Error>",
      "fn main() -> Option<()>",
      "fn main() -> Result<(), String>",
    ],
    correctAnswer: "fn main() -> anyhow::Result<()>",
    explanation: "anyhow::Error accepte toute erreur standard : ? fonctionne avec chacune d'elles.",
    detailedCorrection:
        "anyhow::Result<()> vaut Result<(), anyhow::Error>, et anyhow::Error se construit à partir de n'importe quel type d'erreur standard. ? fonctionne donc avec les erreurs io, serde_json ou de parsing, et .context(\"chargement de la configuration\") ajoute une explication. std::io::Error n'accepterait que les erreurs io. String n'implémente pas les conversions nécessaires. Option perdrait toute information sur l'erreur.",
  ),

  // l-19-4-1 — Configuration
  Exercise(
    id: 'ex-l-19-4-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-19',
    lessonId: 'l-19-4-1',
    title: "Quelle valeur l'emporte ?",
    prompt: "Le code définit un port par défaut à 3000, le fichier config.toml indique port = 8080, et l'application est lancée avec la variable d'environnement APP_PORT=9000. Avec la hiérarchie habituelle, quel port est utilisé ?",
    choices: const [
      "9000",
      "8080",
      "3000",
      "Le programme refuse de démarrer à cause du conflit",
    ],
    correctAnswer: "9000",
    explanation: "Défauts, puis fichier, puis environnement, puis ligne de commande : chaque source écrase les précédentes.",
    detailedCorrection:
        "Le fichier remplace la valeur par défaut (8080 au lieu de 3000), puis l'environnement remplace le fichier (9000). C'est pratique en déploiement : le même fichier sert partout, et chaque environnement ajuste quelques valeurs par des variables. Un argument de ligne de commande, s'il existait, l'emporterait encore.",
  ),
  Exercise(
    id: 'ex-l-19-4-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-19',
    lessonId: 'l-19-4-1',
    title: "Quand valider la configuration ?",
    prompt: "Vrai ou faux ? Il vaut mieux attendre la première utilisation d'une valeur de configuration (par exemple la première connexion à la base) pour vérifier qu'elle est valide.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "On valide toute la configuration au démarrage : une erreur doit apparaître tout de suite, pas des heures plus tard.",
    detailedCorrection:
        "C'est faux. Une URL mal formée découverte à la première requête provoque une panne en production, parfois longtemps après le déploiement. En validant tout au chargement (port dans une plage correcte, URL analysable, fichiers présents), l'application refuse de démarrer avec un message clair, et le problème est corrigé immédiatement. On transforme souvent la configuration brute en struct typée dont les champs sont déjà vérifiés.",
  ),

  // l-19-4-2 — Clean code
  Exercise(
    id: 'ex-l-19-4-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-19',
    lessonId: 'l-19-4-2',
    title: "Un nom qui exprime l'intention",
    prompt: "Une fonction renvoie la liste des clients qui n'ont rien commandé depuis un an. Quel nom est le plus clair ?",
    choices: const [
      "clients_inactifs_depuis_un_an",
      "filtrer_vec_clients_par_date",
      "traiter_donnees",
      "get_list2",
    ],
    correctAnswer: "clients_inactifs_depuis_un_an",
    explanation: "Le nom dit ce que l'on obtient, pas comment le code l'obtient.",
    detailedCorrection:
        "filtrer_vec_clients_par_date décrit l'implémentation : si elle change (base de données au lieu d'un Vec), le nom devient faux. traiter_donnees et get_list2 ne disent rien. clients_inactifs_depuis_un_an se lit comme une phrase à l'appel et ne dépend pas de la façon dont le résultat est calculé. En Rust, on suit le snake_case pour les fonctions, et on évite le préfixe get_ pour un simple accès.",
  ),
  Exercise(
    id: 'ex-l-19-4-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-19',
    lessonId: 'l-19-4-2',
    title: "Deux String inversées",
    prompt: "Ce code compile, mais l'utilisateur enregistré a un nom et un e-mail échangés. Trouvez le bug, puis proposez une conception qui l'aurait rendu impossible.",
    codeSnippet: r'''fn creer_utilisateur(nom: String, email: String) {
    println!("nom = {}, e-mail = {}", nom, email);
}

fn main() {
    let email = String::from("ada@exemple.fr");
    let nom = String::from("Ada");
    creer_utilisateur(email, nom);
}''',
    correctAnswer: "Les arguments sont passés dans le mauvais ordre : creer_utilisateur(email, nom) au lieu de (nom, email). Avec des types dédiés, struct Nom(String) et struct Email(String), le compilateur refuserait l'inversion.",
    explanation: "Deux paramètres de même type primitif peuvent être inversés sans que le compilateur le voie.",
    detailedCorrection:
        "Pour le compilateur, deux String sont interchangeables : l'erreur passe inaperçue jusqu'à ce qu'un utilisateur s'en plaigne. Avec fn creer_utilisateur(nom: Nom, email: Email), l'appel inversé ne compile plus (mismatched types). Le type Email peut en plus valider son contenu dans son constructeur, par exemple Email::parse renvoyant un Result.",
  ),
];
