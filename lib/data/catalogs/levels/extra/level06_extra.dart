import '../../../../domain/models/lesson.dart';

/// Niveau 6 — chapitre complémentaire : méthodes et modélisation.
final chapterN6C4 = Chapter(
  id: 'n6-c4',
  levelId: 'niveau-6',
  title: 'Modéliser avec les types',
  description: "Choisir comment une méthode reçoit son instance, puis combiner structs et enums pour qu'un état invalide ne puisse même pas s'écrire.",
  lessons: [
    Lesson(
      id: 'l-6-4-1',
      chapterId: 'n6-c4',
      title: '&self, &mut self ou self : comment une méthode reçoit l\'instance',
      objective: "Choisir entre &self, &mut self et self selon qu'une méthode lit, modifie ou consomme l'instance.",
      estimatedMinutes: 7,
      introduction:
          "Le premier paramètre d'une méthode dit ce qu'elle fait de l'instance : la lire, la modifier ou la consommer. Ce sont exactement les trois cas de l'ownership : emprunt, emprunt mutable, propriété.",
      explanation: const [
        "&self est un raccourci pour self: &Self : la méthode emprunte l'instance en lecture. C'est le cas le plus fréquent : accesseurs, calculs, affichage. On peut l'appeler sur n'importe quelle variable, mutable ou non.",
        "&mut self emprunte l'instance en écriture : la méthode peut modifier ses champs. On ne peut l'appeler que sur une variable déclarée avec let mut, et pas pendant qu'un autre emprunt de l'instance est actif.",
        "self prend la propriété de l'instance : après l'appel, la variable n'est plus utilisable, sauf si le type est Copy. On l'utilise pour transformer l'instance en autre chose (terminer un calcul, convertir), ou pour la libérer volontairement.",
        "Une variante courante consiste à prendre mut self et à renvoyer Self : la méthode modifie l'instance et la rend, ce qui permet d'enchaîner les appels, comme Texte::new().ajouter(\"a\").ajouter(\"b\"). C'est la base du patron builder, vu au niveau 20.",
        "À l'appel, Rust ajoute automatiquement &, &mut ou rien : on écrit toujours c.lire() et c.incrementer(), jamais (&mut c).incrementer(). C'est ce qu'on appelle l'emprunt automatique du receveur.",
      ],
      analogy:
          "Une voiture de location : la regarder dans le parking, c'est &self ; la conduire et faire le plein, c'est &mut self ; la rendre à l'agence en échange de la caution, c'est self, après quoi vous n'avez plus la voiture.",
      codeExample: const CodeExample(
        caption: 'Les trois formes de receveur',
        code: r'''struct Compteur {
    nom: String,
    valeur: u32,
}

impl Compteur {
    fn new(nom: &str) -> Self {
        Compteur { nom: nom.to_string(), valeur: 0 }
    }

    fn lire(&self) -> u32 {
        self.valeur
    }

    fn incrementer(&mut self) {
        self.valeur += 1;
    }

    fn terminer(self) -> String {
        format!("{} : {}", self.nom, self.valeur)
    }
}

fn main() {
    let mut c = Compteur::new("visites");
    c.incrementer();
    c.incrementer();
    println!("{}", c.lire());
    let bilan = c.terminer();
    println!("{bilan}");
}''',
        lineNotes: [
          LineNote(line: 7, explanation: 'Fonction associée, sans receveur : on l\'appelle avec Compteur::new.'),
          LineNote(line: 11, explanation: '&self : simple lecture.'),
          LineNote(line: 15, explanation: '&mut self : la méthode modifie un champ.'),
          LineNote(line: 19, explanation: 'self : la méthode consomme le compteur et rend un bilan.'),
          LineNote(line: 25, explanation: 'mut est nécessaire pour appeler incrementer.'),
          LineNote(line: 28, explanation: 'Affiche 2.'),
          LineNote(line: 29, explanation: 'c est consommé : l\'utiliser après cette ligne ne compilerait pas.'),
          LineNote(line: 30, explanation: 'Affiche « visites : 2 ».'),
        ],
      ),
      keyPoints: const [
        "&self pour lire, &mut self pour modifier, self pour consommer l'instance.",
        "Une méthode &mut self ne peut être appelée que sur une variable let mut.",
        "Après un appel à une méthode self, la variable n'est plus utilisable.",
        "mut self -> Self permet d'enchaîner les appels.",
      ],
      warnings: const [
        "Choisir self par facilité oblige l'appelant à cloner l'instance s'il en a encore besoin. Ne consommez l'instance que si la méthode la transforme vraiment.",
      ],
      commonMistakes: const [
        "Oublier mut sur la variable, puis s'étonner de l'erreur E0596 « cannot borrow as mutable » en appelant une méthode &mut self.",
        "Écrire fn incrementer(self) au lieu de &mut self : la méthode modifie une copie consommée, et la variable n'est plus utilisable après l'appel.",
        "Mettre &mut self sur une méthode qui ne fait que lire : elle devient inutilisable sur les variables non mutables.",
      ],
      devTip:
          "Partez toujours de &self, et ne passez à &mut self ou à self que si le compilateur ou le rôle de la méthode l'exige. Les noms aident aussi : en Rust, les méthodes into_… consomment l'instance, et les méthodes as_… l'empruntent.",
      exerciseId: 'ex-l-6-4-1',
      correction:
          "incrementer prend &mut self, ce qui exige une variable mutable. Il faut déclarer let mut c = Compteur::new(\"clics\");.",
      summary:
          "Le receveur d'une méthode dit ce qu'elle fait de l'instance : &self la lit, &mut self la modifie, self la consomme. Rust ajoute automatiquement l'emprunt à l'appel.",
    ),
    Lesson(
      id: 'l-6-4-2',
      chapterId: 'n6-c4',
      title: 'Modéliser un domaine avec structs et enums',
      objective: "Combiner structs et enums porteurs de données pour que les états impossibles ne puissent pas être représentés.",
      estimatedMinutes: 8,
      introduction:
          "Un bon modèle de données empêche les erreurs avant même qu'on écrive la logique. En Rust, on vise un principe simple : rendre les états invalides impossibles à représenter.",
      explanation: const [
        "Imaginons une commande modélisée avec des booléens : struct Commande { payee: bool, expediee: bool, suivi: Option<String> }. Rien n'empêche une commande expédiée mais non payée, ou expédiée sans numéro de suivi. Chaque fonction doit vérifier ces incohérences, et un oubli suffit à créer un bug.",
        "Avec un enum, chaque état devient une variante qui porte exactement les données qui ont un sens pour lui : EnAttente ne porte rien, Payee porte un montant, Expediee un montant et un numéro de suivi, Annulee une raison. Une commande expédiée sans suivi n'est plus seulement interdite : elle est impossible à écrire.",
        "La struct regroupe ce qui est commun à tous les états, comme l'identifiant, et contient l'enum pour ce qui change. Les méthodes utilisent match pour traiter chaque état, et l'exhaustivité garantit qu'aucun n'est oublié : si on ajoute une variante plus tard, le compilateur indique tous les match à compléter.",
        "Pour changer d'état, on remplace la valeur entière de l'enum : commande.statut = Statut::Payee { montant: 40 };. Une transition invalide, comme expédier une commande en attente, se traite dans une méthode qui vérifie l'état courant avec match.",
      ],
      analogy:
          "Un formulaire papier avec des cases « payée », « expédiée », « annulée » qu'on peut toutes cocher en même temps, c'est le modèle à booléens. Un enum, c'est un classeur à onglets : la commande est rangée dans un seul onglet à la fois, et chaque onglet a ses propres champs à remplir.",
      codeExample: const CodeExample(
        caption: 'Une commande dont chaque état porte ses propres données',
        code: r'''enum Statut {
    EnAttente,
    Payee { montant: u32 },
    Expediee { montant: u32, suivi: String },
    Annulee { raison: String },
}

struct Commande {
    id: u32,
    statut: Statut,
}

impl Commande {
    fn description(&self) -> String {
        match &self.statut {
            Statut::EnAttente => format!("#{} en attente", self.id),
            Statut::Payee { montant } => format!("#{} payée ({montant} €)", self.id),
            Statut::Expediee { montant, suivi } => {
                format!("#{} expédiée ({montant} €), suivi {suivi}", self.id)
            }
            Statut::Annulee { raison } => format!("#{} annulée : {raison}", self.id),
        }
    }
}

fn main() {
    let commandes = [
        Commande { id: 1, statut: Statut::EnAttente },
        Commande { id: 2, statut: Statut::Payee { montant: 25 } },
        Commande { id: 3, statut: Statut::Expediee { montant: 40, suivi: "FR123".to_string() } },
        Commande { id: 4, statut: Statut::Annulee { raison: "rupture".to_string() } },
    ];
    for c in &commandes {
        println!("{}", c.description());
    }
}''',
        lineNotes: [
          LineNote(line: 2, explanation: 'Une variante sans donnée.'),
          LineNote(line: 4, explanation: 'Une commande expédiée a forcément un montant et un numéro de suivi.'),
          LineNote(line: 8, explanation: 'La struct porte ce qui est commun à tous les états.'),
          LineNote(line: 15, explanation: 'On filtre une référence à l\'enum : les champs sont empruntés, pas déplacés.'),
          LineNote(line: 30, explanation: 'Cette commande sera affichée « #3 expédiée (40 €), suivi FR123 ».'),
        ],
      ),
      keyPoints: const [
        "Plusieurs booléens qui s'excluent sont le signe qu'il faut un enum.",
        "Chaque variante porte uniquement les données qui ont un sens dans cet état.",
        "La struct contient les données communes, et un champ enum pour l'état.",
        "L'exhaustivité de match garantit que chaque état est traité, même après l'ajout d'une variante.",
      ],
      warnings: const [
        "Un match avec une branche _ => perd la garantie d'exhaustivité : en ajoutant une variante, le compilateur ne vous signalera plus ce match. Listez les variantes quand c'est possible.",
      ],
      commonMistakes: const [
        "Utiliser un Option<String> pour une donnée qui n'existe que dans un état précis, au lieu de la placer dans la variante concernée.",
        "Représenter un état par une chaîne (\"payee\", \"expediee\") : une faute de frappe devient un nouvel état silencieux.",
        "Écrire match self.statut au lieu de match &self.statut dans une méthode &self : le compilateur refuse de déplacer les String hors de l'instance empruntée.",
      ],
      devTip:
          "Quand vous modélisez, cherchez d'abord tous les états possibles et ce que chacun doit savoir, avant d'écrire une seule ligne de logique. Le temps passé sur les types évite ensuite des vérifications partout.",
      exerciseId: 'ex-l-6-4-2',
      correction:
          "Avec un enum dont la variante Expediee porte un champ suivi: String, une commande expédiée possède forcément un numéro de suivi : l'état incohérent ne peut pas être construit. Les autres modèles l'autorisent tous.",
      summary:
          "Un enum dont chaque variante porte ses propres données, placé dans une struct qui garde les données communes, rend les états incohérents impossibles à représenter ; match oblige à traiter chacun.",
    ),
  ],
);
