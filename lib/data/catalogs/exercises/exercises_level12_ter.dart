import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 12 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel12Ter = <Exercise>[
  // l-12-4-1 — Initialisation paresseuse : OnceLock et LazyLock
  Exercise(
    id: 'ex-l-12-4-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-12',
    lessonId: 'l-12-4-1',
    title: 'Une case remplie une seule fois',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''use std::sync::OnceLock;

static NOM: OnceLock<String> = OnceLock::new();

fn main() {
    println!("{:?}", NOM.get());
    let a = NOM.get_or_init(|| String::from("Ada"));
    let b = NOM.get_or_init(|| String::from("Bob"));
    println!("{a} {b} {}", NOM.set(String::from("Cy")).is_ok());
}''',
    correctAnswer: "None\nAda Ada false",
    explanation: "La case est vide, puis remplie par le premier get_or_init ; le second et set la trouvent déjà remplie.",
    detailedCorrection:
        "Au départ, NOM est vide : get() renvoie None. Le premier get_or_init exécute sa closure et stocke « Ada ». Le second trouve la case remplie : sa closure n'est jamais exécutée, et il renvoie aussi « Ada ». set échoue toujours sur une case déjà remplie : il renvoie Err(String::from(\"Cy\")), et is_ok() vaut false.",
  ),
  Exercise(
    id: 'ex-l-12-4-1-b',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-12',
    lessonId: 'l-12-4-1',
    title: 'Une table globale refusée',
    prompt: "Le compilateur affiche error[E0015]: cannot call non-const associated function `HashMap::<u32, &str>::new` in statics. Que signifie ce message, et comment obtenir cette table globale ?",
    codeSnippet: r'''use std::collections::HashMap;

static CODES: HashMap<u32, &str> = HashMap::new();''',
    correctAnswer: "Une static doit être initialisée par une expression constante, calculable à la compilation, et HashMap::new n'est pas const. Il faut une initialisation paresseuse : static CODES: LazyLock<HashMap<u32, &str>> = LazyLock::new(|| HashMap::from([(404, \"introuvable\")]));",
    explanation: "Les static exigent une valeur constante ; LazyLock repousse la construction au premier accès.",
    detailedCorrection:
        "La valeur d'une static est calculée à la compilation et placée directement dans l'exécutable. Seules les fonctions const peuvent y être appelées ; HashMap::new ne l'est pas, car il initialise un générateur aléatoire pour le hachage. LazyLock (std::sync) contient une closure exécutée une seule fois, au premier accès. On remplit d'ailleurs souvent la table dans cette même closure.",
  ),
  Exercise(
    id: 'ex-l-12-4-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-12',
    lessonId: 'l-12-4-1',
    title: 'OnceLock ou LazyLock ?',
    prompt: "Votre programme lit un chemin de configuration dans ses arguments au démarrage, puis toutes les fonctions doivent pouvoir le consulter. Quel type est le plus adapté pour cette static ?",
    choices: const [
      'OnceLock<PathBuf>, rempli dans main avec set',
      'LazyLock<PathBuf>, avec une closure qui renvoie un chemin fixe',
      'Une static mut PathBuf',
      'RefCell<PathBuf>',
    ],
    correctAnswer: 'OnceLock<PathBuf>, rempli dans main avec set',
    explanation: "La valeur n'est connue qu'au démarrage, dans main : on remplit la case au moment voulu.",
    detailedCorrection:
        "La closure d'un LazyLock doit produire la valeur toute seule : elle convient à une table fixe, moins à une donnée que main découvre en lisant les arguments. OnceLock se remplit explicitement, une seule fois, avec set ou get_or_init. static mut demande du code unsafe à chaque accès. RefCell n'est pas Sync, il ne peut pas être placé dans une static.",
  ),

  // l-12-4-2 — Choisir le bon smart pointer
  Exercise(
    id: 'ex-l-12-4-2',
    type: ExerciseType.choisirType,
    levelId: 'niveau-12',
    lessonId: 'l-12-4-2',
    title: 'Un cache partagé entre threads',
    prompt: "Plusieurs threads partagent un cache, et chacun peut y ajouter des entrées. Quel type choisir ?",
    choices: const [
      'Rc<RefCell<HashMap<String, String>>>',
      'Arc<Mutex<HashMap<String, String>>>',
      'Box<HashMap<String, String>>',
      'Arc<HashMap<String, String>>',
    ],
    correctAnswer: 'Arc<Mutex<HashMap<String, String>>>',
    explanation: "Plusieurs propriétaires entre threads : Arc. Modification partagée entre threads : Mutex.",
    detailedCorrection:
        "Rc et RefCell ne sont pas utilisables entre threads : le compilateur refuserait de les envoyer dans thread::spawn. Box n'a qu'un seul propriétaire. Arc seul permet de partager le cache, mais uniquement en lecture. Arc<Mutex<…>> combine les deux besoins : chaque thread possède un Arc, et verrouille le Mutex le temps d'une modification. Si les lectures sont bien plus fréquentes que les écritures, RwLock est une alternative.",
  ),
  Exercise(
    id: 'ex-l-12-4-2-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-12',
    lessonId: 'l-12-4-2',
    title: 'Rc<RefCell> dans un thread',
    prompt: "Vrai ou faux ? Une valeur de type Rc<RefCell<Vec<i32>>> peut être déplacée dans un thread créé avec thread::spawn.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Rc n'est pas Send : son compteur n'est pas protégé contre les accès simultanés.",
    detailedCorrection:
        "C'est faux. Le compteur de Rc est modifié sans précaution particulière : deux threads qui le changeraient en même temps pourraient le corrompre. Rust l'empêche à la compilation, car Rc n'implémente pas Send, et RefCell n'implémente pas Sync. L'équivalent utilisable entre threads est Arc<Mutex<Vec<i32>>>.",
  ),
  Exercise(
    id: 'ex-l-12-4-2-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-12',
    lessonId: 'l-12-4-2',
    title: 'Rc ne voyage pas',
    prompt: "Le compilateur affiche error[E0277]: `Rc<Mutex<i32>>` cannot be sent between threads safely. Pourquoi, et quelle est la correction ?",
    codeSnippet: r'''use std::rc::Rc;
use std::sync::Mutex;
use std::thread;

fn main() {
    let total = Rc::new(Mutex::new(0));
    let copie = Rc::clone(&total);
    let t = thread::spawn(move || {
        *copie.lock().unwrap() += 1;
    });
    t.join().unwrap();
}''',
    correctAnswer: "Rc n'implémente pas Send : son compteur de références n'est pas atomique, le partager entre threads pourrait le corrompre. Il faut remplacer Rc par Arc (std::sync::Arc), dont le compteur est atomique.",
    explanation: "Le Mutex protège la valeur, mais pas le compteur du Rc : c'est Arc qu'il faut entre threads.",
    detailedCorrection:
        "Le Mutex rend bien l'accès à l'entier sûr, mais le Rc lui-même est partagé entre le thread principal et le nouveau thread : clonages et libérations modifieraient son compteur sans synchronisation. thread::spawn exige que la closure soit Send, ce qui n'est pas le cas avec un Rc capturé. En écrivant Arc::new et Arc::clone, le programme compile : Arc fait la même chose que Rc, avec un compteur atomique.",
  ),
];
