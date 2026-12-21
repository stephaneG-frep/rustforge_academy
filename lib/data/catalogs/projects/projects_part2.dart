import '../../../domain/models/project_item.dart';

/// Projets 11 à 20 : des itérateurs jusqu'au projet final (niveaux 11 à 20).
final projectsPart2 = <ProjectItem>[
  ProjectItem(
    id: 'proj-statistiques-ventes',
    index: 11,
    title: "Statistiques de ventes avec des itérateurs",
    difficulty: 3,
    recommendedLevel: 11,
    objective: "Analyser un petit fichier CSV de ventes uniquement avec des chaînes d'itérateurs et des closures : lignes rejetées, total par produit, filtre paramétrable et moyenne glissante.",
    skills: const ['closures', 'filter_map', 'fold', 'windows', 'Fn en paramètre'],
    steps: const [
      "Définissez struct Vente { jour, produit, quantite, prix_centimes } avec une méthode montant().",
      "Écrivez analyser_ligne(&str) -> Option<Vente> : découpez sur les virgules et renvoyez None pour toute ligne mal formée.",
      "Construisez le Vec<Vente> avec lines().skip(1).filter_map(analyser_ligne), puis affichez le nombre de lignes rejetées.",
      "Calculez le chiffre d'affaires par produit avec fold et une HashMap, puis affichez-le du plus grand au plus petit.",
      "Écrivez total_si<F: Fn(&Vente) -> bool>(ventes, critere), et appelez-la avec une closure qui capture un seuil.",
      "Calculez le total de chaque jour, puis une moyenne glissante sur 2 jours avec windows(2).",
    ],
    hints: const [
      "filter_map applique une fonction qui renvoie une Option, et ne garde que les Some : parfait pour ignorer les lignes invalides.",
      "Dans analyser_ligne, champs[0].parse().ok()? quitte la fonction avec None dès qu'un champ ne se convertit pas.",
      "fold(HashMap::new(), |mut acc, v| { ...; acc }) : l'accumulateur doit être renvoyé à chaque tour.",
      "Avec filter(|&v| critere(v)), le motif &v retire une couche de référence : v est un &Vente.",
    ],
    solutionCode: r'''use std::collections::HashMap;

#[derive(Debug, Clone)]
struct Vente {
    jour: u32,
    produit: String,
    quantite: u32,
    prix_centimes: u32,
}

impl Vente {
    fn montant(&self) -> u64 {
        self.quantite as u64 * self.prix_centimes as u64
    }
}

fn analyser_ligne(ligne: &str) -> Option<Vente> {
    let champs: Vec<&str> = ligne.split(',').map(str::trim).collect();
    if champs.len() != 4 {
        return None;
    }
    Some(Vente {
        jour: champs[0].parse().ok()?,
        produit: champs[1].to_string(),
        quantite: champs[2].parse().ok()?,
        prix_centimes: champs[3].parse().ok()?,
    })
}

fn total_si<F>(ventes: &[Vente], critere: F) -> u64
where
    F: Fn(&Vente) -> bool,
{
    ventes.iter().filter(|&v| critere(v)).map(Vente::montant).sum()
}

fn main() {
    let csv = "jour,produit,quantite,prix_centimes
1,cafe,3,250
1,croissant,2,120
2,cafe,5,250
2,the,1,300
3,croissant,4,120
3,ligne cassée
4,cafe,2,250";

    let ventes: Vec<Vente> = csv.lines().skip(1).filter_map(analyser_ligne).collect();
    let rejetees = csv.lines().skip(1).count() - ventes.len();
    println!("{} ventes lues, {} ligne(s) rejetée(s)", ventes.len(), rejetees);

    let par_produit = ventes.iter().fold(HashMap::new(), |mut acc, v| {
        *acc.entry(v.produit.as_str()).or_insert(0u64) += v.montant();
        acc
    });
    let mut classement: Vec<(&str, u64)> = par_produit.into_iter().collect();
    classement.sort_by(|a, b| b.1.cmp(&a.1));
    for (produit, total) in &classement {
        println!("{:<10} {:>6.2} €", produit, *total as f64 / 100.0);
    }

    let seuil = 500;
    let gros_tickets = total_si(&ventes, |v| v.montant() >= seuil);
    println!("Ventes d'au moins 5 € : {:.2} €", gros_tickets as f64 / 100.0);

    let mut par_jour = vec![0u64; 4];
    for v in &ventes {
        par_jour[(v.jour - 1) as usize] += v.montant();
    }
    let moyennes: Vec<f64> = par_jour
        .windows(2)
        .map(|w| w.iter().sum::<u64>() as f64 / 2.0 / 100.0)
        .collect();
    println!("Moyenne glissante sur 2 jours (€) : {:?}", moyennes);
}''',
    explanation:
        "Le programme ne contient presque aucune variable mutable : chaque étape est une transformation d'itérateur, facile à relire et à tester séparément. total_si accepte n'importe quelle closure Fn(&Vente) -> bool : la closure |v| v.montant() >= seuil capture seuil par référence. Le critère de filtrage devient un paramètre comme un autre. En mode release, ces chaînes compilent en boucles aussi rapides qu'un code écrit à la main.",
    challenges: const [
      "Remplacez le découpage manuel par votre propre itérateur : une struct LecteurVentes qui implémente Iterator<Item = Vente>.",
      "Trouvez le jour au plus gros chiffre d'affaires avec enumerate et max_by_key.",
      "Lisez un vrai fichier CSV passé en argument, en gérant les guillemets avec le crate csv.",
    ],
  ),
  ProjectItem(
    id: 'proj-arbre-partage',
    index: 12,
    title: "Arborescence de fichiers avec Rc et Weak",
    difficulty: 4,
    recommendedLevel: 12,
    objective: "Modéliser une arborescence où chaque nœud connaît ses enfants et son parent, calculer les tailles et reconstruire les chemins, sans fuite mémoire.",
    skills: const ['Rc<T>', 'Weak<T>', 'RefCell<T>', 'récursion'],
    steps: const [
      "Définissez struct Noeud { nom, taille, parent: RefCell<Weak<Noeud>>, enfants: RefCell<Vec<Rc<Noeud>>> }.",
      "Écrivez Noeud::nouveau(nom, taille) -> Rc<Noeud>, avec un parent vide (Weak::new()).",
      "Écrivez ajouter_enfant(parent: &Rc<Noeud>, enfant: Rc<Noeud>) : l'enfant reçoit Rc::downgrade(parent), le parent ajoute l'enfant à sa liste.",
      "Écrivez taille_totale(&self), qui additionne récursivement la taille du nœud et celles de ses enfants.",
      "Écrivez chemin(&self), qui remonte les parents avec upgrade() pour produire un chemin comme projet/src/main.rs.",
      "Affichez l'arbre indenté, puis les compteurs Rc::strong_count et Rc::weak_count d'un nœud.",
    ],
    hints: const [
      "Si le parent était un Rc, parent et enfant se garderaient mutuellement en vie : ce cycle ne serait jamais libéré.",
      "upgrade() renvoie Option<Rc<Noeud>> : None si le parent a déjà été détruit.",
      "RefCell permet de modifier enfants et parent alors que le nœud est partagé par des Rc, qui ne donnent qu'un accès en lecture.",
      "Limitez la durée des borrow() et borrow_mut() : un emprunt resté actif provoque une panique au prochain borrow_mut().",
    ],
    solutionCode: r'''use std::cell::RefCell;
use std::rc::{Rc, Weak};

struct Noeud {
    nom: String,
    taille: u64,
    parent: RefCell<Weak<Noeud>>,
    enfants: RefCell<Vec<Rc<Noeud>>>,
}

impl Noeud {
    fn nouveau(nom: &str, taille: u64) -> Rc<Noeud> {
        Rc::new(Noeud {
            nom: nom.to_string(),
            taille,
            parent: RefCell::new(Weak::new()),
            enfants: RefCell::new(Vec::new()),
        })
    }

    fn ajouter_enfant(parent: &Rc<Noeud>, enfant: Rc<Noeud>) {
        *enfant.parent.borrow_mut() = Rc::downgrade(parent);
        parent.enfants.borrow_mut().push(enfant);
    }

    fn taille_totale(&self) -> u64 {
        self.taille
            + self
                .enfants
                .borrow()
                .iter()
                .map(|e| e.taille_totale())
                .sum::<u64>()
    }

    fn chemin(&self) -> String {
        match self.parent.borrow().upgrade() {
            Some(parent) => format!("{}/{}", parent.chemin(), self.nom),
            None => self.nom.clone(),
        }
    }

    fn afficher(&self, profondeur: usize) {
        println!("{}{} ({} o)", "  ".repeat(profondeur), self.nom, self.taille_totale());
        for enfant in self.enfants.borrow().iter() {
            enfant.afficher(profondeur + 1);
        }
    }
}

fn main() {
    let racine = Noeud::nouveau("projet", 0);
    let src = Noeud::nouveau("src", 0);
    let main_rs = Noeud::nouveau("main.rs", 1200);

    Noeud::ajouter_enfant(&src, Rc::clone(&main_rs));
    Noeud::ajouter_enfant(&src, Noeud::nouveau("lib.rs", 3400));
    Noeud::ajouter_enfant(&racine, src);
    Noeud::ajouter_enfant(&racine, Noeud::nouveau("Cargo.toml", 300));

    racine.afficher(0);
    println!("Chemin : {}", main_rs.chemin());
    println!(
        "main.rs : {} référence(s) forte(s), {} faible(s)",
        Rc::strong_count(&main_rs),
        Rc::weak_count(&main_rs)
    );
}''',
    explanation:
        "Les enfants sont possédés (Rc) : un nœud vit tant que son parent existe. Le lien vers le parent est faible (Weak) : il ne garde pas le parent en vie, ce qui évite un cycle de références que Rc ne saurait jamais libérer. main.rs a 2 références fortes (la variable main_rs et la liste d'enfants de src) et aucune faible, car personne ne le désigne comme parent. Le programme affiche projet (4900 o), puis l'arbre indenté et le chemin projet/src/main.rs.",
    challenges: const [
      "Écrivez rechercher(&Rc<Noeud>, nom) -> Option<Rc<Noeud>>, qui parcourt tout l'arbre.",
      "Retirez src de la racine, détruisez la variable racine, et vérifiez que le chemin de main.rs devient simplement « src/main.rs », puis « main.rs ».",
      "Rendez le nom modifiable avec un RefCell<String>, et ajoutez une méthode renommer(&self, nouveau).",
    ],
  ),
  ProjectItem(
    id: 'proj-compteur-parallele',
    index: 13,
    title: "Compteur de mots parallèle",
    difficulty: 4,
    recommendedLevel: 13,
    objective: "Découper un texte en blocs, compter les mots de chaque bloc dans un thread séparé, puis fusionner les résultats reçus par un canal.",
    skills: const ['thread::spawn', 'mpsc', 'move', 'HashMap', 'chunks'],
    steps: const [
      "Écrivez compter(texte: &str) -> HashMap<String, usize>, la version séquentielle, qui servira aussi de référence.",
      "Dans compter_en_parallele(texte, nb_threads), découpez les lignes en nb_threads blocs avec chunks.",
      "Pour chaque bloc, créez une String possédée avec join, clonez l'émetteur tx, et lancez un thread avec une closure move.",
      "Chaque thread compte son bloc et envoie sa HashMap dans le canal.",
      "Détruisez l'émetteur d'origine avec drop(tx), puis fusionnez les résultats partiels reçus dans une seule HashMap.",
      "Vérifiez avec assert_eq! que les versions parallèle et séquentielle donnent exactement le même résultat.",
    ],
    hints: const [
      "Un thread lancé avec spawn peut survivre à la fonction : il ne peut pas emprunter le texte, il faut lui envoyer une copie possédée de son bloc.",
      "La boucle for partiel in rx ne s'arrête que quand tous les émetteurs sont détruits : sans drop(tx), elle attend indéfiniment.",
      "len.div_ceil(n) arrondit la division au supérieur, pour que tous les blocs tiennent dans n threads.",
      "Pour mesurer un gain réel, utilisez un gros texte et compilez avec --release.",
    ],
    solutionCode: r'''use std::collections::HashMap;
use std::sync::mpsc;
use std::thread;

fn compter(texte: &str) -> HashMap<String, usize> {
    let mut compteur = HashMap::new();
    for mot in texte.split_whitespace() {
        let mot = mot
            .trim_matches(|c: char| !c.is_alphanumeric())
            .to_lowercase();
        if !mot.is_empty() {
            *compteur.entry(mot).or_insert(0) += 1;
        }
    }
    compteur
}

fn compter_en_parallele(texte: &str, nb_threads: usize) -> HashMap<String, usize> {
    let lignes: Vec<&str> = texte.lines().collect();
    let taille_bloc = lignes.len().div_ceil(nb_threads).max(1);
    let (tx, rx) = mpsc::channel();

    for bloc in lignes.chunks(taille_bloc) {
        let bloc = bloc.join("\n");
        let tx = tx.clone();
        thread::spawn(move || {
            tx.send(compter(&bloc)).unwrap();
        });
    }
    drop(tx);

    let mut total = HashMap::new();
    for partiel in rx {
        for (mot, n) in partiel {
            *total.entry(mot).or_insert(0) += n;
        }
    }
    total
}

fn main() {
    let texte = "Rust est rapide.\nRust est sûr.\nLes threads Rust sont sûrs.\nLe compilateur veille.";
    let resultat = compter_en_parallele(texte, 2);
    assert_eq!(resultat, compter(texte));

    let mut classement: Vec<(String, usize)> = resultat.into_iter().collect();
    classement.sort_by(|a, b| b.1.cmp(&a.1).then(a.0.cmp(&b.0)));
    for (mot, n) in classement.iter().take(3) {
        println!("{} : {}", mot, n);
    }
}''',
    explanation:
        "Chaque thread travaille sur ses propres données et ne partage rien : aucun verrou n'est nécessaire, et le compilateur garantit l'absence de course de données. Les résultats partiels transitent par le canal, puis main les fusionne. L'assert_eq! final compare la version parallèle à la version séquentielle, une bonne habitude pour tout code concurrent. Le programme affiche rust : 3, est : 2, puis compilateur : 1.",
    challenges: const [
      "Comptez les mots de plusieurs fichiers passés en arguments, avec un thread par fichier.",
      "Écrivez une seconde version qui partage une Arc<Mutex<HashMap>> entre les threads, et comparez les temps sur un gros texte.",
      "Réécrivez compter_en_parallele avec thread::scope : les threads peuvent alors emprunter les lignes sans les copier.",
    ],
  ),
  ProjectItem(
    id: 'proj-12-api-simple',
    index: 14,
    title: "API HTTP de tâches",
    difficulty: 4,
    recommendedLevel: 14,
    objective: "Construire une API REST asynchrone avec axum : un point de santé, la liste des tâches et la création d'une tâche validée, avec un état partagé entre les requêtes.",
    skills: const ['async/await', 'Tokio', 'axum', 'serde', 'Arc<Mutex<T>>'],
    steps: const [
      "Ajoutez axum = \"0.8\", tokio = { version = \"1\", features = [\"full\"] } et serde (avec la feature derive) dans Cargo.toml.",
      "Définissez Tache (Serialize) et NouvelleTache (Deserialize), puis un état partagé Etat { taches: Arc<Mutex<Vec<Tache>>> } qui dérive Clone.",
      "Écrivez le handler GET /sante, qui renvoie simplement \"OK\".",
      "Écrivez GET /taches, qui renvoie la liste en JSON, et POST /taches, qui crée une tâche et répond 201 Created.",
      "Refusez un titre vide avec 400 Bad Request et un message explicatif.",
      "Assemblez le Router, lancez le serveur avec #[tokio::main], puis testez avec curl.",
    ],
    hints: const [
      "State(etat): State<Etat> donne accès à l'état partagé ; Json(entree): Json<NouvelleTache> désérialise le corps de la requête.",
      "Un handler peut renvoyer Result<(StatusCode, Json<T>), (StatusCode, String)> : axum transforme chaque cas en réponse HTTP.",
      "Ne gardez jamais un MutexGuard de std pendant un .await : le handler ne serait plus Send. Ici, aucun .await n'a lieu pendant le verrouillage.",
      "Testez la création avec : curl -X POST -H \"Content-Type: application/json\" -d '{\"titre\":\"Apprendre axum\"}' http://127.0.0.1:3000/taches",
    ],
    solutionCode: r'''use axum::{extract::State, http::StatusCode, routing::get, Json, Router};
use serde::{Deserialize, Serialize};
use std::sync::{Arc, Mutex};

#[derive(Clone, Serialize)]
struct Tache {
    id: u32,
    titre: String,
    terminee: bool,
}

#[derive(Deserialize)]
struct NouvelleTache {
    titre: String,
}

#[derive(Clone, Default)]
struct Etat {
    taches: Arc<Mutex<Vec<Tache>>>,
}

async fn sante() -> &'static str {
    "OK"
}

async fn lister(State(etat): State<Etat>) -> Json<Vec<Tache>> {
    let taches = etat.taches.lock().unwrap();
    Json(taches.clone())
}

async fn creer(
    State(etat): State<Etat>,
    Json(entree): Json<NouvelleTache>,
) -> Result<(StatusCode, Json<Tache>), (StatusCode, String)> {
    let titre = entree.titre.trim();
    if titre.is_empty() {
        return Err((StatusCode::BAD_REQUEST, "le titre est vide".to_string()));
    }

    let mut taches = etat.taches.lock().unwrap();
    let tache = Tache {
        id: taches.len() as u32 + 1,
        titre: titre.to_string(),
        terminee: false,
    };
    taches.push(tache.clone());
    Ok((StatusCode::CREATED, Json(tache)))
}

#[tokio::main]
async fn main() {
    let app = Router::new()
        .route("/sante", get(sante))
        .route("/taches", get(lister).post(creer))
        .with_state(Etat::default());

    let listener = tokio::net::TcpListener::bind("127.0.0.1:3000").await.unwrap();
    println!("Serveur sur http://127.0.0.1:3000");
    axum::serve(listener, app).await.unwrap();
}''',
    explanation:
        "axum s'appuie sur le système de types : les extracteurs (State, Json) décrivent ce dont le handler a besoin, et les types de retour décrivent la réponse HTTP. Un corps JSON mal formé est refusé automatiquement, avant même d'atteindre creer. L'état est cloné pour chaque requête, mais il ne contient qu'un Arc : toutes les requêtes partagent la même liste, protégée par le Mutex.",
    challenges: const [
      "Ajoutez PATCH /taches/{id} pour marquer une tâche comme terminée, avec 404 Not Found si l'identifiant n'existe pas.",
      "Sauvegardez les tâches en JSON à chaque modification, en réutilisant le projet 10.",
      "Écrivez des tests qui appellent le Router directement, sans réseau, avec tower::ServiceExt::oneshot.",
    ],
  ),
  ProjectItem(
    id: 'proj-10-explorateur-fichiers',
    index: 15,
    title: "Explorateur de fichiers",
    difficulty: 3,
    recommendedLevel: 15,
    objective: "Afficher récursivement le contenu d'un dossier, trié et indenté, avec des tailles lisibles et le total, sans s'arrêter au premier dossier illisible.",
    skills: const ['std::fs', 'Path', 'DirEntry', 'récursion', 'io::Result'],
    steps: const [
      "Lisez le dossier de départ (par défaut .) et la profondeur maximale (par défaut 3) depuis les arguments.",
      "Écrivez taille_lisible(octets) -> String, qui convertit en Ko, Mo ou Go avec une décimale.",
      "Dans explorer(chemin, profondeur, profondeur_max) -> io::Result<u64>, lisez les entrées avec read_dir et triez-les par nom.",
      "Affichez chaque fichier avec sa taille, et chaque dossier avec un / final.",
      "Explorez les sous-dossiers récursivement tant que la profondeur maximale n'est pas atteinte, en additionnant les tailles.",
      "Si un sous-dossier est illisible (droits insuffisants), affichez l'erreur et continuez avec les autres.",
    ],
    hints: const [
      "fs::read_dir(chemin)?.collect::<io::Result<Vec<_>>>()? lit toutes les entrées, et s'arrête à la première erreur.",
      "Sur Linux et macOS, DirEntry::metadata ne suit pas les liens symboliques : un lien vers un dossier parent ne provoque donc pas de boucle infinie.",
      "file_name() renvoie un OsString : to_string_lossy() le convertit pour l'affichage, même s'il contient des octets invalides.",
    ],
    solutionCode: r'''use std::env;
use std::fs;
use std::io;
use std::path::Path;

fn taille_lisible(octets: u64) -> String {
    let unites = ["o", "Ko", "Mo", "Go"];
    let mut valeur = octets as f64;
    let mut i = 0;
    while valeur >= 1024.0 && i < unites.len() - 1 {
        valeur /= 1024.0;
        i += 1;
    }
    format!("{:.1} {}", valeur, unites[i])
}

fn explorer(chemin: &Path, profondeur: usize, profondeur_max: usize) -> io::Result<u64> {
    let mut entrees = fs::read_dir(chemin)?.collect::<io::Result<Vec<_>>>()?;
    entrees.sort_by_key(|e| e.file_name());

    let mut total = 0;
    for entree in entrees {
        let meta = entree.metadata()?;
        let nom = entree.file_name();
        let indent = "  ".repeat(profondeur);

        if meta.is_dir() {
            println!("{}{}/", indent, nom.to_string_lossy());
            if profondeur < profondeur_max {
                match explorer(&entree.path(), profondeur + 1, profondeur_max) {
                    Ok(taille) => total += taille,
                    Err(e) => eprintln!("{}  (illisible : {})", indent, e),
                }
            }
        } else {
            total += meta.len();
            println!("{}{} ({})", indent, nom.to_string_lossy(), taille_lisible(meta.len()));
        }
    }
    Ok(total)
}

fn main() -> io::Result<()> {
    let args: Vec<String> = env::args().collect();
    let racine = args.get(1).map(String::as_str).unwrap_or(".");
    let profondeur_max = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(3);

    let total = explorer(Path::new(racine), 0, profondeur_max)?;
    println!("Total : {}", taille_lisible(total));
    Ok(())
}''',
    explanation:
        "Chaque appel d'explorer renvoie la taille de son sous-arbre : la récursion calcule naturellement les totaux. Une erreur sur le dossier de départ remonte jusqu'à main avec ?, mais une erreur sur un sous-dossier est seulement signalée : un outil d'exploration doit résister à un dossier protégé. Trier les entrées rend l'affichage stable d'une exécution à l'autre.",
    challenges: const [
      "Ajoutez une option --ext rs qui n'affiche que les fichiers d'une extension donnée.",
      "Affichez les 10 plus gros fichiers de l'arborescence, triés par taille décroissante.",
      "Comptez le nombre de fichiers par extension dans une HashMap, et affichez un résumé à la fin.",
    ],
  ),
  ProjectItem(
    id: 'proj-14-cli-arguments',
    index: 16,
    title: "Outil de recherche en ligne de commande",
    difficulty: 4,
    recommendedLevel: 15,
    objective: "Construire un petit grep avec clap : un motif, plusieurs fichiers, des options -i, -n et -c, une aide générée automatiquement et un code de sortie qui indique si le motif a été trouvé.",
    skills: const ['clap', 'derive', 'std::fs', 'itérateurs', 'ExitCode'],
    steps: const [
      "Ajoutez clap = { version = \"4\", features = [\"derive\"] } dans Cargo.toml.",
      "Définissez struct Args avec #[derive(Parser)] : un motif, une liste de fichiers obligatoire et trois options booléennes.",
      "Documentez chaque champ avec /// : ces commentaires deviennent l'aide affichée par --help.",
      "Pour chaque fichier, lisez son contenu ; en cas d'échec, affichez l'erreur sur stderr et passez au fichier suivant.",
      "Filtrez les lignes avec enumerate et filter, puis affichez-les selon les options, avec le nom du fichier en préfixe s'il y en a plusieurs.",
      "Renvoyez ExitCode::SUCCESS si au moins une ligne a été trouvée, et le code 1 sinon, comme grep.",
    ],
    hints: const [
      "#[arg(short, long)] sur insensible_a_la_casse crée à la fois -i et --insensible-a-la-casse.",
      "#[command(version, about)] reprend la version de Cargo.toml et le commentaire /// de la struct.",
      "Un Vec<PathBuf> avec #[arg(required = true)] accepte un ou plusieurs fichiers.",
      "Le code de sortie permet d'enchaîner dans un shell : `recherche TODO src/main.rs && echo trouvé`.",
    ],
    solutionCode: r'''use clap::Parser;
use std::fs;
use std::path::PathBuf;
use std::process::ExitCode;

/// Recherche un motif dans des fichiers texte.
#[derive(Parser)]
#[command(version, about)]
struct Args {
    /// Motif à rechercher
    motif: String,

    /// Fichiers dans lesquels chercher
    #[arg(required = true)]
    fichiers: Vec<PathBuf>,

    /// Ignore la différence entre majuscules et minuscules
    #[arg(short, long)]
    insensible_a_la_casse: bool,

    /// Affiche les numéros de ligne
    #[arg(short = 'n', long)]
    numeros: bool,

    /// N'affiche que le nombre de lignes trouvées
    #[arg(short, long)]
    compter: bool,
}

fn correspond(ligne: &str, motif: &str, insensible: bool) -> bool {
    if insensible {
        ligne.to_lowercase().contains(&motif.to_lowercase())
    } else {
        ligne.contains(motif)
    }
}

fn main() -> ExitCode {
    let args = Args::parse();
    let plusieurs = args.fichiers.len() > 1;
    let mut trouve = false;

    for chemin in &args.fichiers {
        let contenu = match fs::read_to_string(chemin) {
            Ok(c) => c,
            Err(e) => {
                eprintln!("{} : {}", chemin.display(), e);
                continue;
            }
        };

        let resultats: Vec<(usize, &str)> = contenu
            .lines()
            .enumerate()
            .filter(|(_, l)| correspond(l, &args.motif, args.insensible_a_la_casse))
            .collect();
        trouve |= !resultats.is_empty();

        let prefixe = if plusieurs { format!("{}:", chemin.display()) } else { String::new() };
        if args.compter {
            println!("{}{}", prefixe, resultats.len());
            continue;
        }
        for (i, ligne) in resultats {
            if args.numeros {
                println!("{}{}:{}", prefixe, i + 1, ligne);
            } else {
                println!("{}{}", prefixe, ligne);
            }
        }
    }

    if trouve {
        ExitCode::SUCCESS
    } else {
        ExitCode::from(1)
    }
}''',
    explanation:
        "clap génère, à partir d'une simple struct, l'analyse des arguments, la validation, les messages d'erreur et l'aide --help. Le programme ne traite que des valeurs déjà typées. La recherche elle-même est une chaîne d'itérateurs, et la fonction correspond se teste séparément. Respecter les conventions Unix (erreurs sur stderr, code de sortie significatif) rend l'outil utilisable dans des scripts.",
    challenges: const [
      "Acceptez des expressions régulières avec le crate regex.",
      "Colorez le motif trouvé dans chaque ligne, par exemple avec le crate colored, mais seulement si la sortie est un terminal.",
      "Ajoutez une option -r qui cherche récursivement dans un dossier, en réutilisant le projet 15.",
    ],
  ),
  ProjectItem(
    id: 'proj-parseur-durees',
    index: 17,
    title: "Bibliothèque de durées entièrement testée",
    difficulty: 4,
    recommendedLevel: 16,
    objective: "Écrire une petite bibliothèque qui convertit « 1h30m » en secondes et inversement, et la couvrir par des tests unitaires, des doctests et un test d'intégration.",
    skills: const ['#[test]', 'doctests', 'tests d\'intégration', 'macro_rules!', 'checked_*'],
    steps: const [
      "Créez la bibliothèque avec `cargo new --lib durees`.",
      "Définissez enum ErreurDuree (Vide, UniteInconnue, NombreManquant, UniteManquante, Depassement), avec Display et std::error::Error.",
      "Écrivez analyser_duree(&str) -> Result<u64, ErreurDuree>, qui lit les chiffres puis multiplie par 3600, 60 ou 1 selon l'unité h, m ou s.",
      "Utilisez checked_mul et checked_add pour qu'une durée géante renvoie Depassement au lieu de déborder.",
      "Écrivez formater_duree(u64) -> String, puis documentez les deux fonctions avec des exemples qui servent de doctests.",
      "Ajoutez des tests unitaires (générés par une macro pour les cas valides), un test aller-retour et un test d'intégration dans tests/api.rs, puis lancez `cargo test`.",
    ],
    hints: const [
      "c.to_digit(10) renvoie Some(chiffre) pour un caractère de 0 à 9, et None sinon.",
      "nombre.take() renvoie la valeur de l'Option et la remet à None : pratique pour « consommer » le nombre lu avant une unité.",
      "Une macro_rules! peut générer une fonction #[test] par cas : chaque cas a ainsi son propre nom dans le rapport de cargo test.",
      "Un test d'intégration n'accède qu'à l'API publique : c'est un bon moyen de vérifier que tout ce qui doit être pub l'est bien.",
    ],
    solutionCode: r'''// src/lib.rs
//! Analyse et formatage de durées comme « 1h30m » ou « 45s ».

use std::fmt;

/// Erreur renvoyée par [`analyser_duree`].
#[derive(Debug, PartialEq)]
pub enum ErreurDuree {
    Vide,
    UniteInconnue(char),
    NombreManquant(char),
    UniteManquante,
    Depassement,
}

impl fmt::Display for ErreurDuree {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            ErreurDuree::Vide => write!(f, "durée vide"),
            ErreurDuree::UniteInconnue(c) => write!(f, "unité inconnue : {}", c),
            ErreurDuree::NombreManquant(c) => write!(f, "nombre manquant avant « {} »", c),
            ErreurDuree::UniteManquante => write!(f, "unité manquante à la fin (h, m ou s)"),
            ErreurDuree::Depassement => write!(f, "durée trop grande"),
        }
    }
}

impl std::error::Error for ErreurDuree {}

/// Convertit une durée comme « 1h30m » en nombre de secondes.
///
/// ```
/// use durees::analyser_duree;
///
/// assert_eq!(analyser_duree("1h30m"), Ok(5400));
/// assert_eq!(analyser_duree("45s"), Ok(45));
/// assert!(analyser_duree("10x").is_err());
/// ```
pub fn analyser_duree(texte: &str) -> Result<u64, ErreurDuree> {
    let texte = texte.trim();
    if texte.is_empty() {
        return Err(ErreurDuree::Vide);
    }

    let mut total: u64 = 0;
    let mut nombre: Option<u64> = None;

    for c in texte.chars() {
        if let Some(chiffre) = c.to_digit(10) {
            let n = nombre.unwrap_or(0);
            nombre = Some(
                n.checked_mul(10)
                    .and_then(|n| n.checked_add(chiffre as u64))
                    .ok_or(ErreurDuree::Depassement)?,
            );
            continue;
        }
        let facteur = match c {
            'h' => 3600,
            'm' => 60,
            's' => 1,
            autre => return Err(ErreurDuree::UniteInconnue(autre)),
        };
        let n = nombre.take().ok_or(ErreurDuree::NombreManquant(c))?;
        total = n
            .checked_mul(facteur)
            .and_then(|s| total.checked_add(s))
            .ok_or(ErreurDuree::Depassement)?;
    }

    if nombre.is_some() {
        return Err(ErreurDuree::UniteManquante);
    }
    Ok(total)
}

/// Formate un nombre de secondes, par exemple 5415 en « 1h30m15s ».
///
/// ```
/// assert_eq!(durees::formater_duree(5415), "1h30m15s");
/// assert_eq!(durees::formater_duree(0), "0s");
/// ```
pub fn formater_duree(secondes: u64) -> String {
    let (h, m, s) = (secondes / 3600, secondes % 3600 / 60, secondes % 60);
    let mut texte = String::new();
    if h > 0 {
        texte.push_str(&format!("{}h", h));
    }
    if m > 0 {
        texte.push_str(&format!("{}m", m));
    }
    if s > 0 || texte.is_empty() {
        texte.push_str(&format!("{}s", s));
    }
    texte
}

#[cfg(test)]
mod tests {
    use super::*;

    macro_rules! cas_valides {
        ($($nom:ident : $entree:expr => $attendu:expr),+ $(,)?) => {
            $(
                #[test]
                fn $nom() {
                    assert_eq!(analyser_duree($entree), Ok($attendu));
                }
            )+
        };
    }

    cas_valides! {
        secondes_seules: "45s" => 45,
        heures_et_minutes: "1h30m" => 5400,
        complet: "2h5m10s" => 7510,
        espaces_autour: "  10m " => 600,
        ordre_libre: "30s1m" => 90,
    }

    #[test]
    fn refuse_une_unite_inconnue() {
        assert_eq!(analyser_duree("10x"), Err(ErreurDuree::UniteInconnue('x')));
    }

    #[test]
    fn refuse_un_nombre_sans_unite() {
        assert_eq!(analyser_duree("1h30"), Err(ErreurDuree::UniteManquante));
    }

    #[test]
    fn refuse_une_unite_sans_nombre() {
        assert_eq!(analyser_duree("h"), Err(ErreurDuree::NombreManquant('h')));
    }

    #[test]
    fn detecte_le_depassement() {
        assert_eq!(analyser_duree("99999999999999999999s"), Err(ErreurDuree::Depassement));
    }

    #[test]
    fn aller_retour() {
        for s in [0, 59, 60, 3599, 3600, 86_399] {
            assert_eq!(analyser_duree(&formater_duree(s)), Ok(s));
        }
    }
}

// tests/api.rs
use durees::{analyser_duree, formater_duree, ErreurDuree};

#[test]
fn api_publique_utilisable() {
    let secondes = analyser_duree("1h1m1s").unwrap();
    assert_eq!(formater_duree(secondes), "1h1m1s");
    assert_eq!(analyser_duree(""), Err(ErreurDuree::Vide));
}''',
    explanation:
        "Les trois sortes de tests se complètent. Les tests unitaires vérifient chaque règle, y compris les cas d'erreur. Les doctests garantissent que les exemples de la documentation restent justes. Le test d'intégration utilise le crate comme le ferait un utilisateur. La macro cas_valides! évite de copier cinq fois la même fonction, tout en gardant un test nommé par cas. Les opérations checked_* rendent le dépassement impossible à ignorer, en debug comme en release.",
    challenges: const [
      "Ajoutez les jours (j) et les millisecondes (ms), en lisant le caractère suivant avec chars().peekable().",
      "Ajoutez un test par propriétés avec le crate proptest : pour toute durée s, analyser(formater(s)) == s.",
      "Mesurez analyser_duree avec criterion, puis essayez de l'accélérer en travaillant sur les octets plutôt que sur les char.",
    ],
  ),
  ProjectItem(
    id: 'proj-13-sqlite',
    index: 18,
    title: "Catalogue de livres avec SQLite",
    difficulty: 4,
    recommendedLevel: 17,
    objective: "Stocker et interroger des livres dans une base SQLite locale, avec des requêtes paramétrées, une transaction pour les insertions groupées et des tests sur une base en mémoire.",
    skills: const ['rusqlite', 'features Cargo', 'requêtes paramétrées', 'transactions', 'Option<T>'],
    steps: const [
      "Ajoutez rusqlite avec la feature bundled (`cargo add rusqlite --features bundled`), qui compile SQLite avec le projet.",
      "Écrivez struct Depot { conn: Connection } avec ouvrir(chemin), qui crée la table livres si elle n'existe pas.",
      "Écrivez ajouter(titre, annee) -> Result<i64>, qui renvoie l'identifiant créé avec last_insert_rowid().",
      "Écrivez ajouter_plusieurs(&mut self, livres), qui insère tous les livres dans une seule transaction.",
      "Écrivez trouver(id) -> Result<Option<Livre>> avec query_row et optional(), puis publies_avant(annee) -> Result<Vec<Livre>> avec query_map.",
      "Écrivez un test qui ouvre une base \":memory:\", ajoute un livre, puis le retrouve.",
    ],
    hints: const [
      "N'insérez jamais une valeur dans le SQL avec format!() : les paramètres ?1, ?2 rendent l'injection SQL impossible.",
      "Une transaction regroupe les insertions : soit elles réussissent toutes, soit aucune n'est enregistrée, et c'est beaucoup plus rapide.",
      "use rusqlite::OptionalExtension; ajoute optional(), qui transforme l'erreur « aucune ligne » en Ok(None).",
      "Une base \":memory:\" disparaît à la fin du test : chaque test part d'un état propre.",
    ],
    solutionCode: r'''use rusqlite::{params, Connection, OptionalExtension, Result};

#[derive(Debug, PartialEq)]
struct Livre {
    id: i64,
    titre: String,
    annee: i32,
}

struct Depot {
    conn: Connection,
}

impl Depot {
    fn ouvrir(chemin: &str) -> Result<Self> {
        let conn = Connection::open(chemin)?;
        conn.execute(
            "CREATE TABLE IF NOT EXISTS livres (
                id INTEGER PRIMARY KEY,
                titre TEXT NOT NULL,
                annee INTEGER NOT NULL
            )",
            [],
        )?;
        Ok(Depot { conn })
    }

    fn ajouter(&self, titre: &str, annee: i32) -> Result<i64> {
        self.conn.execute(
            "INSERT INTO livres (titre, annee) VALUES (?1, ?2)",
            params![titre, annee],
        )?;
        Ok(self.conn.last_insert_rowid())
    }

    fn ajouter_plusieurs(&mut self, livres: &[(&str, i32)]) -> Result<()> {
        let tx = self.conn.transaction()?;
        for (titre, annee) in livres {
            tx.execute(
                "INSERT INTO livres (titre, annee) VALUES (?1, ?2)",
                params![titre, annee],
            )?;
        }
        tx.commit()
    }

    fn trouver(&self, id: i64) -> Result<Option<Livre>> {
        self.conn
            .query_row(
                "SELECT id, titre, annee FROM livres WHERE id = ?1",
                params![id],
                |ligne| {
                    Ok(Livre { id: ligne.get(0)?, titre: ligne.get(1)?, annee: ligne.get(2)? })
                },
            )
            .optional()
    }

    fn publies_avant(&self, annee: i32) -> Result<Vec<Livre>> {
        let mut requete = self
            .conn
            .prepare("SELECT id, titre, annee FROM livres WHERE annee < ?1 ORDER BY annee")?;
        let livres = requete.query_map(params![annee], |ligne| {
            Ok(Livre { id: ligne.get(0)?, titre: ligne.get(1)?, annee: ligne.get(2)? })
        })?;
        livres.collect()
    }
}

fn main() -> Result<()> {
    let mut depot = Depot::ouvrir("bibliotheque.db")?;
    let id = depot.ajouter("Le Petit Prince", 1943)?;
    depot.ajouter_plusieurs(&[("Dune", 1965), ("Neuromancien", 1984)])?;

    println!("Ajouté : {:?}", depot.trouver(id)?);
    for livre in depot.publies_avant(1970)? {
        println!("{} ({})", livre.titre, livre.annee);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn retrouve_un_livre_ajoute() -> Result<()> {
        let depot = Depot::ouvrir(":memory:")?;
        let id = depot.ajouter("Fondation", 1951)?;
        assert_eq!(depot.trouver(id)?.map(|l| l.titre), Some("Fondation".to_string()));
        assert_eq!(depot.trouver(id + 1)?, None);
        Ok(())
    }
}''',
    explanation:
        "Le Depot regroupe tout le SQL au même endroit : le reste du programme manipule des Livre, jamais des requêtes. Les paramètres liés (?1, ?2) séparent strictement le code SQL des données, ce qui rend l'injection SQL structurellement impossible. La feature bundled, choisie dans Cargo.toml, évite d'avoir à installer SQLite sur la machine. Le test sur une base en mémoire est rapide et n'a besoin d'aucun fichier.",
    challenges: const [
      "Ajoutez une table emprunts avec une clé étrangère vers livres, et une requête qui liste les livres actuellement empruntés.",
      "Gérez l'évolution du schéma : lisez PRAGMA user_version au démarrage, et appliquez les migrations manquantes.",
      "Cachez Depot derrière un trait Stockage, et écrivez une seconde implémentation en mémoire pour les tests.",
    ],
  ),
  ProjectItem(
    id: 'proj-optimisation-doublons',
    index: 19,
    title: "Optimiser un détecteur de doublons, mesures à l'appui",
    difficulty: 5,
    recommendedLevel: 20,
    objective: "Écrire une version naïve puis une version optimisée d'un détecteur de doublons, prouver qu'elles donnent le même résultat, et mesurer le gain avec criterion.",
    skills: const ['complexité', 'HashSet', 'with_capacity', 'criterion', 'black_box'],
    steps: const [
      "Créez la bibliothèque avec `cargo new --lib doublons` et écrivez doublons_naif, qui cherche chaque valeur parmi les précédentes (O(n²)).",
      "Écrivez doublons_rapide, qui fait un seul passage avec deux HashSet (O(n)), dont l'un est créé avec with_capacity.",
      "Écrivez un test qui vérifie que les deux versions renvoient exactement la même liste, dans le même ordre, sur 2 000 valeurs.",
      "Ajoutez criterion dans [dev-dependencies], et une section [[bench]] avec harness = false dans Cargo.toml.",
      "Dans benches/doublons.rs, comparez les deux versions pour 100, 1 000 et 10 000 valeurs avec un groupe de benchmarks.",
      "Lancez `cargo bench`, observez comment le temps évolue avec la taille, puis profilez la version naïve avec cargo flamegraph.",
    ],
    hints: const [
      "HashSet::insert renvoie false si la valeur était déjà présente : un seul appel suffit à tester et à enregistrer.",
      "black_box empêche le compilateur de précalculer le résultat à partir de données constantes.",
      "Ajoutez debug = true dans [profile.release] pour que le flamegraph affiche les noms des fonctions.",
      "Si 10 fois plus de données rendent le calcul 100 fois plus lent, la complexité est quadratique.",
    ],
    solutionCode: r'''// src/lib.rs
use std::collections::HashSet;

/// Version naïve : compare chaque élément à tous les précédents, en O(n²).
pub fn doublons_naif(valeurs: &[u64]) -> Vec<u64> {
    let mut doublons = Vec::new();
    for (i, v) in valeurs.iter().enumerate() {
        if valeurs[..i].contains(v) && !doublons.contains(v) {
            doublons.push(*v);
        }
    }
    doublons
}

/// Version optimisée : un seul passage avec deux HashSet, en O(n).
pub fn doublons_rapide(valeurs: &[u64]) -> Vec<u64> {
    let mut vus = HashSet::with_capacity(valeurs.len());
    let mut deja_signales = HashSet::new();
    let mut doublons = Vec::new();
    for &v in valeurs {
        if !vus.insert(v) && deja_signales.insert(v) {
            doublons.push(v);
        }
    }
    doublons
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn les_deux_versions_concordent() {
        let valeurs: Vec<u64> = (0..2_000).map(|i| (i * 7_919) % 1_500).collect();
        assert_eq!(doublons_naif(&valeurs), doublons_rapide(&valeurs));
    }

    #[test]
    fn ordre_de_premiere_repetition() {
        assert_eq!(doublons_rapide(&[3, 1, 3, 2, 1, 3]), vec![3, 1]);
    }
}

// benches/doublons.rs
use criterion::{criterion_group, criterion_main, BenchmarkId, Criterion};
use doublons::{doublons_naif, doublons_rapide};
use std::hint::black_box;

fn comparer(c: &mut Criterion) {
    let mut groupe = c.benchmark_group("doublons");
    for taille in [100u64, 1_000, 10_000] {
        let valeurs: Vec<u64> = (0..taille).map(|i| (i * 7_919) % (taille / 2 + 1)).collect();
        groupe.bench_with_input(BenchmarkId::new("naif", taille), &valeurs, |b, v| {
            b.iter(|| doublons_naif(black_box(v)))
        });
        groupe.bench_with_input(BenchmarkId::new("rapide", taille), &valeurs, |b, v| {
            b.iter(|| doublons_rapide(black_box(v)))
        });
    }
    groupe.finish();
}

criterion_group!(benches, comparer);
criterion_main!(benches);

// Cargo.toml (extrait)
// [dev-dependencies]
// criterion = "0.5"
//
// [[bench]]
// name = "doublons"
// harness = false
//
// [profile.release]
// debug = true''',
    explanation:
        "La version naïve est simple et juste, ce qui en fait une excellente référence pour tester la version rapide. Le gain ne vient pas d'une astuce de bas niveau, mais d'un changement de structure de données : chaque recherche passe de O(n) à O(1) en moyenne. criterion transforme l'intuition en mesure : le temps de la version naïve est multiplié par environ 100 quand les données sont multipliées par 10, alors que celui de la version rapide suit les données. On optimise toujours dans cet ordre : un test qui protège le comportement, une mesure, puis le changement.",
    challenges: const [
      "Ajoutez une troisième version qui trie une copie puis parcourt les voisins (O(n log n)), et placez-la dans le benchmark.",
      "Remplacez le hachage par défaut par un hachage plus rapide (crate ahash ou rustc-hash), et mesurez la différence.",
      "Générez le flamegraph des deux versions, et expliquez ce qui occupe le plus de place dans chacun.",
    ],
  ),
  ProjectItem(
    id: 'proj-15-final',
    index: 20,
    title: "Projet final : gestionnaire de bibliothèque",
    difficulty: 5,
    recommendedLevel: 20,
    objective: "Réunir tous les acquis du parcours dans une application structurée en workspace : une bibliothèque métier testée et un outil en ligne de commande, avec persistance JSON, erreurs typées, logs et intégration continue.",
    skills: const [
      'workspace Cargo',
      'thiserror et anyhow',
      'serde',
      'clap',
      'tests',
      'log',
      'clippy',
    ],
    steps: const [
      "Créez un workspace avec deux crates : bibliotheque-core (bibliothèque) et bibliotheque-cli (binaire), et centralisez serde et serde_json dans [workspace.dependencies].",
      "Dans core, modélisez Livre (avec un emprunteur facultatif) et Bibliotheque, qui range les livres par ISBN dans une HashMap.",
      "Définissez ErreurBibliotheque avec thiserror : livre introuvable, déjà emprunté, pas emprunté, ISBN en double.",
      "Implémentez ajouter, emprunter, rendre et disponibles, et documentez chaque fonction publique avec ///.",
      "Écrivez un test unitaire par règle métier, par exemple l'impossibilité d'emprunter un livre déjà emprunté.",
      "Dans cli, définissez les sous-commandes avec clap, chargez et sauvegardez le fichier JSON, et propagez les erreurs avec anyhow et context.",
      "Initialisez env_logger, et journalisez chaque modification enregistrée.",
      "Mettez en place une intégration continue qui lance cargo fmt --check, cargo clippy -- -D warnings et cargo test.",
    ],
    hints: const [
      "Le crate core ne fait aucune entrée-sortie : il est donc entièrement testable, et réutilisable par une future API web.",
      "thiserror convient à la bibliothèque (l'appelant peut faire un match sur les variantes), anyhow à l'application (on veut surtout un message clair).",
      "with_context(|| format!(\"lecture de {}\", chemin.display())) ajoute à l'erreur le fichier concerné.",
      "Le nom de crate bibliotheque-core s'importe en Rust sous la forme bibliotheque_core.",
    ],
    solutionCode: r'''# Cargo.toml (racine du workspace)
[workspace]
resolver = "2"
members = ["bibliotheque-core", "bibliotheque-cli"]

[workspace.dependencies]
serde = { version = "1", features = ["derive"] }
serde_json = "1"

// bibliotheque-core/src/lib.rs
use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use thiserror::Error;

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
pub struct Livre {
    pub isbn: String,
    pub titre: String,
    pub emprunteur: Option<String>,
}

#[derive(Debug, Error, PartialEq)]
pub enum ErreurBibliotheque {
    #[error("aucun livre avec l'ISBN {0}")]
    LivreIntrouvable(String),
    #[error("« {titre} » est déjà emprunté par {par}")]
    DejaEmprunte { titre: String, par: String },
    #[error("« {0} » n'est pas emprunté")]
    PasEmprunte(String),
    #[error("l'ISBN {0} existe déjà")]
    IsbnEnDouble(String),
}

#[derive(Debug, Default, Serialize, Deserialize)]
pub struct Bibliotheque {
    livres: HashMap<String, Livre>,
}

impl Bibliotheque {
    /// Ajoute un livre au catalogue.
    pub fn ajouter(&mut self, isbn: &str, titre: &str) -> Result<(), ErreurBibliotheque> {
        if self.livres.contains_key(isbn) {
            return Err(ErreurBibliotheque::IsbnEnDouble(isbn.to_string()));
        }
        let livre = Livre { isbn: isbn.to_string(), titre: titre.to_string(), emprunteur: None };
        self.livres.insert(isbn.to_string(), livre);
        Ok(())
    }

    /// Prête un livre disponible à `lecteur`.
    pub fn emprunter(&mut self, isbn: &str, lecteur: &str) -> Result<(), ErreurBibliotheque> {
        let livre = self
            .livres
            .get_mut(isbn)
            .ok_or_else(|| ErreurBibliotheque::LivreIntrouvable(isbn.to_string()))?;
        if let Some(par) = &livre.emprunteur {
            return Err(ErreurBibliotheque::DejaEmprunte {
                titre: livre.titre.clone(),
                par: par.clone(),
            });
        }
        livre.emprunteur = Some(lecteur.to_string());
        Ok(())
    }

    /// Enregistre le retour d'un livre emprunté.
    pub fn rendre(&mut self, isbn: &str) -> Result<(), ErreurBibliotheque> {
        let livre = self
            .livres
            .get_mut(isbn)
            .ok_or_else(|| ErreurBibliotheque::LivreIntrouvable(isbn.to_string()))?;
        if livre.emprunteur.take().is_none() {
            return Err(ErreurBibliotheque::PasEmprunte(livre.titre.clone()));
        }
        Ok(())
    }

    /// Livres disponibles, triés par titre.
    pub fn disponibles(&self) -> Vec<&Livre> {
        let mut liste: Vec<&Livre> =
            self.livres.values().filter(|l| l.emprunteur.is_none()).collect();
        liste.sort_by(|a, b| a.titre.cmp(&b.titre));
        liste
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn bibliotheque_de_test() -> Bibliotheque {
        let mut b = Bibliotheque::default();
        b.ajouter("978-1", "Dune").unwrap();
        b
    }

    #[test]
    fn refuse_un_double_emprunt() {
        let mut b = bibliotheque_de_test();
        b.emprunter("978-1", "Ada").unwrap();
        assert_eq!(
            b.emprunter("978-1", "Alan"),
            Err(ErreurBibliotheque::DejaEmprunte { titre: "Dune".into(), par: "Ada".into() })
        );
    }

    #[test]
    fn un_livre_rendu_redevient_disponible() {
        let mut b = bibliotheque_de_test();
        b.emprunter("978-1", "Ada").unwrap();
        b.rendre("978-1").unwrap();
        assert_eq!(b.disponibles().len(), 1);
    }

    #[test]
    fn signale_un_isbn_inconnu() {
        let mut b = bibliotheque_de_test();
        assert!(matches!(b.rendre("000"), Err(ErreurBibliotheque::LivreIntrouvable(_))));
    }
}

// bibliotheque-cli/src/main.rs
use anyhow::{Context, Result};
use bibliotheque_core::Bibliotheque;
use clap::{Parser, Subcommand};
use std::fs;
use std::path::Path;

#[derive(Parser)]
#[command(version, about = "Gestion des emprunts d'une bibliothèque")]
struct Cli {
    #[command(subcommand)]
    commande: Commande,
}

#[derive(Subcommand)]
enum Commande {
    /// Ajoute un livre au catalogue
    Ajouter { isbn: String, titre: String },
    /// Prête un livre à un lecteur
    Emprunter { isbn: String, lecteur: String },
    /// Enregistre le retour d'un livre
    Rendre { isbn: String },
    /// Liste les livres disponibles
    Disponibles,
}

const FICHIER: &str = "bibliotheque.json";

fn charger(chemin: &Path) -> Result<Bibliotheque> {
    if !chemin.exists() {
        return Ok(Bibliotheque::default());
    }
    let texte = fs::read_to_string(chemin)
        .with_context(|| format!("lecture de {}", chemin.display()))?;
    serde_json::from_str(&texte).context("fichier de données corrompu")
}

fn sauvegarder(biblio: &Bibliotheque, chemin: &Path) -> Result<()> {
    let json = serde_json::to_string_pretty(biblio)?;
    fs::write(chemin, json).with_context(|| format!("écriture de {}", chemin.display()))
}

fn main() -> Result<()> {
    env_logger::init();
    let cli = Cli::parse();
    let chemin = Path::new(FICHIER);
    let mut biblio = charger(chemin)?;

    match cli.commande {
        Commande::Ajouter { isbn, titre } => biblio.ajouter(&isbn, &titre)?,
        Commande::Emprunter { isbn, lecteur } => biblio.emprunter(&isbn, &lecteur)?,
        Commande::Rendre { isbn } => biblio.rendre(&isbn)?,
        Commande::Disponibles => {
            for livre in biblio.disponibles() {
                println!("{}  {}", livre.isbn, livre.titre);
            }
            return Ok(());
        }
    }

    sauvegarder(&biblio, chemin)?;
    log::info!("modification enregistrée dans {}", FICHIER);
    Ok(())
}''',
    explanation:
        "Le découpage en workspace sépare ce qui change rarement (les règles métier, dans core) de ce qui dépend de l'environnement (fichiers, arguments, logs, dans cli). Les erreurs typées de core décrivent précisément chaque refus, et anyhow les enrichit de contexte avant de les afficher. Les tests documentent les règles, clippy et fmt gardent le code homogène, et l'intégration continue empêche toute régression de passer inaperçue : c'est le standard attendu d'un code Rust prêt pour la production.",
    challenges: const [
      "Ajoutez une date d'emprunt et une commande retards qui liste les livres empruntés depuis plus de 21 jours (crate chrono).",
      "Ajoutez une API web axum dans un troisième crate du workspace, qui réutilise bibliotheque-core sans rien y changer.",
      "Remplacez le fichier JSON par SQLite (projet 18), derrière un trait Stockage, sans modifier les règles métier.",
    ],
  ),
];
