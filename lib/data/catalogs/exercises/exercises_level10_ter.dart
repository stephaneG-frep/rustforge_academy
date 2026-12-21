import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 10 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel10Ter = <Exercise>[
  // l-10-3-1 — Les lifetimes dans les blocs impl
  Exercise(
    id: 'ex-l-10-3-1',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-10',
    lessonId: 'l-10-3-1',
    title: 'Deux mots à la fois',
    prompt: "Le compilateur affiche error[E0499]: cannot borrow `lecteur` as mutable more than once at a time, à la ligne du second appel. Pourquoi, et quelle signature corrige le problème ?",
    codeSnippet: r'''struct Lecteur<'a> {
    mots: Vec<&'a str>,
}

impl<'a> Lecteur<'a> {
    fn suivant(&mut self) -> Option<&str> {
        self.mots.pop()
    }
}

fn main() {
    let texte = String::from("a b");
    let mut lecteur = Lecteur { mots: texte.split(' ').collect() };
    let premier = lecteur.suivant();
    let second = lecteur.suivant();
    println!("{premier:?} {second:?}");
}''',
    correctAnswer: "Sans annotation, le mot renvoyé est rattaché à l'emprunt &mut self : tant que premier est utilisé, lecteur reste emprunté mutablement et le second appel est refusé. Il faut écrire fn suivant(&mut self) -> Option<&'a str>, car le mot vient du texte d'origine.",
    explanation: "L'élision rattache le résultat à &mut self ; le rattacher à 'a libère l'emprunt dès la fin de l'appel.",
    detailedCorrection:
        "Les règles d'élision donnent à la référence renvoyée la lifetime de &mut self. premier « prolonge » donc l'emprunt mutable de lecteur jusqu'à sa dernière utilisation, dans le println!. Le second appel demande un nouvel emprunt mutable pendant que le premier est encore actif : E0499. Or les mots sont des tranches de texte, qui vivent 'a. Avec -> Option<&'a str>, le résultat ne dépend plus de l'emprunt de self, qui se termine dès la fin de l'appel. Le programme affiche alors Some(\"b\") Some(\"a\").",
  ),
  Exercise(
    id: 'ex-l-10-3-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-10',
    lessonId: 'l-10-3-1',
    title: 'Déclarer la lifetime du bloc impl',
    prompt: "Complétez la première ligne du bloc d'implémentation.",
    codeSnippet: r'''struct Extrait<'a> {
    partie: &'a str,
}

impl___ Extrait<'a> {
    fn partie(&self) -> &'a str {
        self.partie
    }
}''',
    correctAnswer: "<'a>",
    explanation: "impl<'a> déclare la lifetime, qu'Extrait<'a> utilise ensuite.",
    detailedCorrection:
        "Comme pour un paramètre de type générique (impl<T> Pile<T>), une lifetime doit être déclarée avant d'être utilisée : impl<'a> Extrait<'a>. Sans la déclaration, le compilateur signale E0261, « use of undeclared lifetime name 'a ». Si aucune méthode n'avait besoin de nommer 'a, on pourrait écrire impl Extrait<'_>.",
  ),
  Exercise(
    id: 'ex-l-10-3-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-10',
    lessonId: 'l-10-3-1',
    title: 'La lifetime anonyme',
    prompt: "Dans fn afficher(e: &Extrait<'_>), que signifie '_ ?",
    choices: const [
      "Une lifetime déduite par le compilateur, qu'on n'a pas besoin de nommer",
      "La lifetime 'static",
      "L'absence de lifetime : Extrait n'emprunte rien",
      "Une lifetime ignorée, que le compilateur ne vérifie pas",
    ],
    correctAnswer: "Une lifetime déduite par le compilateur, qu'on n'a pas besoin de nommer",
    explanation: "'_ est la lifetime anonyme : elle signale un emprunt sans ajouter de paramètre <'a> inutile.",
    detailedCorrection:
        "'_ demande au compilateur d'appliquer l'élision : il choisit lui-même une lifetime, exactement comme pour un &str sans annotation, et la vérifie aussi rigoureusement que les autres. Elle rappelle au lecteur qu'Extrait contient une référence. Ce n'est pas 'static, qui imposerait une donnée vivant jusqu'à la fin du programme.",
  ),

  // l-10-3-2 — Cow : emprunter quand on peut, posséder quand il faut
  Exercise(
    id: 'ex-l-10-3-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-10',
    lessonId: 'l-10-3-2',
    title: 'À quoi sert Cow ?',
    prompt: "Une fonction échappe les caractères < et > d'un texte. La plupart des textes n'en contiennent pas. Quel est l'intérêt de lui faire renvoyer un Cow<'_, str> plutôt qu'une String ?",
    choices: const [
      "Éviter une allocation quand le texte n'a pas besoin d'être modifié",
      "Partager le texte entre plusieurs threads",
      "Rendre le texte modifiable par plusieurs propriétaires",
      "Accélérer le remplacement des caractères",
    ],
    correctAnswer: "Éviter une allocation quand le texte n'a pas besoin d'être modifié",
    explanation: "Sans < ni >, la fonction rend un emprunt de l'original : aucune String n'est créée.",
    detailedCorrection:
        "Avec une String en retour, la fonction devrait allouer et copier chaque texte, même inchangé. Avec Cow, elle renvoie Cow::Borrowed(texte) dans le cas courant, et Cow::Owned seulement quand il y a un caractère à échapper. Cow n'a rien à voir avec le partage entre threads (Arc) ni avec la propriété multiple (Rc), et il n'accélère pas le remplacement lui-même.",
  ),
  Exercise(
    id: 'ex-l-10-3-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-10',
    lessonId: 'l-10-3-2',
    title: 'Emprunté ou possédé ?',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''use std::borrow::Cow;

fn sans_espaces(s: &str) -> Cow<'_, str> {
    if s.contains(' ') {
        Cow::Owned(s.replace(' ', ""))
    } else {
        Cow::Borrowed(s)
    }
}

fn main() {
    let a = sans_espaces("a b c");
    let b = sans_espaces("abc");
    println!("{a} {b} {}", matches!(b, Cow::Borrowed(_)));
}''',
    correctAnswer: "abc abc true",
    explanation: "Les deux Cow s'affichent « abc », mais seul le premier a nécessité une nouvelle String.",
    detailedCorrection:
        "« a b c » contient des espaces : la fonction crée une String sans espaces et renvoie Cow::Owned(\"abc\"). « abc » n'en contient pas : elle renvoie Cow::Borrowed, un simple emprunt de l'original. À l'affichage, les deux donnent « abc ». matches! vérifie la variante de b : c'est bien Borrowed, d'où true.",
  ),
  Exercise(
    id: 'ex-l-10-3-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-10',
    lessonId: 'l-10-3-2',
    title: 'Utiliser un Cow comme un &str',
    prompt: "Vrai ou faux ? On peut appeler .len() sur un Cow<str>, ou le passer à une fonction qui attend un &str en écrivant &cow, sans le convertir d'abord.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Cow implémente Deref vers str : il s'utilise comme un &str, quelle que soit sa variante.",
    detailedCorrection:
        "C'est vrai : grâce à Deref, les méthodes de str sont directement disponibles sur un Cow<str>, et &cow se convertit automatiquement en &str là où c'est attendu. C'est ce qui rend Cow pratique : l'appelant n'a généralement pas besoin de savoir s'il a reçu un emprunt ou une valeur possédée. into_owned() n'est utile que pour obtenir une String.",
  ),
];
