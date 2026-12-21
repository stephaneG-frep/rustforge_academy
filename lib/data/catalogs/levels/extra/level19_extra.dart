import '../../../../domain/models/lesson.dart';

/// Niveau 19 — chapitre complémentaire : architecture et observabilité.
final chapterN19C5 = Chapter(
  id: 'n19-c5',
  levelId: 'niveau-19',
  title: 'Architecture et observabilité',
  description: "Séparer le cœur métier des détails techniques avec des ports et des adaptateurs, puis suivre ce que fait l'application en production avec tracing.",
  lessons: [
    Lesson(
      id: 'l-19-5-1',
      chapterId: 'n19-c5',
      title: 'Ports et adaptateurs : protéger le cœur métier',
      objective: "Organiser une application pour que la logique métier ne dépende d'aucune technologie, en définissant des traits (ports) implémentés par des adaptateurs.",
      estimatedMinutes: 10,
      introduction:
          "Dans beaucoup d'applications, les règles métier sont mêlées aux requêtes SQL et au code HTTP. Changer de base de données ou tester une règle devient alors pénible. L'architecture « ports et adaptateurs », dite aussi hexagonale, met le métier au centre et repousse la technique en périphérie.",
      explanation: const [
        "Le domaine contient les types et les règles métier : une commande, un plafond à respecter. Il ne dépend d'aucune crate technique, ni sqlx, ni axum, ni serde si possible : on peut le lire, le compiler et le tester seul.",
        "Quand le domaine a besoin de l'extérieur, par exemple pour enregistrer une commande, il définit un trait qui décrit ce besoin dans ses propres termes : c'est un port, comme DepotCommandes. Le service métier est générique sur ce trait, ou reçoit un Box<dyn DepotCommandes>.",
        "Les adaptateurs implémentent les ports avec une technologie précise : DepotPostgres avec sqlx, DepotMemoire avec un Vec pour les tests et les démonstrations. D'autres adaptateurs, dits entrants, appellent le domaine : un serveur HTTP, une interface en ligne de commande.",
        "Les dépendances pointent toujours vers le centre : les adaptateurs connaissent le domaine, jamais l'inverse. Dans un workspace, cela se traduit par une crate domaine sans dépendance technique, et des crates d'adaptateurs qui en dépendent. Le compilateur garantit alors l'isolation.",
        "Cette architecture a un coût : plus de traits et de types. Elle se justifie quand les règles métier sont riches ou que la technologie risque de changer. Pour un petit outil, une organisation en modules simples suffit.",
      ],
      analogy:
          "Le domaine, c'est un appareil électrique ; les ports, ce sont ses prises normalisées ; les adaptateurs, ce sont les adaptateurs de voyage. L'appareil fonctionne dans n'importe quel pays sans être modifié : seul l'adaptateur change.",
      codeExample: const CodeExample(
        caption: 'Un service métier, un port et un adaptateur en mémoire',
        code: r'''pub struct Commande {
    pub id: u32,
    pub montant: u32,
}

pub trait DepotCommandes {
    fn enregistrer(&mut self, commande: Commande) -> Result<(), String>;
    fn total(&self) -> u32;
}

pub struct ServiceCommandes<D: DepotCommandes> {
    depot: D,
    plafond: u32,
}

impl<D: DepotCommandes> ServiceCommandes<D> {
    pub fn new(depot: D, plafond: u32) -> Self {
        ServiceCommandes { depot, plafond }
    }

    pub fn passer(&mut self, id: u32, montant: u32) -> Result<u32, String> {
        if self.depot.total() + montant > self.plafond {
            return Err(format!("commande {id} refusée : plafond dépassé"));
        }
        self.depot.enregistrer(Commande { id, montant })?;
        Ok(self.depot.total())
    }
}

pub struct DepotMemoire {
    commandes: Vec<Commande>,
}

impl DepotCommandes for DepotMemoire {
    fn enregistrer(&mut self, commande: Commande) -> Result<(), String> {
        self.commandes.push(commande);
        Ok(())
    }

    fn total(&self) -> u32 {
        self.commandes.iter().map(|c| c.montant).sum()
    }
}

fn main() {
    let depot = DepotMemoire { commandes: Vec::new() };
    let mut service = ServiceCommandes::new(depot, 100);
    println!("{:?}", service.passer(1, 60));
    println!("{:?}", service.passer(2, 50));
    println!("{:?}", service.passer(3, 40));
}''',
        lineNotes: [
          LineNote(line: 6, explanation: 'Le port : défini par le domaine, dans ses propres termes.'),
          LineNote(line: 11, explanation: 'Le service métier ne connaît que le port, pas la technologie.'),
          LineNote(line: 22, explanation: 'La règle métier : un plafond à ne pas dépasser.'),
          LineNote(line: 30, explanation: 'Un adaptateur : ici en mémoire ; un autre pourrait utiliser une base de données.'),
          LineNote(line: 48, explanation: 'Affiche Ok(60).'),
          LineNote(line: 49, explanation: 'Affiche Err("commande 2 refusée : plafond dépassé").'),
          LineNote(line: 50, explanation: 'Affiche Ok(100) : 60 + 40 atteint exactement le plafond.'),
        ],
      ),
      diagram: r'''   adaptateurs entrants     [ HTTP (axum) ]    [ CLI (clap) ]
                                     \           /
   domaine                     ServiceCommandes + règles
                                          |
   port                         trait DepotCommandes
                                     /           \
   adaptateurs sortants   [ DepotPostgres ]  [ DepotMemoire ]

   Les dépendances pointent toujours vers le domaine.''',
      keyPoints: const [
        "Le domaine contient les règles métier et ne dépend d'aucune crate technique.",
        "Un port est un trait défini par le domaine ; un adaptateur l'implémente avec une technologie.",
        "Les dépendances pointent vers le domaine : un workspace avec une crate domaine isolée le garantit.",
        "Le domaine se teste avec des adaptateurs en mémoire, sans base de données ni serveur.",
      ],
      warnings: const [
        "Ne créez pas un port pour chaque fonction : un port correspond à un besoin du domaine envers l'extérieur (stocker, notifier, payer). Trop d'abstractions rendent le code plus difficile à suivre.",
      ],
      commonMistakes: const [
        "Faire renvoyer des types de sqlx ou des erreurs HTTP par le domaine : la technique fuit vers le centre.",
        "Définir le trait du dépôt dans la crate de l'adaptateur Postgres : le domaine dépend alors de l'adaptateur, à l'inverse de ce qu'on veut.",
        "Appliquer cette architecture à un script de cent lignes, où elle n'apporte que de la complexité.",
      ],
      devTip:
          "Un bon test de l'isolation : la crate domaine doit compiler et passer ses tests avec cargo test -p domaine, sans base de données, sans réseau et sans variable d'environnement.",
      exerciseId: 'ex-l-19-5-1',
      correction:
          "sqlx est une technologie : il appartient à l'adaptateur qui implémente le port de stockage. Le domaine ne doit dépendre d'aucune crate technique, pour rester testable et indépendant de la base de données.",
      summary:
          "L'architecture ports et adaptateurs place les règles métier au centre, sans dépendance technique. Le domaine définit des traits (ports), implémentés par des adaptateurs interchangeables, et les dépendances pointent toujours vers le centre.",
    ),
    Lesson(
      id: 'l-19-5-2',
      chapterId: 'n19-c5',
      title: 'Observabilité avec tracing : spans et événements',
      objective: "Instrumenter une application avec tracing : émettre des événements structurés, les regrouper dans des spans avec #[instrument], et configurer leur affichage avec un subscriber.",
      estimatedMinutes: 9,
      introduction:
          "En production, on ne peut pas lancer un débogueur. Il faut que l'application raconte ce qu'elle fait. tracing va plus loin que les logs classiques : chaque message porte des champs structurés, et s'inscrit dans le contexte de l'opération en cours.",
      explanation: const [
        "Un événement est un message ponctuel, émis avec info!, warn!, error!, debug! ou trace!. Il peut porter des champs structurés : warn!(montant, client = %nom, \"montant inhabituel\") attache montant et client au message, au lieu de les noyer dans le texte. % utilise Display, ? utilise Debug.",
        "Un span représente une opération qui dure, comme le traitement d'une commande. Tous les événements émis pendant le span en héritent le contexte : on sait à quelle commande appartient chaque message, même quand plusieurs commandes sont traitées en parallèle. Les spans s'imbriquent.",
        "#[instrument] placé sur une fonction crée automatiquement un span à chaque appel, avec ses arguments comme champs. skip(arg) exclut un argument, par exemple un mot de passe ou une grosse structure.",
        "Les macros ne font qu'émettre : c'est un subscriber qui décide quoi afficher et où. tracing_subscriber::fmt() affiche en texte lisible ; .json() produit du JSON pour un outil d'analyse ; d'autres envoient vers OpenTelemetry. Avec la feature env-filter, la variable RUST_LOG règle le niveau de détail, par exemple RUST_LOG=info,ma_crate=debug.",
        "En asynchrone, tracing est presque indispensable : une tâche peut être suspendue et reprise plus tard sur un autre thread, et seul un span permet de relier ses messages. Pour une future, on attache le span avec .instrument(span).",
      ],
      analogy:
          "Les logs classiques, c'est un fil de discussion où tout le monde parle en même temps. tracing, c'est une conversation organisée en fils : chaque message est rangé dans le fil de la commande ou de la requête qui l'a produit, avec des étiquettes qu'on peut filtrer.",
      codeExample: const CodeExample(
        caption: 'Des spans automatiques et des événements structurés',
        code: r'''use tracing::{info, instrument, warn};

#[instrument]
fn traiter_commande(id: u32, montant: u32) -> Result<(), String> {
    info!("début du traitement");
    if montant > 1000 {
        warn!(montant, "montant inhabituel");
    }
    payer(montant)?;
    info!("commande traitée");
    Ok(())
}

#[instrument]
fn payer(montant: u32) -> Result<(), String> {
    if montant == 0 {
        return Err("montant nul".to_string());
    }
    info!(moyen = "carte", "paiement accepté");
    Ok(())
}

fn main() {
    tracing_subscriber::fmt().with_target(false).init();
    if let Err(e) = traiter_commande(42, 1500) {
        eprintln!("échec : {e}");
    }
}''',
        lineNotes: [
          LineNote(line: 3, explanation: 'Un span traiter_commande{id=… montant=…} est créé à chaque appel.'),
          LineNote(line: 7, explanation: 'Un événement avec un champ structuré montant.'),
          LineNote(line: 9, explanation: 'Le span de payer s\'imbrique dans celui de traiter_commande.'),
          LineNote(line: 19, explanation: 'Un champ moyen, avec une valeur littérale.'),
          LineNote(line: 24, explanation: 'Sans subscriber, les événements ne sont affichés nulle part.'),
        ],
      ),
      diagram: r'''Sortie du programme (horodatage retiré) :

 INFO traiter_commande{id=42 montant=1500}: début du traitement
 WARN traiter_commande{id=42 montant=1500}: montant inhabituel montant=1500
 INFO traiter_commande{id=42 montant=1500}:payer{montant=1500}: paiement accepté moyen="carte"
 INFO traiter_commande{id=42 montant=1500}: commande traitée''',
      keyPoints: const [
        "Un événement (info!, warn!…) est un message ponctuel, avec des champs structurés.",
        "Un span représente une opération qui dure ; les événements émis pendant le span héritent de son contexte.",
        "#[instrument] crée un span par appel de fonction, avec ses arguments comme champs.",
        "Un subscriber décide de l'affichage : texte, JSON, OpenTelemetry ; RUST_LOG règle le niveau de détail.",
      ],
      warnings: const [
        "#[instrument] enregistre tous les arguments par défaut : excluez les données sensibles (mots de passe, jetons) avec skip, pour qu'elles n'apparaissent jamais dans les journaux.",
      ],
      commonMistakes: const [
        "Oublier d'initialiser un subscriber : les macros ne produisent alors aucune sortie, sans aucune erreur.",
        "Tout mettre dans le texte du message (« commande 42 de 1500 € ») au lieu de champs : impossible ensuite de filtrer ou d'agréger par montant.",
        "Garder un span « entré » avec span.enter() à travers un .await : en asynchrone, il faut .instrument(span) sur la future.",
      ],
      devTip:
          "tracing est compatible avec les crates qui utilisent log : avec tracing-subscriber, leurs messages sont capturés aussi. Vous pouvez donc migrer une application progressivement, sans toucher aux dépendances.",
      exerciseId: 'ex-l-19-5-2',
      correction:
          "Un span représente une opération qui dure, avec un début et une fin ; un événement est un message ponctuel. Les événements émis pendant un span en héritent le contexte.",
      summary:
          "tracing émet des événements structurés, rangés dans des spans qui représentent les opérations en cours ; #[instrument] crée ces spans automatiquement, et un subscriber choisit comment les afficher.",
    ),
  ],
);
