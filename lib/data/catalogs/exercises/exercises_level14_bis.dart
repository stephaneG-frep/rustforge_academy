import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 14 (2 par leçon).
final exercisesLevel14Bis = <Exercise>[
  // l-14-1-1 — async, await et futures paresseuses
  Exercise(
    id: 'ex-l-14-1-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-14',
    lessonId: 'l-14-1-1',
    title: "Une future qui attend son tour",
    prompt: "Quelle est la sortie exacte de ce programme (Tokio est installé) ?",
    codeSnippet: r'''async fn dire(msg: &str) {
    println!("{}", msg);
}

#[tokio::main]
async fn main() {
    let f = dire("deux");
    println!("un");
    f.await;
    println!("trois");
}''',
    correctAnswer: "un\ndeux\ntrois",
    explanation: "Appeler dire(\"deux\") crée seulement une future : son corps ne s'exécute qu'au .await.",
    detailedCorrection:
        "Une fonction async renvoie une valeur qui implémente Future, sans rien exécuter. let f = dire(\"deux\") ne fait donc rien de visible, et « un » s'affiche en premier. f.await lance enfin le corps de dire, qui affiche « deux », puis main continue avec « trois ». Une future jamais attendue ne s'exécute jamais : le compilateur avertit d'ailleurs avec unused implementer of `Future` that must be used.",
  ),
  Exercise(
    id: 'ex-l-14-1-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-14',
    lessonId: 'l-14-1-1',
    title: "await hors d'une fonction async",
    prompt: "Vrai ou faux ? On peut utiliser .await dans n'importe quelle fonction, async ou non.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: ".await n'est permis que dans une fonction ou un bloc async (sinon error[E0728]).",
    detailedCorrection:
        "C'est faux. .await suspend la fonction en cours jusqu'à ce que la future soit prête ; seule une fonction async peut être suspendue puis reprise, car le compilateur la transforme en machine à états. Dans une fonction ordinaire, il signale E0728 (`await` is only allowed inside `async` functions and blocks). Pour lancer du code async depuis un main synchrone, on passe par un exécuteur, par exemple avec #[tokio::main].",
  ),

  // l-14-1-2 — Exécuteur, poll et Waker
  Exercise(
    id: 'ex-l-14-1-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-14',
    lessonId: 'l-14-1-2',
    title: "Le sens de Poll::Pending",
    prompt: "Que signifie un appel à poll() qui renvoie Poll::Pending ?",
    choices: const [
      "La future n'est pas encore prête ; elle préviendra l'exécuteur via le Waker quand elle pourra avancer",
      "La future a échoué et doit être abandonnée",
      "L'exécuteur doit rappeler poll() immédiatement, en boucle",
      "La future est terminée mais n'a pas de valeur de retour",
    ],
    correctAnswer: "La future n'est pas encore prête ; elle préviendra l'exécuteur via le Waker quand elle pourra avancer",
    explanation: "Pending veut dire « pas encore » ; Ready(valeur) veut dire « terminé ».",
    detailedCorrection:
        "poll() renvoie Poll::Ready(v) quand le résultat est disponible, ou Poll::Pending sinon. Dans ce cas, la future a enregistré le Waker reçu dans le Context ; quand l'événement attendu arrive (données réseau, minuterie…), elle appelle wake(), et l'exécuteur la repolle. Rappeler poll() en boucle fonctionnerait, mais gaspillerait le processeur : c'est justement ce que le Waker évite.",
  ),
  Exercise(
    id: 'ex-l-14-1-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-14',
    lessonId: 'l-14-1-2',
    title: "Oublier le Waker",
    prompt: "Vrai ou faux ? Si une future renvoie Poll::Pending sans jamais faire appeler le Waker, l'exécuteur risque de ne plus jamais la repoller, et la tâche reste bloquée.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Un exécuteur efficace ne repolle une future que lorsqu'elle a été réveillée.",
    detailedCorrection:
        "C'est vrai. Renvoyer Pending est une promesse : « je te préviendrai ». L'exécuteur range alors la tâche et passe aux autres. Si personne n'appelle wake() sur le Waker, la tâche n'est jamais reprise : le programme semble figé, sans erreur. Les futures de Tokio, comme sleep ou la lecture d'un socket, gèrent cela pour vous ; il faut y penser seulement quand on implémente Future à la main.",
  ),

  // l-14-2-1 — Mettre en place Tokio
  Exercise(
    id: 'ex-l-14-2-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-14',
    lessonId: 'l-14-2-1',
    title: "Un main async sans runtime",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''use std::time::Duration;

async fn main() {
    tokio::time::sleep(Duration::from_millis(100)).await;
    println!("réveillé");
}''',
    correctAnswer: "main ne peut pas être async tout seul (error[E0752]: `main` function is not allowed to be `async`). Il faut ajouter #[tokio::main] au-dessus de async fn main().",
    explanation: "Rust ne fournit pas d'exécuteur : #[tokio::main] démarre le runtime Tokio et y exécute main.",
    detailedCorrection:
        "Une future ne fait rien sans exécuteur pour la poller, et la bibliothèque standard n'en contient pas. La macro #[tokio::main] réécrit main en une fonction synchrone qui crée un runtime Tokio, puis appelle block_on sur le corps async. Il faut aussi tokio dans Cargo.toml, avec les fonctionnalités nécessaires, par exemple features = [\"full\"] ou au moins \"macros\", \"rt-multi-thread\" et \"time\".",
  ),
  Exercise(
    id: 'ex-l-14-2-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-14',
    lessonId: 'l-14-2-1',
    title: "Attendre dans du code async",
    prompt: "Dans une fonction async exécutée par Tokio, comment attendre une seconde sans bloquer les autres tâches ?",
    choices: const [
      "tokio::time::sleep(Duration::from_secs(1)).await;",
      "std::thread::sleep(Duration::from_secs(1));",
      "tokio::time::sleep(Duration::from_secs(1));",
      "loop {} pendant une seconde",
    ],
    correctAnswer: "tokio::time::sleep(Duration::from_secs(1)).await;",
    explanation: "tokio::time::sleep rend la main au runtime pendant l'attente ; il faut l'attendre avec .await.",
    detailedCorrection:
        "std::thread::sleep bloque tout le thread du runtime : les autres tâches qui partagent ce thread sont figées pendant une seconde. tokio::time::sleep renvoie une future : avec .await, la tâche se suspend et le runtime en exécute d'autres. Sans .await, la future est créée puis jetée, et rien n'attend. Une boucle active consommerait 100 % d'un cœur.",
  ),

  // l-14-2-2 — tokio::spawn et JoinHandle
  Exercise(
    id: 'ex-l-14-2-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-14',
    lessonId: 'l-14-2-2',
    title: "Récupérer le résultat d'une tâche",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''#[tokio::main]
async fn main() {
    let h1 = tokio::spawn(async { 2 * 21 });
    let h2 = tokio::spawn(async { String::from("ok") });
    let n = h1.await.unwrap();
    let s = h2.await.unwrap();
    println!("{} {}", n, s);
}''',
    correctAnswer: "42 ok",
    explanation: "Chaque JoinHandle s'attend avec .await et renvoie un Result ; unwrap() donne la valeur de la tâche.",
    detailedCorrection:
        "tokio::spawn lance les deux tâches tout de suite, en parallèle avec main. h1.await renvoie Ok(42), ou Err(JoinError) si la tâche avait paniqué ou été annulée. Même si h2 se termine avant h1, ses résultats sont lus dans l'ordre choisi par main : l'affichage est toujours « 42 ok ».",
  ),
  Exercise(
    id: 'ex-l-14-2-2-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-14',
    lessonId: 'l-14-2-2',
    title: "expected i32, found Result",
    prompt: "Le compilateur affiche error[E0308]: mismatched types, expected `i32`, found `Result<i32, JoinError>`. Expliquez et corrigez.",
    codeSnippet: r'''#[tokio::main]
async fn main() {
    let h = tokio::spawn(async { 10 });
    let n: i32 = h.await;
    println!("{}", n);
}''',
    correctAnswer: "Attendre un JoinHandle renvoie un Result, car la tâche a pu paniquer ou être annulée. Il faut traiter ce Result : let n: i32 = h.await.unwrap(); (ou un match, ou ? dans une fonction qui le permet).",
    explanation: "JoinHandle<T> produit un Result<T, JoinError>, pas directement T.",
    detailedCorrection:
        "Une tâche lancée avec tokio::spawn vit indépendamment de celle qui l'attend : elle peut paniquer, ou être annulée avec abort(). Tokio rapporte ces cas par Err(JoinError) au lieu de faire paniquer l'appelant. unwrap() propage la panique, ce qui convient à un exemple ; en production, on peut tester e.is_panic() ou e.is_cancelled() dans un match.",
  ),

  // l-14-3-1 — Réseau asynchrone
  Exercise(
    id: 'ex-l-14-3-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-14',
    lessonId: 'l-14-3-1',
    title: "Une connexion jamais attendue",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''use tokio::io::AsyncWriteExt;
use tokio::net::TcpStream;

#[tokio::main]
async fn main() -> std::io::Result<()> {
    let mut stream = TcpStream::connect("127.0.0.1:8080")?;
    stream.write_all(b"ping").await?;
    Ok(())
}''',
    correctAnswer: "TcpStream::connect renvoie une future : il faut l'attendre avant d'appliquer ?. Il faut écrire TcpStream::connect(\"127.0.0.1:8080\").await?.",
    explanation: "? s'applique à un Result ; la future doit d'abord être attendue pour produire ce Result.",
    detailedCorrection:
        "Dans Tokio, connect est une fonction async : son appel produit une future, qui n'implémente pas Try. Le compilateur refuse donc le ? (the `?` operator can only be applied to values that implement `Try`) et suggère lui-même d'ajouter .await. Avec .await?, on obtient d'abord le Result<TcpStream>, puis ? en extrait le flux ou propage l'erreur.",
  ),
  Exercise(
    id: 'ex-l-14-3-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-14',
    lessonId: 'l-14-3-1',
    title: "Le trait qui fournit read",
    prompt: "Pour appeler stream.read(&mut tampon).await sur un tokio::net::TcpStream, quel trait faut-il importer ?",
    choices: const [
      "tokio::io::AsyncReadExt",
      "std::io::Read",
      "tokio::io::AsyncWriteExt",
      "std::future::Future",
    ],
    correctAnswer: "tokio::io::AsyncReadExt",
    explanation: "Les méthodes read, read_exact ou read_to_end asynchrones viennent d'AsyncReadExt.",
    detailedCorrection:
        "TcpStream implémente le trait de bas niveau AsyncRead ; les méthodes pratiques qui renvoient des futures (read, read_to_end…) sont fournies par l'extension AsyncReadExt, qu'il faut importer. std::io::Read est la version bloquante et ne s'applique pas au TcpStream de Tokio. AsyncWriteExt fournit write_all et flush, pour l'écriture.",
  ),

  // l-14-3-2 — join! et select!
  Exercise(
    id: 'ex-l-14-3-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-14',
    lessonId: 'l-14-3-2',
    title: "La durée d'un join!",
    prompt: "Deux futures attendent respectivement 1 seconde et 2 secondes avec tokio::time::sleep. Combien de temps prend tokio::join!(a, b) ?",
    choices: const [
      "Environ 2 secondes",
      "Environ 3 secondes",
      "Environ 1 seconde",
      "Cela dépend du nombre de cœurs",
    ],
    correctAnswer: "Environ 2 secondes",
    explanation: "join! fait progresser les deux futures en même temps et attend la plus lente.",
    detailedCorrection:
        "Les deux attentes se recouvrent : join! renvoie quand les deux futures sont terminées, donc après la plus longue, soit environ 2 secondes. Les attendre l'une après l'autre (a.await; b.await;) prendrait 3 secondes. Le nombre de cœurs ne change rien ici : join! exécute les futures de façon concurrente sur la même tâche, sans les répartir sur plusieurs threads.",
  ),
  Exercise(
    id: 'ex-l-14-3-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-14',
    lessonId: 'l-14-3-2',
    title: "Le premier arrivé avec select!",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use std::time::Duration;
use tokio::time::sleep;

#[tokio::main]
async fn main() {
    tokio::select! {
        _ = sleep(Duration::from_millis(500)) => println!("lent"),
        _ = sleep(Duration::from_millis(50)) => println!("rapide"),
    }
    println!("fin");
}''',
    correctAnswer: "rapide\nfin",
    explanation: "select! exécute la branche de la première future terminée et abandonne les autres.",
    detailedCorrection:
        "Les deux minuteries démarrent ensemble. Celle de 50 ms finit la première : select! exécute sa branche, qui affiche « rapide ». La future de 500 ms est alors détruite, donc annulée : « lent » ne s'affiche jamais. L'ordre d'écriture des branches ne compte pas, seule la vitesse décide. C'est le schéma classique pour imposer un délai maximal à une opération.",
  ),
];
