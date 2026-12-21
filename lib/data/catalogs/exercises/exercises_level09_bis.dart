import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 9 (2 par leçon).
final exercisesLevel09Bis = <Exercise>[
  // l-9-1-1 — Fonctions et structures génériques
  Exercise(
    id: 'ex-l-9-1-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-9',
    lessonId: 'l-9-1-1',
    title: "Un seul T pour deux types",
    prompt: "Ce code ne compile pas. Trouvez l'erreur et corrigez la déclaration de Point.",
    codeSnippet: r'''struct Point<T> {
    x: T,
    y: T,
}

fn main() {
    let p = Point { x: 5, y: 4.5 };
    println!("{} {}", p.x, p.y);
}''',
    correctAnswer: "Avec un seul paramètre T, x et y doivent avoir le même type ; ici 5 est un entier et 4.5 un flottant. Il faut struct Point<T, U> { x: T, y: U }.",
    explanation: "Un même paramètre générique désigne un seul type concret pour toute l'instance.",
    detailedCorrection:
        "En lisant x: 5, le compilateur fixe T à un type entier ; y: 4.5 devrait alors être aussi un entier, d'où l'erreur E0308 (expected integer, found floating-point number). Pour autoriser deux types différents, il faut deux paramètres : struct Point<T, U> { x: T, y: U }. Point { x: 5, y: 4.5 } devient alors un Point<i32, f64>, et le programme affiche « 5 4.5 ».",
  ),
  Exercise(
    id: 'ex-l-9-1-1-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-9',
    lessonId: 'l-9-1-1',
    title: "Une fonction, plusieurs types",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn premier<T: Copy>(liste: &[T]) -> T {
    liste[0]
}

fn main() {
    println!("{}", premier(&[7, 8, 9]));
    println!("{}", premier(&['x', 'y']));
    println!("{}", premier(&[1.5, 2.5]));
}''',
    correctAnswer: "7\nx\n1.5",
    explanation: "La même fonction générique s'applique à des entiers, des caractères et des flottants.",
    detailedCorrection:
        "premier renvoie le premier élément d'une slice, quel que soit le type T, du moment qu'il est Copy (pour pouvoir le copier hors de la slice). Le compilateur génère trois versions spécialisées (monomorphisation) : pour i32, char et f64. Les résultats sont 7, x et 1.5. Avec une slice vide, liste[0] paniquerait : une version robuste renverrait un Option<T>, par exemple avec liste.first().copied().",
  ),

  // l-9-1-2 — Trait bounds et where
  Exercise(
    id: 'ex-l-9-1-2-b',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-9',
    lessonId: 'l-9-1-2',
    title: "Un T qu'on ne sait pas afficher",
    prompt: "Le compilateur affiche error[E0277]: `T` doesn't implement `std::fmt::Display`. Pourquoi, et comment corriger ?",
    codeSnippet: r'''fn afficher_deux_fois<T>(valeur: T) {
    println!("{} {}", valeur, valeur);
}

fn main() {
    afficher_deux_fois(42);
}''',
    correctAnswer: "Rien ne garantit que n'importe quel T sait s'afficher avec {} : il faut une contrainte, fn afficher_deux_fois<T: std::fmt::Display>(valeur: T).",
    explanation: "Dans une fonction générique, on ne peut utiliser que les capacités promises par les trait bounds de T.",
    detailedCorrection:
        "Le compilateur vérifie la fonction générique une seule fois, pour tous les T possibles, pas seulement pour l'appel avec 42. Or {} exige le trait Display, que beaucoup de types n'implémentent pas. En ajoutant le bound T: Display (avec use std::fmt::Display; ou le chemin complet), on promet que T sait s'afficher, et la fonction compile. Le programme affiche « 42 42 ».",
  ),
  Exercise(
    id: 'ex-l-9-1-2-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-9',
    lessonId: 'l-9-1-2',
    title: "Écrire une clause where",
    prompt: "Complétez la clause where pour que la fonction compile.",
    codeSnippet: r'''use std::fmt::Debug;

fn comparer<T, U>(a: T, b: U)
where
    ___
{
    println!("{:?} / {:?}", a, b);
}''',
    correctAnswer: "T: Debug, U: Debug,",
    explanation: "Chaque paramètre affiché avec {:?} doit implémenter Debug ; where liste les contraintes après la signature.",
    detailedCorrection:
        "a et b sont affichés avec {:?}, qui exige Debug : il faut donc contraindre les deux paramètres. La clause where T: Debug, U: Debug est équivalente à fn comparer<T: Debug, U: Debug>(a: T, b: U), mais reste lisible quand les contraintes s'allongent. where ne change pas le sens des contraintes, seulement l'endroit où on les écrit.",
  ),

  // l-9-2-1 — Définir et implémenter un trait
  Exercise(
    id: 'ex-l-9-2-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-9',
    lessonId: 'l-9-2-1',
    title: "Méthode par défaut et redéfinition",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''trait Saluer {
    fn nom(&self) -> String;

    fn saluer(&self) -> String {
        format!("Bonjour, {} !", self.nom())
    }
}

struct Chat;
struct Robot;

impl Saluer for Chat {
    fn nom(&self) -> String {
        String::from("Minou")
    }
}

impl Saluer for Robot {
    fn nom(&self) -> String {
        String::from("R2")
    }

    fn saluer(&self) -> String {
        String::from("BIP BOUP")
    }
}

fn main() {
    println!("{}", Chat.saluer());
    println!("{}", Robot.saluer());
}''',
    correctAnswer: "Bonjour, Minou !\nBIP BOUP",
    explanation: "Chat utilise la méthode par défaut du trait ; Robot la redéfinit.",
    detailedCorrection:
        "Le trait Saluer fournit une implémentation par défaut de saluer, qui s'appuie sur nom(). Chat n'implémente que nom : il hérite donc de saluer par défaut, d'où « Bonjour, Minou ! ». Robot redéfinit saluer : sa propre version remplace celle du trait, d'où « BIP BOUP ». Chat et Robot sont des structs unitaires : leur nom suffit à créer une instance.",
  ),
  Exercise(
    id: 'ex-l-9-2-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-9',
    lessonId: 'l-9-2-1',
    title: "Le trait qu'on ne peut pas dériver",
    prompt: "Lequel de ces traits de la bibliothèque standard ne peut PAS être obtenu avec #[derive(...)] ?",
    choices: const ['Display', 'Debug', 'Clone', 'Default'],
    correctAnswer: 'Display',
    explanation: "Display décrit l'affichage destiné à l'utilisateur : il doit toujours être écrit à la main.",
    detailedCorrection:
        "Debug, Clone et Default (ainsi que PartialEq, Copy, Hash…) se dérivent automatiquement, car leur comportement se déduit mécaniquement des champs. Display, lui, décrit un affichage pensé pour un humain : le compilateur ne peut pas deviner le format voulu (« 20 °C » ? « Température : 20 » ?). Il faut donc écrire impl fmt::Display for MonType à la main. Des crates externes proposent des macros pour cela, mais pas la bibliothèque standard.",
  ),

  // l-9-2-2 — impl Trait, dyn Trait, From et Into
  Exercise(
    id: 'ex-l-9-2-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-9',
    lessonId: 'l-9-2-2',
    title: "Into offert par From",
    prompt: "On a écrit impl From<Celsius> for Fahrenheit, et c est un Celsius. Laquelle de ces lignes compile sans rien ajouter ?",
    choices: const [
      "let f: Fahrenheit = c.into();",
      "let f = c.into();",
      "let f = c.from();",
      "let f: Celsius = Fahrenheit::into(c);",
    ],
    correctAnswer: "let f: Fahrenheit = c.into();",
    explanation: "Implémenter From<Celsius> for Fahrenheit fournit automatiquement Into<Fahrenheit> pour Celsius ; le type cible doit être connu.",
    detailedCorrection:
        "La bibliothèque standard contient une implémentation générique : si B implémente From<A>, alors A implémente Into<B>. c.into() est donc disponible, mais il faut indiquer la cible (let f: Fahrenheit), sinon le compilateur ne sait pas vers quel type convertir (type annotations needed). from est une fonction associée qui s'appelle Fahrenheit::from(c), pas une méthode sur c. La dernière ligne annonce un Celsius alors que la conversion produit un Fahrenheit.",
  ),
  Exercise(
    id: 'ex-l-9-2-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-9',
    lessonId: 'l-9-2-2',
    title: "Une ferme de trait objects",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''trait Animal {
    fn cri(&self) -> String;
}

struct Chien;
struct Vache;

impl Animal for Chien {
    fn cri(&self) -> String {
        String::from("Ouaf")
    }
}

impl Animal for Vache {
    fn cri(&self) -> String {
        String::from("Meuh")
    }
}

fn main() {
    let ferme: Vec<Box<dyn Animal>> = vec![Box::new(Chien), Box::new(Vache), Box::new(Chien)];
    let cris: Vec<String> = ferme.iter().map(|a| a.cri()).collect();
    println!("{}", cris.join(" "));
}''',
    correctAnswer: "Ouaf Meuh Ouaf",
    explanation: "Chaque Box<dyn Animal> appelle la méthode cri de son type réel, choisie à l'exécution.",
    detailedCorrection:
        "Le Vec contient des types différents (Chien et Vache), ce qui n'est possible que derrière un pointeur vers un trait object : Box<dyn Animal>. À l'appel de a.cri(), Rust consulte la table de méthodes de chaque objet (dispatch dynamique) et appelle la bonne implémentation. Les cris sont collectés dans l'ordre du Vec, puis join(\" \") les assemble : « Ouaf Meuh Ouaf ».",
  ),

  // l-9-3-1 — Le bloc impl : méthodes et fonctions associées
  Exercise(
    id: 'ex-l-9-3-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-9',
    lessonId: 'l-9-3-1',
    title: "Une méthode qui consomme l'instance",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''struct Carre {
    cote: u32,
}

impl Carre {
    fn aire(self) -> u32 {
        self.cote * self.cote
    }
}

fn main() {
    let c = Carre { cote: 3 };
    println!("{}", c.aire());
    println!("{}", c.aire());
}''',
    correctAnswer: "aire prend self par valeur : le premier appel déplace c, qui n'existe plus au second (error[E0382]: use of moved value: `c`). Il faut fn aire(&self) -> u32.",
    explanation: "self sans & consomme l'instance ; une méthode qui ne fait que lire doit prendre &self.",
    detailedCorrection:
        "fn aire(self) prend la propriété de l'instance : après c.aire(), c est déplacé dans la méthode puis détruit à sa fin. Le second appel est refusé (E0382). Comme aire ne fait que lire les champs, elle doit emprunter : fn aire(&self). Les deux appels affichent alors 9. On réserve self par valeur aux méthodes qui transforment ou consomment volontairement l'objet (par exemple into_string).",
  ),
  Exercise(
    id: 'ex-l-9-3-1-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-9',
    lessonId: 'l-9-3-1',
    title: "Le type courant dans un impl",
    prompt: "Complétez le type de retour de new avec le mot-clé qui désigne le type courant, pour que la signature reste correcte même si la struct est renommée.",
    codeSnippet: r'''struct Compteur {
    valeur: u32,
}

impl Compteur {
    fn new() -> ___ {
        Self { valeur: 0 }
    }
}''',
    correctAnswer: "Self : fn new() -> Self",
    explanation: "Self (avec majuscule) désigne le type du bloc impl, ici Compteur.",
    detailedCorrection:
        "Dans un bloc impl, Self est un alias du type courant : fn new() -> Self équivaut à fn new() -> Compteur. L'avantage est que la signature n'a pas à changer si l'on renomme la struct. Attention à la casse : self (minuscule) désigne l'instance dans une méthode, et new n'en a pas, puisque c'est une fonction associée appelée avec Compteur::new().",
  ),

  // l-9-3-2 — Display, Debug et Default en détail
  Exercise(
    id: 'ex-l-9-3-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-9',
    lessonId: 'l-9-3-2',
    title: "Ce que donne Default dérivé",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''#[derive(Debug, Default)]
struct Profil {
    nom: String,
    niveau: u32,
    actif: bool,
}

fn main() {
    let p = Profil::default();
    println!("{:?}", p);
}''',
    correctAnswer: "Profil { nom: \"\", niveau: 0, actif: false }",
    explanation: "Default dérivé donne à chaque champ sa valeur « zéro » : chaîne vide, 0, false.",
    detailedCorrection:
        "#[derive(Default)] appelle Default::default() sur chaque champ : String::default() est une chaîne vide, u32::default() vaut 0 et bool::default() vaut false. Debug affiche la chaîne entre guillemets, d'où nom: \"\". Si l'on voulait d'autres valeurs initiales (un niveau 1, actif à true), il faudrait écrire impl Default for Profil à la main.",
  ),
  Exercise(
    id: 'ex-l-9-3-2-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-9',
    lessonId: 'l-9-3-2',
    title: "Une valeur par défaut métier",
    prompt: "Complétez default() pour que la consigne par défaut d'un Thermostat soit 20.0 °C.",
    codeSnippet: r'''struct Thermostat {
    consigne: f64,
}

impl Default for Thermostat {
    fn default() -> Self {
        ___
    }
}''',
    correctAnswer: "Thermostat { consigne: 20.0 } (ou Self { consigne: 20.0 })",
    explanation: "Un impl Default manuel permet de choisir une valeur par défaut qui a un sens métier.",
    detailedCorrection:
        "#[derive(Default)] donnerait consigne: 0.0, ce qui n'a pas de sens pour un thermostat. En implémentant Default à la main, default() renvoie l'instance de notre choix : Self { consigne: 20.0 }. On peut alors écrire Thermostat::default(), ou compléter une autre struct avec ..Default::default().",
  ),
];
