import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 6 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel06Ter = <Exercise>[
  // l-6-4-1 — &self, &mut self ou self
  Exercise(
    id: 'ex-l-6-4-1',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-6',
    lessonId: 'l-6-4-1',
    title: 'Incrémenter un compteur figé',
    prompt: "Le compilateur affiche error[E0596]: cannot borrow `c` as mutable, as it is not declared as mutable. Pourquoi ?",
    codeSnippet: r'''struct Compteur {
    valeur: u32,
}

impl Compteur {
    fn incrementer(&mut self) {
        self.valeur += 1;
    }
}

fn main() {
    let c = Compteur { valeur: 0 };
    c.incrementer();
    println!("{}", c.valeur);
}''',
    correctAnswer: "incrementer prend &mut self : l'appeler emprunte c en écriture, ce qui n'est possible que si c est mutable. Il faut écrire let mut c = Compteur { valeur: 0 };.",
    explanation: "Une méthode &mut self ne s'appelle que sur une variable déclarée avec let mut.",
    detailedCorrection:
        "c.incrementer() est traduit en Compteur::incrementer(&mut c). Or une variable déclarée sans mut ne peut pas être empruntée mutablement : c'est la même règle que pour modifier directement c.valeur. La correction est de déclarer let mut c. Changer la méthode en &self ne compilerait pas non plus, car elle ne pourrait alors plus modifier self.valeur.",
  ),
  Exercise(
    id: 'ex-l-6-4-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-6',
    lessonId: 'l-6-4-1',
    title: 'Le bon receveur',
    prompt: "Une méthode remettre_a_zero met le champ valeur d'un Compteur à 0. L'appelant doit pouvoir continuer à utiliser son compteur ensuite. Quel receveur choisir ?",
    choices: const ['&self', '&mut self', 'self', 'Aucun : une fonction associée'],
    correctAnswer: '&mut self',
    explanation: "La méthode modifie l'instance sans la consommer : c'est un emprunt mutable.",
    detailedCorrection:
        "&self ne permet pas de modifier les champs. self permettrait de les modifier, mais consommerait le compteur : l'appelant ne pourrait plus l'utiliser, sauf si la méthode le renvoyait. Une fonction associée n'a pas d'instance du tout. &mut self modifie le compteur de l'appelant en place, qui reste propriétaire.",
  ),
  Exercise(
    id: 'ex-l-6-4-1-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-6',
    lessonId: 'l-6-4-1',
    title: 'Des appels enchaînés',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''struct Texte(String);

impl Texte {
    fn ajouter(mut self, s: &str) -> Self {
        self.0.push_str(s);
        self
    }

    fn longueur(&self) -> usize {
        self.0.len()
    }
}

fn main() {
    let t = Texte(String::from("ab")).ajouter("cd").ajouter("e");
    println!("{} {}", t.0, t.longueur());
}''',
    correctAnswer: "abcde 5",
    explanation: "Chaque appel à ajouter consomme le Texte, le modifie et le renvoie, ce qui permet d'enchaîner.",
    detailedCorrection:
        "Texte(String::from(\"ab\")) crée une valeur temporaire. ajouter(\"cd\") la consomme (mut self), y ajoute « cd » et la renvoie ; le second ajouter fait de même avec « e ». t reçoit le résultat final, « abcde ». longueur prend &self : elle lit seulement, et t reste utilisable. La chaîne fait 5 octets. self.0 désigne le premier (et seul) champ de la tuple struct.",
  ),

  // l-6-4-2 — Modéliser un domaine avec structs et enums
  Exercise(
    id: 'ex-l-6-4-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-6',
    lessonId: 'l-6-4-2',
    title: 'Un suivi obligatoire',
    prompt: "Quel modèle rend impossible une commande expédiée sans numéro de suivi ?",
    choices: const [
      'struct Commande { expediee: bool, suivi: Option<String> }',
      'struct Commande { statut: String, suivi: String }',
      'enum Statut { EnAttente, Expediee { suivi: String } }',
      'struct Commande { expediee: bool, suivi: String }',
    ],
    correctAnswer: 'enum Statut { EnAttente, Expediee { suivi: String } }',
    explanation: "La variante Expediee ne peut pas être construite sans son champ suivi.",
    detailedCorrection:
        "Avec l'enum, écrire Statut::Expediee sans suivi est une erreur de compilation. Le premier modèle autorise expediee: true avec suivi: None. Le deuxième repose sur une chaîne libre, où \"expedié\" mal orthographié passerait inaperçu. Le dernier oblige à fournir un suivi même pour une commande en attente, qu'on remplira avec une chaîne vide, ce qui ne vaut pas mieux.",
  ),
  Exercise(
    id: 'ex-l-6-4-2-b',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-6',
    lessonId: 'l-6-4-2',
    title: 'Une nouvelle variante',
    prompt: "On ajoute la variante Rembourse à l'enum Statut, et le compilateur affiche error[E0004]: non-exhaustive patterns: `&Statut::Rembourse` not covered. Que faut-il en conclure ?",
    codeSnippet: r'''enum Statut {
    EnAttente,
    Payee,
    Rembourse,
}

fn libelle(s: &Statut) -> &str {
    match s {
        Statut::EnAttente => "en attente",
        Statut::Payee => "payée",
    }
}''',
    correctAnswer: "Le match de libelle ne traite pas la nouvelle variante Rembourse : il faut ajouter une branche Statut::Rembourse => \"remboursée\". C'est le compilateur qui signale chaque match à compléter.",
    explanation: "match doit couvrir toutes les variantes : en ajouter une révèle tous les endroits à mettre à jour.",
    detailedCorrection:
        "C'est précisément l'intérêt de modéliser avec un enum : ajouter un état ne laisse aucun traitement incomplet passer inaperçu. Le compilateur liste chaque match qui oublie Rembourse, et il suffit d'ajouter la branche. Ajouter une branche _ => \"inconnu\" ferait aussi taire l'erreur, mais au prix de cette garantie pour toutes les variantes futures.",
  ),
  Exercise(
    id: 'ex-l-6-4-2-c',
    type: ExerciseType.choisirType,
    levelId: 'niveau-6',
    lessonId: 'l-6-4-2',
    title: 'Modéliser une connexion',
    prompt: "Une connexion réseau est soit déconnectée, soit connectée à une adresse précise. Quel type la représente sans permettre d'état incohérent ?",
    choices: const [
      '(bool, String)',
      'enum Connexion { Deconnectee, Connectee(String) }',
      'Option<bool>',
      'struct Connexion { connectee: bool, adresse: String }',
    ],
    correctAnswer: 'enum Connexion { Deconnectee, Connectee(String) }',
    explanation: "L'adresse n'existe que dans l'état connecté : elle appartient à la variante Connectee.",
    detailedCorrection:
        "Le tuple et la struct permettent une connexion déconnectée qui aurait pourtant une adresse, ou une connexion connectée avec une adresse vide. Option<bool> ne stocke aucune adresse. L'enum exprime exactement le domaine : deux états, dont un seul porte une adresse. Option<String> conviendrait aussi, mais l'enum nomme clairement les états.",
  ),
];
