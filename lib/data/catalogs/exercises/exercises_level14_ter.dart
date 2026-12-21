import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 14 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel14Ter = <Exercise>[
  // l-14-4-1 — tokio::sync::mpsc
  Exercise(
    id: 'ex-l-14-4-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-14',
    lessonId: 'l-14-4-1',
    title: 'Un consommateur qui attend pour rien',
    prompt: "Ce programme affiche bien les trois messages, mais ne se termine jamais. Quelle est l'erreur ?",
    codeSnippet: r'''use tokio::sync::mpsc;

#[tokio::main]
async fn main() {
    let (tx, mut rx) = mpsc::channel(4);
    for id in 0..3 {
        let tx = tx.clone();
        tokio::spawn(async move {
            tx.send(id).await.unwrap();
        });
    }
    while let Some(id) = rx.recv().await {
        println!("reçu {id}");
    }
    println!("fini");
}''',
    correctAnswer: "L'émetteur tx d'origine n'est jamais détruit : le canal a toujours un émetteur vivant, donc recv() attend un prochain message au lieu de renvoyer None. Il faut ajouter drop(tx); après la boucle qui lance les tâches.",
    explanation: "recv() ne renvoie None que lorsque tous les émetteurs, y compris l'original, ont disparu.",
    detailedCorrection:
        "Chaque tâche possède un clone de tx, détruit à la fin de la tâche. Mais l'émetteur d'origine vit dans main jusqu'à la fin de la fonction, c'est-à-dire après la boucle : du point de vue du canal, quelqu'un peut encore envoyer. recv() attend donc indéfiniment, et « fini » n'est jamais affiché. Avec drop(tx); juste avant le while let, le canal se ferme dès que les trois tâches ont terminé.",
  ),
  Exercise(
    id: 'ex-l-14-4-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-14',
    lessonId: 'l-14-4-1',
    title: 'Un canal plein',
    prompt: "Avec let (tx, rx) = tokio::sync::mpsc::channel(2);, que se passe-t-il si une tâche appelle tx.send(x).await alors que 2 messages attendent déjà dans le canal ?",
    choices: const [
      'La tâche attend qu\'une place se libère, sans bloquer le thread',
      'Le message est perdu',
      'send renvoie immédiatement une erreur',
      'Le programme panique',
    ],
    correctAnswer: 'La tâche attend qu\'une place se libère, sans bloquer le thread',
    explanation: "C'est la contre-pression : le producteur est mis en pause jusqu'à ce que le consommateur lise un message.",
    detailedCorrection:
        "Un canal borné ne perd jamais de message et ne panique pas quand il est plein : send(…).await suspend la tâche jusqu'à ce qu'une place se libère. Pendant ce temps, l'exécuteur fait avancer d'autres tâches. send renvoie une erreur seulement si le récepteur a été détruit. Pour essayer d'envoyer sans attendre, il existe try_send, qui renvoie une erreur si le canal est plein.",
  ),
  Exercise(
    id: 'ex-l-14-4-1-c',
    type: ExerciseType.choisirType,
    levelId: 'niveau-14',
    lessonId: 'l-14-4-1',
    title: 'Une seule réponse',
    prompt: "Une tâche lance un calcul dans une autre tâche et attend une seule réponse en retour. Quel canal de Tokio est fait pour ce cas ?",
    choices: const [
      'tokio::sync::oneshot',
      'tokio::sync::broadcast',
      'tokio::sync::watch',
      'std::sync::mpsc',
    ],
    correctAnswer: 'tokio::sync::oneshot',
    explanation: "oneshot transporte exactement un message, d'un émetteur vers un récepteur.",
    detailedCorrection:
        "oneshot::channel() crée une paire dont l'émetteur ne peut envoyer qu'une fois : c'est le moyen idiomatique de renvoyer une réponse. broadcast envoie chaque message à plusieurs abonnés, watch diffuse la dernière valeur d'un état, et std::sync::mpsc bloquerait le thread de l'exécuteur à la réception.",
  ),

  // l-14-4-2 — Ne pas bloquer l'exécuteur
  Exercise(
    id: 'ex-l-14-4-2',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-14',
    lessonId: 'l-14-4-2',
    title: 'Une pause qui ralentit tout',
    prompt: "Dans ce serveur, chaque requête attend une seconde avant de répondre. Sous charge, toutes les requêtes deviennent beaucoup plus lentes qu'une seconde. Quelle est l'erreur ?",
    codeSnippet: r'''use std::time::Duration;

async fn traiter(requete: u32) -> String {
    std::thread::sleep(Duration::from_secs(1));
    format!("réponse {requete}")
}''',
    correctAnswer: "std::thread::sleep bloque tout le thread de l'exécuteur : les autres tâches de ce thread ne peuvent plus avancer. Il faut utiliser tokio::time::sleep(Duration::from_secs(1)).await, qui rend la main pendant l'attente.",
    explanation: "Une pause synchrone dans une fonction async bloque le thread ; la pause de Tokio laisse travailler les autres tâches.",
    detailedCorrection:
        "L'exécuteur fait tourner de nombreuses tâches sur quelques threads. std::thread::sleep endort le thread lui-même : pendant une seconde, aucune autre tâche de ce thread ne progresse. Avec beaucoup de requêtes, elles s'attendent les unes les autres. tokio::time::sleep(…).await, lui, suspend uniquement la tâche courante et rend le thread à l'exécuteur, qui traite d'autres requêtes pendant l'attente.",
  ),
  Exercise(
    id: 'ex-l-14-4-2-b',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-14',
    lessonId: 'l-14-4-2',
    title: 'Un verrou à travers un await',
    prompt: "tokio::spawn refuse cette tâche avec error: future cannot be sent between threads safely, et la note « has type MutexGuard<'_, u32> which is not Send … await occurs here, with guard maybe used later ». Expliquez.",
    codeSnippet: r'''use std::sync::{Arc, Mutex};

async fn incrementer(compteur: Arc<Mutex<u32>>) {
    let mut n = compteur.lock().unwrap();
    tokio::time::sleep(std::time::Duration::from_millis(10)).await;
    *n += 1;
}''',
    correctAnswer: "Le MutexGuard de std est gardé pendant le .await. Or une tâche peut reprendre sur un autre thread après un .await, et ce guard n'est pas Send. Il faut relâcher le verrou avant l'attente (modifier n, puis le détruire avant le sleep), ou utiliser tokio::sync::Mutex si le verrou doit vraiment être gardé.",
    explanation: "Un guard de std ne doit jamais traverser un .await : la tâche ne serait plus Send.",
    detailedCorrection:
        "Après un .await, Tokio peut reprendre la tâche sur n'importe quel thread de son groupe. Tout ce que la tâche garde en vie à travers l'await doit donc être Send. Le MutexGuard de std ne l'est pas : un verrou de std doit être relâché par le thread qui l'a pris. En plus, garder le verrou pendant 10 ms bloquerait les autres tâches. La correction la plus simple : faire la modification dans un bloc { let mut n = compteur.lock().unwrap(); *n += 1; } avant le sleep. Si le verrou doit couvrir l'attente, tokio::sync::Mutex et son lock().await conviennent.",
  ),
  Exercise(
    id: 'ex-l-14-4-2-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-14',
    lessonId: 'l-14-4-2',
    title: 'Déporter un calcul lourd',
    prompt: "compresser est une fonction synchrone qui met plusieurs secondes à s'exécuter. Complétez la ligne pour l'exécuter sans bloquer l'exécuteur.",
    codeSnippet: r'''async fn traiter(donnees: Vec<u8>) -> Vec<u8> {
    tokio::task::___(move || compresser(donnees))
        .await
        .unwrap()
}''',
    correctAnswer: "spawn_blocking",
    explanation: "spawn_blocking exécute la closure sur un groupe de threads réservé au code bloquant.",
    detailedCorrection:
        "spawn_blocking lance la closure sur un thread dédié au code bloquant, et renvoie un JoinHandle qu'on attend avec .await : la tâche courante est suspendue sans bloquer les threads de l'exécuteur. unwrap() traite le cas où la closure aurait paniqué. move transfère donnees dans la closure, qui doit être 'static. tokio::spawn ne conviendrait pas : il exécuterait le calcul sur un thread de l'exécuteur, qu'il bloquerait.",
  ),
];
