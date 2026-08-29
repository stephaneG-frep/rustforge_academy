import '../../../domain/models/lesson.dart';

final level13 = LearningLevel(
  id: 'niveau-13',
  index: 13,
  title: 'Concurrence',
  subtitle: "Threads, channels, Mutex et Arc pour écrire du code Rust concurrent et sûr.",
  chapters: [
    Chapter(
      id: 'n13-c1',
      levelId: 'niveau-13',
      title: "Threads et channels",
      description:
          "Créer des threads avec spawn, attendre leur fin avec join, et les faire communiquer avec des channels.",
      lessons: [
        Lesson(
          id: 'l-13-1-1',
          chapterId: 'n13-c1',
          title: "Créer des threads avec spawn et join",
          objective: "Savoir lancer un thread avec thread::spawn et attendre sa fin avec join.",
          estimatedMinutes: 7,
          introduction:
              "Rust permet de lancer de vrais threads système avec std::thread, sans bibliothèque externe.",
          explanation: const [
            "thread::spawn prend une closure et lance immédiatement un nouveau thread du système "
                "d'exploitation pour l'exécuter. La fonction retourne un JoinHandle, une valeur qui "
                "représente ce thread en cours d'exécution.",
            "L'ordre d'exécution entre le thread principal et le thread créé n'est pas garanti : "
                "c'est le planificateur (scheduler) de l'OS qui décide, ce qui explique pourquoi le "
                "résultat affiché peut varier légèrement d'une exécution à l'autre.",
            "handle.join() bloque le thread appelant jusqu'à ce que le thread représenté par ce "
                "handle se termine. Elle retourne un Result : Ok si le thread s'est terminé "
                "normalement, Err si le thread a paniqué.",
            "Le compilateur vérifie, via le trait Send, que tout ce qui est capturé par la closure "
                "peut être transféré en toute sécurité vers un autre thread : c'est une garantie "
                "obtenue à la compilation, sans coût à l'exécution.",
          ],
          analogy:
              "Deux ouvriers travaillent sur le même chantier : l'un continue de poser des briques "
              "(le thread principal), l'autre part chercher du matériel (le thread créé). join() "
              "revient à attendre que l'ouvrier parti au dépôt soit rentré avant de continuer.",
          codeExample: const CodeExample(
            caption: "Lancer un thread et attendre sa fin",
            code: 'use std::thread;\n'
                '\n'
                'fn main() {\n'
                '    let handle = thread::spawn(|| {\n'
                '        for i in 1..=5 {\n'
                '            println!("Thread enfant : {}", i);\n'
                '        }\n'
                '    });\n'
                '\n'
                '    for i in 1..=3 {\n'
                '        println!("Thread principal : {}", i);\n'
                '    }\n'
                '\n'
                '    handle.join().unwrap();\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "Importe le module thread de la bibliothèque standard."),
              LineNote(
                line: 4,
                explanation:
                    "thread::spawn lance un nouveau thread OS et exécute la closure passée en argument ; il retourne un JoinHandle.",
              ),
              LineNote(
                line: 14,
                explanation:
                    "join() bloque le thread principal jusqu'à la fin du thread enfant ; unwrap() panique si ce dernier a paniqué.",
              ),
            ],
          ),
          keyPoints: const [
            "thread::spawn crée un thread OS et retourne un JoinHandle.",
            "join() bloque jusqu'à la fin du thread et propage les panics via un Result.",
            "L'ordre d'exécution entre threads n'est jamais garanti.",
          ],
          warnings: const [
            "Si le thread principal se termine avant qu'un join() n'ait été appelé, les threads "
                "enfants encore actifs sont interrompus brutalement.",
            "Chaque thread OS a un coût réel (mémoire, création) : évitez d'en créer des milliers "
                "pour des tâches très courtes.",
          ],
          commonMistakes: const [
            "Oublier d'appeler join(), ce qui empêche de garantir que le thread enfant a bien "
                "terminé avant la fin de main.",
            "Capturer une référence à une variable locale sans move devant la closure, ce qui "
                "provoque une erreur car le compilateur ne peut pas garantir sa durée de vie.",
          ],
          devTip:
              "Ajoutez move devant la closure passée à spawn dès que vous capturez une variable : "
              "c'est presque toujours ce que vous voulez pour un thread.",
          exerciseId: 'ex-l-13-1-1',
          correction:
              "thread::spawn lance le thread enfant, qui affiche ses messages en parallèle du "
              "thread principal ; handle.join().unwrap() attend la fin du thread enfant avant que "
              "main ne se termine, garantissant que tous ses messages sont bien affichés.",
          summary:
              "thread::spawn crée un thread, join() attend sa fin ; l'ordre d'affichage entre "
              "threads n'est jamais garanti.",
        ),
        Lesson(
          id: 'l-13-1-2',
          chapterId: 'n13-c1',
          title: "Communiquer avec des channels (mpsc)",
          objective: "Faire communiquer deux threads en s'échangeant des messages via un channel mpsc.",
          estimatedMinutes: 8,
          introduction:
              "Plutôt que de partager de la mémoire, on peut faire communiquer des threads en "
              "s'envoyant des messages via un channel.",
          explanation: const [
            "Les channels permettent à des threads de communiquer sans mémoire partagée explicite : "
                "on envoie des messages plutôt que d'accéder directement aux mêmes données.",
            "mpsc signifie multiple producer, single consumer : plusieurs émetteurs (Sender, "
                "clonables) peuvent envoyer des messages vers un seul récepteur (Receiver).",
            "send() transfère la propriété (ownership) de la valeur envoyée : il devient impossible "
                "de continuer à l'utiliser côté émetteur après l'envoi, ce qui évite par construction "
                "les data races sur cette donnée.",
            "Itérer directement sur le récepteur (for x in rx) bloque le thread consommateur "
                "jusqu'à réception d'un message, et la boucle se termine automatiquement quand tous "
                "les émetteurs correspondants ont été abandonnés (dropped).",
          ],
          analogy:
              "Un channel mpsc, c'est une boîte aux lettres à sens unique : le facteur (thread "
              "producteur) dépose des lettres, le destinataire (thread principal) les récupère une "
              "par une, dans l'ordre où elles sont arrivées.",
          codeExample: const CodeExample(
            caption: "Envoyer des messages d'un thread vers un autre",
            code: 'use std::sync::mpsc;\n'
                'use std::thread;\n'
                '\n'
                'fn main() {\n'
                '    let (tx, rx) = mpsc::channel();\n'
                '\n'
                '    thread::spawn(move || {\n'
                '        let messages = vec!["salut", "depuis", "le", "thread"];\n'
                '        for msg in messages {\n'
                '            tx.send(msg.to_string()).unwrap();\n'
                '        }\n'
                '    });\n'
                '\n'
                '    for recu in rx {\n'
                '        println!("Reçu : {}", recu);\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "mpsc = multiple producer, single consumer : le module de channels de std."),
              LineNote(line: 5, explanation: "mpsc::channel() crée une paire émetteur (tx) / récepteur (rx)."),
              LineNote(line: 7, explanation: "move transfère la propriété de tx dans la closure exécutée par le thread enfant."),
              LineNote(
                line: 14,
                explanation:
                    "Itérer sur rx bloque et reçoit les messages jusqu'à ce que tous les émetteurs soient fermés.",
              ),
            ],
          ),
          keyPoints: const [
            "mpsc::channel() retourne une paire (Sender, Receiver).",
            "send() déplace (move) la valeur envoyée ; le récepteur en devient seul propriétaire.",
            "La boucle for sur rx se termine quand tous les Sender associés ont été abandonnés.",
          ],
          warnings: const [
            "tx doit être cloné (tx.clone()) si plusieurs threads doivent envoyer sur le même "
                "channel : un seul tx ne peut être déplacé (move) que dans une seule closure.",
            "Un récepteur qui attend indéfiniment (recv() bloquant) alors qu'aucun émetteur "
                "n'enverra plus rien crée un blocage silencieux du thread.",
          ],
          commonMistakes: const [
            "Oublier move devant la closure alors qu'on y capture tx, ce qui provoque une erreur "
                "de compilation.",
            "Essayer de réutiliser une variable après l'avoir envoyée avec send(), ce qui échoue "
                "car send() en a pris la propriété.",
          ],
          devTip:
              "Pour un pattern producteur/consommateur avec plusieurs producteurs, clonez tx autant "
              "de fois que nécessaire avant de le déplacer dans chaque thread.",
          exerciseId: 'ex-l-13-1-2',
          correction:
              "Le thread enfant envoie quatre messages via tx.send(...) ; le thread principal les "
              "reçoit un par un en itérant sur rx, dans l'ordre d'envoi, jusqu'à ce que tx soit "
              "abandonné à la fin de la closure, ce qui ferme naturellement la boucle.",
          summary:
              "Les channels mpsc permettent d'échanger des messages entre threads sans mémoire "
              "partagée ; send() déplace la valeur, et le récepteur peut être itéré directement.",
        ),
      ],
    ),
    Chapter(
      id: 'n13-c2',
      levelId: 'niveau-13',
      title: "Partager l'état avec Mutex et Arc",
      description:
          "Protéger une donnée partagée avec Mutex, la partager entre threads avec Arc, et comprendre Send/Sync.",
      lessons: [
        Lesson(
          id: 'l-13-2-1',
          chapterId: 'n13-c2',
          title: "Protéger une donnée partagée avec Mutex",
          objective: "Comprendre comment Mutex protège l'accès concurrent à une donnée.",
          estimatedMinutes: 8,
          introduction:
              "Un Mutex garantit qu'un seul thread à la fois peut accéder à la donnée qu'il protège.",
          explanation: const [
            "Un Mutex<T> (mutual exclusion) enveloppe une valeur et garantit qu'un seul thread à la "
                "fois peut y accéder, en lecture comme en écriture, via lock().",
            "lock() retourne un MutexGuard, une sorte de référence intelligente qui déréférence vers "
                "la donnée protégée et relâche automatiquement le verrou dès qu'elle sort de portée "
                "(un pattern appelé RAII).",
            "thread::scope permet à des threads de courte durée d'emprunter des données locales "
                "(comme un Mutex) sans avoir besoin d'une propriété partagée explicite : Rust "
                "garantit statiquement que tous les threads du scope se terminent avant qu'il ne "
                "rende la main.",
            "Si un thread panique alors qu'il détient le verrou, le Mutex est marqué empoisonné "
                "(poisoned) : les appels suivants à lock() retournent une erreur, ce qui protège "
                "contre l'utilisation d'une donnée potentiellement incohérente.",
          ],
          analogy:
              "Un Mutex, c'est un carnet unique posé sur une table : un seul ouvrier peut le prendre "
              "pour écrire dedans à la fois, et il le repose automatiquement (déverrouille) dès "
              "qu'il a terminé.",
          codeExample: const CodeExample(
            caption: "Incrémenter un compteur partagé en toute sécurité",
            code: 'use std::sync::Mutex;\n'
                'use std::thread;\n'
                '\n'
                'fn main() {\n'
                '    let compteur = Mutex::new(0);\n'
                '\n'
                '    thread::scope(|s| {\n'
                '        for _ in 0..10 {\n'
                '            s.spawn(|| {\n'
                '                let mut valeur = compteur.lock().unwrap();\n'
                '                *valeur += 1;\n'
                '            });\n'
                '        }\n'
                '    });\n'
                '\n'
                '    println!("Résultat : {}", *compteur.lock().unwrap());\n'
                '}',
            lineNotes: [
              LineNote(line: 5, explanation: "Mutex::new(0) crée un verrou protégeant la valeur 0."),
              LineNote(
                line: 7,
                explanation:
                    "thread::scope permet aux threads lancés avec s.spawn d'emprunter des variables locales en toute sécurité.",
              ),
              LineNote(
                line: 10,
                explanation:
                    "lock() acquiert le verrou (en bloquant si un autre thread le détient déjà) et retourne un MutexGuard.",
              ),
              LineNote(line: 11, explanation: "*valeur déréférence le MutexGuard pour modifier la donnée protégée."),
            ],
          ),
          keyPoints: const [
            "Mutex<T> protège une valeur : un seul thread peut la posséder (lock) à la fois.",
            "lock() retourne un MutexGuard qui déréférence vers la donnée et déverrouille "
                "automatiquement à la fin de sa portée.",
            "thread::scope permet d'emprunter des données locales dans des threads sans Arc, tant "
                "que tous les threads se terminent dans le scope.",
          ],
          warnings: const [
            "Garder un MutexGuard plus longtemps que nécessaire bloque les autres threads : "
                "limitez sa portée au strict minimum.",
            "Un même thread qui tente de reverrouiller un Mutex qu'il détient déjà provoque un "
                "deadlock.",
          ],
          commonMistakes: const [
            "Oublier que lock() retourne un Result (à cause du poisoning) et l'utiliser comme si "
                "c'était directement la valeur protégée.",
            "Vouloir partager un Mutex entre threads spawn classiques (hors scope) sans Arc : le "
                "compilateur refuse car la référence n'est pas 'static.",
          ],
          devTip:
              "Préférez thread::scope pour des threads de courte durée qui empruntent des données "
              "locales : c'est plus simple qu'Arc<Mutex<T>> quand c'est possible.",
          exerciseId: 'ex-l-13-2-1',
          correction:
              "Chaque thread créé dans le scope appelle compteur.lock().unwrap() pour obtenir un "
              "accès exclusif temporaire, incrémente la valeur, puis relâche automatiquement le "
              "verrou ; thread::scope garantit que les dix threads terminent avant l'affichage final.",
          summary:
              "Mutex<T> protège une donnée partagée avec lock()/MutexGuard ; thread::scope permet "
              "d'emprunter des données locales sans Arc pour des threads bornés.",
        ),
        Lesson(
          id: 'l-13-2-2',
          chapterId: 'n13-c2',
          title: "Partager la propriété entre threads avec Arc",
          objective: "Utiliser Arc<Mutex<T>> pour partager un état mutable entre plusieurs threads spawn.",
          estimatedMinutes: 9,
          introduction:
              "Pour des threads spawn classiques (hors scope), il faut partager la propriété d'une "
              "donnée entre threads avec Arc.",
          explanation: const [
            "Contrairement à thread::scope, thread::spawn classique exige que les données capturées "
                "vivent aussi longtemps que 'static, car rien ne garantit que le thread se termine "
                "avant la fonction appelante.",
            "Arc<T> (Atomic Reference Counted) est l'équivalent thread-safe de Rc<T> : plusieurs "
                "threads peuvent posséder collectivement la même donnée, chacun via son propre "
                "clone du pointeur, le compteur de références étant mis à jour de façon atomique.",
            "Le pattern Arc<Mutex<T>> est extrêmement courant en Rust : Arc gère le partage de la "
                "propriété entre threads, Mutex gère l'exclusion mutuelle sur la donnée elle-même.",
            "Send et Sync sont deux traits marqueurs vérifiés par le compilateur : Send signifie "
                "qu'un type peut être transféré vers un autre thread, Sync signifie qu'il peut être "
                "partagé par référence entre threads. Rc<T> n'est ni Send ni Sync, contrairement à "
                "Arc<T> ; le compilateur refuse donc de compiler du code qui violerait ces garanties.",
          ],
          analogy:
              "Arc, c'est un contrat de copropriété d'un même appartement (le Mutex) : chaque "
              "colocataire a sa propre clé (son clone d'Arc) qui donne accès au même appartement, "
              "et un compteur central sait combien de clés existent encore.",
          codeExample: const CodeExample(
            caption: "Un compteur partagé entre dix threads",
            code: 'use std::sync::{Arc, Mutex};\n'
                'use std::thread;\n'
                '\n'
                'fn main() {\n'
                '    let compteur = Arc::new(Mutex::new(0));\n'
                '    let mut handles = vec![];\n'
                '\n'
                '    for _ in 0..10 {\n'
                '        let compteur = Arc::clone(&compteur);\n'
                '        let handle = thread::spawn(move || {\n'
                '            let mut valeur = compteur.lock().unwrap();\n'
                '            *valeur += 1;\n'
                '        });\n'
                '        handles.push(handle);\n'
                '    }\n'
                '\n'
                '    for handle in handles {\n'
                '        handle.join().unwrap();\n'
                '    }\n'
                '\n'
                '    println!("Résultat : {}", *compteur.lock().unwrap());\n'
                '}',
            lineNotes: [
              LineNote(
                line: 5,
                explanation: "Arc::new(Mutex::new(0)) combine un compteur de références atomique avec un verrou.",
              ),
              LineNote(
                line: 9,
                explanation:
                    "Arc::clone(&compteur) incrémente le compteur de références et crée un nouveau pointeur vers la même donnée.",
              ),
              LineNote(line: 10, explanation: "move transfère la propriété du clone d'Arc (pas de l'original) dans le thread."),
              LineNote(
                line: 21,
                explanation: "Après join() de tous les threads, la valeur protégée reflète bien les dix incrémentations.",
              ),
            ],
          ),
          keyPoints: const [
            "Arc<T> permet à plusieurs threads de partager la propriété d'une même donnée via un "
                "compteur de références atomique.",
            "Le pattern Arc<Mutex<T>> combine partage de propriété (Arc) et exclusion mutuelle "
                "(Mutex).",
            "Send (transférable entre threads) et Sync (partageable par référence entre threads) "
                "sont vérifiés par le compilateur ; Rc<T> n'est ni Send ni Sync, contrairement à "
                "Arc<T>.",
          ],
          warnings: const [
            "Arc::clone ne clone pas la donnée interne, seulement le pointeur partagé : toute "
                "modification via le Mutex est visible par tous les clones.",
            "Utiliser Rc<Mutex<T>> à la place d'Arc<Mutex<T>> ne compile pas dans un contexte "
                "multithread : c'est le compilateur qui vous protège.",
          ],
          commonMistakes: const [
            "Oublier de cloner l'Arc avant de le déplacer dans la boucle : le premier thread "
                "capturerait l'original et les threads suivants échoueraient à la compilation.",
            "Confondre Arc::clone(&compteur) (clone du pointeur, peu coûteux) avec un clone "
                "profond de la donnée protégée.",
          ],
          devTip:
              "Appelez toujours Arc::clone(&x) plutôt que x.clone() dans du code partagé : c'est "
              "strictement équivalent, mais rend explicite qu'on clone un pointeur, pas la donnée.",
          exerciseId: 'ex-l-13-2-2',
          correction:
              "Chaque itération clone l'Arc (Arc::clone(&compteur)) avant de le déplacer dans la "
              "closure du thread spawn ; les dix threads partagent ainsi la même donnée protégée "
              "par le Mutex, et join() garantit qu'ils sont tous terminés avant l'affichage final.",
          summary:
              "Arc<Mutex<T>> est le duo standard pour partager un état mutable entre threads ; "
              "Send et Sync sont vérifiés par le compilateur pour garantir l'absence de data races.",
        ),
      ],
    ),
  ],
);
