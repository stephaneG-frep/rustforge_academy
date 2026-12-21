import '../../../../domain/models/lesson.dart';

/// Niveau 18 — chapitre complémentaire : encoder plus d'informations dans les types.
final chapterN18C4 = Chapter(
  id: 'n18-c4',
  levelId: 'niveau-18',
  title: 'Des types plus expressifs',
  description: "Paramétrer un type par une valeur constante avec les const generics, calculer à la compilation avec const fn, et marquer des types avec PhantomData.",
  lessons: [
    Lesson(
      id: 'l-18-4-1',
      chapterId: 'n18-c4',
      title: 'Const generics et const fn',
      objective: "Paramétrer un type ou une fonction par une valeur constante, comme une taille de tableau, et calculer des valeurs à la compilation avec const fn.",
      estimatedMinutes: 9,
      introduction:
          "Les génériques paramètrent un type par un autre type. Les const generics le paramètrent par une valeur, comme une taille : un vecteur de dimension 3 et un vecteur de dimension 2 deviennent deux types différents, que le compilateur empêche de mélanger.",
      explanation: const [
        "struct Vecteur<const N: usize> { composantes: [f64; N] } déclare un paramètre constant N. Vecteur<3> et Vecteur<2> sont des types distincts : une fonction qui attend deux vecteurs de même dimension refuse à la compilation un mélange, au lieu d'échouer à l'exécution.",
        "Une fonction peut aussi être générique sur une constante : fn somme<const N: usize>(valeurs: [i32; N]) accepte un tableau de n'importe quelle taille, et N est déduit à l'appel. C'est ainsi que la bibliothèque standard implémente Debug, PartialEq ou Default pour les tableaux de toutes tailles.",
        "Les paramètres constants sont limités aux entiers, à bool et à char. Les calculs sur ces paramètres dans les types, comme [f64; N + 1], ne sont pas encore stabilisés.",
        "Une const fn peut être évaluée à la compilation, quand on l'utilise pour une const, une static ou une taille de tableau : const TAILLE: usize = kilo_octets(4); est calculé une fois pour toutes. La même fonction reste appelable normalement à l'exécution.",
        "Le corps d'une const fn est restreint : pas d'allocation sur le tas, pas d'entrées-sorties, et seulement des appels à d'autres const fn. Ces limites reculent à chaque version de Rust : boucles, if, match et références y sont désormais permis.",
      ],
      analogy:
          "Les const generics, ce sont des prises électriques au format imposé : une prise à 3 broches ne rentre pas dans une prise à 2 broches, et on le voit avant même de brancher. const fn, c'est une recette qu'on peut préparer à l'avance, en usine, plutôt qu'au moment du service.",
      codeExample: const CodeExample(
        caption: 'Des dimensions vérifiées à la compilation',
        code: r'''#[derive(Debug)]
struct Vecteur<const N: usize> {
    composantes: [f64; N],
}

impl<const N: usize> Vecteur<N> {
    const fn zero() -> Self {
        Vecteur { composantes: [0.0; N] }
    }

    fn produit_scalaire(&self, autre: &Self) -> f64 {
        self.composantes.iter().zip(&autre.composantes).map(|(a, b)| a * b).sum()
    }
}

const fn kilo_octets(n: usize) -> usize {
    n * 1024
}

const TAILLE_TAMPON: usize = kilo_octets(4);

fn somme<const N: usize>(valeurs: [i32; N]) -> i32 {
    valeurs.iter().sum()
}

fn main() {
    let a = Vecteur { composantes: [1.0, 2.0, 3.0] };
    let b = Vecteur { composantes: [4.0, 5.0, 6.0] };
    println!("{}", a.produit_scalaire(&b));
    let origine: Vecteur<2> = Vecteur::zero();
    println!("{origine:?}");
    let tampon = [0u8; TAILLE_TAMPON];
    println!("{} {}", tampon.len(), somme([1, 2, 3, 4]));
}''',
        lineNotes: [
          LineNote(line: 2, explanation: 'N est une valeur, connue à la compilation, qui fait partie du type.'),
          LineNote(line: 11, explanation: '&Self impose un vecteur de même dimension N.'),
          LineNote(line: 20, explanation: 'kilo_octets est évaluée à la compilation : TAILLE_TAMPON vaut 4096.'),
          LineNote(line: 27, explanation: 'N est déduit des tableaux : a et b sont des Vecteur<3>.'),
          LineNote(line: 29, explanation: 'Affiche 32 (4 + 10 + 18).'),
          LineNote(line: 31, explanation: 'Affiche Vecteur { composantes: [0.0, 0.0] }.'),
          LineNote(line: 33, explanation: 'Affiche « 4096 10 » : N vaut 4 pour l\'appel à somme.'),
        ],
      ),
      keyPoints: const [
        "const N: usize paramètre un type ou une fonction par une valeur : Vecteur<2> et Vecteur<3> sont des types distincts.",
        "La valeur est souvent déduite, par exemple de la taille d'un tableau.",
        "Les paramètres constants sont des entiers, des bool ou des char.",
        "Une const fn est évaluable à la compilation, et reste appelable normalement.",
      ],
      warnings: const [
        "Chaque valeur de N produit une copie du code, comme pour les génériques classiques (monomorphisation). Pour des tailles très variées connues seulement à l'exécution, une slice ou un Vec reste plus adapté.",
      ],
      commonMistakes: const [
        "Écrire struct Vecteur<N: usize> en oubliant const : N est alors compris comme un paramètre de type, et usize comme un trait.",
        "Essayer d'écrire [f64; N + 1] dans une signature : ce calcul sur le paramètre n'est pas encore stable.",
        "Appeler une fonction non const, comme String::from ou Vec::push, dans une const fn.",
      ],
      devTip:
          "Marquez const fn les petits constructeurs et calculs qui peuvent l'être : cela ne coûte rien, et vos utilisateurs pourront les employer dans des constantes. Clippy signale ces candidats avec le lint missing_const_for_fn.",
      exerciseId: 'ex-l-18-4-1',
      correction:
          "produit_scalaire attend un &Self, c'est-à-dire un Vecteur de même dimension. a est un Vecteur<3> et c un Vecteur<2> : ce sont deux types différents, et le compilateur refuse le mélange.",
      summary:
          "Les const generics paramètrent un type ou une fonction par une valeur constante, ce qui fait vérifier des tailles à la compilation ; const fn permet de calculer des valeurs pendant la compilation.",
    ),
    Lesson(
      id: 'l-18-4-2',
      chapterId: 'n18-c4',
      title: 'PhantomData et les types marqueurs',
      objective: "Utiliser PhantomData pour paramétrer un type par un marqueur qui n'est pas stocké, afin que le compilateur distingue des valeurs de même représentation.",
      estimatedMinutes: 9,
      introduction:
          "Une longueur en mètres et une longueur en pieds sont toutes deux un f64. Les confondre a déjà détruit une sonde spatiale. En ajoutant un paramètre de type qui ne sert qu'à marquer l'unité, Rust peut refuser ce mélange à la compilation, sans aucun coût à l'exécution.",
      explanation: const [
        "On voudrait écrire struct Longueur<U> { valeur: f64 }. Mais Rust refuse un paramètre de type inutilisé, avec l'erreur E0392 : « parameter U is never used ». PhantomData<U> règle ce problème : c'est un champ de taille nulle qui dit au compilateur « ce type est lié à U », sans rien stocker.",
        "Les marqueurs sont de simples types vides, comme struct Metres; et struct Pieds;. Longueur<Metres> et Longueur<Pieds> ont la même représentation en mémoire, un f64, mais ce sont des types différents : les additionner est une erreur de compilation.",
        "On définit ensuite les opérations permises : une addition entre longueurs de même unité (impl<U> Add for Longueur<U>), et des conversions explicites entre unités (impl From<Longueur<Pieds>> for Longueur<Metres>).",
        "Le même procédé sert à distinguer des identifiants : Id<Client> et Id<Commande> sont deux u32, mais on ne peut pas passer l'un à la place de l'autre. Il est aussi à la base du patron typestate, vu au niveau 20, où le marqueur représente l'état d'un objet.",
        "Dans le code unsafe, PhantomData sert aussi à indiquer qu'une struct possède ou emprunte des données à travers un pointeur brut, par exemple PhantomData<&'a T>, pour que le compilateur applique les bonnes règles de lifetime.",
      ],
      analogy:
          "PhantomData, c'est l'étiquette de couleur sur un câble : elle ne change rien au fil de cuivre à l'intérieur, mais elle empêche de brancher le câble rouge dans la prise bleue. Le compilateur lit l'étiquette, puis la retire : il n'en reste rien dans le programme final.",
      codeExample: const CodeExample(
        caption: 'Des longueurs qui connaissent leur unité',
        code: r'''use std::marker::PhantomData;
use std::ops::Add;

struct Metres;
struct Pieds;

struct Longueur<U> {
    valeur: f64,
    unite: PhantomData<U>,
}

impl<U> Longueur<U> {
    fn new(valeur: f64) -> Self {
        Longueur { valeur, unite: PhantomData }
    }
}

impl<U> Add for Longueur<U> {
    type Output = Longueur<U>;

    fn add(self, autre: Self) -> Self::Output {
        Longueur::new(self.valeur + autre.valeur)
    }
}

impl From<Longueur<Pieds>> for Longueur<Metres> {
    fn from(l: Longueur<Pieds>) -> Self {
        Longueur::new(l.valeur * 0.3048)
    }
}

fn main() {
    let piste = Longueur::<Metres>::new(100.0);
    let mat = Longueur::<Pieds>::new(10.0);
    let total = piste + Longueur::from(mat);
    println!("{:.3} m", total.valeur);
}''',
        lineNotes: [
          LineNote(line: 4, explanation: 'Des types vides, qui ne servent que de marqueurs.'),
          LineNote(line: 9, explanation: 'Un champ de taille nulle : Longueur<U> occupe exactement la place d\'un f64.'),
          LineNote(line: 18, explanation: 'L\'addition n\'est définie qu\'entre longueurs de même unité.'),
          LineNote(line: 26, explanation: 'La seule façon de passer des pieds aux mètres : une conversion explicite.'),
          LineNote(line: 35, explanation: 'piste + mat ne compilerait pas ; il faut convertir mat d\'abord.'),
          LineNote(line: 36, explanation: 'Affiche « 103.048 m ».'),
        ],
      ),
      keyPoints: const [
        "PhantomData<T> est un champ de taille nulle qui lie un type à T sans rien stocker.",
        "Il évite l'erreur E0392 sur un paramètre de type qui n'apparaît dans aucun champ.",
        "Des marqueurs distincts rendent incompatibles des valeurs de même représentation : unités, identifiants, états.",
        "Le coût à l'exécution est nul : les marqueurs disparaissent à la compilation.",
      ],
      warnings: const [
        "#[derive(Clone, Copy, PartialEq…)] sur Longueur<U> exige que U implémente aussi ces traits. Pour des marqueurs vides, dérivez-les aussi sur les marqueurs, ou implémentez les traits à la main sans contrainte sur U.",
      ],
      commonMistakes: const [
        "Rendre les champs publics : n'importe qui peut alors construire une Longueur<Metres> avec une valeur en pieds, et la garantie disparaît.",
        "Créer des marqueurs avec des données : ils doivent rester vides, c'est le type seul qui compte.",
        "Confondre PhantomData avec Option : PhantomData ne contient jamais de valeur.",
      ],
      devTip:
          "Pour des unités physiques complètes (vitesses, forces, conversions automatiques), la crate uom applique ce principe à grande échelle. Pour quelques unités ou identifiants, quelques lignes de PhantomData suffisent.",
      exerciseId: 'ex-l-18-4-2',
      correction:
          "U n'apparaît dans aucun champ : Rust refuse un paramètre de type inutilisé. Il faut ajouter un champ marqueur, unite: PhantomData<U>, qui lie le type à U sans rien stocker.",
      summary:
          "PhantomData lie un type à un paramètre qu'il ne stocke pas : des marqueurs vides permettent alors de distinguer à la compilation des valeurs de même représentation, comme des unités ou des identifiants, sans coût à l'exécution.",
    ),
  ],
);
