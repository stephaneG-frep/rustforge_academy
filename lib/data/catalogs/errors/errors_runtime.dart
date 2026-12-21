import '../../../domain/models/rust_error_entry.dart';

/// Erreurs de contrôle du flux, de concurrence et d'asynchrone, puis
/// paniques à l'exécution.
final errorsRuntime = <RustErrorEntry>[
  RustErrorEntry(
    id: 'err-match-incomplet',
    code: 'E0004',
    title: 'match qui oublie des cas',
    category: 'Contrôle du flux',
    originalMessage: 'error[E0004]: non-exhaustive patterns: `Direction::Ouest` not covered',
    pedagogicalTranslation:
        "Votre match ne traite pas toutes les valeurs possibles : ici, la variante Ouest est oubliée.",
    cause:
        "Un match doit être exhaustif : chaque valeur possible doit correspondre à une branche. Cette erreur apparaît souvent après l'ajout d'une variante à un enum : le compilateur signale alors chaque match à compléter.",
    wrongExample: r'''enum Direction {
    Nord,
    Sud,
    Est,
    Ouest,
}

fn symbole(d: Direction) -> char {
    match d {
        Direction::Nord => '^',
        Direction::Sud => 'v',
        Direction::Est => '>',
    } // erreur : Ouest n'est pas traité
}''',
    fix:
        "Ajoutez une branche pour chaque cas manquant. N'utilisez _ => que si les cas restants se traitent vraiment tous de la même façon.",
    correctExample: r'''fn symbole(d: Direction) -> char {
    match d {
        Direction::Nord => '^',
        Direction::Sud => 'v',
        Direction::Est => '>',
        Direction::Ouest => '<',
    }
}''',
    visualExplanation: 'Direction = { Nord, Sud, Est, Ouest }\n'
        'match     = { Nord, Sud, Est }\n'
        '                              ↑ Ouest non couvert',
  ),
  RustErrorEntry(
    id: 'err-if-sans-else',
    code: 'E0317',
    title: 'if utilisé comme valeur, sans else',
    category: 'Contrôle du flux',
    originalMessage: 'error[E0317]: `if` may be missing an `else` clause',
    pedagogicalTranslation:
        "Vous utilisez un if pour produire une valeur, mais sans branche else : que vaudrait l'expression si la condition est fausse ?",
    cause:
        "Un if utilisé comme expression doit produire une valeur dans tous les cas, et chaque branche doit avoir le même type. Sans else, la branche manquante vaudrait (), ce qui ne correspond pas au type de l'autre branche.",
    wrongExample: r'''let age = 15;
let statut = if age >= 18 {
    "majeur"
}; // erreur : et si age < 18 ?''',
    fix: "Ajoutez une branche else qui produit une valeur du même type.",
    correctExample: r'''let age = 15;
let statut = if age >= 18 { "majeur" } else { "mineur" };''',
    visualExplanation: 'condition vraie  → "majeur" (&str)\n'
        'condition fausse → ???       ← il faut un else',
  ),
  RustErrorEntry(
    id: 'err-pas-send',
    code: 'E0277',
    title: 'Type qui ne peut pas passer entre threads',
    category: 'Concurrence et async',
    originalMessage: 'error[E0277]: `Rc<i32>` cannot be sent between threads safely',
    pedagogicalTranslation:
        "Vous envoyez un Rc dans un autre thread, mais Rc n'est pas conçu pour être partagé entre threads.",
    cause:
        "Le compteur de références de Rc n'est pas protégé contre les accès simultanés : deux threads qui le modifieraient en même temps pourraient le corrompre. Rust l'empêche grâce au trait Send, que Rc n'implémente pas. Il en va de même pour RefCell, qui n'est pas Sync.",
    wrongExample: r'''use std::rc::Rc;
use std::thread;

let donnee = Rc::new(5);
let copie = Rc::clone(&donnee);
thread::spawn(move || {
    println!("{copie}"); // erreur : Rc n'est pas Send
});''',
    fix:
        "Utilisez Arc à la place de Rc, et Mutex ou RwLock à la place de RefCell si la donnée doit être modifiée.",
    correctExample: r'''use std::sync::Arc;
use std::thread;

let donnee = Arc::new(5);
let copie = Arc::clone(&donnee);
let t = thread::spawn(move || {
    println!("{copie}");
});
t.join().unwrap();''',
    visualExplanation: 'un thread         plusieurs threads\n'
        'Rc<T>        →    Arc<T>\n'
        'RefCell<T>   →    Mutex<T> / RwLock<T>',
  ),
  RustErrorEntry(
    id: 'err-await-hors-async',
    code: 'E0728',
    title: 'await en dehors d\'une fonction async',
    category: 'Concurrence et async',
    originalMessage: 'error[E0728]: `await` is only allowed inside `async` functions and blocks',
    pedagogicalTranslation:
        "Vous utilisez .await dans une fonction ordinaire. Seules les fonctions et les blocs async peuvent attendre une future.",
    cause:
        ".await suspend la fonction en cours jusqu'à ce que la future soit prête : seule une fonction async, elle-même transformée en future, peut être suspendue ainsi. main ne peut pas être async sans un exécuteur comme Tokio.",
    wrongExample: r'''async fn telecharger() -> String {
    String::from("contenu")
}

fn main() {
    let texte = telecharger().await; // erreur : main n'est pas async
    println!("{texte}");
}''',
    fix:
        "Rendez la fonction appelante async. Pour main, utilisez un exécuteur : #[tokio::main] async fn main().",
    correctExample: r'''async fn telecharger() -> String {
    String::from("contenu")
}

#[tokio::main]
async fn main() {
    let texte = telecharger().await;
    println!("{texte}");
}''',
    visualExplanation: 'fn main        ── .await ✗  (ne peut pas être suspendue)\n'
        'async fn main  ── .await ✓  (exécutée par Tokio)',
  ),
  RustErrorEntry(
    id: 'panic-unwrap-none',
    code: 'panic',
    title: 'unwrap sur une valeur absente',
    category: "À l'exécution",
    originalMessage: "thread 'main' panicked at src/main.rs:5:38:\ncalled `Option::unwrap()` on a `None` value",
    pedagogicalTranslation:
        "Le programme compile, mais s'arrête à l'exécution : unwrap() a été appelé sur un None. La valeur que vous supposiez présente ne l'était pas.",
    cause:
        "unwrap() dit « je suis sûr qu'il y a une valeur » ; si c'est faux, le programme panique. Avec un Result, le message devient « called Result::unwrap() on an Err value », suivi de l'erreur. Le message indique le fichier, la ligne et la colonne de l'unwrap fautif.",
    wrongExample: r'''use std::collections::HashMap;

fn main() {
    let stock = HashMap::from([("pommes", 3)]);
    let poires = stock.get("poires").unwrap(); // panique : None
    println!("{poires}");
}''',
    fix:
        "Traitez explicitement le cas absent : match, if let, unwrap_or(valeur), ou ? dans une fonction qui renvoie Option ou Result. Gardez expect(\"raison\") pour les cas vraiment impossibles.",
    correctExample: r'''use std::collections::HashMap;

fn main() {
    let stock = HashMap::from([("pommes", 3)]);
    let poires = stock.get("poires").copied().unwrap_or(0);
    println!("{poires}"); // 0
}''',
    visualExplanation: 'get("poires") → None\n'
        '.unwrap()     → « il y a forcément une valeur »  ✗  panique\n'
        '.unwrap_or(0) → None devient 0                     ✓',
  ),
  RustErrorEntry(
    id: 'panic-index-hors-limites',
    code: 'panic',
    title: 'Index hors des limites',
    category: "À l'exécution",
    originalMessage: "thread 'main' panicked at src/main.rs:3:13:\nindex out of bounds: the len is 3 but the index is 5",
    pedagogicalTranslation:
        "Vous lisez l'élément d'index 5 d'une collection qui n'en contient que 3 (indices 0, 1 et 2). Rust arrête le programme au lieu de lire de la mémoire au hasard.",
    cause:
        "L'accès par crochets, v[i], vérifie les limites à l'exécution et panique en cas de dépassement. Les causes fréquentes : un indice calculé, une boucle qui va jusqu'à len() inclus, une collection vide. Pour les chaînes, un découpage &s[a..b] panique aussi s'il tombe au milieu d'un caractère multi-octet.",
    wrongExample: r'''fn main() {
    let notes = vec![12, 15, 9];
    let n = notes[5]; // panique : il n'y a que 3 éléments
    println!("{n}");
}''',
    fix:
        "Utilisez get(i), qui renvoie un Option au lieu de paniquer, ou parcourez la collection avec for et des itérateurs, qui ne sortent jamais des limites.",
    correctExample: r'''fn main() {
    let notes = vec![12, 15, 9];
    match notes.get(5) {
        Some(n) => println!("{n}"),
        None => println!("pas de note à cette position"),
    }
}''',
    visualExplanation: 'index :  0    1    2\n'
        'notes : [12] [15] [9]\n'
        '                       5 ← hors limites : panique',
  ),
  RustErrorEntry(
    id: 'panic-depassement',
    code: 'panic',
    title: 'Dépassement de capacité d\'un entier',
    category: "À l'exécution",
    originalMessage: "thread 'main' panicked at src/main.rs:4:17:\nattempt to subtract with overflow",
    pedagogicalTranslation:
        "Un calcul a produit un résultat qui ne tient pas dans le type : ici, une soustraction sur un entier non signé qui passerait sous zéro.",
    cause:
        "Chaque type entier a des bornes : un u32 va de 0 à 4294967295. En mode debug, dépasser ces bornes provoque une panique (« attempt to add / subtract / multiply with overflow »). En mode release, le calcul reboucle silencieusement : 0 - 1 donne 4294967295, un bug encore plus difficile à repérer.",
    wrongExample: r'''fn main() {
    let stock: u32 = 2;
    let vendus: u32 = 5;
    let reste = stock - vendus; // panique en debug
    println!("{reste}");
}''',
    fix:
        "Choisissez le comportement voulu explicitement : checked_sub renvoie None en cas de dépassement, saturating_sub s'arrête à la borne, et un type signé (i64) accepte les valeurs négatives.",
    correctExample: r'''fn main() {
    let stock: u32 = 2;
    let vendus: u32 = 5;
    match stock.checked_sub(vendus) {
        Some(reste) => println!("reste {reste}"),
        None => println!("stock insuffisant"),
    }
}''',
    visualExplanation: 'u32 : 0 ─────────────────── 4294967295\n'
        '      2 - 5 = -3  ← en dehors : panique (debug)\n'
        'checked_sub → None    saturating_sub → 0',
  ),
];
