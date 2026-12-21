import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 19 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel19Ter = <Exercise>[
  // l-19-5-1 — Ports et adaptateurs
  Exercise(
    id: 'ex-l-19-5-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-19',
    lessonId: 'l-19-5-1',
    title: 'Où mettre sqlx ?',
    prompt: "Un workspace contient trois crates : domaine (règles métier), stockage_postgres et api_http. Laquelle doit déclarer la dépendance à sqlx ?",
    choices: const ['stockage_postgres', 'domaine', 'api_http', 'Les trois'],
    correctAnswer: 'stockage_postgres',
    explanation: "sqlx est un détail technique : il appartient à l'adaptateur qui implémente le port de stockage.",
    detailedCorrection:
        "stockage_postgres implémente le trait de dépôt défini par domaine, en utilisant sqlx. domaine ne doit dépendre d'aucune technologie : il reste testable sans base de données, et un changement de base ne le touche pas. api_http appelle le domaine et n'a pas à connaître la base : c'est le programme principal qui branche l'adaptateur Postgres sur le service.",
  ),
  Exercise(
    id: 'ex-l-19-5-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-19',
    lessonId: 'l-19-5-1',
    title: 'Une règle métier trop technique',
    prompt: "Cette fonction de la crate domaine compile et fonctionne. Quel est le problème de conception ?",
    codeSnippet: r'''// crate domaine
pub async fn passer_commande(
    pool: &sqlx::PgPool,
    montant: i64,
) -> Result<(), sqlx::Error> {
    if montant <= 0 {
        return Ok(());
    }
    sqlx::query("INSERT INTO commandes (montant) VALUES ($1)")
        .bind(montant)
        .execute(pool)
        .await?;
    Ok(())
}''',
    correctAnswer: "La règle métier dépend directement de sqlx et de PostgreSQL : on ne peut ni la tester sans base de données, ni changer de stockage sans la modifier. Il faut définir un trait (port) DepotCommandes dans le domaine, que la fonction reçoit, et l'implémenter avec sqlx dans une crate d'adaptateur.",
    explanation: "Le domaine doit exprimer ses besoins par des traits, pas appeler directement une technologie.",
    detailedCorrection:
        "Ici, la règle (refuser un montant nul ou négatif) est mêlée à une requête SQL, et même le type d'erreur vient de sqlx. Tester la règle exige une vraie base, et passer à un autre stockage oblige à réécrire le domaine. Avec un port, la fonction devient passer_commande(depot: &mut impl DepotCommandes, montant: i64) -> Result<(), ErreurCommande> : un test utilise un dépôt en mémoire, la production un dépôt sqlx. Remarquez aussi que le montant invalide est ignoré silencieusement : une erreur métier explicite serait préférable.",
  ),
  Exercise(
    id: 'ex-l-19-5-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-19',
    lessonId: 'l-19-5-1',
    title: 'Qui définit le port ?',
    prompt: "Vrai ou faux ? Dans l'architecture ports et adaptateurs, c'est le domaine qui définit les traits (ports), et les adaptateurs qui les implémentent.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Le domaine exprime ses besoins ; les adaptateurs s'y conforment. Les dépendances pointent donc vers le domaine.",
    detailedCorrection:
        "C'est vrai, et c'est l'essentiel du principe. Si le trait était défini dans l'adaptateur, le domaine devrait dépendre de l'adaptateur pour l'utiliser, et la dépendance serait inversée. En plaçant le port dans le domaine, l'adaptateur dépend du domaine pour l'implémenter : on parle d'inversion de dépendance.",
  ),

  // l-19-5-2 — Observabilité avec tracing
  Exercise(
    id: 'ex-l-19-5-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-19',
    lessonId: 'l-19-5-2',
    title: 'Span ou événement ?',
    prompt: "Dans tracing, quelle est la différence entre un span et un événement ?",
    choices: const [
      'Un span représente une opération qui dure ; un événement est un message ponctuel',
      'Un span est un message d\'erreur ; un événement est un message d\'information',
      'Un span est affiché en JSON ; un événement en texte',
      'Aucune : ce sont deux noms pour la même chose',
    ],
    correctAnswer: 'Un span représente une opération qui dure ; un événement est un message ponctuel',
    explanation: "Un span a un début et une fin, et donne son contexte aux événements émis pendant sa durée.",
    detailedCorrection:
        "Un span correspond par exemple au traitement d'une requête : il commence, peut contenir d'autres spans, puis se termine. Un événement, émis avec info! ou warn!, se produit à un instant précis ; s'il est émis à l'intérieur d'un span, il hérite de ses champs. Le niveau (info, error…) et le format d'affichage concernent les deux, et ne les distinguent pas.",
  ),
  Exercise(
    id: 'ex-l-19-5-2-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-19',
    lessonId: 'l-19-5-2',
    title: 'Un span par appel',
    prompt: "Complétez l'attribut pour qu'un span portant les arguments de la fonction soit créé à chaque appel.",
    codeSnippet: r'''use tracing::info;

#[tracing::___]
fn charger_profil(utilisateur_id: u64) {
    info!("chargement");
}''',
    correctAnswer: "instrument",
    explanation: "#[tracing::instrument] crée un span nommé charger_profil, avec le champ utilisateur_id.",
    detailedCorrection:
        "#[instrument] enveloppe le corps de la fonction dans un span. Chaque événement émis pendant l'appel, comme « chargement », est affiché avec le contexte charger_profil{utilisateur_id=7}. Pour exclure un argument sensible ou volumineux, on écrit #[instrument(skip(mot_de_passe))].",
  ),
  Exercise(
    id: 'ex-l-19-5-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-19',
    lessonId: 'l-19-5-2',
    title: 'Des journaux muets',
    prompt: "Ce programme compile et s'exécute, mais n'affiche aucun message de journal. Quelle est l'erreur ?",
    codeSnippet: r'''use tracing::{info, warn};

fn main() {
    info!("démarrage du serveur");
    warn!(port = 8080, "port par défaut utilisé");
}''',
    correctAnswer: "Aucun subscriber n'est initialisé : les macros émettent les événements, mais personne ne les affiche. Il faut ajouter tracing_subscriber::fmt::init(); au début de main.",
    explanation: "tracing sépare l'émission (les macros) de l'affichage (le subscriber) ; sans subscriber, les événements sont ignorés.",
    detailedCorrection:
        "Les macros de tracing sont très légères : sans subscriber actif, elles ne font presque rien. C'est voulu, car une bibliothèque peut émettre des événements sans imposer de format, et l'application choisit d'afficher en texte, en JSON ou ailleurs. tracing_subscriber::fmt::init() installe un subscriber qui affiche en texte sur la sortie standard, avec le niveau INFO par défaut.",
  ),
];
