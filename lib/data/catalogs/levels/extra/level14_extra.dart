import '../../../../domain/models/lesson.dart';

/// Niveau 14 — chapitre complémentaire : communiquer et ne pas bloquer en async.
final chapterN14C4 = Chapter(
  id: 'n14-c4',
  levelId: 'niveau-14',
  title: 'Async en pratique',
  description: "Faire communiquer des tâches avec les canaux de Tokio, puis éviter de bloquer l'exécuteur : spawn_blocking et Mutex asynchrone.",
  lessons: [
    Lesson(
      id: 'l-14-4-1',
      chapterId: 'n14-c4',
      title: 'Faire communiquer des tâches avec tokio::sync::mpsc',
      objective: "Utiliser un canal asynchrone de Tokio pour envoyer des messages entre tâches, avec une capacité bornée qui régule les producteurs.",
      estimatedMinutes: 8,
      introduction:
          "Comme les threads, les tâches asynchrones communiquent volontiers par messages. Tokio fournit ses propres canaux, dont l'attente se fait avec .await, sans bloquer le thread.",
      explanation: const [
        "tokio::sync::mpsc::channel(capacite) crée un émetteur (Sender) et un récepteur (Receiver). La capacité est obligatoire : c'est le nombre de messages qui peuvent attendre dans le canal. tx.send(valeur).await envoie un message, en attendant qu'une place se libère si le canal est plein.",
        "Cette attente est la contre-pression (backpressure) : un producteur plus rapide que le consommateur est automatiquement ralenti, au lieu de remplir la mémoire. Le canal std::sync::mpsc::channel du niveau 13, lui, est illimité.",
        "rx.recv().await renvoie Some(message), ou None quand tous les émetteurs ont été détruits et que le canal est vide. while let Some(msg) = rx.recv().await est donc la boucle naturelle d'un consommateur : elle se termine toute seule quand plus personne ne peut envoyer.",
        "Pour plusieurs producteurs, on clone le Sender : chaque tâche reçoit le sien. Il faut penser à détruire l'émetteur d'origine (drop(tx)) s'il n'est pas utilisé, sinon le consommateur attendra indéfiniment.",
        "Tokio propose d'autres canaux selon le besoin : oneshot pour une réponse unique, broadcast pour que chaque message soit reçu par tous les abonnés, watch pour diffuser la dernière valeur d'un état.",
      ],
      analogy:
          "Un canal borné, c'est un tapis roulant de boulangerie avec dix places : les boulangers y posent les pains, le vendeur les prend. Si le tapis est plein, les boulangers attendent un peu au lieu d'empiler les pains par terre. Quand tous les boulangers sont rentrés chez eux et que le tapis est vide, le vendeur ferme la boutique.",
      codeExample: const CodeExample(
        caption: 'Trois producteurs, un consommateur',
        code: r'''use tokio::sync::mpsc;
use tokio::time::{sleep, Duration};

#[tokio::main]
async fn main() {
    let (tx, mut rx) = mpsc::channel::<String>(8);

    for id in 1..=3 {
        let tx = tx.clone();
        tokio::spawn(async move {
            for n in 1..=2 {
                sleep(Duration::from_millis(10 * id)).await;
                tx.send(format!("capteur {id} : mesure {n}")).await.unwrap();
            }
        });
    }
    drop(tx);

    let mut recues = 0;
    while let Some(message) = rx.recv().await {
        println!("{message}");
        recues += 1;
    }
    println!("{recues} messages reçus, canal fermé");
}''',
        lineNotes: [
          LineNote(line: 6, explanation: 'Un canal borné : au plus 8 messages en attente.'),
          LineNote(line: 9, explanation: 'Chaque tâche reçoit son propre émetteur.'),
          LineNote(line: 13, explanation: 'send attend si le canal est plein : c\'est la contre-pression.'),
          LineNote(line: 17, explanation: 'Sans ce drop, l\'émetteur d\'origine resterait vivant et la boucle ne se terminerait jamais.'),
          LineNote(line: 20, explanation: 'recv renvoie None quand tous les émetteurs sont détruits.'),
          LineNote(line: 24, explanation: 'Affiche « 6 messages reçus, canal fermé ».'),
        ],
      ),
      keyPoints: const [
        "mpsc::channel(n) crée un canal borné : send(…).await attend qu'une place se libère.",
        "rx.recv().await renvoie None quand tous les émetteurs ont disparu.",
        "On clone le Sender pour chaque producteur, et on détruit l'original s'il ne sert pas.",
        "oneshot, broadcast et watch couvrent les autres besoins de communication.",
      ],
      warnings: const [
        "Les messages de plusieurs producteurs arrivent dans un ordre qui dépend de leur vitesse : seul l'ordre des messages d'un même producteur est garanti.",
      ],
      commonMistakes: const [
        "Oublier drop(tx) après avoir cloné l'émetteur pour chaque tâche : le consommateur attend un message qui ne viendra jamais.",
        "Utiliser std::sync::mpsc dans du code asynchrone : son recv() bloque le thread de l'exécuteur au lieu de laisser travailler les autres tâches.",
        "Ignorer le Result de send : il signale que le récepteur a disparu, et qu'il est inutile de continuer à produire.",
      ],
      devTip:
          "Choisissez la capacité d'un canal en pensant à la mémoire maximale acceptable, pas à la vitesse : une capacité modeste suffit presque toujours, la contre-pression se charge du reste.",
      exerciseId: 'ex-l-14-4-1',
      correction:
          "L'émetteur tx d'origine n'est jamais détruit : même quand les tâches ont terminé, le canal a encore un émetteur vivant, donc recv() attend indéfiniment au lieu de renvoyer None. Il faut ajouter drop(tx); après la boucle qui lance les tâches.",
      summary:
          "Les canaux de Tokio font communiquer des tâches sans bloquer : un canal borné régule les producteurs, et recv() renvoie None quand tous les émetteurs ont disparu.",
    ),
    Lesson(
      id: 'l-14-4-2',
      chapterId: 'n14-c4',
      title: "Ne pas bloquer l'exécuteur : spawn_blocking et Mutex asynchrone",
      objective: "Repérer le code bloquant dans une tâche asynchrone, le déporter avec spawn_blocking, et choisir entre le Mutex de std et celui de Tokio.",
      estimatedMinutes: 9,
      introduction:
          "Un exécuteur asynchrone fait tourner de nombreuses tâches sur quelques threads, à condition que chaque tâche rende vite la main à chaque .await. Une seule tâche qui bloque son thread ralentit toutes les autres.",
      explanation: const [
        "Sont bloquants : std::thread::sleep, les lectures de fichiers de std::fs, un calcul de plusieurs millisecondes, ou l'attente d'un verrou très disputé. Pendant ce temps, le thread de l'exécuteur ne peut faire avancer aucune autre tâche.",
        "Pour les attentes, on utilise les versions asynchrones : tokio::time::sleep au lieu de std::thread::sleep, tokio::fs au lieu de std::fs. Pour un calcul lourd ou une bibliothèque qui n'existe qu'en version bloquante, on déporte le travail avec tokio::task::spawn_blocking(closure) : il s'exécute sur un groupe de threads réservé, et on attend son résultat avec .await.",
        "Pour un état partagé, le Mutex de std reste souvent le bon choix en async, à une condition : ne jamais garder son MutexGuard pendant un .await. Le verrou est alors pris et relâché sans pause, très vite. Garder un guard de std à travers un .await rend d'ailleurs la tâche non Send, et tokio::spawn la refuse.",
        "tokio::sync::Mutex se verrouille avec lock().await, et son guard peut être gardé pendant un .await : on l'utilise quand il faut garder le verrou pendant une opération asynchrone, par exemple écrire sur une connexion partagée. Il est plus lent que celui de std, donc à réserver à ce cas.",
      ],
      analogy:
          "L'exécuteur est un serveur qui s'occupe de vingt tables : il prend une commande, puis passe à la suivante pendant que la cuisine prépare. Un code bloquant, c'est le serveur qui reste planté devant une table à attendre que le client se décide. spawn_blocking, c'est appeler un collègue pour s'occuper de ce client hésitant.",
      codeExample: const CodeExample(
        caption: 'Un calcul lourd déporté et un compteur partagé',
        code: r'''use std::sync::{Arc, Mutex};
use tokio::task;

fn somme_lourde(n: u64) -> u64 {
    (1..=n).map(|x| x % 7).sum()
}

#[tokio::main]
async fn main() {
    let visites = Arc::new(Mutex::new(0u32));

    let mut taches = Vec::new();
    for _ in 0..3 {
        let visites = Arc::clone(&visites);
        taches.push(tokio::spawn(async move {
            {
                let mut v = visites.lock().unwrap();
                *v += 1;
            }
            tokio::time::sleep(std::time::Duration::from_millis(5)).await;
        }));
    }
    for t in taches {
        t.await.unwrap();
    }

    let resultat = task::spawn_blocking(|| somme_lourde(70_000_000)).await.unwrap();
    println!("visites : {}", visites.lock().unwrap());
    println!("somme : {resultat}");
}''',
        lineNotes: [
          LineNote(line: 4, explanation: 'Un calcul long et synchrone : il ne doit pas tourner directement dans une tâche async.'),
          LineNote(line: 10, explanation: 'Le Mutex de std suffit : son verrou ne sera jamais gardé pendant un .await.'),
          LineNote(line: 16, explanation: 'Un bloc limite la vie du guard : le verrou est relâché avant l\'await.'),
          LineNote(line: 20, explanation: 'La pause asynchrone de Tokio, et non std::thread::sleep.'),
          LineNote(line: 27, explanation: 'Le calcul tourne sur un thread réservé ; la tâche attend son résultat sans bloquer l\'exécuteur.'),
          LineNote(line: 28, explanation: 'Affiche « visites : 3 ».'),
          LineNote(line: 29, explanation: 'Affiche « somme : 210000000 ».'),
        ],
      ),
      keyPoints: const [
        "Une tâche asynchrone ne doit jamais bloquer son thread : sleep, fs et calculs lourds ont des alternatives.",
        "spawn_blocking déporte un code bloquant sur des threads réservés, et .await attend son résultat.",
        "Le Mutex de std convient en async si son guard n'est jamais gardé pendant un .await.",
        "tokio::sync::Mutex permet de garder le verrou pendant un .await, au prix d'un coût plus élevé.",
      ],
      warnings: const [
        "Un code bloquant ne provoque aucune erreur : le programme fonctionne, mais toutes les autres tâches ralentissent. Le symptôme typique est un serveur dont toutes les réponses deviennent lentes en même temps.",
      ],
      commonMistakes: const [
        "Appeler std::thread::sleep dans une fonction async : tout le thread de l'exécuteur s'arrête.",
        "Garder un MutexGuard de std jusqu'à un .await : la tâche n'est plus Send, et tokio::spawn signale « future cannot be sent between threads safely ».",
        "Utiliser tokio::sync::Mutex partout par précaution, alors qu'un Mutex de std, relâché avant chaque .await, est plus rapide.",
      ],
      devTip:
          "tokio-console, l'outil de diagnostic de Tokio, affiche les tâches qui gardent la main trop longtemps sans atteindre un .await : c'est le moyen le plus rapide de trouver un code bloquant caché.",
      exerciseId: 'ex-l-14-4-2',
      correction:
          "std::thread::sleep bloque le thread entier pendant une seconde : les autres tâches de ce thread ne peuvent pas avancer. Il faut tokio::time::sleep(Duration::from_secs(1)).await, qui rend la main à l'exécuteur pendant l'attente.",
      summary:
          "En async, rien ne doit bloquer le thread : on utilise les versions asynchrones des attentes, spawn_blocking pour le code bloquant, et le Mutex de std seulement s'il est relâché avant chaque .await.",
    ),
  ],
);
