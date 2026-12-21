import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 18 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel18Ter = <Exercise>[
  // l-18-4-1 — Const generics et const fn
  Exercise(
    id: 'ex-l-18-4-1',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-18',
    lessonId: 'l-18-4-1',
    title: 'Des dimensions incompatibles',
    prompt: "Le compilateur affiche error[E0308]: mismatched types, expected `&Vecteur<3>`, found `&Vecteur<2>`. Que signifie ce message ?",
    codeSnippet: r'''struct Vecteur<const N: usize> {
    composantes: [f64; N],
}

impl<const N: usize> Vecteur<N> {
    fn produit_scalaire(&self, autre: &Self) -> f64 {
        self.composantes.iter().zip(&autre.composantes).map(|(a, b)| a * b).sum()
    }
}

fn main() {
    let a = Vecteur { composantes: [1.0, 2.0, 3.0] };
    let c = Vecteur { composantes: [1.0, 2.0] };
    println!("{}", a.produit_scalaire(&c));
}''',
    correctAnswer: "a est un Vecteur<3> et c un Vecteur<2> : la dimension fait partie du type. produit_scalaire attend un &Self, donc un vecteur de même dimension, et le compilateur refuse le mélange avant même l'exécution.",
    explanation: "Avec les const generics, la taille fait partie du type : des dimensions différentes donnent des types différents.",
    detailedCorrection:
        "Le compilateur déduit N = 3 pour a et N = 2 pour c. Dans produit_scalaire, Self désigne Vecteur<3> pour l'appel a.produit_scalaire : il faut donc un &Vecteur<3>. Avec des Vec<f64>, ce programme aurait compilé, et zip aurait silencieusement ignoré la troisième composante : un calcul faux sans aucune erreur. Les const generics transforment ce bug en erreur de compilation.",
  ),
  Exercise(
    id: 'ex-l-18-4-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-18',
    lessonId: 'l-18-4-1',
    title: 'Une taille déduite',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''fn premier_et_dernier<const N: usize>(t: [u32; N]) -> (u32, u32, usize) {
    (t[0], t[N - 1], N)
}

fn main() {
    let (a, b, n) = premier_et_dernier([7, 8, 9, 10]);
    println!("{a} {b} {n}");
}''',
    correctAnswer: "7 10 4",
    explanation: "N est déduit de la taille du tableau, 4 : t[N - 1] est donc le dernier élément, 10.",
    detailedCorrection:
        "À l'appel, le compilateur voit un tableau [u32; 4] et en déduit N = 4. Dans la fonction, N est une constante ordinaire : t[0] vaut 7, t[N - 1], soit t[3], vaut 10, et N vaut 4. Le compilateur génère une version de la fonction pour chaque taille utilisée.",
  ),
  Exercise(
    id: 'ex-l-18-4-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-18',
    lessonId: 'l-18-4-1',
    title: 'Où appeler une const fn ?',
    prompt: "Vrai ou faux ? Une const fn ne peut être appelée que pour initialiser une const ou une static.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Une const fn peut être évaluée à la compilation, mais elle reste une fonction normale, appelable à l'exécution.",
    detailedCorrection:
        "C'est faux. const fn signifie « peut être évaluée à la compilation », pas « seulement ». Utilisée dans une const, une static ou une taille de tableau, elle est calculée par le compilateur. Appelée dans une fonction ordinaire, avec des arguments connus seulement à l'exécution, elle s'exécute comme n'importe quelle fonction.",
  ),

  // l-18-4-2 — PhantomData et les types marqueurs
  Exercise(
    id: 'ex-l-18-4-2',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-18',
    lessonId: 'l-18-4-2',
    title: 'Un paramètre inutilisé',
    prompt: "Le compilateur affiche error[E0392]: type parameter `U` is never used, avec help: consider removing `U`, referring to it in a field, or using a marker such as `PhantomData`. Comment garder ce paramètre ?",
    codeSnippet: r'''struct Metres;

struct Longueur<U> {
    valeur: f64,
}

fn main() {
    let l: Longueur<Metres> = Longueur { valeur: 3.0 };
    println!("{}", l.valeur);
}''',
    correctAnswer: "Rust refuse un paramètre de type qui n'apparaît dans aucun champ. Il faut ajouter un champ unite: PhantomData<U> (use std::marker::PhantomData;), qui lie le type à U sans rien stocker, et l'initialiser avec unite: PhantomData.",
    explanation: "PhantomData<U> fait « utiliser » U par la struct, avec une taille nulle.",
    detailedCorrection:
        "Le compilateur doit savoir comment un paramètre de type est utilisé pour appliquer les bonnes règles (variance, Drop, Send…). Un paramètre absent de tous les champs est donc refusé. PhantomData<U> est un champ de taille nulle qui se comporte, pour ces règles, comme si la struct contenait un U. Longueur<Metres> continue d'occuper exactement 8 octets, comme un f64.",
  ),
  Exercise(
    id: 'ex-l-18-4-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-18',
    lessonId: 'l-18-4-2',
    title: 'La taille d\'un fantôme',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''use std::marker::PhantomData;
use std::mem::size_of;

struct Id<T> {
    valeur: u32,
    marqueur: PhantomData<T>,
}

struct Client;

fn main() {
    println!("{} {}", size_of::<Id<Client>>(), size_of::<PhantomData<String>>());
}''',
    correctAnswer: "4 0",
    explanation: "PhantomData a une taille nulle : Id<Client> occupe seulement les 4 octets de son u32.",
    detailedCorrection:
        "PhantomData<T> ne stocke jamais de T, quelle que soit la taille de T : size_of::<PhantomData<String>>() vaut 0, alors qu'une String occupe 24 octets sur une machine 64 bits. Id<Client> ne contient donc qu'un u32, soit 4 octets. Les marqueurs n'ont aucun coût en mémoire ni à l'exécution.",
  ),
  Exercise(
    id: 'ex-l-18-4-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-18',
    lessonId: 'l-18-4-2',
    title: 'Mètres plus pieds',
    prompt: "Avec le type Longueur<U> de la leçon, qui implémente Add uniquement entre longueurs de même unité, que se passe-t-il si l'on écrit Longueur::<Metres>::new(1.0) + Longueur::<Pieds>::new(1.0) ?",
    choices: const [
      'Une erreur de compilation : les deux types sont incompatibles',
      'Le résultat vaut 2.0, en mètres',
      'Le programme panique à l\'exécution',
      'La conversion en mètres est faite automatiquement',
    ],
    correctAnswer: 'Une erreur de compilation : les deux types sont incompatibles',
    explanation: "Add n'est défini qu'entre Longueur<U> et Longueur<U> : mélanger deux unités ne compile pas.",
    detailedCorrection:
        "impl<U> Add for Longueur<U> définit l'addition avec Self, donc avec la même unité. Longueur<Pieds> n'est pas une Longueur<Metres> : le compilateur signale un type incompatible. Il n'y a aucune vérification à l'exécution ni aucune conversion implicite : il faut écrire la conversion, par exemple Longueur::<Metres>::from(longueur_en_pieds). C'est tout l'intérêt du marqueur.",
  ),
];
