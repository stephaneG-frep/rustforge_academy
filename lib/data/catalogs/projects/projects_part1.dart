import '../../../domain/models/project_item.dart';

/// Projets 1 à 10 : des premiers pas jusqu'aux traits (niveaux 1 à 9).
final projectsPart1 = <ProjectItem>[
  ProjectItem(
    id: 'proj-01-hello-rust',
    index: 1,
    title: "Hello Rust",
    difficulty: 1,
    recommendedLevel: 1,
    objective: "Écrire, compiler et exécuter votre tout premier programme Rust avec Cargo, puis découvrir les outils qui l'accompagnent.",
    skills: const ['fn main', 'println!', 'variables', 'Cargo'],
    steps: const [
      "Installez Rust avec rustup, puis vérifiez l'installation avec `rustc --version` et `cargo --version`.",
      "Créez le projet avec `cargo new hello_rust` et ouvrez le dossier : repérez Cargo.toml et src/main.rs.",
      "Dans src/main.rs, remplacez le message de println! par un message de bienvenue.",
      "Stockez votre prénom et l'année en cours dans deux variables, puis affichez-les dans une phrase.",
      "Lancez `cargo run`, puis retrouvez l'exécutable produit dans target/debug/.",
      "Compilez en mode optimisé avec `cargo build --release` et repérez le nouvel exécutable dans target/release/.",
    ],
    hints: const [
      "println!(\"Bonjour, {} !\", prenom) remplace {} par la valeur de prenom.",
      "Chaque instruction se termine par un point-virgule.",
      "`cargo check` vérifie le code bien plus vite que `cargo build`, sans produire d'exécutable : idéal pendant l'écriture.",
    ],
    solutionCode: r'''fn main() {
    let prenom = "Ada";
    let annee = 2026;

    println!("Bienvenue dans RustForge Academy !");
    println!("Ce programme a été écrit par {} en {}.", prenom, annee);
}''',
    explanation:
        "Ce premier projet valide votre environnement (rustup, Cargo) et la boucle de travail de base : écrire, vérifier, compiler, exécuter. Les {} de println! sont remplacés, dans l'ordre, par les valeurs qui suivent la chaîne de format. Le mode release produit un exécutable bien plus rapide, au prix d'une compilation plus longue.",
    challenges: const [
      "Affichez le message dans un cadre dessiné avec des caractères comme + - et |.",
      "Utilisez {:>30} pour aligner un texte à droite sur 30 caractères, et {:^30} pour le centrer.",
      "Indentez volontairement mal votre code, lancez `cargo fmt`, et observez la correction.",
    ],
  ),
  ProjectItem(
    id: 'proj-02-calculatrice',
    index: 2,
    title: "Calculatrice CLI",
    difficulty: 1,
    recommendedLevel: 3,
    objective: "Construire une calculatrice qui lit deux nombres et un opérateur depuis la ligne de commande, et qui refuse proprement les saisies invalides.",
    skills: const ['env::args', 'parse()', 'match', 'gardes de match'],
    steps: const [
      "Récupérez les arguments dans un Vec<String> avec std::env::args().collect().",
      "Vérifiez qu'il y a exactement 3 arguments utilisateur (le Vec a alors une longueur de 4) ; sinon, affichez un message d'usage et quittez.",
      "Écrivez une fonction lire_nombre qui convertit un texte en f64 avec parse(), et qui quitte avec un message clair si la conversion échoue.",
      "Faites un match sur l'opérateur : +, -, x (ou *) et /.",
      "Ajoutez une garde de match pour refuser la division par zéro.",
      "Testez avec `cargo run -- 6 x 7`, puis avec des saisies invalides comme `cargo run -- 6 x abc`.",
    ],
    hints: const [
      "args[0] contient le chemin du programme : les arguments de l'utilisateur commencent à l'indice 1.",
      "Dans un terminal, * est remplacé par la liste des fichiers du dossier : acceptez aussi x pour la multiplication.",
      "std::process::exit(1) termine le programme avec un code d'erreur ; son type de retour, !, est accepté dans n'importe quelle branche de match.",
      "eprintln! écrit sur la sortie d'erreur : réservez-le aux messages d'erreur.",
    ],
    solutionCode: r'''use std::env;
use std::process;

fn lire_nombre(texte: &str) -> f64 {
    match texte.parse::<f64>() {
        Ok(n) => n,
        Err(_) => {
            eprintln!("« {} » n'est pas un nombre valide", texte);
            process::exit(1);
        }
    }
}

fn main() {
    let args: Vec<String> = env::args().collect();
    if args.len() != 4 {
        eprintln!("usage : calculatrice <nombre> <opérateur> <nombre>");
        process::exit(1);
    }

    let a = lire_nombre(&args[1]);
    let b = lire_nombre(&args[3]);

    let resultat = match args[2].as_str() {
        "+" => a + b,
        "-" => a - b,
        "x" | "*" => a * b,
        "/" if b == 0.0 => {
            eprintln!("Erreur : division par zéro");
            process::exit(1);
        }
        "/" => a / b,
        autre => {
            eprintln!("Opérateur inconnu : {}", autre);
            process::exit(1);
        }
    };

    println!("{} {} {} = {}", a, args[2], b, resultat);
}''',
    explanation:
        "Le projet combine les arguments de la ligne de commande, la conversion de texte en nombre et le pattern matching. La garde \"/\" if b == 0.0 est testée avant la branche \"/\" générale : l'ordre des branches compte. Toutes les erreurs mènent à un message explicite et à un code de sortie non nul, ce qu'attendent les scripts qui appellent un outil en ligne de commande.",
    challenges: const [
      "Ajoutez le reste de la division (%) et la puissance (^, avec la méthode powf).",
      "Proposez un mode interactif qui lit des lignes comme « 3 + 4 » sur l'entrée standard jusqu'à la saisie de « quitter ».",
      "Faites une version en entiers (i64) qui utilise checked_div et checked_mul pour détecter la division par zéro et les dépassements.",
    ],
  ),
  ProjectItem(
    id: 'proj-04-devinette',
    index: 3,
    title: "Jeu de devinette",
    difficulty: 2,
    recommendedLevel: 3,
    objective: "Faire deviner un nombre secret tiré au hasard, en donnant des indices « plus » ou « moins » et en comptant les essais.",
    skills: const ['loop', 'match', 'Ordering', 'stdin', 'crate rand'],
    steps: const [
      "Créez le projet avec `cargo new devinette`, puis ajoutez rand = \"0.8\" sous [dependencies] dans Cargo.toml.",
      "Tirez le nombre secret entre 1 et 100 avec rand::thread_rng().gen_range(1..=100).",
      "Dans une boucle loop, lisez une ligne de l'entrée standard avec io::stdin().read_line.",
      "Convertissez la saisie avec trim() puis parse() ; si elle est invalide, affichez un message et passez au tour suivant avec continue.",
      "Comparez l'essai au secret avec cmp, et faites un match sur les trois variantes d'Ordering.",
      "Comptez les essais valides et affichez leur nombre quand le joueur trouve, avant de sortir de la boucle avec break.",
    ],
    hints: const [
      "rand 0.9 a renommé thread_rng en rng et gen_range en random_range : gardez la version 0.8 pour suivre cette solution, ou adaptez ces deux noms.",
      "read_line conserve le retour à la ligne final : sans trim(), parse() échoue toujours.",
      "read_line ajoute le texte à la fin de la String : créez-la dans la boucle, ou videz-la avec clear() à chaque tour.",
      "essai.cmp(&secret) renvoie Ordering::Less, Greater ou Equal.",
    ],
    solutionCode: r'''use rand::Rng;
use std::cmp::Ordering;
use std::io;

fn main() {
    let secret = rand::thread_rng().gen_range(1..=100);
    let mut essais = 0;
    println!("Devinez le nombre entre 1 et 100 !");

    loop {
        let mut saisie = String::new();
        io::stdin()
            .read_line(&mut saisie)
            .expect("lecture de l'entrée impossible");

        let essai: u32 = match saisie.trim().parse() {
            Ok(n) => n,
            Err(_) => {
                println!("Entrez un nombre entier, s'il vous plaît.");
                continue;
            }
        };
        essais += 1;

        match essai.cmp(&secret) {
            Ordering::Less => println!("Trop petit !"),
            Ordering::Greater => println!("Trop grand !"),
            Ordering::Equal => {
                println!("Gagné en {} essais !", essais);
                break;
            }
        }
    }
}''',
    explanation:
        "Ce classique combine une boucle infinie, la gestion d'une saisie invalide avec continue, et un match exhaustif sur Ordering. Le type du secret (u32) est déduit par le compilateur de sa comparaison avec essai. Ajouter une dépendance dans Cargo.toml suffit pour que Cargo la télécharge et la compile au prochain build.",
    challenges: const [
      "Limitez le joueur à 7 essais, et révélez le nombre secret en cas d'échec.",
      "Proposez trois difficultés au démarrage : 1 à 10, 1 à 100 ou 1 à 1 000.",
      "Enregistrez le meilleur score dans un fichier texte, et félicitez le joueur quand il le bat.",
    ],
  ),
  ProjectItem(
    id: 'proj-03-convertisseur',
    index: 4,
    title: "Convertisseur de températures",
    difficulty: 1,
    recommendedLevel: 4,
    objective: "Écrire des fonctions de conversion Celsius ↔ Fahrenheit, interpréter des saisies comme « 37.5C », et vérifier le tout avec des tests unitaires.",
    skills: const ['fonctions', 'f64', 'Option', 'tests unitaires'],
    steps: const [
      "Écrivez la fonction celsius_vers_fahrenheit(c: f64) -> f64, puis sa réciproque fahrenheit_vers_celsius.",
      "Écrivez convertir(saisie: &str) -> Option<String> : elle reconnaît le suffixe C ou F avec strip_suffix, convertit la valeur et renvoie le texte du résultat.",
      "Renvoyez None si le suffixe est inconnu ou si le nombre est invalide.",
      "Dans main, convertissez plusieurs saisies de test, dont une invalide, et affichez les résultats avec une décimale ({:.1}).",
      "Ajoutez un module #[cfg(test)] avec une fonction proche(a, b) qui compare deux flottants avec une tolérance.",
      "Testez le point de congélation, un aller-retour Celsius → Fahrenheit → Celsius, et une saisie invalide, puis lancez `cargo test`.",
    ],
    hints: const [
      "°F = °C × 9/5 + 32 ; °C = (°F − 32) × 5/9.",
      "Comparer deux f64 avec == est fragile à cause des arrondis : préférez (a - b).abs() < 1e-9.",
      "valeur.parse().ok()? convertit l'erreur de parse() en None, et quitte la fonction si c'est le cas.",
    ],
    solutionCode: r'''fn celsius_vers_fahrenheit(c: f64) -> f64 {
    c * 9.0 / 5.0 + 32.0
}

fn fahrenheit_vers_celsius(f: f64) -> f64 {
    (f - 32.0) * 5.0 / 9.0
}

fn convertir(saisie: &str) -> Option<String> {
    let saisie = saisie.trim();
    if let Some(valeur) = saisie.strip_suffix('C') {
        let c: f64 = valeur.parse().ok()?;
        Some(format!("{:.1}°C = {:.1}°F", c, celsius_vers_fahrenheit(c)))
    } else if let Some(valeur) = saisie.strip_suffix('F') {
        let f: f64 = valeur.parse().ok()?;
        Some(format!("{:.1}°F = {:.1}°C", f, fahrenheit_vers_celsius(f)))
    } else {
        None
    }
}

fn main() {
    for saisie in ["0C", "100C", "98.6F", "abc"] {
        match convertir(saisie) {
            Some(texte) => println!("{}", texte),
            None => println!("« {} » : format attendu 37.5C ou 99.5F", saisie),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn proche(a: f64, b: f64) -> bool {
        (a - b).abs() < 1e-9
    }

    #[test]
    fn point_de_congelation() {
        assert!(proche(celsius_vers_fahrenheit(0.0), 32.0));
    }

    #[test]
    fn aller_retour() {
        let c = 21.5;
        assert!(proche(fahrenheit_vers_celsius(celsius_vers_fahrenheit(c)), c));
    }

    #[test]
    fn saisie_invalide() {
        assert_eq!(convertir("abc"), None);
    }
}''',
    explanation:
        "Les deux fonctions de conversion sont pures : même entrée, même sortie, sans effet de bord. Elles sont donc très faciles à tester. Option exprime qu'une saisie peut ne rien donner, et l'opérateur ? sur une Option rend le code de convertir court et lisible. Le module de tests n'est compilé que par `cargo test`.",
    challenges: const [
      "Ajoutez les kelvins (K = °C + 273.15), avec les tests correspondants.",
      "Écrivez un test qui vérifie que −40 °C et −40 °F sont la même température.",
      "Affichez un tableau de conversion de −20 °C à 40 °C, de 5 en 5, avec des colonnes alignées.",
    ],
  ),
  ProjectItem(
    id: 'proj-06-gestionnaire-taches',
    index: 5,
    title: "Gestionnaire de tâches interactif",
    difficulty: 2,
    recommendedLevel: 6,
    objective: "Créer un gestionnaire de tâches en mémoire, piloté par des commandes tapées au clavier : ajouter, terminer, lister et quitter.",
    skills: const ['struct', 'enum', 'impl', 'Vec<T>', 'slice patterns'],
    steps: const [
      "Définissez un enum Priorite (Basse, Normale, Haute) et une struct Tache avec un titre, une priorité et un booléen terminee.",
      "Créez une struct Gestionnaire qui contient un Vec<Tache>, avec un constructeur nouveau().",
      "Implémentez ajouter(&mut self, ...), terminer(&mut self, numero) -> bool et lister(&self).",
      "Dans main, lisez des lignes en boucle et découpez-les en mots avec split_whitespace.",
      "Faites un match sur la liste des mots (mots.as_slice()) pour reconnaître chaque commande et ses arguments.",
      "Arrêtez la boucle sur la commande quitter, ou quand l'entrée standard est fermée (read_line renvoie 0).",
    ],
    hints: const [
      "get_mut(numero) renvoie une Option<&mut Tache> : un numéro invalide ne fait pas planter le programme.",
      "Le motif [\"ajouter\", priorite, titre @ ..] capture tous les mots restants dans titre ; titre.join(\" \") les réassemble.",
      "print! n'affiche pas immédiatement : appelez io::stdout().flush() pour que l'invite « > » apparaisse avant la saisie.",
      "Pour afficher la priorité avec {:?}, ajoutez #[derive(Debug)] sur l'enum.",
    ],
    solutionCode: r'''use std::io::{self, Write};

#[derive(Debug, Clone, Copy)]
enum Priorite {
    Basse,
    Normale,
    Haute,
}

struct Tache {
    titre: String,
    priorite: Priorite,
    terminee: bool,
}

struct Gestionnaire {
    taches: Vec<Tache>,
}

impl Gestionnaire {
    fn nouveau() -> Self {
        Gestionnaire { taches: Vec::new() }
    }

    fn ajouter(&mut self, titre: &str, priorite: Priorite) {
        self.taches.push(Tache { titre: titre.to_string(), priorite, terminee: false });
    }

    fn terminer(&mut self, numero: usize) -> bool {
        match self.taches.get_mut(numero) {
            Some(tache) => {
                tache.terminee = true;
                true
            }
            None => false,
        }
    }

    fn lister(&self) {
        if self.taches.is_empty() {
            println!("Aucune tâche.");
        }
        for (i, t) in self.taches.iter().enumerate() {
            let etat = if t.terminee { "x" } else { " " };
            println!("{} [{}] {} ({:?})", i, etat, t.titre, t.priorite);
        }
    }
}

fn lire_priorite(texte: &str) -> Priorite {
    match texte {
        "haute" => Priorite::Haute,
        "basse" => Priorite::Basse,
        _ => Priorite::Normale,
    }
}

fn main() {
    let mut g = Gestionnaire::nouveau();
    loop {
        print!("> ");
        io::stdout().flush().unwrap();

        let mut ligne = String::new();
        if io::stdin().read_line(&mut ligne).unwrap() == 0 {
            break;
        }

        let mots: Vec<&str> = ligne.split_whitespace().collect();
        match mots.as_slice() {
            ["ajouter", priorite, titre @ ..] if !titre.is_empty() => {
                g.ajouter(&titre.join(" "), lire_priorite(priorite));
            }
            ["terminer", numero] => match numero.parse::<usize>() {
                Ok(n) if g.terminer(n) => println!("Tâche {} terminée.", n),
                _ => println!("Numéro invalide."),
            },
            ["lister"] => g.lister(),
            ["quitter"] => break,
            _ => println!("Commandes : ajouter <haute|normale|basse> <titre>, terminer <n>, lister, quitter"),
        }
    }
}''',
    explanation:
        "C'est le premier projet qui sépare les données (Tache), leur gestion (Gestionnaire et ses méthodes) et l'interface (la boucle de main). Les méthodes qui modifient l'état prennent &mut self, celles qui ne font que lire prennent &self. Le match sur une slice de mots reconnaît chaque commande et extrait ses arguments en une seule expression.",
    challenges: const [
      "Ajoutez une commande supprimer <n> qui utilise Vec::remove, en vérifiant d'abord que le numéro existe.",
      "Ajoutez #[derive(PartialEq, Eq, PartialOrd, Ord)] sur Priorite, et une commande qui liste les tâches de la plus urgente à la moins urgente.",
      "Sauvegardez les tâches dans un fichier texte à la sortie, et rechargez-les au démarrage.",
    ],
  ),
  ProjectItem(
    id: 'proj-07-analyseur-texte',
    index: 6,
    title: "Analyseur de texte",
    difficulty: 3,
    recommendedLevel: 7,
    objective: "Analyser un fichier texte : nombre de lignes et de mots, mots les plus fréquents, mot le plus long.",
    skills: const ['HashMap', 'String', 'itérateurs', 'tri'],
    steps: const [
      "Lisez le chemin du fichier en premier argument, et son contenu avec std::fs::read_to_string.",
      "Découpez le texte avec split_whitespace, retirez la ponctuation autour de chaque mot et passez-le en minuscules.",
      "Comptez les occurrences dans une HashMap<String, usize> avec entry(...).or_insert(0).",
      "Affichez le nombre de lignes, le nombre total de mots et le nombre de mots différents.",
      "Transformez la HashMap en Vec, triez-la par fréquence décroissante puis par ordre alphabétique, et affichez les 5 premiers mots.",
      "Trouvez le mot le plus long avec max_by_key.",
    ],
    hints: const [
      "mot.trim_matches(|c: char| !c.is_alphanumeric()) retire la ponctuation au début et à la fin du mot.",
      "*compteur.entry(mot).or_insert(0) += 1; est la façon idiomatique de compter avec une HashMap.",
      "L'ordre de parcours d'une HashMap est imprévisible : triez avant d'afficher pour obtenir un résultat stable.",
      "b.1.cmp(a.1).then(a.0.cmp(b.0)) trie par compteur décroissant, puis par mot croissant en cas d'égalité.",
    ],
    solutionCode: r'''use std::collections::HashMap;
use std::env;
use std::fs;

fn frequences(texte: &str) -> HashMap<String, usize> {
    let mut compteur = HashMap::new();
    for brut in texte.split_whitespace() {
        let mot = brut
            .trim_matches(|c: char| !c.is_alphanumeric())
            .to_lowercase();
        if !mot.is_empty() {
            *compteur.entry(mot).or_insert(0) += 1;
        }
    }
    compteur
}

fn main() {
    let chemin = env::args().nth(1).expect("usage : analyseur <fichier>");
    let texte = fs::read_to_string(&chemin).expect("lecture impossible");

    let compteur = frequences(&texte);
    let total: usize = compteur.values().sum();
    println!("Lignes : {}", texte.lines().count());
    println!("Mots : {} (dont {} différents)", total, compteur.len());

    let mut classement: Vec<(&String, &usize)> = compteur.iter().collect();
    classement.sort_by(|a, b| b.1.cmp(a.1).then(a.0.cmp(b.0)));
    println!("Les 5 mots les plus fréquents :");
    for (mot, n) in classement.iter().take(5) {
        println!("  {:<15} {}", mot, n);
    }

    if let Some(plus_long) = compteur.keys().max_by_key(|m| m.chars().count()) {
        println!("Mot le plus long : {}", plus_long);
    }
}''',
    explanation:
        "entry().or_insert() évite une double recherche dans la HashMap : il trouve ou crée l'entrée, puis renvoie une référence mutable vers le compteur. La fonction frequences est séparée de main : elle ne fait pas d'entrée-sortie et se teste facilement. chars().count() compte les caractères, alors que len() compte les octets, ce qui fausserait la mesure des mots accentués.",
    challenges: const [
      "Ignorez les mots vides (le, la, de, et…) en les rangeant dans un HashSet.",
      "Affichez un histogramme des 10 mots les plus fréquents, avec une barre de # proportionnelle à leur nombre.",
      "Lisez le texte sur l'entrée standard quand aucun fichier n'est donné, pour pouvoir écrire `cat livre.txt | analyseur`.",
    ],
  ),
  ProjectItem(
    id: 'proj-05-mot-de-passe',
    index: 7,
    title: "Générateur de mots de passe",
    difficulty: 2,
    recommendedLevel: 7,
    objective: "Générer un mot de passe aléatoire de longueur choisie, qui contient forcément au moins une minuscule, une majuscule, un chiffre et, si on le souhaite, un symbole.",
    skills: const ['Vec<char>', 'itérateurs', 'closures', 'crate rand'],
    steps: const [
      "Ajoutez rand = \"0.8\" dans Cargo.toml, et définissez quatre constantes &str : minuscules, majuscules, chiffres et symboles.",
      "Écrivez generer(longueur, avec_symboles) -> String, qui construit la liste des familles de caractères à utiliser.",
      "Tirez d'abord un caractère dans chaque famille, pour garantir la diversité du résultat.",
      "Complétez jusqu'à la longueur voulue avec des caractères tirés dans l'ensemble des familles.",
      "Mélangez le tout avec shuffle, pour que les premiers caractères ne soient pas prévisibles.",
      "Lisez la longueur (16 par défaut) et l'option --sans-symboles depuis les arguments, et refusez une longueur inférieure à 8.",
    ],
    hints: const [
      "use rand::seq::SliceRandom; donne accès à choose (un élément au hasard) et shuffle (mélange) sur les slices.",
      "flat_map(|f| f.chars()) enchaîne les caractères de toutes les familles en un seul itérateur.",
      "Un itérateur de char se rassemble directement en String avec collect().",
      "ThreadRng, le générateur de rand::thread_rng(), est cryptographiquement sûr : il convient pour des mots de passe.",
    ],
    solutionCode: r'''use rand::seq::SliceRandom;
use rand::Rng;
use std::env;

const MINUSCULES: &str = "abcdefghijklmnopqrstuvwxyz";
const MAJUSCULES: &str = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
const CHIFFRES: &str = "0123456789";
const SYMBOLES: &str = "!@#%&*?-_+=";

fn generer(longueur: usize, avec_symboles: bool) -> String {
    let mut familles = vec![MINUSCULES, MAJUSCULES, CHIFFRES];
    if avec_symboles {
        familles.push(SYMBOLES);
    }
    let tous: Vec<char> = familles.iter().flat_map(|f| f.chars()).collect();
    let mut rng = rand::thread_rng();

    // Un caractère de chaque famille, pour garantir la diversité.
    let mut mdp: Vec<char> = familles
        .iter()
        .map(|f| {
            let caracteres: Vec<char> = f.chars().collect();
            *caracteres.choose(&mut rng).unwrap()
        })
        .collect();

    while mdp.len() < longueur {
        mdp.push(tous[rng.gen_range(0..tous.len())]);
    }
    mdp.shuffle(&mut rng);
    mdp.into_iter().collect()
}

fn main() {
    let args: Vec<String> = env::args().collect();
    let longueur = args.get(1).and_then(|s| s.parse().ok()).unwrap_or(16);
    let avec_symboles = !args.iter().any(|a| a == "--sans-symboles");

    if longueur < 8 {
        eprintln!("Choisissez au moins 8 caractères.");
        return;
    }
    println!("{}", generer(longueur, avec_symboles));
}''',
    explanation:
        "Tirer chaque caractère au hasard ne garantit pas la présence d'un chiffre ou d'une majuscule : on en tire donc un de chaque famille, puis on mélange le tout. La closure passée à map emprunte rng de façon mutable : elle implémente FnMut, ce que map accepte. and_then(...).unwrap_or(16) transforme un argument absent ou invalide en valeur par défaut, sans aucun unwrap risqué.",
    challenges: const [
      "Affichez l'entropie du mot de passe : longueur × log2(taille de l'alphabet), en bits.",
      "Ajoutez une option qui exclut les caractères ambigus (0 et O, 1, l et I).",
      "Générez une phrase de passe de 5 mots tirés au hasard dans une liste de mots.",
    ],
  ),
  ProjectItem(
    id: 'proj-08-carnet-adresses',
    index: 8,
    title: "Carnet d'adresses",
    difficulty: 3,
    recommendedLevel: 8,
    objective: "Gérer des contacts (ajout, recherche par début de nom, suppression), avec des erreurs métier explicites plutôt que des panics.",
    skills: const ['HashMap', 'Option<T>', 'Result<T, E>', 'enum d\'erreur', 'Display'],
    steps: const [
      "Définissez struct Contact { nom, telephone, email }, et une struct Carnet contenant une HashMap<String, Contact>.",
      "Utilisez le nom en minuscules comme clé, pour que « Ada » et « ada » désignent le même contact.",
      "Définissez enum ErreurCarnet { Doublon(String), EmailInvalide(String) } et implémentez Display pour l'afficher clairement.",
      "Implémentez ajouter(&mut self, contact) -> Result<(), ErreurCarnet>, qui refuse les doublons et les e-mails sans @.",
      "Implémentez rechercher(&self, debut) -> Vec<&Contact> (résultats triés par nom) et supprimer(&mut self, nom) -> Option<Contact>.",
      "Dans main, provoquez volontairement un doublon et affichez le message d'erreur au lieu de planter.",
    ],
    hints: const [
      "Result exprime un échec (un ajout refusé) ; Option exprime une absence normale (une recherche sans résultat).",
      "HashMap::remove renvoie déjà une Option<V> : supprimer peut la renvoyer directement.",
      "Dans un filter sur une HashMap, chaque élément est un tuple (&clé, &valeur).",
    ],
    solutionCode: r'''use std::collections::HashMap;
use std::fmt;

#[derive(Debug, Clone)]
struct Contact {
    nom: String,
    telephone: String,
    email: String,
}

#[derive(Debug, PartialEq)]
enum ErreurCarnet {
    Doublon(String),
    EmailInvalide(String),
}

impl fmt::Display for ErreurCarnet {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        match self {
            ErreurCarnet::Doublon(nom) => write!(f, "{} existe déjà", nom),
            ErreurCarnet::EmailInvalide(email) => write!(f, "e-mail invalide : {}", email),
        }
    }
}

struct Carnet {
    contacts: HashMap<String, Contact>,
}

impl Carnet {
    fn nouveau() -> Self {
        Carnet { contacts: HashMap::new() }
    }

    fn ajouter(&mut self, contact: Contact) -> Result<(), ErreurCarnet> {
        if !contact.email.contains('@') {
            return Err(ErreurCarnet::EmailInvalide(contact.email));
        }
        let cle = contact.nom.to_lowercase();
        if self.contacts.contains_key(&cle) {
            return Err(ErreurCarnet::Doublon(contact.nom));
        }
        self.contacts.insert(cle, contact);
        Ok(())
    }

    fn rechercher(&self, debut: &str) -> Vec<&Contact> {
        let debut = debut.to_lowercase();
        let mut trouves: Vec<&Contact> = self
            .contacts
            .iter()
            .filter(|(cle, _)| cle.starts_with(&debut))
            .map(|(_, c)| c)
            .collect();
        trouves.sort_by(|a, b| a.nom.cmp(&b.nom));
        trouves
    }

    fn supprimer(&mut self, nom: &str) -> Option<Contact> {
        self.contacts.remove(&nom.to_lowercase())
    }
}

fn main() {
    let mut carnet = Carnet::nouveau();
    let ada = Contact {
        nom: "Ada Lovelace".into(),
        telephone: "06 12 34 56 78".into(),
        email: "ada@exemple.fr".into(),
    };

    carnet.ajouter(ada.clone()).unwrap();
    if let Err(e) = carnet.ajouter(ada) {
        println!("Refusé : {}", e);
    }

    for c in carnet.rechercher("ada") {
        println!("{} — {} — {}", c.nom, c.telephone, c.email);
    }
    println!("Supprimé : {:?}", carnet.supprimer("ADA LOVELACE").map(|c| c.nom));
}''',
    explanation:
        "Le carnet distingue deux situations : un ajout refusé est une erreur, signalée par un Result avec un type d'erreur précis ; une recherche vide est un résultat normal, d'où un Vec ou une Option. Le type ErreurCarnet permet à l'appelant de réagir différemment à un doublon et à un e-mail invalide, et son implémentation de Display donne un message lisible.",
    challenges: const [
      "Ajoutez modifier_telephone(&mut self, nom, nouveau) -> Result<(), ErreurCarnet>, avec une nouvelle variante Introuvable.",
      "Exportez le carnet au format CSV (nom;téléphone;e-mail), puis réimportez-le.",
      "Étendez la recherche à l'adresse e-mail, et écrivez des tests pour chaque cas.",
    ],
  ),
  ProjectItem(
    id: 'proj-11-gestion-erreurs',
    index: 9,
    title: "Lecteur de configuration avec erreurs personnalisées",
    difficulty: 4,
    recommendedLevel: 8,
    objective: "Lire un fichier de configuration « clé = valeur », et signaler chaque problème (fichier absent, ligne mal formée, clé manquante, nombre invalide) avec un type d'erreur métier.",
    skills: const ['enum d\'erreur', 'Display', 'std::error::Error', 'From', 'opérateur ?'],
    steps: const [
      "Définissez enum ErreurConfig avec les variantes Lecture(io::Error), LigneInvalide { numero, contenu }, CleManquante(&'static str) et NombreInvalide(ParseIntError).",
      "Implémentez Display, puis std::error::Error en exposant la cause d'origine avec source().",
      "Implémentez From<io::Error> et From<ParseIntError> pour que l'opérateur ? convertisse automatiquement ces erreurs.",
      "Écrivez analyser(texte) qui renvoie une HashMap des paires clé/valeur, en ignorant les lignes vides et les commentaires #.",
      "Écrivez charger(chemin) -> Result<Config, ErreurConfig>, qui extrait hote et port.",
      "Dans main, affichez l'erreur et sa cause, puis quittez avec un code d'erreur.",
    ],
    hints: const [
      "split_once('=') renvoie Some((clé, valeur)), ou None si la ligne ne contient pas de =.",
      "ok_or_else(|| ErreurConfig::LigneInvalide { ... }) transforme une Option en Result sans construire l'erreur inutilement.",
      "Dans source(), Some(e) convertit automatiquement &io::Error en &(dyn Error + 'static).",
      "Créez un fichier app.conf avec hote = localhost et port = 8080 pour tester le cas nominal, puis cassez-le de différentes façons.",
    ],
    solutionCode: r'''use std::collections::HashMap;
use std::error::Error;
use std::fmt;
use std::fs;
use std::io;
use std::num::ParseIntError;

#[derive(Debug)]
enum ErreurConfig {
    Lecture(io::Error),
    LigneInvalide { numero: usize, contenu: String },
    CleManquante(&'static str),
    NombreInvalide(ParseIntError),
}

impl fmt::Display for ErreurConfig {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        match self {
            ErreurConfig::Lecture(e) => write!(f, "lecture du fichier impossible : {}", e),
            ErreurConfig::LigneInvalide { numero, contenu } => {
                write!(f, "ligne {} invalide : « {} »", numero, contenu)
            }
            ErreurConfig::CleManquante(cle) => write!(f, "clé obligatoire absente : {}", cle),
            ErreurConfig::NombreInvalide(e) => write!(f, "nombre invalide : {}", e),
        }
    }
}

impl Error for ErreurConfig {
    fn source(&self) -> Option<&(dyn Error + 'static)> {
        match self {
            ErreurConfig::Lecture(e) => Some(e),
            ErreurConfig::NombreInvalide(e) => Some(e),
            _ => None,
        }
    }
}

impl From<io::Error> for ErreurConfig {
    fn from(e: io::Error) -> Self {
        ErreurConfig::Lecture(e)
    }
}

impl From<ParseIntError> for ErreurConfig {
    fn from(e: ParseIntError) -> Self {
        ErreurConfig::NombreInvalide(e)
    }
}

struct Config {
    hote: String,
    port: u16,
}

fn analyser(texte: &str) -> Result<HashMap<String, String>, ErreurConfig> {
    let mut valeurs = HashMap::new();
    for (i, ligne) in texte.lines().enumerate() {
        let ligne = ligne.trim();
        if ligne.is_empty() || ligne.starts_with('#') {
            continue;
        }
        let (cle, valeur) = ligne.split_once('=').ok_or_else(|| ErreurConfig::LigneInvalide {
            numero: i + 1,
            contenu: ligne.to_string(),
        })?;
        valeurs.insert(cle.trim().to_string(), valeur.trim().to_string());
    }
    Ok(valeurs)
}

fn charger(chemin: &str) -> Result<Config, ErreurConfig> {
    let texte = fs::read_to_string(chemin)?;
    let valeurs = analyser(&texte)?;
    let hote = valeurs.get("hote").ok_or(ErreurConfig::CleManquante("hote"))?.clone();
    let port = valeurs
        .get("port")
        .ok_or(ErreurConfig::CleManquante("port"))?
        .parse::<u16>()?;
    Ok(Config { hote, port })
}

fn main() {
    match charger("app.conf") {
        Ok(config) => println!("Connexion à {}:{}", config.hote, config.port),
        Err(e) => {
            eprintln!("Erreur : {}", e);
            if let Some(cause) = e.source() {
                eprintln!("  cause : {}", cause);
            }
            std::process::exit(1);
        }
    }
}''',
    explanation:
        "Chaque échec possible a sa variante, avec les informations utiles pour le corriger : le numéro de la ligne fautive, le nom de la clé manquante. Grâce aux implémentations de From, l'opérateur ? convertit automatiquement les erreurs d'entrée-sortie et de conversion. Le code reste linéaire, sans match imbriqués. source() conserve l'erreur d'origine pour le diagnostic.",
    challenges: const [
      "Écrivez un test pour chaque variante d'erreur, en appelant analyser sur des textes construits à la main.",
      "Refusez le port 0 avec une nouvelle variante PortInvalide.",
      "Une fois le niveau 19 atteint, réécrivez ErreurConfig avec thiserror, et comparez la quantité de code.",
    ],
  ),
  ProjectItem(
    id: 'proj-09-json-reader',
    index: 10,
    title: "Inventaire persistant en JSON",
    difficulty: 3,
    recommendedLevel: 9,
    objective: "Charger un inventaire depuis un fichier JSON (ou partir de zéro s'il n'existe pas), le modifier, calculer sa valeur, puis le sauvegarder.",
    skills: const ['serde', 'derive', 'std::fs', 'Box<dyn Error>', 'Default'],
    steps: const [
      "Ajoutez serde = { version = \"1\", features = [\"derive\"] } et serde_json = \"1\" dans Cargo.toml.",
      "Définissez struct Article { nom, quantite, prix_centimes } et struct Inventaire { articles: Vec<Article> }, avec #[derive(Serialize, Deserialize)].",
      "Ajoutez #[derive(Default)] sur Inventaire pour obtenir un inventaire vide quand le fichier n'existe pas encore.",
      "Écrivez Inventaire::charger(chemin), qui lit et désérialise le fichier s'il existe.",
      "Écrivez sauvegarder(&self, chemin) avec serde_json::to_string_pretty, puis valeur_totale(&self) avec un itérateur.",
      "Dans main, ajoutez un article, sauvegardez, et lancez le programme plusieurs fois : l'inventaire doit grandir à chaque exécution.",
    ],
    hints: const [
      "Stockez les prix en centimes (entiers) : les flottants accumulent des erreurs d'arrondi sur les montants.",
      "Avec Box<dyn Error> comme type d'erreur, ? accepte aussi bien les erreurs io que les erreurs serde_json.",
      "Ok(serde_json::from_str(&texte)?) : le type à désérialiser est déduit du type de retour de la fonction.",
    ],
    solutionCode: r'''use serde::{Deserialize, Serialize};
use std::error::Error;
use std::fs;
use std::path::Path;

#[derive(Debug, Serialize, Deserialize)]
struct Article {
    nom: String,
    quantite: u32,
    prix_centimes: u64,
}

#[derive(Debug, Default, Serialize, Deserialize)]
struct Inventaire {
    articles: Vec<Article>,
}

impl Inventaire {
    fn charger(chemin: &Path) -> Result<Self, Box<dyn Error>> {
        if !chemin.exists() {
            return Ok(Inventaire::default());
        }
        let texte = fs::read_to_string(chemin)?;
        Ok(serde_json::from_str(&texte)?)
    }

    fn sauvegarder(&self, chemin: &Path) -> Result<(), Box<dyn Error>> {
        let json = serde_json::to_string_pretty(self)?;
        fs::write(chemin, json)?;
        Ok(())
    }

    fn valeur_totale(&self) -> u64 {
        self.articles
            .iter()
            .map(|a| a.quantite as u64 * a.prix_centimes)
            .sum()
    }
}

fn main() -> Result<(), Box<dyn Error>> {
    let chemin = Path::new("inventaire.json");
    let mut inventaire = Inventaire::charger(chemin)?;

    inventaire.articles.push(Article {
        nom: "Clavier".into(),
        quantite: 3,
        prix_centimes: 4_990,
    });
    inventaire.sauvegarder(chemin)?;

    println!(
        "{} article(s), valeur totale : {:.2} €",
        inventaire.articles.len(),
        inventaire.valeur_totale() as f64 / 100.0
    );
    Ok(())
}''',
    explanation:
        "Les macros derive de serde génèrent tout le code de conversion à la compilation : il suffit de décrire ses données avec des structs. main renvoie un Result, et ? propage proprement toute erreur de lecture, d'écriture ou de format, sans unwrap. Le même code fonctionne au premier lancement, sans fichier, grâce à Default.",
    challenges: const [
      "Ajoutez des sous-commandes (ajouter, retirer, lister) lues depuis les arguments.",
      "Produisez des clés JSON en camelCase avec #[serde(rename_all = \"camelCase\")], sans renommer les champs Rust.",
      "Rendez l'écriture sûre : écrivez d'abord dans inventaire.json.tmp, puis renommez-le avec fs::rename, pour ne jamais laisser un fichier à moitié écrit.",
    ],
  ),
];
