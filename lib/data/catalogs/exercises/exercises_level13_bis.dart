import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 13 (2 par leçon).
final exercisesLevel13Bis = <Exercise>[
  // l-13-1-1 — spawn et join
  Exercise(
    id: 'ex-l-13-1-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-13',
    lessonId: 'l-13-1-1',
    title: "Récupérer le résultat d'un thread",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use std::thread;

fn main() {
    let h = thread::spawn(|| (1..=4).sum::<i32>());
    let resultat = h.join().unwrap();
    println!("somme = {}", resultat * 10);
}''',
    correctAnswer: "somme = 100",
    explanation: "join() attend la fin du thread et renvoie la valeur de sa closure dans un Result : 1 + 2 + 3 + 4 = 10, puis × 10.",
    detailedCorrection:
        "thread::spawn renvoie un JoinHandle<i32>, car la closure renvoie un i32. join() bloque main jusqu'à la fin du thread, puis renvoie Ok(10), ou Err si le thread a paniqué. unwrap() extrait 10, et le programme affiche 100. Un seul println! s'exécute, après le join : la sortie est donc toujours la même.",
  ),
  Exercise(
    id: 'ex-l-13-1-1-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-13',
    lessonId: 'l-13-1-1',
    title: "Attendre tous les threads",
    prompt: "Complétez la boucle finale pour attendre la fin de chacun des threads lancés.",
    codeSnippet: r'''use std::thread;

fn main() {
    let mut handles = Vec::new();
    for i in 0..4 {
        handles.push(thread::spawn(move || println!("tâche {}", i)));
    }
    for h in handles {
        ___;
    }
    println!("tout est fini");
}''',
    correctAnswer: "h.join().unwrap()",
    explanation: "join() consomme chaque JoinHandle et attend la fin du thread correspondant.",
    detailedCorrection:
        "On garde les JoinHandle dans un Vec, puis on les parcourt par valeur (for h in handles), car join prend self. h.join().unwrap() attend chaque thread et propage une éventuelle panique. « tout est fini » s'affiche donc toujours en dernier, alors que l'ordre des « tâche i » varie d'une exécution à l'autre. Sans ces join, main pourrait se terminer avant certains threads, qui seraient alors interrompus.",
  ),

  // l-13-1-2 — Canaux mpsc
  Exercise(
    id: 'ex-l-13-1-2-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-13',
    lessonId: 'l-13-1-2',
    title: "Utiliser une valeur envoyée",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''use std::sync::mpsc;
use std::thread;

fn main() {
    let (tx, rx) = mpsc::channel();
    thread::spawn(move || {
        let msg = String::from("bonjour");
        tx.send(msg).unwrap();
        println!("envoyé : {}", msg);
    });
    println!("reçu : {}", rx.recv().unwrap());
}''',
    correctAnswer: "send(msg) déplace msg dans le canal : on ne peut plus l'utiliser ensuite (error[E0382]: borrow of moved value: `msg`). Il faut afficher msg avant l'envoi.",
    explanation: "Envoyer une valeur transfère sa propriété au récepteur.",
    detailedCorrection:
        "send prend sa valeur par valeur : après tx.send(msg), la String appartient au canal, puis au thread qui la reçoit. Si l'émetteur pouvait encore la lire, deux threads accéderaient à la même donnée sans synchronisation. Le compilateur refuse donc (E0382). On place le println! avant send, ou on envoie un msg.clone() si l'émetteur doit vraiment garder sa copie.",
  ),
  Exercise(
    id: 'ex-l-13-1-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-13',
    lessonId: 'l-13-1-2',
    title: "Quand la boucle sur rx s'arrête-t-elle ?",
    prompt: "Un thread consommateur fait for msg in rx { ... }. Quand cette boucle se termine-t-elle ?",
    choices: const [
      "Quand tous les émetteurs (tx et ses clones) ont été détruits",
      "Dès que le canal est vide",
      "Après une seconde sans message",
      "Jamais : il faut un break explicite",
    ],
    correctAnswer: "Quand tous les émetteurs (tx et ses clones) ont été détruits",
    explanation: "Tant qu'un émetteur existe, un message peut encore arriver : la boucle attend.",
    detailedCorrection:
        "Itérer sur rx appelle recv() en boucle. Si le canal est vide, recv() bloque, car un émetteur vivant peut encore envoyer. Quand le dernier Sender est détruit, recv() renvoie Err, et la boucle s'arrête. Piège courant : garder un tx inutilisé dans main après avoir cloné les autres ; la boucle ne finit alors jamais. On le libère avec drop(tx).",
  ),

  // l-13-2-1 — Mutex
  Exercise(
    id: 'ex-l-13-2-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-13',
    lessonId: 'l-13-2-1',
    title: "Un Mutex avec thread::scope",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use std::sync::Mutex;
use std::thread;

fn main() {
    let total = Mutex::new(0);
    thread::scope(|s| {
        for i in 1..=3 {
            let total = &total;
            s.spawn(move || {
                *total.lock().unwrap() += i;
            });
        }
    });
    println!("{}", total.into_inner().unwrap());
}''',
    correctAnswer: "6",
    explanation: "Les trois threads ajoutent 1, 2 et 3 sous la protection du Mutex ; scope attend leur fin avant de continuer.",
    detailedCorrection:
        "thread::scope garantit que tous les threads lancés avec s.spawn sont terminés à la sortie du bloc : ils peuvent donc emprunter total sans Arc. Chaque thread verrouille le Mutex, ajoute i, puis le MutexGuard temporaire est libéré à la fin de l'instruction. Quel que soit l'ordre d'exécution, la somme vaut 6. into_inner() consomme le Mutex et rend la valeur, sans verrouiller.",
  ),
  Exercise(
    id: 'ex-l-13-2-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-13',
    lessonId: 'l-13-2-1',
    title: "Quand le verrou est-il relâché ?",
    prompt: "Après let mut n = m.lock().unwrap();, à quel moment le Mutex m est-il déverrouillé ?",
    choices: const [
      "Quand le MutexGuard n est détruit, en général à la fin de sa portée",
      "Quand on appelle m.unlock()",
      "Immédiatement après l'instruction lock()",
      "À la fin du programme",
    ],
    correctAnswer: "Quand le MutexGuard n est détruit, en général à la fin de sa portée",
    explanation: "Le déverrouillage est fait par le Drop du MutexGuard : impossible de l'oublier.",
    detailedCorrection:
        "lock() renvoie un MutexGuard, qui donne accès à la donnée via Deref et DerefMut. Le Mutex n'a pas de méthode unlock : c'est le Drop du guard qui relâche le verrou. On peut le relâcher plus tôt avec drop(n), ou en limitant sa portée par un bloc { }. Garder un guard trop longtemps, par exemple pendant une opération lente, bloque inutilement les autres threads.",
  ),

  // l-13-2-2 — Arc<Mutex<T>>
  Exercise(
    id: 'ex-l-13-2-2-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-13',
    lessonId: 'l-13-2-2',
    title: "Incrémenter un compteur partagé",
    prompt: "Complétez le corps du thread pour incrémenter le compteur partagé.",
    codeSnippet: r'''use std::sync::{Arc, Mutex};
use std::thread;

fn main() {
    let compteur = Arc::new(Mutex::new(0));
    let c = Arc::clone(&compteur);
    let h = thread::spawn(move || {
        let mut n = ___;
        *n += 1;
    });
    h.join().unwrap();
    println!("{}", *compteur.lock().unwrap());
}''',
    correctAnswer: "let mut n = c.lock().unwrap();",
    explanation: "lock() renvoie un Result<MutexGuard> ; unwrap() donne le guard, que l'on déréférence pour modifier la valeur.",
    detailedCorrection:
        "c est le clone de l'Arc déplacé dans le thread. c.lock() attend que le verrou soit libre, et renvoie Err seulement si un autre thread a paniqué en le tenant (verrou « empoisonné »). n est un MutexGuard<i32> : *n += 1 modifie l'entier protégé. Le guard est libéré à la fin de la closure, et main affiche 1.",
  ),
  Exercise(
    id: 'ex-l-13-2-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-13',
    lessonId: 'l-13-2-2',
    title: "Dix threads, un compteur",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use std::sync::{Arc, Mutex};
use std::thread;

fn main() {
    let compteur = Arc::new(Mutex::new(0));
    let mut handles = vec![];
    for _ in 0..10 {
        let c = Arc::clone(&compteur);
        handles.push(thread::spawn(move || {
            for _ in 0..100 {
                *c.lock().unwrap() += 1;
            }
        }));
    }
    for h in handles {
        h.join().unwrap();
    }
    println!("{}", *compteur.lock().unwrap());
}''',
    correctAnswer: "1000",
    explanation: "Chaque incrément se fait sous le verrou : aucun n'est perdu, 10 × 100 = 1000.",
    detailedCorrection:
        "Sans Mutex, deux threads pourraient lire la même valeur, ajouter 1, puis écrire le même résultat : un incrément serait perdu. Ici, le verrou rend chaque lecture-modification-écriture exclusive. Les join garantissent que les dix threads ont fini avant l'affichage : le résultat est toujours exactement 1000, même si l'ordre d'exécution varie.",
  ),

  // l-13-3-1 — Send et Sync
  Exercise(
    id: 'ex-l-13-3-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-13',
    lessonId: 'l-13-3-1',
    title: "Quel type n'est pas Send ?",
    prompt: "Lequel de ces types ne peut PAS être déplacé vers un autre thread ?",
    choices: const [
      "Rc<i32>",
      "Arc<i32>",
      "Vec<String>",
      "Mutex<i32>",
    ],
    correctAnswer: "Rc<i32>",
    explanation: "Rc n'est ni Send ni Sync, car son compteur de références n'est pas atomique.",
    detailedCorrection:
        "Send signifie qu'une valeur peut changer de thread en toute sécurité. Vec<String> est Send, car ses éléments le sont. Arc<i32> et Mutex<i32> sont Send et Sync : leur synchronisation est assurée par des opérations atomiques ou par le verrou. Rc<i32>, lui, n'est pas Send : deux clones dans deux threads modifieraient le même compteur sans synchronisation.",
  ),
  Exercise(
    id: 'ex-l-13-3-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-13',
    lessonId: 'l-13-3-1',
    title: "Implémenter Send soi-même",
    prompt: "Vrai ou faux ? Pour envoyer une struct Point { x: f64, y: f64 } dans un thread, il faut écrire unsafe impl Send for Point {}.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Send et Sync sont des traits automatiques : une struct dont tous les champs sont Send est Send.",
    detailedCorrection:
        "C'est faux. Le compilateur implémente Send et Sync automatiquement pour un type composé uniquement de champs Send et Sync. f64 l'est, donc Point aussi. Écrire unsafe impl Send n'est utile que dans des cas rares, par exemple avec des pointeurs bruts, et c'est alors au programmeur de garantir la sécurité. À l'inverse, une struct contenant un Rc perd automatiquement Send.",
  ),

  // l-13-3-2 — RwLock et atomiques
  Exercise(
    id: 'ex-l-13-3-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-13',
    lessonId: 'l-13-3-2',
    title: "Ce que permet un RwLock",
    prompt: "Que garantit un RwLock<T> ?",
    choices: const [
      "Plusieurs lecteurs simultanés, ou un seul écrivain, jamais les deux à la fois",
      "Un seul accès à la fois, en lecture comme en écriture",
      "Plusieurs écrivains simultanés, à condition qu'il n'y ait aucun lecteur",
      "Des lectures sans aucun verrou, même pendant une écriture",
    ],
    correctAnswer: "Plusieurs lecteurs simultanés, ou un seul écrivain, jamais les deux à la fois",
    explanation: "read() peut être tenu par plusieurs threads ; write() est exclusif.",
    detailedCorrection:
        "RwLock reprend les règles d'emprunt de Rust à l'exécution : autant de lectures (read()) que l'on veut, ou une seule écriture (write()). Il est intéressant quand les lectures sont nombreuses et les écritures rares, comme une configuration partagée. Un Mutex, lui, sérialise tous les accès, ce qui est plus simple mais bloque aussi les lecteurs entre eux.",
  ),
  Exercise(
    id: 'ex-l-13-3-2-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-13',
    lessonId: 'l-13-3-2',
    title: "Un compteur atomique",
    prompt: "Complétez l'appel qui ajoute 1 au compteur de façon atomique.",
    codeSnippet: r'''use std::sync::atomic::{AtomicUsize, Ordering};
use std::thread;

static REQUETES: AtomicUsize = AtomicUsize::new(0);

fn main() {
    thread::scope(|s| {
        for _ in 0..4 {
            s.spawn(|| {
                REQUETES.___;
            });
        }
    });
    println!("{}", REQUETES.load(Ordering::SeqCst));
}''',
    correctAnswer: "REQUETES.fetch_add(1, Ordering::SeqCst);",
    explanation: "fetch_add ajoute une valeur en une seule opération indivisible, sans verrou.",
    detailedCorrection:
        "fetch_add(1, Ordering::SeqCst) lit et incrémente le compteur en une seule opération atomique : deux threads ne peuvent pas s'intercaler, et aucun incrément n'est perdu. Le programme affiche 4. L'atomique n'a pas besoin d'être mut ni enveloppé dans un Mutex : ses méthodes prennent &self. Ordering::SeqCst est l'ordre le plus strict ; Relaxed suffirait pour un simple compteur.",
  ),
];
