import '../../domain/models/project_item.dart';

/// Les 15 mini-projets progressifs de RustForge Academy.
final projectsCatalog = <ProjectItem>[
  ProjectItem(
    id: 'proj-01-hello-rust',
    index: 1,
    title: 'Hello Rust',
    difficulty: 1,
    objective: 'Écrire, compiler et exécuter votre tout premier programme Rust avec Cargo.',
    skills: const ['fn main', 'println!', 'Cargo'],
    steps: const [
      'Créez un nouveau projet avec `cargo new hello_rust`.',
      'Ouvrez src/main.rs et modifiez le message affiché.',
      'Ajoutez une deuxième ligne println! avec votre prénom.',
      'Lancez `cargo run` et vérifiez la sortie.',
    ],
    hints: const [
      'println! accepte plusieurs arguments : println!("{} {}", a, b).',
      'N\'oubliez pas le point-virgule à la fin de chaque instruction.',
    ],
    solutionCode: 'fn main() {\n'
        '    println!("Bienvenue dans RustForge Academy !");\n'
        '    println!("Ce programme a été écrit par un futur artisan Rust.");\n'
        '}',
    explanation:
        'Ce premier projet valide votre environnement (rustup, Cargo) et la boucle de base : '
        'écrire, compiler, exécuter. println! reste l\'outil de débogage le plus utilisé au quotidien.',
  ),
  ProjectItem(
    id: 'proj-02-calculatrice',
    index: 2,
    title: 'Calculatrice CLI',
    difficulty: 1,
    objective: 'Construire une calculatrice qui lit deux nombres et un opérateur depuis les arguments.',
    skills: const ['variables', 'match', 'types scalaires', 'parse()'],
    steps: const [
      'Récupérez les arguments avec std::env::args().',
      'Convertissez les deux nombres avec .parse::<f64>().',
      'Utilisez un match sur l\'opérateur ("+", "-", "*", "/") pour calculer le résultat.',
      'Gérez le cas de la division par zéro.',
    ],
    hints: const [
      'std::env::args() inclut le nom du programme en premier argument (index 0).',
      'parse() retourne un Result : utilisez .expect() ou un match pour le débogage.',
    ],
    solutionCode: 'use std::env;\n\n'
        'fn main() {\n'
        '    let args: Vec<String> = env::args().collect();\n'
        '    let a: f64 = args[1].parse().expect("nombre invalide");\n'
        '    let op = &args[2];\n'
        '    let b: f64 = args[3].parse().expect("nombre invalide");\n\n'
        '    let resultat = match op.as_str() {\n'
        '        "+" => a + b,\n'
        '        "-" => a - b,\n'
        '        "*" => a * b,\n'
        '        "/" if b != 0.0 => a / b,\n'
        '        "/" => { println!("Erreur : division par zéro"); return; }\n'
        '        _ => { println!("Opérateur inconnu"); return; }\n'
        '    };\n'
        '    println!("Résultat : {}", resultat);\n'
        '}',
    explanation:
        'Ce projet met en pratique les arguments CLI, le parsing, et le match avec des gardes '
        '(if b != 0.0), une construction très idiomatique en Rust.',
  ),
  ProjectItem(
    id: 'proj-03-convertisseur',
    index: 3,
    title: 'Convertisseur Celsius / Fahrenheit',
    difficulty: 1,
    objective: 'Écrire des fonctions pures de conversion de température dans les deux sens.',
    skills: const ['fonctions', 'types flottants', 'tests unitaires'],
    steps: const [
      'Écrivez une fonction celsius_vers_fahrenheit(c: f64) -> f64.',
      'Écrivez la fonction inverse fahrenheit_vers_celsius(f: f64) -> f64.',
      'Ajoutez un module de tests avec #[cfg(test)] pour vérifier vos formules.',
    ],
    hints: const [
      '°F = °C * 9/5 + 32',
      'Utilisez assert!( (resultat - attendu).abs() < 0.01 ) pour comparer des flottants.',
    ],
    solutionCode: 'fn celsius_vers_fahrenheit(c: f64) -> f64 {\n'
        '    c * 9.0 / 5.0 + 32.0\n'
        '}\n\n'
        'fn fahrenheit_vers_celsius(f: f64) -> f64 {\n'
        '    (f - 32.0) * 5.0 / 9.0\n'
        '}\n\n'
        'fn main() {\n'
        '    println!("0°C = {}°F", celsius_vers_fahrenheit(0.0));\n'
        '    println!("100°C = {}°F", celsius_vers_fahrenheit(100.0));\n'
        '}\n\n'
        '#[cfg(test)]\n'
        'mod tests {\n'
        '    use super::*;\n\n'
        '    #[test]\n'
        '    fn zero_celsius() {\n'
        '        assert_eq!(celsius_vers_fahrenheit(0.0), 32.0);\n'
        '    }\n'
        '}',
    explanation:
        'Un excellent premier contact avec les tests unitaires Rust : le module tests, annoté '
        '#[cfg(test)], n\'est compilé que lors de `cargo test`.',
  ),
  ProjectItem(
    id: 'proj-04-devinette',
    index: 4,
    title: 'Jeu de devinette',
    difficulty: 2,
    objective: 'Faire deviner un nombre secret généré aléatoirement, avec des indices plus/moins.',
    skills: const ['loop', 'match', 'Result', 'crate externe (rand)'],
    steps: const [
      'Ajoutez la dépendance rand dans Cargo.toml.',
      'Générez un nombre secret entre 1 et 100.',
      'Dans une boucle loop, lisez une saisie utilisateur et comparez-la au secret.',
      'Affichez "Trop grand", "Trop petit" ou "Gagné !" selon le cas, avec std::cmp::Ordering.',
    ],
    hints: const [
      'rand::thread_rng().gen_range(1..=100) génère un nombre aléatoire inclusif.',
      'secret.cmp(&essai) retourne un Ordering (Less, Greater, Equal) idéal pour un match.',
    ],
    solutionCode: 'use std::cmp::Ordering;\n'
        'use std::io;\n'
        'use rand::Rng;\n\n'
        'fn main() {\n'
        '    let secret = rand::thread_rng().gen_range(1..=100);\n\n'
        '    loop {\n'
        '        let mut saisie = String::new();\n'
        '        io::stdin().read_line(&mut saisie).expect("lecture impossible");\n'
        '        let essai: u32 = match saisie.trim().parse() {\n'
        '            Ok(n) => n,\n'
        '            Err(_) => continue,\n'
        '        };\n\n'
        '        match essai.cmp(&secret) {\n'
        '            Ordering::Less => println!("Trop petit !"),\n'
        '            Ordering::Greater => println!("Trop grand !"),\n'
        '            Ordering::Equal => { println!("Gagné !"); break; }\n'
        '        }\n'
        '    }\n'
        '}',
    explanation:
        'Ce classique du tutoriel Rust officiel combine boucle infinie, gestion d\'erreurs de '
        'parsing avec continue, et pattern matching sur un Ordering.',
  ),
  ProjectItem(
    id: 'proj-05-mot-de-passe',
    index: 5,
    title: 'Générateur de mot de passe',
    difficulty: 2,
    objective: 'Générer un mot de passe aléatoire selon une longueur et un jeu de caractères choisis.',
    skills: const ['Vec<char>', 'iterators', 'closures', 'crate rand'],
    steps: const [
      'Définissez un Vec<char> contenant les caractères autorisés (lettres, chiffres, symboles).',
      'Utilisez (0..longueur).map(|_| ..).collect() pour générer les caractères un par un.',
      'Assemblez le résultat en une String.',
      'Permettez de choisir la longueur via un argument CLI.',
    ],
    hints: const [
      'rand::thread_rng().gen_range(0..jeu.len()) choisit un index aléatoire dans le jeu de caractères.',
      '.collect::<String>() fonctionne directement sur un itérateur de char.',
    ],
    solutionCode: 'use rand::Rng;\n\n'
        'fn generer_mot_de_passe(longueur: usize) -> String {\n'
        '    let jeu: Vec<char> = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%"\n'
        '        .chars()\n'
        '        .collect();\n'
        '    let mut rng = rand::thread_rng();\n'
        '    (0..longueur)\n'
        '        .map(|_| jeu[rng.gen_range(0..jeu.len())])\n'
        '        .collect()\n'
        '}\n\n'
        'fn main() {\n'
        '    println!("{}", generer_mot_de_passe(16));\n'
        '}',
    explanation:
        'Un bon exercice sur les chaînes d\'itérateurs : map + collect remplacent avantageusement '
        'une boucle for avec accumulation manuelle.',
  ),
  ProjectItem(
    id: 'proj-06-gestionnaire-taches',
    index: 6,
    title: 'Gestionnaire de tâches CLI',
    difficulty: 2,
    objective: 'Créer un gestionnaire de tâches en mémoire avec ajout, listage et complétion.',
    skills: const ['struct', 'Vec<T>', 'enum', 'impl'],
    steps: const [
      'Définissez une struct Tache { titre: String, terminee: bool }.',
      'Créez une struct Gestionnaire { taches: Vec<Tache> } avec des méthodes ajouter/terminer/lister.',
      'Implémentez un petit menu en boucle pour interagir avec l\'utilisateur.',
    ],
    hints: const [
      'impl Gestionnaire { fn ajouter(&mut self, titre: String) { .. } }',
      'Utilisez l\'index dans le Vec pour retrouver et modifier une tâche précise.',
    ],
    solutionCode: 'struct Tache {\n'
        '    titre: String,\n'
        '    terminee: bool,\n'
        '}\n\n'
        'struct Gestionnaire {\n'
        '    taches: Vec<Tache>,\n'
        '}\n\n'
        'impl Gestionnaire {\n'
        '    fn nouveau() -> Self {\n'
        '        Gestionnaire { taches: Vec::new() }\n'
        '    }\n\n'
        '    fn ajouter(&mut self, titre: &str) {\n'
        '        self.taches.push(Tache { titre: titre.to_string(), terminee: false });\n'
        '    }\n\n'
        '    fn terminer(&mut self, index: usize) {\n'
        '        if let Some(tache) = self.taches.get_mut(index) {\n'
        '            tache.terminee = true;\n'
        '        }\n'
        '    }\n\n'
        '    fn lister(&self) {\n'
        '        for (i, t) in self.taches.iter().enumerate() {\n'
        '            let etat = if t.terminee { "x" } else { " " };\n'
        '            println!("[{}] {} {}", etat, i, t.titre);\n'
        '        }\n'
        '    }\n'
        '}\n\n'
        'fn main() {\n'
        '    let mut g = Gestionnaire::nouveau();\n'
        '    g.ajouter("Apprendre l\'ownership");\n'
        '    g.ajouter("Apprendre les lifetimes");\n'
        '    g.terminer(0);\n'
        '    g.lister();\n'
        '}',
    explanation:
        'Premier vrai projet orienté-objet à la Rust : struct + impl + méthodes avec &mut self '
        'pour modifier l\'état, et .get_mut() pour un accès sûr par index.',
  ),
  ProjectItem(
    id: 'proj-07-analyseur-texte',
    index: 7,
    title: 'Analyseur de texte',
    difficulty: 3,
    objective: 'Analyser un texte : nombre de mots, fréquence des mots, mot le plus long.',
    skills: const ['HashMap', 'String', 'iterators', 'closures'],
    steps: const [
      'Découpez le texte en mots avec .split_whitespace().',
      'Comptez la fréquence de chaque mot dans une HashMap<String, u32>.',
      'Trouvez le mot le plus fréquent et le mot le plus long avec max_by_key.',
    ],
    hints: const [
      '*compteur.entry(mot.to_string()).or_insert(0) += 1; est le pattern idiomatique de comptage.',
      '.max_by_key(|(_, count)| **count) trouve l\'entrée avec le plus grand compteur.',
    ],
    solutionCode: 'use std::collections::HashMap;\n\n'
        'fn main() {\n'
        '    let texte = "rust est rapide rust est sûr rust est moderne";\n'
        '    let mut frequences: HashMap<&str, u32> = HashMap::new();\n\n'
        '    for mot in texte.split_whitespace() {\n'
        '        *frequences.entry(mot).or_insert(0) += 1;\n'
        '    }\n\n'
        '    let plus_frequent = frequences.iter().max_by_key(|(_, count)| **count);\n'
        '    println!("{:?}", plus_frequent);\n\n'
        '    let plus_long = texte.split_whitespace().max_by_key(|mot| mot.len());\n'
        '    println!("Mot le plus long : {:?}", plus_long);\n'
        '}',
    explanation:
        'entry().or_insert() est LE pattern à connaître pour tout comptage avec HashMap : il '
        'évite une double recherche (vérifier l\'existence puis insérer/modifier).',
  ),
  ProjectItem(
    id: 'proj-08-carnet-adresses',
    index: 8,
    title: 'Carnet d\'adresses',
    difficulty: 3,
    objective: 'Gérer des contacts (ajout, recherche, suppression) avec une structure de données adaptée.',
    skills: const ['struct', 'HashMap', 'Option<T>', 'Result<T, E>'],
    steps: const [
      'Définissez struct Contact { nom: String, telephone: String, email: String }.',
      'Stockez les contacts dans HashMap<String, Contact> (clé = nom).',
      'Implémentez ajouter (retourne Result pour refuser les doublons) et rechercher (retourne Option<&Contact>).',
    ],
    hints: const [
      'HashMap::contains_key permet de détecter un doublon avant insertion.',
      'Retournez Err(String) avec un message clair en cas de doublon.',
    ],
    solutionCode: 'use std::collections::HashMap;\n\n'
        '#[derive(Debug)]\n'
        'struct Contact {\n'
        '    telephone: String,\n'
        '    email: String,\n'
        '}\n\n'
        'struct Carnet {\n'
        '    contacts: HashMap<String, Contact>,\n'
        '}\n\n'
        'impl Carnet {\n'
        '    fn ajouter(&mut self, nom: &str, telephone: &str, email: &str) -> Result<(), String> {\n'
        '        if self.contacts.contains_key(nom) {\n'
        '            return Err(format!("{} existe déjà", nom));\n'
        '        }\n'
        '        self.contacts.insert(\n'
        '            nom.to_string(),\n'
        '            Contact { telephone: telephone.to_string(), email: email.to_string() },\n'
        '        );\n'
        '        Ok(())\n'
        '    }\n\n'
        '    fn rechercher(&self, nom: &str) -> Option<&Contact> {\n'
        '        self.contacts.get(nom)\n'
        '    }\n'
        '}',
    explanation:
        'Ce projet illustre la différence d\'usage entre Result (l\'ajout peut échouer, c\'est '
        'une vraie erreur métier) et Option (la recherche peut légitimement ne rien trouver).',
  ),
  ProjectItem(
    id: 'proj-09-json-reader',
    index: 9,
    title: 'Lecteur/écrivain JSON',
    difficulty: 3,
    objective: 'Sérialiser et désérialiser une struct Rust en JSON avec serde.',
    skills: const ['serde', 'derive', 'std::fs', 'Result<T, E>'],
    steps: const [
      'Ajoutez serde et serde_json dans Cargo.toml.',
      'Annotez votre struct avec #[derive(Serialize, Deserialize)].',
      'Écrivez le JSON dans un fichier avec std::fs::write et serde_json::to_string_pretty.',
      'Relisez et désérialisez le fichier avec serde_json::from_str.',
    ],
    hints: const [
      'serde_json::to_string_pretty(&valeur) retourne un Result<String, Error>.',
      'std::fs::read_to_string(chemin) lit tout un fichier en une seule String.',
    ],
    solutionCode: 'use serde::{Deserialize, Serialize};\n'
        'use std::fs;\n\n'
        '#[derive(Serialize, Deserialize, Debug)]\n'
        'struct Configuration {\n'
        '    nom: String,\n'
        '    version: u32,\n'
        '}\n\n'
        'fn main() -> Result<(), Box<dyn std::error::Error>> {\n'
        '    let config = Configuration { nom: "RustForge".into(), version: 1 };\n'
        '    let json = serde_json::to_string_pretty(&config)?;\n'
        '    fs::write("config.json", &json)?;\n\n'
        '    let contenu = fs::read_to_string("config.json")?;\n'
        '    let relu: Configuration = serde_json::from_str(&contenu)?;\n'
        '    println!("{:?}", relu);\n'
        '    Ok(())\n'
        '}',
    explanation:
        'fn main() -> Result<..> avec l\'opérateur ? est le pattern professionnel pour gérer '
        'proprement les erreurs d\'I/O et de sérialisation sans unwrap() en cascade.',
  ),
  ProjectItem(
    id: 'proj-10-explorateur-fichiers',
    index: 10,
    title: 'Explorateur de fichiers',
    difficulty: 3,
    objective: 'Lister récursivement le contenu d\'un dossier avec taille des fichiers.',
    skills: const ['std::fs', 'Path/PathBuf', 'récursion', 'Result<T, E>'],
    steps: const [
      'Utilisez std::fs::read_dir(chemin) pour lister les entrées d\'un dossier.',
      'Pour chaque entrée, distinguez fichier et sous-dossier avec .is_dir().',
      'Appelez récursivement votre fonction pour les sous-dossiers.',
    ],
    hints: const [
      'entry?.path() retourne un PathBuf ; .metadata()?.len() donne la taille en octets.',
      'Une fonction récursive doit retourner Result<(), io::Error> et propager avec ?.',
    ],
    solutionCode: 'use std::fs;\n'
        'use std::io;\n'
        'use std::path::Path;\n\n'
        'fn explorer(chemin: &Path, profondeur: usize) -> io::Result<()> {\n'
        '    for entree in fs::read_dir(chemin)? {\n'
        '        let entree = entree?;\n'
        '        let path = entree.path();\n'
        '        let indent = "  ".repeat(profondeur);\n'
        '        if path.is_dir() {\n'
        '            println!("{}[dir] {}", indent, path.display());\n'
        '            explorer(&path, profondeur + 1)?;\n'
        '        } else {\n'
        '            let taille = entree.metadata()?.len();\n'
        '            println!("{}{} ({} octets)", indent, path.display(), taille);\n'
        '        }\n'
        '    }\n'
        '    Ok(())\n'
        '}\n\n'
        'fn main() -> io::Result<()> {\n'
        '    explorer(Path::new("."), 0)\n'
        '}',
    explanation:
        'La récursion combinée à l\'opérateur ? donne un code très lisible malgré la complexité '
        '(parcours d\'arbre + gestion d\'erreurs I/O potentielles à chaque niveau).',
  ),
  ProjectItem(
    id: 'proj-11-gestion-erreurs',
    index: 11,
    title: 'Application avec gestion d\'erreurs personnalisée',
    difficulty: 4,
    objective: 'Définir un enum d\'erreurs métier et l\'utiliser à travers plusieurs fonctions.',
    skills: const ['enum', 'impl Display/Error', 'opérateur ?', 'From'],
    steps: const [
      'Définissez enum ErreurApp { FichierIntrouvable, DonneesInvalides(String) }.',
      'Implémentez std::fmt::Display et std::error::Error pour ErreurApp.',
      'Implémentez From<std::io::Error> for ErreurApp pour que ? convertisse automatiquement.',
    ],
    hints: const [
      'impl std::fmt::Display permet d\'afficher l\'erreur avec {}.',
      'impl From<io::Error> for ErreurApp rend ? utilisable directement sur du code I/O standard.',
    ],
    solutionCode: 'use std::fmt;\n\n'
        '#[derive(Debug)]\n'
        'enum ErreurApp {\n'
        '    FichierIntrouvable,\n'
        '    DonneesInvalides(String),\n'
        '}\n\n'
        'impl fmt::Display for ErreurApp {\n'
        '    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {\n'
        '        match self {\n'
        '            ErreurApp::FichierIntrouvable => write!(f, "fichier introuvable"),\n'
        '            ErreurApp::DonneesInvalides(msg) => write!(f, "données invalides : {}", msg),\n'
        '        }\n'
        '    }\n'
        '}\n\n'
        'impl std::error::Error for ErreurApp {}\n\n'
        'impl From<std::io::Error> for ErreurApp {\n'
        '    fn from(_: std::io::Error) -> Self {\n'
        '        ErreurApp::FichierIntrouvable\n'
        '    }\n'
        '}',
    explanation:
        'Ce projet est la base de toute gestion d\'erreurs professionnelle en Rust : un type '
        'd\'erreur métier explicite, qui reste compatible avec ? grâce à From.',
  ),
  ProjectItem(
    id: 'proj-12-api-simple',
    index: 12,
    title: 'API HTTP simple',
    difficulty: 4,
    objective: 'Construire une API REST minimale (GET/POST) avec un framework web async.',
    skills: const ['async/await', 'Tokio', 'serde', 'routing'],
    steps: const [
      'Ajoutez axum et tokio dans Cargo.toml.',
      'Définissez une route GET /sante qui retourne "OK".',
      'Définissez une route POST /taches qui reçoit un JSON et retourne un statut.',
      'Lancez le serveur avec #[tokio::main].',
    ],
    hints: const [
      'Router::new().route("/sante", get(handler)) est le point de départ typique avec axum.',
      'Un handler async fn peut prendre Json<T> en paramètre pour désérialiser automatiquement le corps.',
    ],
    solutionCode: 'use axum::{routing::get, Router, Json};\n'
        'use serde::Deserialize;\n\n'
        '#[derive(Deserialize)]\n'
        'struct NouvelleTache {\n'
        '    titre: String,\n'
        '}\n\n'
        'async fn sante() -> &\'static str {\n'
        '    "OK"\n'
        '}\n\n'
        'async fn creer_tache(Json(payload): Json<NouvelleTache>) -> String {\n'
        '    format!("Tâche créée : {}", payload.titre)\n'
        '}\n\n'
        '#[tokio::main]\n'
        'async fn main() {\n'
        '    let app = Router::new().route("/sante", get(sante));\n'
        '    let listener = tokio::net::TcpListener::bind("127.0.0.1:3000").await.unwrap();\n'
        '    axum::serve(listener, app).await.unwrap();\n'
        '}',
    explanation:
        'Ce projet illustre comment Rust asynchrone (Tokio) et un framework comme axum permettent '
        'de construire des API robustes et très performantes avec relativement peu de code.',
  ),
  ProjectItem(
    id: 'proj-13-sqlite',
    index: 13,
    title: 'Petite application avec SQLite',
    difficulty: 4,
    objective: 'Stocker et interroger des données persistantes dans une base SQLite locale.',
    skills: const ['rusqlite', 'Result<T, E>', 'struct', 'requêtes SQL'],
    steps: const [
      'Ajoutez rusqlite (feature "bundled") dans Cargo.toml.',
      'Créez une connexion et une table utilisateurs au démarrage.',
      'Insérez des lignes avec des requêtes paramétrées (jamais de concaténation de String !).',
      'Lisez les lignes avec query_map et désérialisez-les en struct.',
    ],
    hints: const [
      'Toujours utiliser des paramètres liés (?1, ?2) plutôt que du format!() dans le SQL, pour éviter toute injection.',
      'conn.query_map(params, |row| Ok(Struct { .. }))?.collect() reconstruit un Vec<Struct>.',
    ],
    solutionCode: 'use rusqlite::{Connection, Result, params};\n\n'
        'struct Utilisateur { id: i32, nom: String }\n\n'
        'fn main() -> Result<()> {\n'
        '    let conn = Connection::open("app.db")?;\n'
        '    conn.execute(\n'
        '        "CREATE TABLE IF NOT EXISTS utilisateurs (id INTEGER PRIMARY KEY, nom TEXT NOT NULL)",\n'
        '        [],\n'
        '    )?;\n'
        '    conn.execute("INSERT INTO utilisateurs (nom) VALUES (?1)", params!["Ada"])?;\n\n'
        '    let mut stmt = conn.prepare("SELECT id, nom FROM utilisateurs")?;\n'
        '    let utilisateurs = stmt.query_map([], |row| {\n'
        '        Ok(Utilisateur { id: row.get(0)?, nom: row.get(1)? })\n'
        '    })?;\n\n'
        '    for u in utilisateurs {\n'
        '        let u = u?;\n'
        '        println!("{}: {}", u.id, u.nom);\n'
        '    }\n'
        '    Ok(())\n'
        '}',
    explanation:
        'Les requêtes paramétrées (params![..]) ne sont pas qu\'une bonne pratique : elles rendent '
        'l\'injection SQL structurellement impossible, exactement comme l\'ownership rend les data races impossibles.',
  ),
  ProjectItem(
    id: 'proj-14-cli-arguments',
    index: 14,
    title: 'Outil CLI avec arguments structurés',
    difficulty: 4,
    objective: 'Construire un outil en ligne de commande avec sous-commandes et options, façon grep simplifié.',
    skills: const ['clap', 'derive', 'std::fs', 'iterators'],
    steps: const [
      'Ajoutez clap (feature "derive") dans Cargo.toml.',
      'Définissez une struct Args avec #[derive(Parser)] : un motif et un chemin de fichier.',
      'Lisez le fichier ligne par ligne et affichez celles contenant le motif.',
      'Ajoutez une option --insensible-a-la-casse.',
    ],
    hints: const [
      '#[derive(Parser)] génère automatiquement le parsing des arguments et l\'aide --help.',
      'line.to_lowercase().contains(&motif.to_lowercase()) gère la casse insensible.',
    ],
    solutionCode: 'use clap::Parser;\n'
        'use std::fs;\n\n'
        '#[derive(Parser)]\n'
        'struct Args {\n'
        '    motif: String,\n'
        '    chemin: String,\n'
        '    #[arg(short, long)]\n'
        '    insensible_a_la_casse: bool,\n'
        '}\n\n'
        'fn main() {\n'
        '    let args = Args::parse();\n'
        '    let contenu = fs::read_to_string(&args.chemin).expect("lecture impossible");\n\n'
        '    for ligne in contenu.lines() {\n'
        '        let correspond = if args.insensible_a_la_casse {\n'
        '            ligne.to_lowercase().contains(&args.motif.to_lowercase())\n'
        '        } else {\n'
        '            ligne.contains(&args.motif)\n'
        '        };\n'
        '        if correspond {\n'
        '            println!("{}", ligne);\n'
        '        }\n'
        '    }\n'
        '}',
    explanation:
        'clap avec #[derive(Parser)] est la référence de l\'écosystème pour des CLI robustes, avec '
        'validation, messages d\'aide et gestion d\'erreurs générés automatiquement.',
  ),
  ProjectItem(
    id: 'proj-15-final',
    index: 15,
    title: 'Projet final professionnel : gestionnaire de bibliothèque',
    difficulty: 5,
    objective:
        'Combiner l\'ensemble des acquis de la formation dans une application structurée, testée et documentée.',
    skills: const [
      'architecture modulaire',
      'traits',
      'génériques',
      'gestion d\'erreurs custom',
      'sérialisation',
      'tests',
      'Cargo workspace',
    ],
    steps: const [
      'Modélisez Livre, Utilisateur et Emprunt en struct, avec un enum StatutEmprunt.',
      'Séparez le code en modules : modele, stockage (persistance JSON), service (logique métier).',
      'Définissez un type d\'erreur métier ErreurBibliotheque couvrant tous les cas d\'échec.',
      'Implémentez les opérations : ajouter un livre, emprunter, rendre, lister les emprunts en retard.',
      'Écrivez des tests unitaires pour chaque règle métier (ex. impossible d\'emprunter un livre déjà emprunté).',
      'Documentez les fonctions publiques avec /// et générez la doc avec cargo doc.',
    ],
    hints: const [
      'Un module par responsabilité (modele.rs, stockage.rs, service.rs) rend le projet lisible '
          'et facile à faire évoluer.',
      'Le service ne doit jamais manipuler directement le fichier JSON : il passe toujours par le module stockage.',
    ],
    solutionCode: '// src/modele.rs\n'
        '#[derive(Debug, Clone, serde::Serialize, serde::Deserialize)]\n'
        'pub struct Livre {\n'
        '    pub isbn: String,\n'
        '    pub titre: String,\n'
        '    pub emprunte: bool,\n'
        '}\n\n'
        '// src/service.rs\n'
        'use crate::modele::Livre;\n\n'
        '#[derive(Debug)]\n'
        'pub enum ErreurBibliotheque {\n'
        '    LivreIntrouvable,\n'
        '    DejaEmprunte,\n'
        '}\n\n'
        'pub struct Bibliotheque {\n'
        '    livres: Vec<Livre>,\n'
        '}\n\n'
        'impl Bibliotheque {\n'
        '    pub fn emprunter(&mut self, isbn: &str) -> Result<(), ErreurBibliotheque> {\n'
        '        let livre = self\n'
        '            .livres\n'
        '            .iter_mut()\n'
        '            .find(|l| l.isbn == isbn)\n'
        '            .ok_or(ErreurBibliotheque::LivreIntrouvable)?;\n'
        '        if livre.emprunte {\n'
        '            return Err(ErreurBibliotheque::DejaEmprunte);\n'
        '        }\n'
        '        livre.emprunte = true;\n'
        '        Ok(())\n'
        '    }\n'
        '}\n\n'
        '#[cfg(test)]\n'
        'mod tests {\n'
        '    use super::*;\n\n'
        '    #[test]\n'
        '    fn refuse_double_emprunt() {\n'
        '        let mut biblio = Bibliotheque {\n'
        '            livres: vec![Livre { isbn: "1".into(), titre: "Rust".into(), emprunte: true }],\n'
        '        };\n'
        '        assert!(matches!(biblio.emprunter("1"), Err(ErreurBibliotheque::DejaEmprunte)));\n'
        '    }\n'
        '}',
    explanation:
        'Ce projet final synthétise toute la formation : architecture modulaire propre, erreurs '
        'métier explicites, tests qui documentent le comportement attendu — exactement ce qu\'on '
        'attend d\'un code Rust production-ready.',
  ),
];
