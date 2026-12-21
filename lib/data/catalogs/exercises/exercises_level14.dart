import '../../../domain/models/exercise.dart';

final exercisesLevel14 = <Exercise>[
  Exercise(
    id: 'ex-l-14-1-1',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-14',
    title: "await hors contexte async",
    codeSnippet: 'async fn dire_bonjour(nom: &str) -> String {\n'
        '    format!("Bonjour, {} !", nom)\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let message = dire_bonjour("RustForge").await;\n'
        '    println!("{}", message);\n'
        '}',
    prompt:
        "La compilation échoue avec : error[E0728]: `await` is only allowed inside `async` "
        "functions and blocks. Expliquez la cause de cette erreur et corrigez le code.",
    correctAnswer:
        "fn main() n'est pas une fonction async, or .await n'est autorisé que dans une fonction ou "
        "un bloc async. Il faut déclarer async fn main() et fournir un exécuteur, par exemple "
        "#[tokio::main], pour pouvoir réellement exécuter ce code, car Rust n'autorise pas "
        "nativement une fonction main asynchrone sans exécuteur.",
    explanation: ".await n'est utilisable que dans un contexte async ; fn main() classique n'en est pas un.",
    detailedCorrection:
        "L'erreur E0728 signale que .await est utilisé dans main(), qui est une fonction "
        "synchrone ordinaire. Le mot-clé .await ne peut apparaître que dans le corps d'une async "
        "fn ou d'un bloc async { }. La correction minimale de syntaxe serait d'écrire async fn "
        "main() { ... }, mais cela ne suffit pas à faire tourner le programme seul : Rust n'accepte "
        "pas nativement une fonction main() asynchrone brute (il faudrait construire manuellement "
        "un exécuteur et l'appeler sur cette Future). En pratique, on ajoute l'attribut "
        "#[tokio::main] au-dessus de async fn main() { ... }, qui se charge de créer un runtime "
        "Tokio et d'exécuter la Future produite par main() jusqu'à sa fin.",
  ),
  Exercise(
    id: 'ex-l-14-1-2',
    type: ExerciseType.completerCode,
    levelId: 'niveau-14',
    title: "Définition du trait Future",
    codeSnippet: 'use std::pin::Pin;\n'
        'use std::task::{Context, Poll};\n'
        '\n'
        'pub trait Future {\n'
        '    type Output;\n'
        '\n'
        '    fn poll(self: Pin<&mut Self>, cx: &mut Context<\'_>) -> ____;\n'
        '}',
    prompt:
        "Complétez le type de retour manquant (____) de la méthode poll, qui doit permettre "
        "d'indiquer soit que la tâche est terminée avec une valeur de type Output, soit qu'elle ne "
        "l'est pas encore.",
    correctAnswer: "Poll<Self::Output>",
    explanation:
        "poll() retourne Poll::Ready(valeur) ou Poll::Pending, donc son type de retour est "
        "Poll<Self::Output>.",
    detailedCorrection:
        "Le type de retour correct est Poll<Self::Output>. L'énumération Poll<T> a exactement deux "
        "variantes : Ready(T), quand la tâche a produit sa valeur finale (ici de type Output, le "
        "type associé du trait), et Pending, quand la tâche n'a pas encore de résultat et doit être "
        "rappelée plus tard. Un type de retour comme Option<Self::Output> serait incorrect, car "
        "Option ne véhicule pas la sémantique de pas encore prêt, réessaie : ce n'est pas le type "
        "utilisé par l'API réelle de Future, qui doit s'intégrer avec le mécanisme de réveil "
        "(Waker) fourni par Context.",
  ),
  Exercise(
    id: 'ex-l-14-2-1',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-14',
    title: "Construire un programme Tokio concurrent",
    prompt:
        "Remettez ces lignes dans l'ordre pour obtenir un programme Tokio qui télécharge deux "
        "fichiers en concurrence puis affiche les deux résultats une fois terminés.",
    orderedLines: const [
      '#[tokio::main]',
      'async fn main() {',
      '    let tache1 = tokio::spawn(telecharger("a.txt", 300));',
      '    let tache2 = tokio::spawn(telecharger("b.txt", 100));',
      '    let resultat1 = tache1.await.unwrap();',
      '    let resultat2 = tache2.await.unwrap();',
      '    println!("{} et {}", resultat1, resultat2);',
      '}',
    ],
    correctAnswer:
        '#[tokio::main]|async fn main() {|    let tache1 = tokio::spawn(telecharger("a.txt", 300));'
        '|    let tache2 = tokio::spawn(telecharger("b.txt", 100));|    let resultat1 = '
        'tache1.await.unwrap();|    let resultat2 = tache2.await.unwrap();|    println!("{} et {}", '
        'resultat1, resultat2);|}',
    explanation:
        "#[tokio::main] précède async fn main() ; les deux spawn doivent avoir lieu avant les deux "
        "await pour garantir la concurrence.",
    detailedCorrection:
        "L'attribut #[tokio::main] doit précéder immédiatement async fn main() { pour générer le "
        "runtime autour de cette fonction. Les deux tokio::spawn doivent être appelés l'un après "
        "l'autre AVANT tout .await : c'est ce qui garantit que les deux tâches démarrent "
        "immédiatement et progressent en concurrence — si l'on faisait tache1.await avant de "
        "spawn tache2, on perdrait la concurrence. On attend ensuite les deux résultats avec "
        ".await.unwrap() sur chaque JoinHandle, puis on les affiche, avant de fermer l'accolade "
        "finale de main.",
  ),
  Exercise(
    id: 'ex-l-14-2-2',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-14',
    title: "Trois téléchargements en parallèle",
    prompt:
        "Vous disposez d'une fonction async fn telecharger(nom: &'static str) -> String qui simule "
        "un téléchargement. Écrivez le corps d'une fonction #[tokio::main] async fn main() qui "
        "lance le téléchargement de a.txt, b.txt et c.txt EN PARALLÈLE avec Tokio, attend que les "
        "trois soient terminés, puis affiche les trois résultats.",
    correctAnswer: '#[tokio::main]\n'
        'async fn main() {\n'
        '    let t1 = tokio::spawn(telecharger("a.txt"));\n'
        '    let t2 = tokio::spawn(telecharger("b.txt"));\n'
        '    let t3 = tokio::spawn(telecharger("c.txt"));\n'
        '\n'
        '    let (r1, r2, r3) = (t1.await.unwrap(), t2.await.unwrap(), t3.await.unwrap());\n'
        '    println!("{} / {} / {}", r1, r2, r3);\n'
        '}',
    explanation:
        "Il faut spawn les trois tâches avant de les await, pour qu'elles s'exécutent réellement "
        "en parallèle plutôt que séquentiellement.",
    detailedCorrection:
        "La clé du problème est de bien séparer le lancement (spawn) de l'attente (.await) : les "
        "trois tokio::spawn doivent être appelés d'abord, dans n'importe quel ordre, ce qui "
        "enregistre immédiatement les trois Future auprès du runtime Tokio et les fait progresser "
        "en arrière-plan. Ce n'est qu'ensuite qu'on .await chaque JoinHandle pour récupérer les "
        "résultats. Une erreur fréquente serait d'écrire tokio::spawn(telecharger(\"a.txt\")).await "
        "immédiatement suivi du spawn de b.txt : cela attendrait la fin de la première tâche avant "
        "même de lancer la seconde, perdant tout le bénéfice de la concurrence, même si chaque "
        "appel utilise bien tokio::spawn. On peut aussi utiliser tokio::join!(telecharger(\"a.txt\"), "
        "telecharger(\"b.txt\"), telecharger(\"c.txt\")) comme alternative plus concise, qui exécute "
        "les trois Future en concurrence sans créer de tâches séparées.",
  ),
  Exercise(
    id: 'ex-l-14-3-1',
    type: ExerciseType.choisirType,
    levelId: 'niveau-14',
    title: "Le bon trait pour écrire sur un socket",
    prompt:
        "Quel trait faut-il importer pour pouvoir appeler .write_all(...).await sur un "
        "tokio::net::TcpStream ?",
    choices: const [
      "std::io::Write",
      "tokio::io::AsyncWriteExt",
      "std::fmt::Write",
      "tokio::net::TcpWriteExt",
    ],
    correctAnswer: 'tokio::io::AsyncWriteExt',
    explanation:
        "write_all(...).await est une méthode asynchrone apportée par le trait tokio::io::AsyncWriteExt.",
    detailedCorrection:
        "La bonne réponse est tokio::io::AsyncWriteExt : c'est ce trait qui ajoute les méthodes "
        "asynchrones write et write_all (entre autres) à tout type implémentant AsyncWrite, comme "
        "TcpStream. La proposition std::io::Write est fausse : c'est le trait synchrone et "
        "bloquant de la bibliothèque standard, ses méthodes ne retournent pas de Future et ne "
        "peuvent pas être utilisées avec .await. std::fmt::Write est fausse également : ce trait "
        "sert à écrire du texte formaté dans une String ou un buffer, sans rapport avec les E/S "
        "réseau. tokio::net::TcpWriteExt n'existe pas dans Tokio : c'est un nom inventé qui "
        "ressemble à AsyncWriteExt mais ne correspond à aucune API réelle.",
  ),
  Exercise(
    id: 'ex-l-14-3-2',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-14',
    title: "Le temps total avec tokio::join!",
    prompt:
        "Vrai ou faux : dans tokio::join!(recuperer_utilisateur(), recuperer_solde()), si "
        "recuperer_utilisateur() met 200 ms et recuperer_solde() met 150 ms, le temps total "
        "d'attente est d'environ 350 ms (200 + 150).",
    choices: const ["Vrai", "Faux"],
    correctAnswer: 'Faux',
    explanation:
        "join! exécute les Future en concurrence, pas séquentiellement ; le temps total est "
        "proche du plus long délai, pas de la somme.",
    detailedCorrection:
        "C'est Faux. tokio::join! démarre toutes les Future qu'on lui passe en concurrence sur la "
        "tâche courante : les deux sleep internes progressent donc en même temps, pas l'un après "
        "l'autre. Le temps total observé correspond au délai de la Future la plus longue, ici "
        "200 ms pour recuperer_utilisateur(), et non à la somme des deux délais. Le total de "
        "350 ms serait le résultat obtenu avec deux .await successifs et indépendants "
        "(recuperer_utilisateur().await puis recuperer_solde().await), ce qui exécuterait les "
        "opérations l'une après l'autre au lieu de les faire progresser ensemble.",
  ),
];
