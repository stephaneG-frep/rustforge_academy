import '../../../domain/models/exercise.dart';

final exercisesLevel13 = <Exercise>[
  Exercise(
    id: 'ex-l-13-1-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-13',
    title: "Threads et join",
    prompt: "Que fait l'appel handle.join().unwrap() après un thread::spawn ?",
    choices: const [
      "Il arrête immédiatement le thread enfant.",
      "Il bloque le thread appelant jusqu'à la fin du thread enfant, puis récupère son résultat.",
      "Il relance le thread enfant depuis son point de départ.",
      "Il n'a aucun effet si le thread enfant est déjà en cours d'exécution.",
    ],
    correctAnswer: 'Il bloque le thread appelant jusqu\'à la fin du thread enfant, puis récupère son résultat.',
    explanation:
        "join() bloque l'appelant jusqu'à la fin du thread, et unwrap() en extrait le résultat.",
    detailedCorrection:
        "La bonne réponse est la 2e proposition : le JoinHandle retourné par thread::spawn permet "
        "d'attendre explicitement la fin du thread via join(), qui retourne un Result<T, Box<dyn "
        "Any + Send>> — unwrap() en extrait la valeur en cas de succès, ou panique si le thread a "
        "paniqué. La proposition 1 est fausse : join() n'arrête rien, il attend une exécution déjà "
        "en cours jusqu'à son terme naturel. La proposition 3 est fausse : rien ne relance un "
        "thread, il ne s'exécute qu'une seule fois. La proposition 4 est fausse : join() a toujours "
        "un effet (bloquer) tant que le thread n'est pas terminé ; s'il l'est déjà, join() retourne "
        "simplement immédiatement, mais l'appel reste utile et nécessaire pour récupérer le résultat.",
  ),
  Exercise(
    id: 'ex-l-13-1-2',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-13',
    title: "Somme reçue via un channel",
    codeSnippet: 'use std::sync::mpsc;\n'
        'use std::thread;\n'
        '\n'
        'fn main() {\n'
        '    let (tx, rx) = mpsc::channel();\n'
        '\n'
        '    thread::spawn(move || {\n'
        '        for i in 1..=3 {\n'
        '            tx.send(i * 10).unwrap();\n'
        '        }\n'
        '    });\n'
        '\n'
        '    let mut total = 0;\n'
        '    for valeur in rx {\n'
        '        total += valeur;\n'
        '    }\n'
        '    println!("Total : {}", total);\n'
        '}',
    prompt: "Quelle est la sortie exacte affichée par ce programme ?",
    correctAnswer: "Total : 60",
    explanation:
        "Le thread envoie 10, 20 puis 30 ; la boucle sur rx les additionne toutes : 10+20+30 = 60.",
    detailedCorrection:
        "Le thread enfant envoie successivement i * 10 pour i allant de 1 à 3, soit 10, puis 20, "
        "puis 30. La boucle for valeur in rx reçoit ces trois valeurs dans l'ordre d'envoi (un "
        "channel mpsc est FIFO) et les accumule dans total, qui vaut donc 10 + 20 + 30 = 60. La "
        "boucle se termine automatiquement quand tx est abandonné (dropped) à la fin de la closure "
        "du thread, ce qui ferme le channel et met fin à l'itération sur rx.",
  ),
  Exercise(
    id: 'ex-l-13-2-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-13',
    title: "Mutex hors de portée",
    codeSnippet: 'use std::sync::Mutex;\n'
        'use std::thread;\n'
        '\n'
        'fn main() {\n'
        '    let compteur = Mutex::new(0);\n'
        '\n'
        '    for _ in 0..5 {\n'
        '        thread::spawn(|| {\n'
        '            let mut valeur = compteur.lock().unwrap();\n'
        '            *valeur += 1;\n'
        '        });\n'
        '    }\n'
        '\n'
        '    println!("Résultat : {}", *compteur.lock().unwrap());\n'
        '}',
    prompt: "Ce code ne compile pas. Identifiez l'erreur et expliquez comment la corriger.",
    correctAnswer:
        "compteur n'a pas une durée de vie 'static et thread::spawn exige que la closure capture "
        "des données 'static ; ici la closure emprunte compteur par référence sans le déplacer, ce "
        "que le compilateur refuse. Il faut soit utiliser thread::scope pour emprunter compteur en "
        "toute sécurité, soit l'envelopper dans un Arc<Mutex<_>> et cloner l'Arc avant chaque spawn.",
    explanation:
        "thread::spawn exige des données 'static ; un Mutex local emprunté sans Arc ni "
        "thread::scope ne compile pas.",
    detailedCorrection:
        "Le problème vient de la closure passée à thread::spawn : elle capture compteur par "
        "référence implicite, or thread::spawn exige que tout ce qui est capturé soit 'static (le "
        "thread pourrait techniquement survivre à la fonction main). Comme compteur est une "
        "variable locale de main, sa référence n'est pas 'static, donc le compilateur rejette ce "
        "code. Deux corrections sont possibles : (1) remplacer la boucle par un thread::scope(|s| "
        "{ ... s.spawn(...) ... }), qui garantit statiquement que tous les threads se terminent "
        "avant la fin du scope, ce qui autorise l'emprunt ; (2) envelopper compteur dans un "
        "Arc<Mutex<i32>> et cloner cet Arc (Arc::clone(&compteur)) avant chaque spawn, pour donner "
        "à chaque thread sa propre référence partagée 'static grâce au compteur atomique de l'Arc.",
  ),
  Exercise(
    id: 'ex-l-13-2-2',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-13',
    title: "Rc dans un thread",
    prompt:
        "Vrai ou faux : on peut remplacer Arc<Mutex<T>> par Rc<Mutex<T>> dans du code utilisant "
        "thread::spawn ; cela compile et fonctionne exactement de la même façon.",
    choices: const ["Vrai", "Faux"],
    correctAnswer: 'Faux',
    explanation: "Rc<T> n'implémente pas Send : le compilateur refuse de le transférer entre threads.",
    detailedCorrection:
        "C'est Faux. Rc<T> utilise un compteur de références non atomique pour des raisons de "
        "performance en contexte mono-thread : il n'implémente donc ni Send ni Sync, et le "
        "compilateur refuse toute tentative de le transférer ou de le partager entre threads, y "
        "compris via thread::spawn. Arc<T> (Atomic Reference Counted) utilise un compteur "
        "atomique, plus coûteux mais thread-safe, et implémente Send + Sync si T lui-même les "
        "implémente : c'est pourquoi Arc est la version obligatoire dès qu'on travaille avec "
        "plusieurs threads. Cette vérification a lieu entièrement à la compilation, avant même "
        "l'exécution du programme.",
  ),
  Exercise(
    id: 'ex-l-13-3-1',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-13',
    title: "Rc capturé par un thread",
    codeSnippet: 'use std::rc::Rc;\n'
        'use std::thread;\n'
        '\n'
        'fn main() {\n'
        '    let valeur = Rc::new(42);\n'
        '    thread::spawn(move || {\n'
        '        println!("{}", valeur);\n'
        '    });\n'
        '}',
    prompt:
        "Ce code ne compile pas avec une erreur mentionnant que Rc<i32> cannot be sent between "
        "threads safely (le trait Send n'est pas implémenté pour Rc<i32>). Expliquez pourquoi, et "
        "proposez une correction.",
    correctAnswer:
        "Rc<T> utilise un compteur de références non atomique, ce qui n'est pas thread-safe : "
        "Rc<T> n'implémente donc pas Send, et thread::spawn exige que tout ce qui est capturé par "
        "la closure soit Send + 'static. La correction consiste à remplacer Rc::new(42) par "
        "Arc::new(42) : Arc utilise un compteur de références atomique et implémente Send (et "
        "Sync), ce qui permet de le déplacer en toute sécurité vers un autre thread.",
    explanation:
        "Rc n'est pas Send à cause de son compteur non atomique ; il faut utiliser Arc pour du "
        "code multithread.",
    detailedCorrection:
        "Le compilateur refuse ce code car la closure passée à thread::spawn capture valeur (un "
        "Rc<i32>) par move, or thread::spawn exige que tout ce qui est capturé implémente Send. "
        "Rc<T> a été volontairement conçu sans synchronisation interne (son compteur de références "
        "est un simple entier non atomique) pour rester aussi rapide que possible en contexte "
        "mono-thread ; il n'implémente donc ni Send ni Sync. Le compilateur détecte cette violation "
        "à la compilation, avant même que le programme ne s'exécute, ce qui évite tout risque de "
        "corruption du compteur de références par accès concurrent depuis deux threads différents. "
        "La correction consiste simplement à remplacer Rc par Arc (Atomic Reference Counted), qui "
        "utilise un compteur atomique et implémente Send + Sync, sans changer le reste du code.",
  ),
  Exercise(
    id: 'ex-l-13-3-2',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-13',
    title: "Choisir entre Mutex et RwLock",
    prompt:
        "Vous avez une configuration partagée entre de nombreux threads qui la lisent très "
        "fréquemment, et un seul thread qui la met à jour occasionnellement. Quel outil de "
        "synchronisation choisiriez-vous entre Mutex<Config> et RwLock<Config>, et pourquoi ? "
        "Donnez un exemple d'utilisation avec Arc.",
    correctAnswer:
        "RwLock<Config> est préférable ici, car il autorise plusieurs lectures concurrentes sans "
        "se bloquer mutuellement (via read()), contrairement à Mutex qui sérialise tous les accès "
        "y compris entre lecteurs. Exemple : let config = Arc::new(RwLock::new(Config::default())); "
        "puis, dans chaque thread lecteur, let lecteur = Arc::clone(&config); let valeur = "
        "lecteur.read().unwrap(); pour lire, et config.write().unwrap() pour la mise à jour "
        "occasionnelle.",
    explanation:
        "RwLock permet des lectures concurrentes, ce qui est idéal quand les lectures dominent "
        "largement les écritures.",
    detailedCorrection:
        "Le profil d'accès décrit (beaucoup de lectures, très peu d'écritures) est exactement le "
        "cas d'usage pour lequel RwLock a été conçu. Avec un Mutex<Config>, même deux threads qui "
        "veulent seulement LIRE la configuration en même temps devraient se mettre en file "
        "d'attente l'un derrière l'autre, ce qui gaspille du parallélisme inutilement. Avec un "
        "RwLock<Config>, tous les lecteurs peuvent obtenir un accès en lecture (read()) "
        "simultanément tant qu'aucun écrivain n'est actif ; seul le thread qui appelle write() "
        "obtient un accès exclusif, et il attend que les lectures en cours se terminent. On "
        "combine RwLock avec Arc exactement comme pour Mutex, car RwLock seul ne permet pas à "
        "plusieurs threads d'en partager la propriété : Arc<RwLock<Config>> apporte le partage "
        "de propriété (Arc) par-dessus la synchronisation lecture/écriture (RwLock).",
  ),
];
