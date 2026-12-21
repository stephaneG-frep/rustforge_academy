import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 6 (2 par leçon).
final exercisesLevel06Bis = <Exercise>[
  // l-6-1-1 — Les structures et les tuple structs
  Exercise(
    id: 'ex-l-6-1-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-6',
    lessonId: 'l-6-1-1',
    title: "Une instance incomplète",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''struct Utilisateur {
    nom: String,
    age: u32,
    actif: bool,
}

fn main() {
    let u = Utilisateur {
        nom: String::from("Ada"),
        age: 36,
    };
    println!("{}", u.nom);
}''',
    correctAnswer: "Le champ actif n'est pas renseigné : à la création d'une struct, tous les champs doivent recevoir une valeur (error[E0063]: missing field `actif`).",
    explanation: "Rust n'a pas de valeur par défaut implicite : chaque champ doit être initialisé.",
    detailedCorrection:
        "Contrairement à d'autres langages où un champ oublié prend une valeur nulle, Rust exige que toute instance soit complète dès sa création : le compilateur signale E0063 (missing field `actif`). Il faut écrire actif: true (ou false). Pour éviter de répéter des valeurs courantes, on peut écrire un constructeur dans un bloc impl, ou dériver Default et utiliser la syntaxe ..Default::default().",
  ),
  Exercise(
    id: 'ex-l-6-1-1-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-6',
    lessonId: 'l-6-1-1',
    title: "Accéder aux champs d'une tuple struct",
    prompt: "Que va afficher ce programme ?",
    codeSnippet: r'''struct Couleur(u8, u8, u8);
struct Point(i32, i32);

fn main() {
    let rouge = Couleur(255, 0, 0);
    let p = Point(3, -1);
    println!("{} {} {}", rouge.0, rouge.2, p.0 + p.1);
}''',
    correctAnswer: "255 0 2",
    explanation: "Les champs d'une tuple struct s'atteignent par position : .0, .1, .2…",
    detailedCorrection:
        "rouge.0 vaut 255 et rouge.2 (le troisième champ) vaut 0. p.0 + p.1 vaut 3 + (-1) = 2. Le programme affiche « 255 0 2 ». Bien que Couleur et Point aient la même forme qu'un tuple, ce sont des types distincts : une fonction qui attend un Point refusera une Couleur, ce qui évite de les confondre.",
  ),

  // l-6-1-2 — Méthodes, impl et fonctions associées
  Exercise(
    id: 'ex-l-6-1-2-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-6',
    lessonId: 'l-6-1-2',
    title: "Une méthode qui modifie l'instance",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''struct Compteur {
    valeur: u32,
}

impl Compteur {
    fn incrementer(&self) {
        self.valeur += 1;
    }
}

fn main() {
    let mut c = Compteur { valeur: 0 };
    c.incrementer();
    println!("{}", c.valeur);
}''',
    correctAnswer: "La méthode modifie un champ mais reçoit &self (lecture seule) : il faut fn incrementer(&mut self).",
    explanation: "&self permet seulement de lire l'instance ; pour la modifier, la méthode doit recevoir &mut self.",
    detailedCorrection:
        "self.valeur += 1 modifie l'instance, ce qui est impossible à travers une référence immuable : le compilateur signale E0594 (cannot assign to `self.valeur`, which is behind a `&` reference). Avec fn incrementer(&mut self), l'appel c.incrementer() emprunte c de façon mutable, ce qui est possible car c est déclaré let mut. Le programme affiche alors 1.",
  ),
  Exercise(
    id: 'ex-l-6-1-2-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-6',
    lessonId: 'l-6-1-2',
    title: "Appeler un constructeur",
    prompt: "Complétez le trou pour créer un carré de côté 4 avec la fonction associée carre. Le programme doit afficher 16.",
    codeSnippet: r'''struct Rectangle {
    largeur: u32,
    hauteur: u32,
}

impl Rectangle {
    fn carre(cote: u32) -> Self {
        Rectangle { largeur: cote, hauteur: cote }
    }

    fn aire(&self) -> u32 {
        self.largeur * self.hauteur
    }
}

fn main() {
    let r = ___;
    println!("{}", r.aire());
}''',
    correctAnswer: "let r = Rectangle::carre(4);",
    explanation: "carre n'a pas de paramètre self : c'est une fonction associée, appelée avec Type::fonction().",
    detailedCorrection:
        "Une fonction associée n'agit pas sur une instance existante (elle n'a pas de self) : on l'appelle avec le nom du type et ::, ici Rectangle::carre(4). aire, au contraire, a un &self : c'est une méthode, appelée avec un point sur une instance (r.aire()). Écrire r.carre(4) serait impossible, puisqu'il n'existe pas encore de rectangle r à ce moment-là.",
  ),

  // l-6-2-1 — Les énumérations et Option<T>
  Exercise(
    id: 'ex-l-6-2-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-6',
    lessonId: 'l-6-2-1',
    title: "Construire une variante",
    prompt: "Avec enum Message { Quitter, Deplacer { x: i32, y: i32 }, Ecrire(String) }, quelle expression est valide ?",
    choices: const [
      "Message::Deplacer { x: 1, y: 2 }",
      "Message::Deplacer(1, 2)",
      "Message::Ecrire { \"salut\" }",
      "Message::Quitter()",
    ],
    correctAnswer: "Message::Deplacer { x: 1, y: 2 }",
    explanation: "Chaque variante se construit selon sa forme : champs nommés, tuple, ou rien du tout.",
    detailedCorrection:
        "Deplacer est déclarée avec des champs nommés : on la construit avec des accolades et les noms des champs, Message::Deplacer { x: 1, y: 2 }. Message::Deplacer(1, 2) serait la syntaxe d'une variante tuple, ce qu'elle n'est pas. Ecrire est une variante tuple qui se construit avec des parenthèses : Message::Ecrire(String::from(\"salut\")). Quitter ne porte aucune donnée et s'écrit simplement Message::Quitter, sans parenthèses.",
  ),
  Exercise(
    id: 'ex-l-6-2-1-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-6',
    lessonId: 'l-6-2-1',
    title: "Additionner une Option",
    prompt: "Le compilateur affiche error[E0277]: cannot add `Option<i32>` to `{integer}`. Que signifie cette erreur et comment la corriger ?",
    codeSnippet: r'''fn main() {
    let bonus: Option<i32> = Some(5);
    let total = 10 + bonus;
    println!("{}", total);
}''',
    correctAnswer: "Un Option<i32> n'est pas un i32 : il peut valoir None. Il faut d'abord en extraire la valeur, par exemple 10 + bonus.unwrap_or(0).",
    explanation: "Rust oblige à traiter le cas None avant d'utiliser la valeur contenue dans une Option.",
    detailedCorrection:
        "bonus peut contenir un nombre (Some(5)) ou rien (None) : l'addition n'a pas de sens tant qu'on n'a pas décidé quoi faire dans le cas None. C'est exactement ce qui protège Rust des erreurs de valeur nulle. Corrections possibles : bonus.unwrap_or(0) (0 si absent), un match qui traite les deux cas, ou if let Some(b) = bonus { ... }. Éviter unwrap(), qui paniquerait sur None.",
  ),

  // l-6-2-2 — Le pattern matching et la déstructuration
  Exercise(
    id: 'ex-l-6-2-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-6',
    lessonId: 'l-6-2-2',
    title: "Déstructurer les variantes d'un enum",
    prompt: "Pour simplifier, π est approché par 3.0. Que va afficher ce programme ?",
    codeSnippet: r'''enum Forme {
    Cercle { rayon: f64 },
    Rectangle(f64, f64),
}

fn aire(f: &Forme) -> f64 {
    match f {
        Forme::Cercle { rayon } => 3.0 * rayon * rayon,
        Forme::Rectangle(l, h) => l * h,
    }
}

fn main() {
    let formes = [Forme::Cercle { rayon: 2.0 }, Forme::Rectangle(2.5, 4.0)];
    for f in &formes {
        println!("{}", aire(f));
    }
}''',
    correctAnswer: "12\n10",
    explanation: "Le cercle de rayon 2 donne 3 × 2 × 2 = 12 ; le rectangle donne 2.5 × 4 = 10.",
    detailedCorrection:
        "Chaque bras du match déstructure la variante : Forme::Cercle { rayon } lie le champ rayon, Forme::Rectangle(l, h) lie les deux valeurs du tuple. Pour le cercle : 3.0 × 2.0 × 2.0 = 12. Pour le rectangle : 2.5 × 4.0 = 10. Un f64 sans partie décimale s'affiche sans « .0 » avec {} : la sortie est 12 puis 10. Si l'on ajoutait une variante Triangle sans l'ajouter au match, le code ne compilerait plus.",
  ),
  Exercise(
    id: 'ex-l-6-2-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-6',
    lessonId: 'l-6-2-2',
    title: "Extraire la valeur d'une Option",
    prompt: "note est un Option<i32>. Quelle syntaxe exécute un bloc avec la valeur contenue, et ne fait rien si note vaut None ?",
    choices: const [
      "if let Some(n) = note { ... }",
      "if note == Some(n) { ... }",
      "if Some(n) in note { ... }",
      "let n = note.value;",
    ],
    correctAnswer: "if let Some(n) = note { ... }",
    explanation: "if let teste le motif Some(n) et, s'il correspond, lie la valeur à n dans le bloc.",
    detailedCorrection:
        "if let Some(n) = note déstructure conditionnellement : si note contient une valeur, elle est liée à n et le bloc s'exécute ; sinon, rien ne se passe. note == Some(n) est une simple comparaison : elle ne déclare pas n, qui serait introuvable. La syntaxe « in » n'existe pas pour cela en Rust, et Option n'a pas de champ value : on doit toujours passer par un motif ou par une méthode comme unwrap_or.",
  ),

  // l-6-3-1 — Traits dérivés et syntaxe de mise à jour
  Exercise(
    id: 'ex-l-6-3-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-6',
    lessonId: 'l-6-3-1',
    title: "Comparer et afficher des structs dérivées",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''#[derive(Debug, Clone, PartialEq)]
struct Reglages {
    volume: u8,
    muet: bool,
}

fn main() {
    let base = Reglages { volume: 50, muet: false };
    let silencieux = Reglages { muet: true, ..base.clone() };
    println!("{}", base == silencieux);
    println!("{:?}", silencieux);
}''',
    correctAnswer: "false\nReglages { volume: 50, muet: true }",
    explanation: "silencieux reprend volume de base mais change muet : les deux structs diffèrent, et Debug affiche tous les champs.",
    detailedCorrection:
        "..base.clone() complète les champs non précisés à partir d'une copie de base : silencieux a donc volume: 50 et muet: true. PartialEq dérivé compare champ par champ : muet diffère, donc base == silencieux vaut false. Debug dérivé affiche le nom de la struct puis ses champs entre accolades : « Reglages { volume: 50, muet: true } ».",
  ),
  Exercise(
    id: 'ex-l-6-3-1-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-6',
    lessonId: 'l-6-3-1',
    title: "Dériver Debug sur un champ qui ne l'implémente pas",
    prompt: "Le compilateur affiche error[E0277]: `Secret` doesn't implement `Debug`, en pointant le champ secret. Pourquoi ?",
    codeSnippet: r'''struct Secret {
    code: u32,
}

#[derive(Debug)]
struct Coffre {
    nom: String,
    secret: Secret,
}

fn main() {
    let c = Coffre { nom: String::from("banque"), secret: Secret { code: 1234 } };
    println!("{:?}", c);
}''',
    correctAnswer: "#[derive(Debug)] sur Coffre exige que chaque champ implémente Debug ; Secret ne l'implémente pas. Il faut ajouter #[derive(Debug)] sur Secret (ou implémenter Debug à la main).",
    explanation: "Un trait dérivé s'appuie sur le même trait pour chacun des champs.",
    detailedCorrection:
        "Le code généré par #[derive(Debug)] pour Coffre affiche chaque champ en appelant son propre Debug. String l'implémente, mais Secret non : le compilateur indique précisément ce champ. Correction simple : #[derive(Debug)] sur Secret. Pour un vrai secret, on préférera parfois implémenter Debug manuellement afin de masquer le code (par exemple afficher « Secret { code: *** } »).",
  ),

  // l-6-3-2 — Constantes et fonctions associées multiples
  Exercise(
    id: 'ex-l-6-3-2-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-6',
    lessonId: 'l-6-3-2',
    title: "Utiliser une constante associée",
    prompt: "Complétez le trou pour utiliser la constante associée PI dans la méthode aire.",
    codeSnippet: r'''struct Cercle {
    rayon: f64,
}

impl Cercle {
    const PI: f64 = 3.14159;

    fn aire(&self) -> f64 {
        ___ * self.rayon * self.rayon
    }
}''',
    correctAnswer: "Self::PI (ou Cercle::PI)",
    explanation: "Une constante associée appartient au type, pas à l'instance : on l'atteint avec Type::NOM ou Self::NOM.",
    detailedCorrection:
        "PI est déclarée dans le bloc impl : c'est une constante associée au type Cercle. On y accède par le chemin du type, Cercle::PI, ou par Self::PI à l'intérieur du impl (Self désigne le type courant, ce qui reste correct si l'on renomme la struct). self.PI ne fonctionne pas : la constante n'est pas un champ de l'instance et n'occupe aucune mémoire dans chaque cercle.",
  ),
  Exercise(
    id: 'ex-l-6-3-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-6',
    lessonId: 'l-6-3-2',
    title: "Deux constructeurs new ?",
    prompt: "Vrai ou faux ? Dans un même bloc impl, on peut définir deux fonctions new avec des paramètres différents, comme une surcharge en Java ou en C++.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Rust n'a pas de surcharge de fonctions : chaque constructeur doit porter un nom distinct.",
    detailedCorrection:
        "C'est faux : Rust ne permet pas la surcharge, deux fonctions du même nom dans un même impl provoquent une erreur (duplicate definitions). On donne donc des noms explicites aux différents constructeurs, par exemple Rectangle::new(l, h), Rectangle::carre(cote) ou Couleur::depuis_hex(\"#ff0000\"). Ces noms rendent d'ailleurs l'intention plus claire à la lecture qu'une liste de paramètres différente.",
  ),

  // l-6-3-3 — Méthodes sur les enums et gardes
  Exercise(
    id: 'ex-l-6-3-3-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-6',
    lessonId: 'l-6-3-3',
    title: "Gardes et motifs multiples",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    for n in [-4, 0, 2, 8, 9] {
        let classe = match n {
            x if x < 0 => "négatif",
            0 => "zéro",
            1 | 2 | 3 => "petit",
            x if x % 2 == 0 => "grand pair",
            _ => "grand impair",
        };
        println!("{}", classe);
    }
}''',
    correctAnswer: "négatif\nzéro\npetit\ngrand pair\ngrand impair",
    explanation: "Chaque nombre prend le premier bras dont le motif correspond ET dont la garde éventuelle est vraie.",
    detailedCorrection:
        "-4 : la garde x < 0 est vraie, « négatif ». 0 : la garde du premier bras est fausse, Rust essaie le bras suivant, 0 correspond, « zéro ». 2 : correspond à 1 | 2 | 3, « petit ». 8 : aucun des trois premiers bras, la garde x % 2 == 0 est vraie, « grand pair ». 9 : la garde est fausse, on tombe sur _, « grand impair ». Une garde fausse n'est pas une erreur : le match passe simplement au bras suivant.",
  ),
  Exercise(
    id: 'ex-l-6-3-3-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-6',
    lessonId: 'l-6-3-3',
    title: "Quand une garde est fausse",
    prompt: "Dans un match, la valeur correspond au motif d'un bras, mais la garde (if condition) de ce bras est fausse. Que se passe-t-il ?",
    choices: const [
      "Rust essaie les bras suivants",
      "Le programme panique",
      "Le bras est exécuté quand même",
      "Le code ne compile pas",
    ],
    correctAnswer: "Rust essaie les bras suivants",
    explanation: "Un bras ne s'applique que si le motif correspond et que la garde est vraie ; sinon, le match continue.",
    detailedCorrection:
        "La garde fait partie de la condition du bras : motif ET garde doivent être satisfaits. Si la garde est fausse, Rust passe au bras suivant, exactement comme si le motif n'avait pas correspondu. C'est pourquoi l'ordre des bras compte, et pourquoi le compilateur exige souvent un bras _ final : il ne peut pas prouver que les gardes couvrent tous les cas.",
  ),

  // l-6-3-4 — Déstructuration avancée : tuples, .. et alias @
  Exercise(
    id: 'ex-l-6-3-4-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-6',
    lessonId: 'l-6-3-4',
    title: "Capturer une valeur avec @",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    for age in [5, 15, 40] {
        let message = match age {
            n @ 0..=12 => format!("enfant de {} ans", n),
            n @ 13..=17 => format!("ado de {} ans", n),
            n => format!("adulte de {} ans", n),
        };
        println!("{}", message);
    }
}''',
    correctAnswer: "enfant de 5 ans\nado de 15 ans\nadulte de 40 ans",
    explanation: "n @ 0..=12 vérifie que la valeur est dans l'intervalle ET la lie à n pour l'utiliser dans le bras.",
    detailedCorrection:
        "@ combine deux choses : tester un motif (ici un intervalle) et garder la valeur dans une variable. 5 est dans 0..=12, 15 dans 13..=17, et 40 ne correspond qu'au dernier bras, où n capture n'importe quelle valeur. Sans @, avec 0..=12 => ..., on saurait que l'âge est dans l'intervalle, mais on n'aurait pas de variable pour l'afficher.",
  ),
  Exercise(
    id: 'ex-l-6-3-4-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-6',
    lessonId: 'l-6-3-4',
    title: "Ignorer les autres champs",
    prompt: "Complétez le trou pour n'extraire que largeur et hauteur, en ignorant tous les autres champs.",
    codeSnippet: r'''struct Config {
    largeur: u32,
    hauteur: u32,
    titre: String,
    plein_ecran: bool,
}

fn main() {
    let config = Config {
        largeur: 800,
        hauteur: 600,
        titre: String::from("Jeu"),
        plein_ecran: false,
    };
    let Config { largeur, hauteur, ___ } = config;
    println!("{}x{}", largeur, hauteur);
}''',
    correctAnswer: "let Config { largeur, hauteur, .. } = config;",
    explanation: ".. ignore tous les champs qui ne sont pas nommés explicitement dans le motif.",
    detailedCorrection:
        "Dans une déstructuration de struct, tous les champs doivent apparaître, sauf si l'on termine le motif par .., qui signifie « le reste ne m'intéresse pas ». Le programme affiche « 800x600 ». Attention : si l'on extrayait titre (une String, non Copy), config deviendrait partiellement déplacée et ne pourrait plus être utilisée en entier ensuite.",
  ),
];
