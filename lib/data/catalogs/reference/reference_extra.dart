import '../../../domain/models/reference_entry.dart';

/// Entrées complémentaires de l'aide-mémoire : contrôle du flux, fonctions,
/// modules, types personnalisés, smart pointers, concurrence, système,
/// écosystème, Cargo, tests et async.
const referenceExtra = <ReferenceEntry>[
  // ── Contrôle ──
  ReferenceEntry(
    id: 'ref-if-else',
    category: 'Contrôle',
    title: 'if / else',
    syntax: 'if condition { .. } else if autre { .. } else { .. }',
    description: "La condition doit être un bool (pas de conversion depuis un nombre). if est une expression : il peut donner une valeur, à condition que toutes les branches aient le même type.",
    example: r'''let statut = if age >= 18 { "majeur" } else { "mineur" };''',
  ),
  ReferenceEntry(
    id: 'ref-boucles',
    category: 'Contrôle',
    title: 'loop / while / for',
    syntax: 'loop { .. }   while cond { .. }   for x in iter { .. }',
    description: "loop répète sans fin (sortie avec break, qui peut renvoyer une valeur), while tant que la condition est vraie, for parcourt un itérateur ou un intervalle (0..n exclut n, 0..=n l'inclut).",
    example: r'''for i in 0..3 {
    println!("{i}");
}
let double = loop { break 21 * 2; };''',
  ),
  ReferenceEntry(
    id: 'ref-match',
    category: 'Contrôle',
    title: 'match',
    syntax: 'match valeur { motif => expr, _ => expr }',
    description: "Compare une valeur à des motifs, dans l'ordre. Le compilateur exige que tous les cas soient couverts. Motifs possibles : littéraux, intervalles (1..=5), alternatives (a | b), gardes (x if x > 0), déstructuration.",
    example: r'''let texte = match note {
    0..=9 => "insuffisant",
    10 | 11 => "passable",
    n if n >= 16 => "très bien",
    _ => "bien",
};''',
  ),
  ReferenceEntry(
    id: 'ref-if-let',
    category: 'Contrôle',
    title: 'if let / let else',
    syntax: 'if let Motif = valeur { .. }   let Motif = valeur else { return; };',
    description: "if let ne traite qu'un seul motif, sans obligation d'exhaustivité. let else extrait une valeur ou quitte la fonction : le bloc else doit diverger (return, break, continue, panic!).",
    example: r'''if let Some(x) = option {
    println!("{x}");
}
let Ok(n) = texte.parse::<i32>() else {
    return;
};''',
  ),
  ReferenceEntry(
    id: 'ref-break-labels',
    category: 'Contrôle',
    title: 'break, continue et étiquettes',
    syntax: "'nom: loop { .. break 'nom; .. }",
    description: "break sort de la boucle, continue passe au tour suivant. Une étiquette (commençant par une apostrophe) permet de viser une boucle englobante depuis une boucle imbriquée.",
    example: r"""'externe: for i in 0..10 {
    for j in 0..10 {
        if i * j > 20 {
            break 'externe;
        }
    }
}""",
  ),

  // ── Fonctions ──
  ReferenceEntry(
    id: 'ref-fn',
    category: 'Fonctions',
    title: 'Déclarer une fonction',
    syntax: 'fn nom(param: Type) -> Retour { .. }',
    description: "Le type de chaque paramètre et du retour est obligatoire. La dernière expression, sans point-virgule, est la valeur renvoyée ; return permet une sortie anticipée.",
    example: r'''fn aire(largeur: f64, hauteur: f64) -> f64 {
    largeur * hauteur
}''',
  ),
  ReferenceEntry(
    id: 'ref-closure',
    category: 'Fonctions',
    title: 'Closure',
    syntax: '|param| expression     move |param| { .. }',
    description: "Fonction anonyme qui peut capturer les variables de son environnement. move force la capture par valeur, indispensable pour un thread ou une closure renvoyée.",
    example: r'''let facteur = 3;
let multiplier = |x: i32| x * facteur;
println!("{}", multiplier(5)); // 15''',
  ),
  ReferenceEntry(
    id: 'ref-fn-traits',
    category: 'Fonctions',
    title: 'Fn, FnMut, FnOnce',
    syntax: 'fn appliquer<F: Fn(i32) -> i32>(f: F) { .. }',
    description: "Fn emprunte son environnement, FnMut le modifie, FnOnce le consomme (appelable une seule fois). Accepter le trait le moins exigeant possible : FnOnce accepte toutes les closures.",
    example: r'''fn deux_fois<F: FnMut()>(mut f: F) {
    f();
    f();
}
let mut n = 0;
deux_fois(|| n += 1); // n vaut 2''',
  ),

  // ── Modules ──
  ReferenceEntry(
    id: 'ref-mod',
    category: 'Modules',
    title: 'mod et pub',
    syntax: 'mod nom { pub fn .. }     mod nom;',
    description: "Un module regroupe du code. Tout est privé par défaut, pub le rend accessible. mod nom; charge le fichier src/nom.rs (ou src/nom/mod.rs).",
    example: r'''mod geometrie {
    pub fn aire(c: f64) -> f64 { c * c }
    fn interne() {} // privée
}
let a = geometrie::aire(2.0);''',
  ),
  ReferenceEntry(
    id: 'ref-use',
    category: 'Modules',
    title: 'use et chemins',
    syntax: 'use crate::module::Element;   use std::{fs, io};',
    description: "use raccourcit un chemin. crate:: part de la racine de la crate, super:: du module parent, self:: du module courant. as renomme un élément importé.",
    example: r'''use std::collections::HashMap;
use std::io::{self, Write};
use std::fmt::Result as FmtResult;''',
  ),
  ReferenceEntry(
    id: 'ref-pub-crate',
    category: 'Modules',
    title: 'Visibilité restreinte',
    syntax: 'pub(crate)   pub(super)   pub use',
    description: "pub(crate) rend visible dans toute la crate mais pas au-dehors ; pub(super) dans le module parent. pub use réexporte un élément pour simplifier l'API publique.",
    example: r'''pub(crate) fn utilitaire() {}

mod interne {
    pub struct Config;
}
pub use interne::Config;''',
  ),

  // ── Structs et enums ──
  ReferenceEntry(
    id: 'ref-struct',
    category: 'Structs et enums',
    title: 'Struct',
    syntax: 'struct Nom { champ: Type }',
    description: "Regroupe des champs nommés. Écrire { x, y } quand une variable porte le nom du champ ; ..autre complète avec les champs d'une autre instance.",
    example: r'''struct Point {
    x: i32,
    y: i32,
}
let p = Point { x: 1, y: 2 };
let q = Point { x: 5, ..p };''',
  ),
  ReferenceEntry(
    id: 'ref-impl',
    category: 'Structs et enums',
    title: 'Méthodes et fonctions associées',
    syntax: 'impl Type { fn methode(&self) { .. } fn new() -> Self { .. } }',
    description: "&self lit, &mut self modifie, self consomme l'instance. Une fonction sans self (comme new) est associée au type et s'appelle avec Type::fonction().",
    example: r'''impl Point {
    fn new(x: i32, y: i32) -> Self {
        Self { x, y }
    }
    fn deplacer(&mut self, dx: i32) {
        self.x += dx;
    }
}''',
  ),
  ReferenceEntry(
    id: 'ref-enum',
    category: 'Structs et enums',
    title: 'Enum',
    syntax: 'enum Nom { A, B(Type), C { champ: Type } }',
    description: "Une valeur d'enum est exactement une de ses variantes, qui peuvent porter des données. On les traite avec match ou if let ; un enum peut aussi avoir un bloc impl.",
    example: r'''enum Forme {
    Cercle(f64),
    Rectangle { l: f64, h: f64 },
}
let aire = match forme {
    Forme::Cercle(r) => 3.14 * r * r,
    Forme::Rectangle { l, h } => l * h,
};''',
  ),
  ReferenceEntry(
    id: 'ref-tuple-struct',
    category: 'Structs et enums',
    title: 'Tuple struct et newtype',
    syntax: 'struct Nom(Type);',
    description: "Struct dont les champs n'ont pas de nom, accessibles par .0, .1. Le motif newtype enveloppe un seul type pour lui donner un sens distinct (Metres ne se confond pas avec Secondes).",
    example: r'''struct Metres(f64);
struct Couleur(u8, u8, u8);
let d = Metres(12.5);
println!("{}", d.0);''',
  ),

  // ── Smart pointers ──
  ReferenceEntry(
    id: 'ref-box',
    category: 'Smart pointers',
    title: 'Box<T>',
    syntax: 'Box::new(valeur)',
    description: "Place une valeur sur le tas, avec un seul propriétaire. Sert aux types récursifs (listes, arbres), aux objets de trait (Box<dyn Trait>) et aux grosses valeurs.",
    example: r'''enum Liste {
    Element(i32, Box<Liste>),
    Fin,
}
let formes: Vec<Box<dyn Forme>> = Vec::new();''',
  ),
  ReferenceEntry(
    id: 'ref-rc',
    category: 'Smart pointers',
    title: 'Rc<T>',
    syntax: 'Rc::new(valeur)   Rc::clone(&rc)',
    description: "Propriété partagée par comptage de références, dans un seul thread. Rc::clone incrémente le compteur sans copier la donnée ; la valeur est libérée quand le compteur tombe à zéro. Weak évite les cycles.",
    example: r'''use std::rc::Rc;
let a = Rc::new(vec![1, 2, 3]);
let b = Rc::clone(&a);
println!("{}", Rc::strong_count(&a)); // 2''',
  ),
  ReferenceEntry(
    id: 'ref-refcell',
    category: 'Smart pointers',
    title: 'RefCell<T> et Cell<T>',
    syntax: 'cell.borrow()   cell.borrow_mut()   cell.get() / set()',
    description: "Mutabilité interne : modifier une donnée derrière une référence immuable. RefCell vérifie les règles d'emprunt à l'exécution (panique en cas de conflit) ; Cell copie les valeurs Copy sans emprunt. Souvent combiné en Rc<RefCell<T>>.",
    example: r'''use std::cell::RefCell;
let journal = RefCell::new(Vec::new());
journal.borrow_mut().push("démarrage");
println!("{}", journal.borrow().len());''',
  ),
  ReferenceEntry(
    id: 'ref-arc',
    category: 'Smart pointers',
    title: 'Arc<T>',
    syntax: 'Arc::new(valeur)   Arc::clone(&arc)',
    description: "Équivalent de Rc avec un compteur atomique : partage de propriété entre threads. Pour modifier la donnée partagée, l'associer à un Mutex ou un RwLock.",
    example: r'''use std::sync::Arc;
let config = Arc::new(String::from("prod"));
let copie = Arc::clone(&config);
std::thread::spawn(move || println!("{copie}"));''',
  ),

  // ── Concurrence ──
  ReferenceEntry(
    id: 'ref-thread-spawn',
    category: 'Concurrence',
    title: 'thread::spawn',
    syntax: 'let h = thread::spawn(move || { .. }); h.join()',
    description: "Lance un thread système. La closure doit posséder ses données (move) car le thread peut survivre à la fonction. join() attend la fin du thread et renvoie un Result avec sa valeur.",
    example: r'''use std::thread;
let h = thread::spawn(|| 2 + 2);
let resultat = h.join().unwrap(); // 4''',
  ),
  ReferenceEntry(
    id: 'ref-mutex',
    category: 'Concurrence',
    title: 'Arc<Mutex<T>>',
    syntax: 'let garde = mutex.lock().unwrap();',
    description: "Mutex donne un accès exclusif à une donnée. lock() renvoie une garde, libérée automatiquement à la fin de sa portée. Arc permet de partager le Mutex entre plusieurs threads.",
    example: r'''use std::sync::{Arc, Mutex};
let compteur = Arc::new(Mutex::new(0));
let c = Arc::clone(&compteur);
std::thread::spawn(move || *c.lock().unwrap() += 1)
    .join()
    .unwrap();''',
  ),
  ReferenceEntry(
    id: 'ref-channel',
    category: 'Concurrence',
    title: 'Channel mpsc',
    syntax: 'let (tx, rx) = mpsc::channel();',
    description: "Canal de messages : plusieurs émetteurs (tx.clone()), un seul récepteur. send() transfère la propriété de la valeur ; recv() bloque jusqu'au prochain message, et rx peut s'itérer jusqu'à la fermeture de tous les émetteurs.",
    example: r'''use std::sync::mpsc;
let (tx, rx) = mpsc::channel();
std::thread::spawn(move || {
    tx.send("bonjour").unwrap();
});
println!("{}", rx.recv().unwrap());''',
  ),
  ReferenceEntry(
    id: 'ref-atomic',
    category: 'Concurrence',
    title: 'RwLock et types atomiques',
    syntax: 'RwLock::new(v)   AtomicUsize::new(0)',
    description: "RwLock autorise plusieurs lecteurs simultanés ou un seul écrivain. Les types atomiques (AtomicBool, AtomicUsize...) suffisent pour un compteur ou un drapeau partagé, sans verrou.",
    example: r'''use std::sync::atomic::{AtomicUsize, Ordering};
static VISITES: AtomicUsize = AtomicUsize::new(0);
VISITES.fetch_add(1, Ordering::Relaxed);''',
  ),

  // ── Fichiers et système ──
  ReferenceEntry(
    id: 'ref-fs-read',
    category: 'Fichiers et système',
    title: 'Lire un fichier',
    syntax: 'fs::read_to_string(chemin)?',
    description: "Lit tout le fichier dans une String. Renvoie un io::Result : fichier absent ou illisible donne une Err, à propager avec ? ou à traiter avec match.",
    example: r'''use std::fs;
let contenu = fs::read_to_string("config.txt")?;
println!("{} lignes", contenu.lines().count());''',
  ),
  ReferenceEntry(
    id: 'ref-fs-write',
    category: 'Fichiers et système',
    title: 'Écrire un fichier et manipuler des chemins',
    syntax: 'fs::write(chemin, contenu)?   Path::new(..).join(..)',
    description: "fs::write crée ou écrase un fichier. Pour ajouter à la fin, ouvrir avec OpenOptions::new().append(true). Path et PathBuf manipulent les chemins de façon portable.",
    example: r'''use std::fs;
use std::path::Path;
let chemin = Path::new("sortie").join("rapport.txt");
fs::create_dir_all("sortie")?;
fs::write(&chemin, "Terminé\n")?;''',
  ),
  ReferenceEntry(
    id: 'ref-bufreader',
    category: 'Fichiers et système',
    title: 'Lire ligne par ligne',
    syntax: 'BufReader::new(fichier).lines()',
    description: "Pour un gros fichier, lire ligne par ligne évite de tout charger en mémoire. Le trait BufRead doit être importé pour accéder à .lines().",
    example: r'''use std::fs::File;
use std::io::{BufRead, BufReader};
let fichier = File::open("journal.log")?;
for ligne in BufReader::new(fichier).lines() {
    println!("{}", ligne?);
}''',
  ),
  ReferenceEntry(
    id: 'ref-env',
    category: 'Fichiers et système',
    title: "Arguments et variables d'environnement",
    syntax: 'env::args()   env::var("NOM")',
    description: "env::args() itère sur les arguments de la ligne de commande (le premier est le nom du programme). env::var renvoie un Result : Err si la variable n'existe pas.",
    example: r'''use std::env;
let args: Vec<String> = env::args().collect();
let fichier = args.get(1).expect("usage : prog <fichier>");
let mode = env::var("MODE").unwrap_or_else(|_| "dev".to_string());''',
  ),

  // ── Écosystème ──
  ReferenceEntry(
    id: 'ref-serde',
    category: 'Écosystème',
    title: 'Serde',
    syntax: '#[derive(Serialize, Deserialize)]',
    description: "Sérialise et désérialise des structures (JSON avec serde_json, TOML...). Attributs utiles : #[serde(rename = \"..\")], #[serde(default)], #[serde(skip)].",
    example: r'''use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize)]
struct Joueur {
    nom: String,
    #[serde(default)]
    score: u32,
}
let j: Joueur = serde_json::from_str(r#"{"nom":"Ferris"}"#)?;''',
  ),
  ReferenceEntry(
    id: 'ref-thiserror',
    category: 'Écosystème',
    title: 'thiserror',
    syntax: '#[derive(Debug, thiserror::Error)]',
    description: "Génère Display et Error pour un enum d'erreurs, idéal dans une bibliothèque. #[from] ajoute la conversion automatique utilisée par l'opérateur ?.",
    example: r'''#[derive(Debug, thiserror::Error)]
enum ErreurConfig {
    #[error("fichier introuvable")]
    Io(#[from] std::io::Error),
    #[error("valeur invalide : {0}")]
    Invalide(String),
}''',
  ),
  ReferenceEntry(
    id: 'ref-anyhow',
    category: 'Écosystème',
    title: 'anyhow',
    syntax: 'anyhow::Result<T>   .context("..")?',
    description: "Type d'erreur unique qui accepte n'importe quelle erreur, pratique dans une application. .context() ajoute un message lisible ; bail! renvoie une erreur immédiatement.",
    example: r'''use anyhow::{bail, Context, Result};

fn charger(chemin: &str) -> Result<String> {
    let texte = std::fs::read_to_string(chemin)
        .with_context(|| format!("lecture de {chemin}"))?;
    if texte.is_empty() {
        bail!("fichier vide");
    }
    Ok(texte)
}''',
  ),

  // ── Cargo ──
  ReferenceEntry(
    id: 'ref-cargo-add',
    category: 'Cargo',
    title: 'Ajouter une dépendance',
    syntax: 'cargo add nom   cargo add nom --features x',
    description: "cargo add écrit la dépendance dans Cargo.toml. Les features activent des parties optionnelles d'une crate ; [dev-dependencies] ne sert qu'aux tests et exemples.",
    example: r'''cargo add serde --features derive
cargo add tokio --features full
cargo add --dev proptest''',
  ),
  ReferenceEntry(
    id: 'ref-workspace',
    category: 'Cargo',
    title: 'Workspace',
    syntax: '[workspace] members = [..]',
    description: "Regroupe plusieurs crates dans un même dépôt : un seul Cargo.lock et un seul dossier target/. cargo build -p nom compile une crate précise.",
    example: r'''# Cargo.toml à la racine
[workspace]
members = ["coeur", "cli", "serveur"]
resolver = "2"''',
  ),
  ReferenceEntry(
    id: 'ref-cargo-outils',
    category: 'Cargo',
    title: 'fmt, clippy et doc',
    syntax: 'cargo fmt   cargo clippy   cargo doc --open',
    description: "cargo fmt formate le code selon le style officiel, cargo clippy signale le code non idiomatique ou suspect, cargo doc génère la documentation HTML à partir des commentaires ///.",
    example: r'''cargo fmt --check
cargo clippy -- -D warnings
cargo doc --open''',
  ),

  // ── Tests ──
  ReferenceEntry(
    id: 'ref-cfg-test',
    category: 'Tests',
    title: 'Module de tests unitaires',
    syntax: '#[cfg(test)] mod tests { use super::*; .. }',
    description: "Les tests unitaires vivent dans le même fichier que le code. #[cfg(test)] ne compile le module que pour cargo test ; use super::* donne accès aux fonctions, même privées.",
    example: r'''#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn addition() {
        assert_eq!(additionner(2, 3), 5);
    }
}''',
  ),
  ReferenceEntry(
    id: 'ref-integration-tests',
    category: 'Tests',
    title: "Tests d'intégration",
    syntax: 'tests/nom.rs',
    description: "Chaque fichier du dossier tests/ est compilé comme une crate séparée qui n'accède qu'à l'API publique. cargo test nom filtre les tests ; #[ignore] met un test lent de côté.",
    example: r'''// tests/api.rs
use ma_crate::additionner;

#[test]
fn addition_publique() {
    assert_eq!(additionner(1, 1), 2);
}''',
  ),

  // ── Async ──
  ReferenceEntry(
    id: 'ref-tokio-spawn',
    category: 'Async',
    title: 'tokio::spawn',
    syntax: 'let tache = tokio::spawn(async move { .. });',
    description: "Lance une tâche asynchrone légère sur l'exécuteur Tokio. La tâche s'exécute en parallèle ; .await sur le JoinHandle renvoie un Result avec sa valeur.",
    example: r'''let tache = tokio::spawn(async {
    charger_donnees().await
});
let donnees = tache.await?;''',
  ),
  ReferenceEntry(
    id: 'ref-join-select',
    category: 'Async',
    title: 'join! et select!',
    syntax: 'tokio::join!(a, b)   tokio::select! { .. }',
    description: "join! attend plusieurs futures en même temps et renvoie tous leurs résultats. select! attend la première qui se termine et annule les autres, pratique pour un délai d'expiration.",
    example: r'''let (a, b) = tokio::join!(lire_a(), lire_b());

tokio::select! {
    r = requete() => println!("réponse : {r:?}"),
    _ = tokio::time::sleep(Duration::from_secs(5)) => println!("délai dépassé"),
}''',
  ),

  // ── Avancé ──
  ReferenceEntry(
    id: 'ref-unsafe',
    category: 'Avancé',
    title: 'unsafe',
    syntax: 'unsafe { .. }   unsafe fn ..',
    description: "Autorise quelques opérations que le compilateur ne peut pas vérifier : déréférencer un pointeur brut, appeler une fonction unsafe ou C (extern \"C\"), modifier une static mut. Le borrow checker reste actif ; documenter l'invariant avec // SAFETY:.",
    example: r'''let x = 10;
let p = &x as *const i32;
// SAFETY: p pointe vers x, toujours vivant ici.
let v = unsafe { *p };''',
  ),
];
