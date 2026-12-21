import '../../../domain/models/revision_card.dart';

/// Fiches de révision complémentaires : au moins deux fiches par niveau.
final revisionExtra = <RevisionCard>[
  // ── Niveau 1 : Premiers pas ──
  RevisionCard(
    id: 'rev-outils-rust',
    level: 1,
    title: 'rustup, rustc et Cargo en 30 secondes',
    category: 'Outils',
    summary: "rustup installe et met à jour Rust, rustc compile un fichier, Cargo pilote tout un projet.",
    keyPoints: const [
      "rustup gère les versions (toolchains) : rustup update met tout à jour.",
      "rustc main.rs compile un seul fichier ; on l'utilise rarement directement.",
      "Cargo crée, compile, teste et lance un projet : c'est l'outil du quotidien.",
      "rustc --version et cargo --version vérifient l'installation.",
    ],
    miniExample: r'''rustup update
cargo new bonjour
cd bonjour''',
  ),
  RevisionCard(
    id: 'rev-premier-programme',
    level: 1,
    title: 'Premier programme en 30 secondes',
    category: 'Bases',
    summary: "Tout programme Rust démarre dans fn main ; Cargo place le code dans src/main.rs.",
    keyPoints: const [
      "fn main() est le point d'entrée du programme.",
      "println! est une macro (d'où le !) qui affiche une ligne.",
      "cargo run compile puis exécute ; cargo check vérifie sans produire d'exécutable.",
      "cargo build --release produit un binaire optimisé dans target/release/.",
    ],
    miniExample: r'''fn main() {
    println!("Bonjour, Rust !");
}''',
  ),

  // ── Niveau 2 : Fondamentaux ──
  RevisionCard(
    id: 'rev-variables',
    level: 2,
    title: 'Variables en 30 secondes',
    category: 'Bases',
    summary: "Une variable est immuable par défaut : il faut écrire mut pour pouvoir la modifier.",
    keyPoints: const [
      "let x = 5; crée une variable immuable.",
      "let mut x = 5; autorise x = 6; ensuite.",
      "const MAX: u32 = 100; exige un type et une valeur connue à la compilation.",
      "Le shadowing (let x = x + 1;) crée une nouvelle variable, éventuellement d'un autre type.",
    ],
    miniExample: r'''let mut compteur = 0;
compteur += 1;
let texte = "42";
let texte: i32 = texte.parse().unwrap(); // shadowing''',
  ),
  RevisionCard(
    id: 'rev-types-scalaires',
    level: 2,
    title: 'Types scalaires en 30 secondes',
    category: 'Bases',
    summary: "Entiers, flottants, booléens et caractères : des types de taille fixe, copiés à l'affectation.",
    keyPoints: const [
      "Entiers signés i8..i128 et non signés u8..u128 ; i32 par défaut, usize pour les index.",
      "Flottants f32 et f64 (par défaut) ; attention aux erreurs d'arrondi.",
      "char est un caractère Unicode sur 4 octets, écrit entre apostrophes : 'é'.",
      "as convertit entre types numériques, en tronquant si besoin : 3.9 as i32 vaut 3.",
    ],
    miniExample: r'''let age: u8 = 30;
let prix = 9.99_f64;
let lettre = 'R';
let arrondi = prix as i32; // 9''',
  ),

  // ── Niveau 3 : Contrôle du programme ──
  RevisionCard(
    id: 'rev-boucles',
    level: 3,
    title: 'Boucles en 30 secondes',
    category: 'Contrôle',
    summary: "loop répète sans fin, while tant qu'une condition est vraie, for parcourt un itérateur.",
    keyPoints: const [
      "for i in 0..5 va de 0 à 4 ; 0..=5 inclut 5.",
      "loop peut renvoyer une valeur avec break valeur;.",
      "continue passe directement au tour suivant.",
      "Une étiquette 'externe: permet un break 'externe; depuis une boucle imbriquée.",
    ],
    miniExample: r'''let mut n = 0;
let resultat = loop {
    n += 1;
    if n == 10 { break n * 2; }
};''',
  ),

  // ── Niveau 4 : Fonctions et modules ──
  RevisionCard(
    id: 'rev-fonctions',
    level: 4,
    title: 'Fonctions en 30 secondes',
    category: 'Bases',
    summary: "Une fonction déclare le type de chaque paramètre et de son retour ; la dernière expression est la valeur retournée.",
    keyPoints: const [
      "fn nom(a: i32, b: i32) -> i32 : types obligatoires dans la signature.",
      "La dernière expression, sans point-virgule, est renvoyée automatiquement.",
      "return permet une sortie anticipée.",
      "Un tuple permet de renvoyer plusieurs valeurs : -> (i32, i32).",
    ],
    miniExample: r'''fn additionner(a: i32, b: i32) -> i32 {
    a + b // pas de point-virgule
}''',
  ),
  RevisionCard(
    id: 'rev-modules',
    level: 4,
    title: 'Modules en 30 secondes',
    category: 'Organisation',
    summary: "mod regroupe du code, pub le rend visible à l'extérieur, use raccourcit les chemins.",
    keyPoints: const [
      "Tout est privé par défaut : pub ouvre l'accès.",
      "mod reseau; charge le fichier src/reseau.rs (ou src/reseau/mod.rs).",
      "crate:: part de la racine de la crate, super:: du module parent.",
      "pub(crate) rend un élément visible dans toute la crate, mais pas au-dehors.",
    ],
    miniExample: r'''mod math {
    pub fn carre(x: i32) -> i32 { x * x }
}
use math::carre;''',
  ),

  // ── Niveau 6 : Structures et enums ──
  RevisionCard(
    id: 'rev-structs',
    level: 6,
    title: 'Structs en 30 secondes',
    category: 'Types',
    summary: "Une struct regroupe des champs nommés ; un bloc impl lui ajoute des méthodes.",
    keyPoints: const [
      "&self lit, &mut self modifie, self consomme la valeur.",
      "Une fonction associée sans self (comme new) s'appelle avec Type::new().",
      "#[derive(Debug, Clone, PartialEq)] génère des implémentations utiles.",
      "..autre copie les champs restants d'une autre instance (syntaxe de mise à jour).",
    ],
    miniExample: r'''#[derive(Debug)]
struct Point { x: i32, y: i32 }

impl Point {
    fn new(x: i32, y: i32) -> Self { Self { x, y } }
}''',
  ),
  RevisionCard(
    id: 'rev-enums',
    level: 6,
    title: 'Enums en 30 secondes',
    category: 'Types',
    summary: "Un enum liste des variantes possibles, chacune pouvant porter ses propres données.",
    keyPoints: const [
      "Une valeur d'enum est exactement une de ses variantes.",
      "Les variantes peuvent contenir des données : Deplacer { x: i32, y: i32 }.",
      "match sur un enum doit couvrir toutes les variantes.",
      "Option<T> et Result<T, E> sont de simples enums de la bibliothèque standard.",
    ],
    miniExample: r'''enum Message {
    Quitter,
    Ecrire(String),
    Deplacer { x: i32, y: i32 },
}''',
  ),

  // ── Niveau 10 : Lifetimes ──
  RevisionCard(
    id: 'rev-elision',
    level: 10,
    title: "Elision des lifetimes en 30 secondes",
    category: 'Ownership',
    summary: "Trois règles permettent au compilateur de deviner les lifetimes ; sinon, il faut les écrire.",
    keyPoints: const [
      "Règle 1 : chaque paramètre référence reçoit son propre lifetime.",
      "Règle 2 : un seul lifetime en entrée ? Il est donné à toutes les références de sortie.",
      "Règle 3 : avec &self ou &mut self, la sortie prend le lifetime de self.",
      "Deux références en entrée et une en sortie, sans self : annotation obligatoire.",
    ],
    miniExample: r'''fn premier_mot(s: &str) -> &str { .. } // règle 2

fn plus_long<'a>(x: &'a str, y: &'a str) -> &'a str { .. }''',
  ),

  // ── Niveau 12 : Smart pointers ──
  RevisionCard(
    id: 'rev-box-rc',
    level: 12,
    title: 'Box, Rc et Arc en 30 secondes',
    category: 'Smart pointers',
    summary: "Box place une valeur sur le tas, Rc la partage entre plusieurs propriétaires, Arc fait de même entre threads.",
    keyPoints: const [
      "Box<T> : un seul propriétaire, utile pour les types récursifs et dyn Trait.",
      "Rc<T> : compteur de références, réservé à un seul thread.",
      "Rc::clone(&a) incrémente le compteur, sans copier la donnée.",
      "Arc<T> : comme Rc, mais avec un compteur atomique, utilisable entre threads.",
    ],
    miniExample: r'''use std::rc::Rc;
let a = Rc::new(String::from("partagé"));
let b = Rc::clone(&a);
println!("{}", Rc::strong_count(&a)); // 2''',
  ),
  RevisionCard(
    id: 'rev-refcell',
    level: 12,
    title: 'RefCell et Cell en 30 secondes',
    category: 'Smart pointers',
    summary: "La mutabilité interne permet de modifier une donnée derrière une référence immuable, avec vérification à l'exécution.",
    keyPoints: const [
      "RefCell<T> : borrow() et borrow_mut() vérifient les règles d'emprunt à l'exécution.",
      "Deux borrow_mut() simultanés provoquent une panique, pas une erreur de compilation.",
      "Cell<T> : get() et set() pour les types Copy, sans aucun emprunt.",
      "Rc<RefCell<T>> : donnée partagée et modifiable, dans un seul thread.",
    ],
    miniExample: r'''use std::cell::RefCell;
let v = RefCell::new(vec![1, 2]);
v.borrow_mut().push(3);
println!("{:?}", v.borrow());''',
  ),

  // ── Niveau 13 : Concurrence ──
  RevisionCard(
    id: 'rev-channels-mutex',
    level: 13,
    title: 'Channels et Mutex en 30 secondes',
    category: 'Concurrence',
    summary: "Deux façons de coopérer entre threads : s'envoyer des messages (mpsc) ou partager une donnée protégée (Mutex).",
    keyPoints: const [
      "mpsc::channel() renvoie un émetteur (tx) et un récepteur (rx).",
      "tx.clone() permet à plusieurs threads d'envoyer vers le même récepteur.",
      "mutex.lock().unwrap() donne un accès exclusif, relâché à la fin du scope.",
      "RwLock autorise plusieurs lecteurs ; les types atomiques suffisent pour un compteur.",
    ],
    miniExample: r'''let (tx, rx) = std::sync::mpsc::channel();
std::thread::spawn(move || tx.send(42).unwrap());
println!("{}", rx.recv().unwrap());''',
  ),

  // ── Niveau 14 : Async Rust ──
  RevisionCard(
    id: 'rev-tokio',
    level: 14,
    title: 'Tokio en 30 secondes',
    category: 'Concurrence',
    summary: "Tokio est l'exécuteur async le plus utilisé : il lance les Future et fournit des I/O asynchrones.",
    keyPoints: const [
      "#[tokio::main] transforme main en fonction async exécutée par Tokio.",
      "tokio::spawn lance une tâche légère qui s'exécute en parallèle.",
      "tokio::join! attend plusieurs Future à la fois ; select! garde le premier terminé.",
      "Ne jamais bloquer une tâche async (std::thread::sleep) : utiliser tokio::time::sleep.",
    ],
    miniExample: r'''#[tokio::main]
async fn main() {
    let tache = tokio::spawn(async { 1 + 1 });
    println!("{}", tache.await.unwrap());
}''',
  ),

  // ── Niveau 15 : Fichiers et système ──
  RevisionCard(
    id: 'rev-fichiers',
    level: 15,
    title: 'Fichiers en 30 secondes',
    category: 'Système',
    summary: "std::fs lit et écrit des fichiers ; chaque opération renvoie un Result à gérer.",
    keyPoints: const [
      "fs::read_to_string(chemin) lit tout le fichier dans une String.",
      "fs::write(chemin, contenu) crée ou écrase le fichier.",
      "BufReader et .lines() lisent un gros fichier ligne par ligne.",
      "Path et PathBuf manipulent les chemins sans se soucier du système.",
    ],
    miniExample: r'''use std::fs;
let texte = fs::read_to_string("notes.txt")?;
fs::write("copie.txt", &texte)?;''',
  ),
  RevisionCard(
    id: 'rev-env',
    level: 15,
    title: 'Arguments et environnement en 30 secondes',
    category: 'Système',
    summary: "std::env donne accès aux arguments de la ligne de commande et aux variables d'environnement.",
    keyPoints: const [
      "env::args() renvoie un itérateur ; le premier élément est le nom du programme.",
      "env::var(\"NOM\") renvoie un Result : Err si la variable est absente.",
      "env::current_dir() donne le dossier courant.",
      "std::process::exit(code) termine le programme avec un code de sortie.",
    ],
    miniExample: r'''let args: Vec<String> = std::env::args().collect();
let fichier = args.get(1).expect("usage : prog <fichier>");
let niveau = std::env::var("LOG").unwrap_or_default();''',
  ),

  // ── Niveau 16 : Tests ──
  RevisionCard(
    id: 'rev-tests-unitaires',
    level: 16,
    title: 'Tests unitaires en 30 secondes',
    category: 'Tests',
    summary: "Un test est une fonction marquée #[test], rangée dans un module #[cfg(test)] à côté du code.",
    keyPoints: const [
      "assert!, assert_eq! et assert_ne! font échouer le test si la condition est fausse.",
      "#[cfg(test)] compile le module de tests uniquement pour cargo test.",
      "#[should_panic] vérifie qu'une fonction panique bien.",
      "Un test peut renvoyer Result<(), String> pour utiliser l'opérateur ?.",
    ],
    miniExample: r'''#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn addition() {
        assert_eq!(additionner(2, 2), 4);
    }
}''',
  ),
  RevisionCard(
    id: 'rev-tests-integration',
    level: 16,
    title: "Tests d'intégration en 30 secondes",
    category: 'Tests',
    summary: "Les tests d'intégration, dans le dossier tests/, utilisent la crate comme le ferait un utilisateur externe.",
    keyPoints: const [
      "Chaque fichier de tests/ est compilé comme une crate séparée.",
      "Ils n'accèdent qu'à l'API publique (pub) de la bibliothèque.",
      "cargo test nom_du_test ne lance que les tests dont le nom correspond.",
      "#[ignore] met un test lent de côté ; cargo test -- --ignored le lance.",
    ],
    miniExample: r'''// tests/api.rs
use ma_crate::additionner;

#[test]
fn addition_publique() {
    assert_eq!(additionner(1, 2), 3);
}''',
  ),

  // ── Niveau 17 : Cargo avancé ──
  RevisionCard(
    id: 'rev-features-workspaces',
    level: 17,
    title: 'Features et workspaces en 30 secondes',
    category: 'Outils',
    summary: "Les features activent du code optionnel ; un workspace regroupe plusieurs crates qui partagent un Cargo.lock.",
    keyPoints: const [
      "[features] déclare des options ; #[cfg(feature = \"x\")] conditionne le code.",
      "cargo build --features x active une feature à la compilation.",
      "[profile.release] règle les optimisations (opt-level, lto...).",
      "[workspace] members = [...] regroupe les crates ; un seul dossier target/.",
    ],
    miniExample: r'''[features]
default = []
json = ["dep:serde_json"]

[workspace]
members = ["coeur", "cli"]''',
  ),

  // ── Niveau 18 : Rust avancé ──
  RevisionCard(
    id: 'rev-unsafe',
    level: 18,
    title: 'unsafe en 30 secondes',
    category: 'Avancé',
    summary: "unsafe ne désactive pas le borrow checker : il autorise quelques opérations dont le développeur garantit la sûreté.",
    keyPoints: const [
      "Déréférencer un pointeur brut (*const T, *mut T) exige un bloc unsafe.",
      "Appeler une fonction unsafe ou une fonction C (extern \"C\") aussi.",
      "Garder les blocs unsafe petits et documenter l'invariant avec // SAFETY:.",
      "Envelopper le code unsafe dans une API sûre pour le reste du programme.",
    ],
    miniExample: r'''let x = 5;
let p = &x as *const i32;
// SAFETY: p pointe vers x, toujours vivant ici.
let valeur = unsafe { *p };''',
  ),
  RevisionCard(
    id: 'rev-macros',
    level: 18,
    title: 'Macros en 30 secondes',
    category: 'Avancé',
    summary: "Une macro génère du code à la compilation : macro_rules! par motifs, ou macros procédurales écrites en Rust.",
    keyPoints: const [
      "macro_rules! associe des motifs (\$x:expr, \$nom:ident...) à du code généré.",
      "\$(...),* répète un motif pour un nombre variable d'arguments.",
      "Les macros procédurales (derive, attributs) vivent dans une crate proc-macro dédiée.",
      "Préférer une fonction quand elle suffit : les macros sont plus dures à lire.",
    ],
    miniExample: r'''macro_rules! carre {
    ($x:expr) => { $x * $x };
}
let n = carre!(4); // 16''',
  ),

  // ── Niveau 19 : Architecture professionnelle ──
  RevisionCard(
    id: 'rev-serde',
    level: 19,
    title: 'Serde en 30 secondes',
    category: 'Écosystème',
    summary: "Serde sérialise et désérialise des structures Rust (JSON, TOML...) grâce à deux derive.",
    keyPoints: const [
      "#[derive(Serialize, Deserialize)] sur la struct suffit dans la plupart des cas.",
      "serde_json::to_string et serde_json::from_str font la conversion JSON.",
      "#[serde(rename = \"nom\")] change le nom d'un champ dans le JSON.",
      "#[serde(default)] utilise Default quand un champ est absent.",
    ],
    miniExample: r'''#[derive(Serialize, Deserialize)]
struct Config { port: u16 }

let c: Config = serde_json::from_str(r#"{"port":8080}"#)?;''',
  ),
  RevisionCard(
    id: 'rev-thiserror-anyhow',
    level: 19,
    title: 'thiserror et anyhow en 30 secondes',
    category: 'Erreurs',
    summary: "thiserror définit des erreurs précises pour une bibliothèque, anyhow simplifie leur propagation dans une application.",
    keyPoints: const [
      "#[derive(thiserror::Error)] et #[error(\"...\")] génèrent Display et Error.",
      "#[from] crée la conversion automatique utilisée par l'opérateur ?.",
      "anyhow::Result<T> accepte n'importe quelle erreur.",
      ".context(\"message\") ajoute une explication lisible à l'erreur.",
    ],
    miniExample: r'''#[derive(Debug, thiserror::Error)]
enum ErreurApp {
    #[error("fichier illisible")]
    Io(#[from] std::io::Error),
}''',
  ),

  // ── Niveau 20 : Expert ──
  RevisionCard(
    id: 'rev-performance',
    level: 20,
    title: 'Performance en 30 secondes',
    category: 'Expert',
    summary: "Mesurer avant d'optimiser : benchmark, profilage, puis réduction des allocations et du bon choix de structure.",
    keyPoints: const [
      "Toujours mesurer en mode --release ; le mode debug n'est pas représentatif.",
      "criterion fournit des benchmarks statistiquement fiables.",
      "Vec::with_capacity évite des réallocations répétées.",
      "Emprunter (&str, &[T]) plutôt que cloner évite des copies inutiles.",
    ],
    miniExample: r'''let mut v = Vec::with_capacity(1000);
for i in 0..1000 {
    v.push(i);
}''',
  ),
  RevisionCard(
    id: 'rev-patterns',
    level: 20,
    title: 'Patterns idiomatiques en 30 secondes',
    category: 'Expert',
    summary: "Builder, newtype et typestate utilisent le système de types pour rendre les erreurs impossibles.",
    keyPoints: const [
      "Builder : construire pas à pas un objet aux nombreux paramètres optionnels.",
      "Newtype : struct Metres(f64); empêche de confondre deux nombres de sens différent.",
      "Typestate : chaque état est un type, les méthodes invalides n'existent pas.",
      "cargo clippy signale le code non idiomatique ; l'intégrer à la CI.",
    ],
    miniExample: r'''struct Metres(f64);
struct Secondes(f64);

fn vitesse(d: Metres, t: Secondes) -> f64 {
    d.0 / t.0
}''',
  ),
];
