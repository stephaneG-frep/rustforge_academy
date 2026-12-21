import '../../../domain/models/rust_error_entry.dart';

/// Erreurs de types, de traits, de noms et de modules.
final errorsTypes = <RustErrorEntry>[
  RustErrorEntry(
    id: 'err-mismatched-types',
    code: 'E0308',
    title: 'Types incompatibles',
    category: 'Types et traits',
    originalMessage: 'error[E0308]: mismatched types',
    pedagogicalTranslation:
        "Vous fournissez une valeur d'un type différent de celui attendu à cet endroit. Le compilateur précise les deux : « expected i32, found &str ».",
    cause:
        "Rust ne fait aucune conversion implicite : un i32 et un &str, ou une valeur T et un Option<T>, sont des types différents. Les causes fréquentes : un texte passé à la place d'un nombre, une valeur nue renvoyée au lieu de Some(valeur) ou Ok(valeur), un point-virgule en trop à la fin d'une fonction (qui renvoie alors ()).",
    wrongExample: r'''fn double(n: i32) -> i32 {
    n * 2
}

fn chercher() -> Option<i32> {
    42 // erreur : attendu Option<i32>, trouvé un entier
}

fn main() {
    let r = double("5"); // erreur : attendu i32, trouvé &str
}''',
    fix:
        "Convertissez explicitement (parse, as, into), enveloppez la valeur (Some, Ok), ou retirez le point-virgule final si la fonction doit renvoyer la dernière expression.",
    correctExample: r'''fn chercher() -> Option<i32> {
    Some(42)
}

fn main() {
    let n: i32 = "5".parse().expect("nombre attendu");
    let r = double(n);
}''',
    visualExplanation: 'attendu : i32          fourni : "5" (&str)\n'
        'attendu : Option<i32>  fourni : 42\n'
        '          ↑ aucune conversion implicite : il faut parse, Some(…)',
  ),
  RustErrorEntry(
    id: 'err-trait-non-implemente',
    code: 'E0277',
    title: 'Trait non implémenté',
    category: 'Types et traits',
    originalMessage: 'error[E0277]: `Point` doesn\'t implement `std::fmt::Display`',
    pedagogicalTranslation:
        "Vous utilisez Point d'une façon qui demande un trait qu'il n'implémente pas : ici, l'afficher avec {}, qui demande Display.",
    cause:
        "Beaucoup d'opérations reposent sur des traits : {} demande Display, {:?} demande Debug, sort demande Ord, une clé de HashMap demande Eq et Hash. Le même code E0277 apparaît sous la forme « the trait bound `T: Trait` is not satisfied » quand une fonction générique exige un trait.",
    wrongExample: r'''struct Point {
    x: i32,
    y: i32,
}

fn main() {
    let p = Point { x: 1, y: 2 };
    println!("{}", p); // erreur : Point n'implémente pas Display
}''',
    fix:
        "Implémentez le trait demandé, ou dérivez-le quand c'est possible : #[derive(Debug)] puis {:?} pour un affichage de débogage.",
    correctExample: r'''use std::fmt;

struct Point {
    x: i32,
    y: i32,
}

impl fmt::Display for Point {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "({}, {})", self.x, self.y)
    }
}

fn main() {
    let p = Point { x: 1, y: 2 };
    println!("{}", p); // (1, 2)
}''',
    visualExplanation: '{}    demande  Display\n'
        '{:?}  demande  Debug\n'
        'sort  demande  Ord\n'
        'Point n\'implémente rien de tout cela  ← à ajouter',
  ),
  RustErrorEntry(
    id: 'err-methode-introuvable',
    code: 'E0599',
    title: 'Méthode introuvable',
    category: 'Types et traits',
    originalMessage: 'error[E0599]: no method named `lines` found for struct `BufReader` in the current scope',
    pedagogicalTranslation:
        "La méthode lines n'est pas trouvée sur ce type. Souvent, elle existe, mais elle vient d'un trait qui n'est pas importé.",
    cause:
        "Les méthodes d'un trait ne sont utilisables que si le trait est importé avec use. lines vient du trait BufRead, write_all de Write, read_to_string de Read. Le message help: indique alors le trait à importer. Sinon, la méthode n'existe vraiment pas sur ce type : vérifiez son nom, ou le type réel de la valeur (un Result à la place de sa valeur, par exemple).",
    wrongExample: r'''use std::fs::File;
use std::io::BufReader;

let lecteur = BufReader::new(File::open("a.txt")?);
for ligne in lecteur.lines() { // erreur : BufRead n'est pas importé
    println!("{}", ligne?);
}''',
    fix: "Importez le trait qui fournit la méthode : use std::io::BufRead;.",
    correctExample: r'''use std::fs::File;
use std::io::{BufRead, BufReader};

let lecteur = BufReader::new(File::open("a.txt")?);
for ligne in lecteur.lines() {
    println!("{}", ligne?);
}''',
    visualExplanation: 'BufReader ──implémente──► BufRead ──fournit──► lines()\n'
        '                                ↑ trait absent des use : méthode invisible',
  ),
  RustErrorEntry(
    id: 'err-operateur-non-defini',
    code: 'E0369',
    title: 'Opérateur non défini pour ce type',
    category: 'Types et traits',
    originalMessage: 'error[E0369]: binary operation `==` cannot be applied to type `Couleur`',
    pedagogicalTranslation:
        "Vous comparez deux valeurs de type Couleur avec ==, mais rien ne dit à Rust comment les comparer.",
    cause:
        "Chaque opérateur correspond à un trait : == à PartialEq, < à PartialOrd, + à Add, * à Mul. Vos propres types ne les implémentent pas automatiquement.",
    wrongExample: r'''enum Couleur {
    Rouge,
    Vert,
}

fn est_rouge(c: Couleur) -> bool {
    c == Couleur::Rouge // erreur : PartialEq n'est pas implémenté
}''',
    fix:
        "Dérivez le trait correspondant (#[derive(PartialEq)]), ou implémentez-le. Pour tester une variante, matches!(c, Couleur::Rouge) fonctionne aussi sans PartialEq.",
    correctExample: r'''#[derive(PartialEq)]
enum Couleur {
    Rouge,
    Vert,
}

fn est_rouge(c: Couleur) -> bool {
    c == Couleur::Rouge
}''',
    visualExplanation: '==  →  PartialEq      <  →  PartialOrd\n'
        '+   →  Add            *  →  Mul\n'
        'Couleur : aucun de ces traits  ← #[derive(PartialEq)]',
  ),
  RustErrorEntry(
    id: 'err-annotation-type',
    code: 'E0282',
    title: 'Le compilateur ne peut pas deviner le type',
    category: 'Types et traits',
    originalMessage: 'error[E0282]: type annotations needed for `Vec<_>`',
    pedagogicalTranslation:
        "Le compilateur ne peut pas déterminer un type à partir du code : ici, le type des éléments du Vec, qui reste vide.",
    cause:
        "L'inférence de type déduit les types de l'utilisation qui en est faite. Un Vec jamais rempli, un parse() ou un collect() dont le résultat n'est pas utilisé de façon précise ne donnent aucun indice. parse et collect produisent des messages proches (« type annotations needed », E0283 ou E0284).",
    wrongExample: r'''let v = Vec::new(); // erreur : Vec de quoi ?
println!("{}", v.len());

let n = "42".parse().unwrap(); // même problème : parse vers quel type ?''',
    fix:
        "Annotez la variable (let v: Vec<i32>), ou utilisez la syntaxe turbofish sur l'appel : \"42\".parse::<i32>(), collect::<Vec<_>>().",
    correctExample: r'''let v: Vec<i32> = Vec::new();
println!("{}", v.len());

let n = "42".parse::<i32>().unwrap();''',
    visualExplanation: 'Vec::new()  →  Vec<?>   aucun élément, aucun indice\n'
        'let v: Vec<i32>  →  le ? est résolu',
  ),
  RustErrorEntry(
    id: 'err-nombre-arguments',
    code: 'E0061',
    title: 'Mauvais nombre d\'arguments',
    category: 'Types et traits',
    originalMessage: 'error[E0061]: this function takes 2 arguments but 1 argument was supplied',
    pedagogicalTranslation:
        "Vous appelez une fonction avec un nombre d'arguments différent de celui de sa définition.",
    cause:
        "Rust n'a ni paramètres optionnels, ni valeurs par défaut, ni surcharge : chaque appel doit fournir exactement les arguments déclarés. Le message indique l'argument manquant ou en trop.",
    wrongExample: r'''fn aire(largeur: u32, hauteur: u32) -> u32 {
    largeur * hauteur
}

fn main() {
    let a = aire(5); // erreur : il manque hauteur
}''',
    fix:
        "Fournissez tous les arguments. Pour des paramètres facultatifs, utilisez Option, ou une struct avec Default, ou un patron builder.",
    correctExample: r'''fn aire(largeur: u32, hauteur: u32) -> u32 {
    largeur * hauteur
}

fn main() {
    let a = aire(5, 3); // 15
}''',
    visualExplanation: 'définition : aire(largeur, hauteur)\n'
        'appel      : aire(5,      ???   )  ← argument manquant',
  ),
  RustErrorEntry(
    id: 'err-valeur-introuvable',
    code: 'E0425',
    title: 'Nom introuvable',
    category: 'Noms et modules',
    originalMessage: 'error[E0425]: cannot find value `compteure` in this scope',
    pedagogicalTranslation:
        "Aucune variable ni fonction ne porte ce nom à cet endroit du code. C'est souvent une faute de frappe, ou une variable déclarée dans un autre bloc.",
    cause:
        "Une variable n'existe que dans le bloc où elle est déclarée, et seulement après sa déclaration. Le compilateur propose souvent un nom proche (help: a local variable with a similar name exists).",
    wrongExample: r'''let compteur = 3;
println!("{}", compteure); // faute de frappe

if compteur > 0 {
    let message = "positif";
}
println!("{message}"); // message n'existe que dans le bloc du if''',
    fix:
        "Corrigez le nom, ou déclarez la variable dans un bloc qui englobe toutes ses utilisations.",
    correctExample: r'''let compteur = 3;
println!("{}", compteur);

let message = if compteur > 0 { "positif" } else { "nul" };
println!("{message}");''',
    visualExplanation: '{ let message … }   ← message vit ici\n'
        'println!(message)    ← ici, message n\'existe plus',
  ),
  RustErrorEntry(
    id: 'err-type-non-declare',
    code: 'E0433',
    title: 'Type ou module non importé',
    category: 'Noms et modules',
    originalMessage: 'error[E0433]: failed to resolve: use of undeclared type `HashMap`',
    pedagogicalTranslation:
        "Vous utilisez HashMap sans l'avoir importé : seuls quelques types, comme Vec, String ou Option, sont disponibles sans use.",
    cause:
        "Le prélude de Rust n'importe automatiquement que les éléments les plus courants. HashMap, HashSet, File ou Rc doivent être importés avec use. Pour une crate externe, elle doit aussi être déclarée dans Cargo.toml, sinon on obtient « unresolved import » (E0432).",
    wrongExample: r'''fn main() {
    let mut stock = HashMap::new(); // erreur : HashMap n'est pas importé
    stock.insert("pommes", 3);
}''',
    fix: "Ajoutez l'import en tête du fichier : use std::collections::HashMap;.",
    correctExample: r'''use std::collections::HashMap;

fn main() {
    let mut stock = HashMap::new();
    stock.insert("pommes", 3);
}''',
    visualExplanation: 'prélude (automatique) : Vec, String, Option, Result, Box…\n'
        'à importer            : HashMap, HashSet, File, Rc, Arc…',
  ),
  RustErrorEntry(
    id: 'err-fonction-privee',
    code: 'E0603',
    title: 'Élément privé d\'un module',
    category: 'Noms et modules',
    originalMessage: 'error[E0603]: function `taux` is private',
    pedagogicalTranslation:
        "La fonction existe, mais elle est privée à son module : on ne peut pas l'appeler depuis l'extérieur.",
    cause:
        "Tout est privé par défaut en Rust : fonctions, structs, champs, modules. Seul ce qui est marqué pub est visible depuis les autres modules. Un champ de struct non pub produit un message voisin (E0616, « field is private »).",
    wrongExample: r'''mod banque {
    fn taux() -> f64 {
        0.03
    }
}

fn main() {
    println!("{}", banque::taux()); // erreur : taux est privée
}''',
    fix:
        "Rendez l'élément public avec pub, ou pub(crate) pour le limiter à votre crate, si l'appeler de l'extérieur a du sens.",
    correctExample: r'''mod banque {
    pub fn taux() -> f64 {
        0.03
    }
}

fn main() {
    println!("{}", banque::taux());
}''',
    visualExplanation: 'mod banque {  fn taux   ← visible seulement dans banque }\n'
        'mod banque {  pub fn taux  ← visible depuis l\'extérieur }',
  ),
];
