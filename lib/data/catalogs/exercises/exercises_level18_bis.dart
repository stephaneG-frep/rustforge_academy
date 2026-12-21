import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 18 (2 par leçon).
final exercisesLevel18Bis = <Exercise>[
  // l-18-1-1 — unsafe et pointeurs bruts
  Exercise(
    id: 'ex-l-18-1-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-18',
    lessonId: 'l-18-1-1',
    title: "Écrire à travers un pointeur brut",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let mut x = 5;
    let p = &mut x as *mut i32;
    unsafe {
        *p += 10;
    }
    println!("{}", x);
}''',
    correctAnswer: "15",
    explanation: "p pointe vers x : écrire dans *p modifie x.",
    detailedCorrection:
        "La conversion &mut x as *mut i32 crée un pointeur brut vers x ; cette création est sûre et ne demande pas unsafe. Le déréférencement, lui, l'exige : le compilateur ne peut plus garantir que le pointeur est valide. Ici, x est toujours vivant et aucun autre emprunt n'est actif pendant l'écriture : l'opération est correcte, et x vaut 15.",
  ),
  Exercise(
    id: 'ex-l-18-1-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-18',
    lessonId: 'l-18-1-1',
    title: "Créer un pointeur brut",
    prompt: "Vrai ou faux ? La ligne let p = &x as *const i32; doit obligatoirement se trouver dans un bloc unsafe.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Créer un pointeur brut est sûr ; seul son déréférencement (*p) demande unsafe.",
    detailedCorrection:
        "C'est faux. Un pointeur brut n'est qu'une adresse : la fabriquer ne peut rien casser. Le danger apparaît quand on lit ou écrit à cette adresse, car elle peut être nulle, mal alignée ou ne plus désigner une donnée valide. C'est pourquoi seul *p exige un bloc unsafe. Gardez ces blocs aussi courts que possible, autour des seules opérations qui en ont besoin.",
  ),

  // l-18-1-2 — FFI
  Exercise(
    id: 'ex-l-18-1-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-18',
    lessonId: 'l-18-1-2',
    title: "Le rôle de #[no_mangle]",
    prompt: "Pourquoi écrit-on #[no_mangle] sur une fonction pub extern \"C\" fn additionner(...) destinée à être appelée depuis C ?",
    choices: const [
      "Pour que le symbole exporté s'appelle exactement additionner, et que l'éditeur de liens C le trouve",
      "Pour désactiver les vérifications d'emprunt dans la fonction",
      "Pour que la fonction utilise la convention d'appel du C",
      "Pour rendre la fonction publique dans le crate",
    ],
    correctAnswer: "Pour que le symbole exporté s'appelle exactement additionner, et que l'éditeur de liens C le trouve",
    explanation: "Sans #[no_mangle], rustc transforme le nom en un symbole unique et illisible depuis C.",
    detailedCorrection:
        "Le name mangling encode dans le symbole le chemin du module, un hachage, etc., ce qui permet à Rust d'avoir plusieurs fonctions de même nom dans des modules différents. Le code C, lui, cherche le nom brut additionner. #[no_mangle] désactive cette transformation. La convention d'appel, c'est extern \"C\" qui la fixe. Le vérificateur d'emprunts, lui, reste actif dans tous les cas.",
  ),
  Exercise(
    id: 'ex-l-18-1-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-18',
    lessonId: 'l-18-1-2',
    title: "Passer une String à du C",
    prompt: "Vrai ou faux ? On peut passer directement le pointeur d'une String Rust (s.as_ptr()) à une fonction C qui attend une chaîne terminée par un octet nul (const char*).",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Une String Rust n'est pas terminée par un octet nul : il faut passer par CString.",
    detailedCorrection:
        "C'est faux. Une String connaît sa longueur et ne termine pas ses octets par \\0 : la fonction C lirait au-delà de la fin, jusqu'à trouver un zéro par hasard. CString::new(s) ajoute l'octet nul final, et refuse une chaîne qui contient déjà un \\0 au milieu. On passe alors c.as_ptr(), en gardant c vivant pendant tout l'appel. Dans l'autre sens, CStr permet de lire une chaîne fournie par C.",
  ),

  // l-18-2-1 — macro_rules!
  Exercise(
    id: 'ex-l-18-2-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-18',
    lessonId: 'l-18-2-1',
    title: "Une macro avec répétition",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''macro_rules! somme {
    ($($x:expr),+) => {
        0 $(+ $x)+
    };
}

fn main() {
    println!("{}", somme!(1, 2, 3 * 4));
    println!("{}", somme!(7));
}''',
    correctAnswer: "15\n7",
    explanation: "La répétition génère 0 + 1 + 2 + 3 * 4, puis 0 + 7.",
    detailedCorrection:
        "\$(\$x:expr),+ capture une ou plusieurs expressions séparées par des virgules. Dans l'expansion, \$(+ \$x)+ répète « + expression » pour chacune. somme!(1, 2, 3 * 4) devient donc 0 + 1 + 2 + 3 * 4. Comme \$x est capturée en tant qu'expression complète, 3 * 4 reste groupée et vaut 12 : le total fait 15. somme!(7) devient 0 + 7.",
  ),
  Exercise(
    id: 'ex-l-18-2-1-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-18',
    lessonId: 'l-18-2-1',
    title: "Une macro introuvable",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''fn main() {
    saluer!("Ada");
}

macro_rules! saluer {
    ($nom:expr) => {
        println!("Bonjour, {} !", $nom)
    };
}''',
    correctAnswer: "Une macro macro_rules! n'est utilisable qu'après sa définition dans le fichier (error: cannot find macro `saluer` in this scope). Il faut placer la définition au-dessus de main.",
    explanation: "Contrairement aux fonctions, les macros déclaratives suivent l'ordre textuel du code.",
    detailedCorrection:
        "Une fonction peut être appelée avant sa définition, car le compilateur connaît tous les éléments du module. Une macro_rules!, elle, n'existe qu'à partir de la ligne où elle est définie. En déplaçant le bloc macro_rules! avant fn main, le programme affiche « Bonjour, Ada ! ». Pour exporter une macro hors de son crate, on ajoute #[macro_export].",
  ),

  // l-18-2-2 — Macros procédurales et attributs
  Exercise(
    id: 'ex-l-18-2-2-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-18',
    lessonId: 'l-18-2-2',
    title: "assert_eq! sur une struct",
    prompt: "Ce test ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''struct Point {
    x: i32,
    y: i32,
}

#[test]
fn origine() {
    let p = Point { x: 0, y: 0 };
    assert_eq!(p, Point { x: 0, y: 0 });
}''',
    correctAnswer: "Point n'implémente ni PartialEq (pour comparer) ni Debug (pour afficher l'échec). Il faut ajouter #[derive(Debug, PartialEq)] au-dessus de struct Point.",
    explanation: "assert_eq! compare avec == et affiche les valeurs avec {:?} : les deux traits sont nécessaires.",
    detailedCorrection:
        "Le compilateur signale d'abord binary operation `==` cannot be applied to type `Point` (E0369), puis l'absence de Debug. #[derive(Debug, PartialEq)] est une macro procédurale de type derive : elle génère les implémentations à partir des champs, ici une comparaison champ par champ et un affichage Point { x: 0, y: 0 }. Tous les champs doivent eux-mêmes implémenter ces traits, ce qui est le cas de i32.",
  ),
  Exercise(
    id: 'ex-l-18-2-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-18',
    lessonId: 'l-18-2-2',
    title: "#! en tête de fichier",
    prompt: "Vrai ou faux ? Placé en première ligne de src/lib.rs, #![allow(dead_code)] s'applique à tout le crate, et non seulement à l'élément qui suit.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "#![...] est un attribut interne : il s'applique à l'élément qui le contient, ici le crate entier.",
    detailedCorrection:
        "C'est vrai. #[...] (attribut externe) porte sur l'élément qui suit : une fonction, une struct, un module. #![...] (attribut interne) porte sur l'élément englobant : en tête de lib.rs ou main.rs, c'est le crate. On l'utilise ainsi pour #![deny(missing_docs)] ou #![forbid(unsafe_code)]. Écrire #[allow(dead_code)] au même endroit ne viserait que le premier élément du fichier.",
  ),

  // l-18-3-1 — Fonctions unsafe
  Exercise(
    id: 'ex-l-18-3-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-18',
    lessonId: 'l-18-3-1',
    title: "Appeler une unsafe fn",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''/// # Safety
/// `i` doit être strictement inférieur à `v.len()`.
unsafe fn lire_sans_verif(v: &[i32], i: usize) -> i32 {
    unsafe { *v.get_unchecked(i) }
}

fn main() {
    let v = vec![10, 20, 30];
    let x = lire_sans_verif(&v, 1);
    println!("{}", x);
}''',
    correctAnswer: "Appeler une unsafe fn exige un bloc unsafe (error[E0133]: call to unsafe function is unsafe and requires unsafe block). Il faut écrire let x = unsafe { lire_sans_verif(&v, 1) };.",
    explanation: "Le bloc unsafe à l'appel signifie : « j'ai vérifié que le contrat de la section # Safety est respecté ».",
    detailedCorrection:
        "unsafe fn annonce que la fonction a des préconditions que le compilateur ne peut pas vérifier : ici, un indice valide. L'appelant doit donc les garantir, et le signaler par un bloc unsafe. 1 < 3 : le contrat est respecté, et le programme affiche 20. Un commentaire // SAFETY: à côté du bloc explique en général pourquoi l'appel est correct.",
  ),
  Exercise(
    id: 'ex-l-18-3-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-18',
    lessonId: 'l-18-3-1',
    title: "Le contenu d'une section # Safety",
    prompt: "Que doit contenir la section # Safety de la documentation d'une unsafe fn ?",
    choices: const [
      "Les conditions précises que l'appelant doit garantir pour que l'appel soit correct",
      "La liste des blocs unsafe présents dans le corps de la fonction",
      "Une justification de la rapidité de la fonction",
      "Le nom de l'auteur responsable du code unsafe",
    ],
    correctAnswer: "Les conditions précises que l'appelant doit garantir pour que l'appel soit correct",
    explanation: "C'est le contrat de la fonction : sans lui, l'appelant ne peut pas savoir comment l'utiliser sans danger.",
    detailedCorrection:
        "Par exemple : « ptr doit être non nul, aligné et pointer vers un T initialisé », ou « i doit être inférieur à len ». L'appelant vérifie ces conditions avant d'écrire son bloc unsafe. Clippy signale d'ailleurs, avec le lint missing_safety_doc, une unsafe fn publique sans section # Safety.",
  ),

  // l-18-3-2 — Traits avancés
  Exercise(
    id: 'ex-l-18-3-2-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-18',
    lessonId: 'l-18-3-2',
    title: "Surcharger l'opérateur +",
    prompt: "Complétez la ligne manquante pour que Point { x: 1, y: 2 } + Point { x: 3, y: 4 } donne un Point.",
    codeSnippet: r'''use std::ops::Add;

#[derive(Debug, Clone, Copy)]
struct Point {
    x: i32,
    y: i32,
}

impl Add for Point {
    ___
    fn add(self, autre: Point) -> Point {
        Point { x: self.x + autre.x, y: self.y + autre.y }
    }
}''',
    correctAnswer: "type Output = Point;",
    explanation: "Le trait Add exige le type associé Output, qui indique le type du résultat de +.",
    detailedCorrection:
        "Add déclare type Output; et fn add(self, rhs: Rhs) -> Self::Output. Sans type Output = Point;, le compilateur signale un élément manquant (E0046). Une fois complété, Point { x: 1, y: 2 } + Point { x: 3, y: 4 } vaut Point { x: 4, y: 6 }. On aurait aussi pu écrire -> Self::Output dans la signature de add.",
  ),
  Exercise(
    id: 'ex-l-18-3-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-18',
    lessonId: 'l-18-3-2',
    title: "Deux méthodes voler",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''trait Pilote {
    fn voler(&self);
}

struct Humain;

impl Pilote for Humain {
    fn voler(&self) {
        println!("Ici le commandant");
    }
}

impl Humain {
    fn voler(&self) {
        println!("*agite les bras*");
    }
}

fn main() {
    let h = Humain;
    h.voler();
    Pilote::voler(&h);
}''',
    correctAnswer: "*agite les bras*\nIci le commandant",
    explanation: "h.voler() choisit la méthode propre au type ; Pilote::voler(&h) appelle explicitement celle du trait.",
    detailedCorrection:
        "Quand un type a une méthode inhérente et une méthode de trait de même nom, la notation h.voler() appelle la méthode inhérente, définie dans impl Humain. Pour atteindre celle du trait, on nomme le trait : Pilote::voler(&h). Si deux traits définissaient voler et qu'il n'y avait pas de méthode inhérente, h.voler() serait ambigu (E0034), et cette syntaxe serait obligatoire.",
  ),

  // l-18-3-3 — newtype, alias, DST
  Exercise(
    id: 'ex-l-18-3-3-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-18',
    lessonId: 'l-18-3-3',
    title: "Un alias ne protège rien",
    prompt: "Ce programme compile-t-il ? Si oui, quelle est sa sortie exacte ?",
    codeSnippet: r'''type Kilometres = f64;
type Miles = f64;

fn main() {
    let trajet: Kilometres = 5.0;
    let retour: Miles = 2.5;
    println!("{}", trajet + retour);
}''',
    correctAnswer: "7.5",
    explanation: "Kilometres et Miles sont deux noms de f64 : le compilateur les additionne sans broncher.",
    detailedCorrection:
        "Un alias créé avec type ne définit pas un nouveau type, seulement un autre nom. Kilometres, Miles et f64 sont strictement interchangeables : le programme compile et affiche 7.5, même si additionner des kilomètres et des miles n'a aucun sens. Pour que le compilateur refuse ce mélange, il faut des newtypes : struct Kilometres(f64); et struct Miles(f64);.",
  ),
  Exercise(
    id: 'ex-l-18-3-3-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-18',
    lessonId: 'l-18-3-3',
    title: "Additionner deux newtypes",
    prompt: "Ce code ne compile pas. Trouvez l'erreur et proposez une correction.",
    codeSnippet: r'''struct Kilometres(f64);

fn main() {
    let a = Kilometres(5.0);
    let b = Kilometres(2.0);
    let total = a + b;
    println!("{}", total.0);
}''',
    correctAnswer: "Un newtype n'hérite d'aucune opération de f64 (error[E0369]: cannot add `Kilometres` to `Kilometres`). Il faut implémenter std::ops::Add pour Kilometres, ou additionner les valeurs internes : Kilometres(a.0 + b.0).",
    explanation: "Le newtype crée un type vraiment distinct : il faut lui donner explicitement les opérations voulues.",
    detailedCorrection:
        "C'est le revers de la sécurité apportée par le newtype : Kilometres ne sait rien faire tant qu'on ne l'a pas défini. impl Add for Kilometres { type Output = Kilometres; fn add(self, o: Kilometres) -> Kilometres { Kilometres(self.0 + o.0) } } rend a + b possible, tout en interdisant toujours d'additionner des Kilometres et des Miles. Le programme affiche alors 7.",
  ),
];
