import '../../../domain/models/lesson.dart';
import 'extra/level14_extra.dart';

final level14 = LearningLevel(
  id: 'niveau-14',
  index: 14,
  title: "Async Rust",
  subtitle: "Écrire du code asynchrone avec async/await, comprendre les Future, et découvrir Tokio.",
  chapters: [
    Chapter(
      id: 'n14-c1',
      levelId: 'niveau-14',
      title: "Les bases de async/await",
      description: "La syntaxe async/await, le trait Future, et le rôle d'un exécuteur.",
      lessons: [
        Lesson(
          id: 'l-14-1-1',
          chapterId: 'n14-c1',
          title: "async, await et les Future",
          objective: "Comprendre ce que produit une fonction async fn et le rôle de .await.",
          estimatedMinutes: 7,
          introduction:
              "Une fonction async fn ne s'exécute pas quand on l'appelle : elle décrit un calcul "
              "qui pourra être exécuté plus tard.",
          explanation: const [
            "Une fonction async fn ne s'exécute pas quand on l'appelle : elle retourne "
                "immédiatement une valeur qui implémente le trait Future, une sorte de promesse de "
                "résultat futur.",
            ".await est le point où l'on demande à cette Future d'avancer jusqu'à son terme. "
                "Contrairement à un appel bloquant, .await ne bloque pas le thread : il rend la "
                "main à l'exécuteur, qui peut faire progresser d'autres tâches en attendant.",
            "Un Future représente un calcul qui peut ne pas être encore terminé. En interne, il "
                "expose une méthode poll(), appelée régulièrement par l'exécuteur : elle retourne "
                "soit Poll::Ready(valeur), soit Poll::Pending si ce n'est pas encore fini.",
            "La bibliothèque standard de Rust ne fournit pas d'exécuteur : du code async fn seul ne "
                "peut donc pas s'exécuter tel quel. Il faut un exécuteur externe, comme Tokio, que "
                "nous découvrirons au chapitre suivant, pour réellement lancer et faire avancer les "
                "Future.",
          ],
          analogy:
              "Une Future, c'est comme un ticket de retrait au pressing : le déposer (appeler la "
              "fonction async) ne vous donne pas le linge immédiatement, il vous donne un ticket ; "
              ".await, c'est revenir chercher le linge quand il est prêt, sans rester bloqué à la "
              "caisse entre-temps.",
          codeExample: const CodeExample(
            caption: "Une fonction asynchrone et son point d'attente",
            code: 'async fn dire_bonjour(nom: &str) -> String {\n'
                '    format!("Bonjour, {} !", nom)\n'
                '}\n'
                '\n'
                'async fn programme() {\n'
                '    let message = dire_bonjour("RustForge").await;\n'
                '    println!("{}", message);\n'
                '}',
            lineNotes: [
              LineNote(
                line: 1,
                explanation:
                    "async fn déclare une fonction asynchrone : l'appeler ne l'exécute pas, elle retourne une Future<Output = String>.",
              ),
              LineNote(
                line: 5,
                explanation: "programme() est elle aussi une async fn : son appel produit également une Future, ici Future<Output = ()>.",
              ),
              LineNote(
                line: 6,
                explanation: ".await fait progresser la Future retournée par dire_bonjour jusqu'à obtenir la String, sans bloquer le thread.",
              ),
            ],
          ),
          keyPoints: const [
            "async fn retourne une valeur qui implémente Future ; elle ne s'exécute pas à l'appel.",
            ".await fait progresser une Future sans bloquer le thread ; il faut être dans un "
                "contexte async pour l'utiliser.",
            "Une Future non exécutée par un exécuteur ne fait strictement rien.",
          ],
          warnings: const [
            "Ce code seul ne constitue pas un programme exécutable : il manque un exécuteur, car "
                "fn main() classique ne peut pas être async sans aide externe.",
            ".await ne peut être utilisé qu'à l'intérieur d'une fonction ou d'un bloc async.",
          ],
          commonMistakes: const [
            "Croire qu'appeler une fonction async fn exécute son code immédiatement, alors qu'elle "
                "ne fait que construire une Future paresseuse.",
            "Essayer d'utiliser .await dans un fn main() classique sans exécuteur : cela ne compile "
                "pas.",
          ],
          devTip:
              "Retenez toujours qu'une Future ne fait rien tant que personne ne l'exécute : c'est "
              "la source numéro un de confusion chez les débutants venant d'autres langages.",
          exerciseId: 'ex-l-14-1-1',
          correction:
              "dire_bonjour retourne une Future<Output = String> ; l'appeler ne l'exécute pas. "
              ".await dans programme() fait progresser cette Future jusqu'à obtenir la String, sans "
              "bloquer le thread — mais il faut un exécuteur externe pour que programme() elle-même "
              "puisse être exécutée.",
          summary:
              "async fn produit une Future paresseuse ; .await la fait progresser sans bloquer le "
              "thread ; std ne fournit pas d'exécuteur, il en faut un externe comme Tokio.",
        ),
        Lesson(
          id: 'l-14-1-2',
          chapterId: 'n14-c1',
          title: "Le rôle d'un exécuteur",
          objective: "Comprendre comment un exécuteur fait progresser une Future via poll() et un Waker.",
          estimatedMinutes: 8,
          introduction:
              "Un exécuteur est le programme qui pilote réellement les Future en les interrogeant "
              "régulièrement jusqu'à leur terme.",
          explanation: const [
            "Un exécuteur (executor) est le programme qui pilote les Future : il les appelle via "
                "poll() jusqu'à ce qu'elles renvoient Poll::Ready, en s'occupant potentiellement de "
                "plusieurs tâches à la fois.",
            "Quand poll() renvoie Poll::Pending, cela signifie que la tâche n'est pas encore prête "
                "(par exemple en attente d'une réponse réseau). Elle fournit alors un Waker à "
                "l'opération sous-jacente : ce Waker servira à prévenir l'exécuteur que la tâche "
                "peut être re-pollée, plutôt que de la retester en boucle inutilement.",
            "La bibliothèque standard de Rust définit le trait Future ainsi que les types Poll, "
                "Context et Waker, mais ne fournit volontairement aucun exécuteur : c'est un choix "
                "de conception qui laisse le choix de l'exécuteur adapté au contexte (serveur, "
                "embarqué, etc.).",
            "Écrire un exécuteur à la main est un exercice pédagogique intéressant mais rarement "
                "nécessaire en pratique : dans l'immense majorité des projets, on utilise un "
                "exécuteur prêt à l'emploi comme Tokio, que nous découvrons dans le prochain "
                "chapitre.",
          ],
          analogy:
              "Un exécuteur, c'est comme un standardiste téléphonique qui gère plusieurs appels en "
              "attente : dès qu'un correspondant (une Future) a du nouveau à dire, le standardiste "
              "(réveillé via le Waker) reprend cet appel précis, au lieu de redemander à tout le "
              "monde en boucle si c'est prêt.",
          codeExample: const CodeExample(
            caption: "Le trait Future de la bibliothèque standard (définition simplifiée)",
            code: 'use std::pin::Pin;\n'
                'use std::task::{Context, Poll};\n'
                '\n'
                'pub trait Future {\n'
                '    type Output;\n'
                '\n'
                '    fn poll(self: Pin<&mut Self>, cx: &mut Context<\'_>) -> Poll<Self::Output>;\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "Pin, Context et Poll sont les briques utilisées par tout Future."),
              LineNote(line: 4, explanation: "pub trait Future : le contrat que toute tâche asynchrone doit respecter."),
              LineNote(
                line: 7,
                explanation:
                    "poll() est appelée à répétition par l'exécuteur ; elle retourne Poll::Ready(valeur) si terminé, Poll::Pending sinon.",
              ),
            ],
          ),
          keyPoints: const [
            "Un exécuteur appelle poll() sur les Future et gère plusieurs tâches concurrentes sur "
                "un même thread (ou pool de threads).",
            "Poll::Pending s'accompagne d'un Waker qui permet de re-solliciter la tâche uniquement "
                "quand elle a progressé, évitant le gaspillage CPU.",
            "La std ne fournit pas d'exécuteur : c'est comblé par des crates externes comme Tokio.",
          ],
          warnings: const [
            "Sans Waker correctement utilisé, un exécuteur naïf devrait repoller sans cesse toutes "
                "les tâches, ce qui gaspille du CPU — les vrais exécuteurs évitent cela.",
            "Ne confondez pas une Future (la description de la tâche) et une tâche activement "
                "gérée par l'exécuteur, avec son propre Waker.",
          ],
          commonMistakes: const [
            "Penser qu'il faut écrire son propre exécuteur pour utiliser async/await : en pratique, "
                "on importe une crate comme Tokio et on ne pense presque jamais au polling manuel.",
            "Oublier que Poll::Pending n'est pas une erreur : c'est un état normal signifiant pas "
                "encore prêt, réessaie plus tard.",
          ],
          devTip:
              "Si vous êtes curieux du détail, l'ouvrage en ligne officiel Asynchronous Programming "
              "in Rust montre comment écrire un mini-exécuteur à la main — excellent pour comprendre "
              "les rouages, mais jamais nécessaire dans un projet réel.",
          exerciseId: 'ex-l-14-1-2',
          correction:
              "poll() est la méthode centrale d'une Future : elle retourne Poll::Ready(valeur) une "
              "fois le résultat disponible, ou Poll::Pending sinon, auquel cas l'exécuteur attend "
              "d'être réveillé via un Waker avant de la rappeler.",
          summary:
              "Un exécuteur pilote les Future via poll(), guidé par des Waker pour éviter le "
              "gaspillage CPU ; std ne fournit pas d'exécuteur, d'où le recours à des crates comme "
              "Tokio.",
        ),
      ],
    ),
    Chapter(
      id: 'n14-c2',
      levelId: 'niveau-14',
      title: "Tokio et l'écosystème asynchrone",
      description:
          "Démarrer un runtime avec Tokio, lancer des tâches concurrentes et enchaîner des opérations asynchrones.",
      lessons: [
        Lesson(
          id: 'l-14-2-1',
          chapterId: 'n14-c2',
          title: "Démarrer avec Tokio",
          objective: "Savoir ajouter Tokio à un projet et démarrer un runtime avec #[tokio::main].",
          estimatedMinutes: 8,
          introduction:
              "Tokio est la bibliothèque asynchrone la plus utilisée de l'écosystème Rust ; elle "
              "n'est pas incluse dans la bibliothèque standard.",
          explanation: const [
            "Tokio est une bibliothèque (crate) externe, la plus utilisée de l'écosystème "
                "asynchrone Rust. Elle n'appartient pas à la bibliothèque standard : il faut "
                "l'ajouter explicitement dans les dépendances de Cargo.toml.",
            "#[tokio::main] est une macro d'attribut qui génère le code de démarrage de "
                "l'exécuteur : elle transforme votre async fn main() en un fn main() normal, qui "
                "crée un runtime Tokio puis exécute votre code asynchrone dedans. Sans elle (ou un "
                "équivalent manuel), async fn main() seule ne compile pas comme point d'entrée.",
            "Une fois dans un contexte Tokio, on peut utiliser .await librement, ainsi que les "
                "utilitaires asynchrones de Tokio comme tokio::time::sleep, l'équivalent async de "
                "std::thread::sleep, qui ne bloque pas le thread.",
            "Tokio propose plusieurs features Cargo (rt, rt-multi-thread, macros, time, net, fs...) "
                "pour n'inclure que ce dont on a besoin ; full les active toutes, pratique en "
                "apprentissage mais à affiner en production pour réduire le temps de compilation.",
          ],
          analogy:
              "Si le trait Future est le plan d'une cuisine (les règles), Tokio est la cuisine "
              "entièrement équipée et le personnel qui exécute réellement les plats (les tâches) en "
              "parallèle.",
          codeExample: const CodeExample(
            caption: "Un premier programme Tokio",
            code: '// Cargo.toml :\n'
                '// [dependencies]\n'
                '// tokio = { version = "1", features = ["full"] }\n'
                '\n'
                'use tokio::time::{sleep, Duration};\n'
                '\n'
                '#[tokio::main]\n'
                'async fn main() {\n'
                '    println!("Démarrage...");\n'
                '    sleep(Duration::from_millis(500)).await;\n'
                '    println!("500 ms plus tard, on continue !");\n'
                '}',
            lineNotes: [
              LineNote(
                line: 1,
                explanation: "Tokio n'est pas dans std : il faut le déclarer comme dépendance dans Cargo.toml.",
              ),
              LineNote(
                line: 7,
                explanation: "#[tokio::main] transforme async fn main() en un programme exécutable, en démarrant un runtime Tokio autour.",
              ),
              LineNote(
                line: 10,
                explanation: "sleep(...).await met la tâche en pause sans bloquer le thread : Tokio peut exécuter d'autres tâches pendant ce temps.",
              ),
            ],
          ),
          keyPoints: const [
            "Tokio est une crate externe : il faut l'ajouter dans Cargo.toml, ce n'est pas fourni "
                "par std.",
            "#[tokio::main] transforme async fn main() en programme exécutable en démarrant un "
                "runtime Tokio.",
            "tokio::time::sleep est l'équivalent non bloquant de std::thread::sleep, à utiliser "
                "avec .await.",
          ],
          warnings: const [
            "Ne mélangez pas std::thread::sleep (bloquant) avec du code async : cela bloquerait "
                "tout le runtime Tokio sur ce thread, empêchant les autres tâches d'avancer.",
            "La feature full alourdit les temps de compilation ; en production, n'activez que les "
                "features réellement utilisées.",
          ],
          commonMistakes: const [
            "Écrire async fn main() sans #[tokio::main] (ou un runtime équivalent) : le programme "
                "ne compile pas, car Rust n'autorise pas nativement une fonction main asynchrone.",
            "Oublier d'ajouter tokio dans Cargo.toml et être surpris que use tokio::... échoue à la "
                "compilation.",
          ],
          devTip:
              "Démarrez toujours un nouveau projet async avec cargo add tokio --features full en "
              "apprentissage, puis affinez les features une fois le besoin clarifié.",
          exerciseId: 'ex-l-14-2-1',
          correction:
              "#[tokio::main] démarre un runtime Tokio autour de async fn main() ; sleep(...).await "
              "suspend l'exécution de main() pendant 500 ms sans bloquer le thread, avant que le "
              "programme n'affiche son deuxième message.",
          summary:
              "Tokio est une crate externe fournissant un runtime asynchrone ; #[tokio::main] "
              "démarre ce runtime autour de votre async fn main().",
        ),
        Lesson(
          id: 'l-14-2-2',
          chapterId: 'n14-c2',
          title: "Concurrence avec tokio::spawn",
          objective: "Lancer plusieurs tâches asynchrones en concurrence avec tokio::spawn et récupérer leurs résultats.",
          estimatedMinutes: 9,
          introduction:
              "tokio::spawn permet de lancer plusieurs tâches asynchrones qui progressent réellement "
              "en même temps sur le runtime.",
          explanation: const [
            "tokio::spawn ressemble à thread::spawn mais pour des tâches asynchrones : au lieu de "
                "créer un thread OS, il enregistre la Future auprès du runtime Tokio, qui peut "
                "exécuter de nombreuses tâches sur un petit nombre de threads réels.",
            "Une fois spawn() appelé, la tâche commence à s'exécuter en arrière-plan immédiatement, "
                "contrairement à une simple Future non spawnée qui ne progresse qu'au moment où on "
                "l'.await directement : c'est ce qui permet une vraie concurrence entre plusieurs "
                "tâches.",
            "tokio::spawn retourne un JoinHandle<T>, que l'on peut .await pour récupérer le "
                "résultat, sous la forme d'un Result<T, JoinError>, une fois la tâche terminée.",
            "Grâce au multiplexage de Tokio, une tâche plus courte peut terminer avant une tâche "
                "plus longue même si elle a été lancée après, et pendant l'attente, le thread n'est "
                "jamais bloqué : il peut exécuter d'autres tâches en attendant.",
          ],
          analogy:
              "tokio::spawn, c'est confier une commande à un autre cuisinier en cuisine (le "
              "runtime) pendant que vous continuez à prendre d'autres commandes en salle ; vous "
              "revenez chercher le plat (.await) seulement quand vous en avez besoin, pas en "
              "restant planté devant le four.",
          codeExample: const CodeExample(
            caption: "Deux téléchargements en concurrence",
            code: 'use tokio::time::{sleep, Duration};\n'
                '\n'
                'async fn telecharger(nom: &str, delai_ms: u64) -> String {\n'
                '    sleep(Duration::from_millis(delai_ms)).await;\n'
                '    format!("{} téléchargé", nom)\n'
                '}\n'
                '\n'
                '#[tokio::main]\n'
                'async fn main() {\n'
                '    let tache1 = tokio::spawn(telecharger("fichier_a.txt", 300));\n'
                '    let tache2 = tokio::spawn(telecharger("fichier_b.txt", 100));\n'
                '\n'
                '    let resultat1 = tache1.await.unwrap();\n'
                '    let resultat2 = tache2.await.unwrap();\n'
                '\n'
                '    println!("{}", resultat1);\n'
                '    println!("{}", resultat2);\n'
                '}',
            lineNotes: [
              LineNote(
                line: 10,
                explanation: "tokio::spawn lance la Future sur le runtime Tokio comme une tâche indépendante, qui démarre immédiatement.",
              ),
              LineNote(
                line: 11,
                explanation: "La deuxième tâche démarre avant que la première ne soit terminée : les deux progressent en concurrence.",
              ),
              LineNote(
                line: 13,
                explanation: ".await sur un JoinHandle attend le résultat de la tâche ; unwrap() gère l'éventuelle erreur JoinError.",
              ),
            ],
          ),
          keyPoints: const [
            "tokio::spawn lance une tâche asynchrone en arrière-plan sur le runtime, immédiatement, "
                "sans attendre un .await.",
            "Plusieurs tâches spawnées progressent en concurrence, potentiellement sur plusieurs "
                "threads selon la configuration du runtime.",
            "tokio::spawn retourne un JoinHandle ; .await dessus renvoie un Result<T, JoinError>.",
          ],
          warnings: const [
            "Si une tâche spawnée panique, l'erreur ne se propage pas automatiquement : elle est "
                "capturée dans le JoinError retourné par .await, à gérer explicitement.",
            "N'utilisez pas tokio::spawn avec des données qui capturent des références non "
                "'static sans passer par Arc ou équivalent : cela exige des données 'static + Send, "
                "comme thread::spawn.",
          ],
          commonMistakes: const [
            "Appeler .await directement sur chaque Future sans spawn, en pensant obtenir de la "
                "concurrence : sans spawn, elles s'exécutent en réalité l'une après l'autre.",
            "Oublier .unwrap() (ou une gestion d'erreur) sur le résultat de tache.await, qui est un "
                "Result<T, JoinError>, pas directement T.",
          ],
          devTip:
              "Pour attendre plusieurs Future en parallèle sans créer de tâches séparées, utilisez "
              "la macro tokio::join! — utile quand vous n'avez pas besoin qu'elles survivent "
              "indépendamment de la fonction courante.",
          exerciseId: 'ex-l-14-2-2',
          correction:
              "Les deux tokio::spawn démarrent immédiatement les deux téléchargements en "
              "concurrence ; comme tache2 attend seulement 100 ms contre 300 ms pour tache1, elle "
              "termine en réalité avant, bien que le programme attende et affiche les résultats "
              "dans l'ordre où ils ont été lancés.",
          summary:
              "tokio::spawn crée une tâche asynchrone concurrente gérée par le runtime ; sans spawn "
              "(ou join!), des .await successifs restent séquentiels.",
        ),
      ],
    ),
    Chapter(
      id: 'n14-c3',
      levelId: 'niveau-14',
      title: "Réseau asynchrone et composition de Future",
      description:
          "Faire des appels réseau avec Tokio, puis composer plusieurs opérations asynchrones "
          "avec join! et select!.",
      lessons: [
        Lesson(
          id: 'l-14-3-1',
          chapterId: 'n14-c3',
          title: "Appels réseau asynchrones avec Tokio",
          objective: "Savoir ouvrir une connexion réseau asynchrone avec tokio::net::TcpStream et échanger des données sans bloquer le thread.",
          estimatedMinutes: 9,
          introduction:
              "Tokio fournit des équivalents asynchrones des primitives réseau de std::net, comme "
              "TcpStream, pour faire des appels réseau sans bloquer le thread.",
          explanation: const [
            "tokio::net::TcpStream est l'équivalent asynchrone de std::net::TcpStream : il permet "
                "d'ouvrir une connexion TCP sans bloquer le thread pendant l'établissement de la "
                "connexion, l'envoi ou la réception de données.",
            "Les traits AsyncReadExt et AsyncWriteExt ajoutent des méthodes comme read_to_end, "
                "read, write_all ou write, chacune retournant une Future à .await, contrairement "
                "aux méthodes bloquantes read/write de std::io::Read et std::io::Write.",
            "Comme toute opération réseau, une connexion peut échouer (hôte injoignable, connexion "
                "refusée, timeout) : chaque appel retourne un Result, et l'opérateur ? propage "
                "l'erreur immédiatement vers l'appelant, exactement comme pour les fichiers vus au "
                "niveau précédent.",
            "Ces primitives réseau bas niveau sont rarement utilisées directement en pratique pour "
                "du HTTP : des crates comme reqwest (basées sur Tokio) offrent une API bien plus "
                "haut niveau pour faire des requêtes HTTP, gérer les redirections, le JSON, etc. "
                "TcpStream reste néanmoins la brique fondamentale sur laquelle ces bibliothèques "
                "s'appuient.",
          ],
          analogy:
              "Un TcpStream asynchrone, c'est comme passer un appel téléphonique sans bloquer la "
              "ligne pendant que ça sonne : on peut continuer à faire autre chose en attendant que "
              "quelqu'un décroche, au lieu de rester figé le combiné à l'oreille.",
          codeExample: const CodeExample(
            caption: "Envoyer une requête HTTP brute via TcpStream",
            code: 'use tokio::io::{AsyncReadExt, AsyncWriteExt};\n'
                'use tokio::net::TcpStream;\n'
                '\n'
                '#[tokio::main]\n'
                'async fn main() -> std::io::Result<()> {\n'
                '    let mut connexion = TcpStream::connect("example.com:80").await?;\n'
                '\n'
                '    let requete = "GET / HTTP/1.1\\r\\nHost: example.com\\r\\nConnection: close\\r\\n\\r\\n";\n'
                '    connexion.write_all(requete.as_bytes()).await?;\n'
                '\n'
                '    let mut reponse = Vec::new();\n'
                '    connexion.read_to_end(&mut reponse).await?;\n'
                '\n'
                '    println!("Réponse reçue : {} octets", reponse.len());\n'
                '    Ok(())\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "AsyncReadExt et AsyncWriteExt fournissent les méthodes asynchrones read_to_end et write_all."),
              LineNote(line: 6, explanation: "TcpStream::connect ouvre la connexion de façon asynchrone ; .await puis ? gèrent l'attente et l'échec éventuel."),
              LineNote(line: 9, explanation: "write_all envoie tous les octets de la requête sur le socket, sans bloquer le thread."),
              LineNote(line: 12, explanation: "read_to_end lit la réponse jusqu'à la fermeture de la connexion, grâce à Connection: close."),
            ],
          ),
          keyPoints: const [
            "tokio::net::TcpStream est l'équivalent asynchrone de std::net::TcpStream, à utiliser "
                "avec .await.",
            "AsyncReadExt et AsyncWriteExt ajoutent des méthodes comme read_to_end et write_all, "
                "non bloquantes.",
            "Pour du HTTP en pratique, on utilise généralement une crate haut niveau comme reqwest "
                "plutôt que TcpStream directement.",
          ],
          warnings: const [
            "Une opération réseau asynchrone peut rester en Pending longtemps (latence réseau) : "
                "pensez à ajouter un timeout, par exemple avec tokio::time::timeout, pour éviter "
                "d'attendre indéfiniment.",
            "read_to_end attend que la connexion soit fermée par le serveur pour terminer : sans "
                "Connection: close, cet appel peut ne jamais se terminer avec un serveur HTTP/1.1 "
                "persistant.",
          ],
          commonMistakes: const [
            "Utiliser std::net::TcpStream (bloquant) dans une fonction async par erreur, ce qui "
                "bloque tout le thread du runtime Tokio pendant l'opération réseau.",
            "Oublier .await après write_all ou read_to_end, ce qui ne fait que construire la "
                "Future sans jamais réellement envoyer ou lire de données.",
          ],
          devTip:
              "Pour du HTTP simple, préférez la crate reqwest (async, basée sur Tokio) à la "
              "manipulation manuelle de TcpStream : gérer soi-même le protocole HTTP est une "
              "source d'erreurs.",
          exerciseId: 'ex-l-14-3-1',
          correction:
              "connexion.write_all(...).await envoie la requête HTTP brute sur le socket TCP de "
              "façon asynchrone ; connexion.read_to_end(...).await lit ensuite la réponse jusqu'à "
              "la fermeture de la connexion (grâce à Connection: close), sans jamais bloquer le "
              "thread du runtime Tokio pendant les échanges réseau.",
          summary:
              "tokio::net::TcpStream et les traits AsyncReadExt/AsyncWriteExt permettent de faire "
              "des appels réseau asynchrones sans bloquer le thread ; pour du HTTP applicatif, une "
              "crate comme reqwest reste préférable en pratique.",
        ),
        Lesson(
          id: 'l-14-3-2',
          chapterId: 'n14-c3',
          title: "Composer des opérations asynchrones avec join! et select!",
          objective: "Savoir exécuter plusieurs Future en concurrence avec tokio::join! et comprendre le rôle de tokio::select!.",
          estimatedMinutes: 8,
          introduction:
              "tokio::join! permet d'exécuter plusieurs opérations asynchrones en concurrence sans "
              "créer de tâches séparées avec spawn.",
          explanation: const [
            "tokio::join!(fut1, fut2, ...) exécute plusieurs Future en concurrence sur le thread "
                "courant, sans créer de tâches séparées comme tokio::spawn : il attend que toutes "
                "se terminent, puis retourne un tuple contenant chacun de leurs résultats, dans "
                "l'ordre où elles ont été passées.",
            "Contrairement à écrire fut1.await puis fut2.await successivement, ce qui les exécute "
                "l'une après l'autre, tokio::join! les fait progresser ensemble : dans l'exemple, "
                "le temps total est proche du maximum des deux délais, pas de leur somme.",
            "tokio::select! est un autre outil de composition : il exécute plusieurs Future en "
                "concurrence mais s'arrête dès que la première d'entre elles se termine, annulant "
                "les autres. Il est très utilisé pour implémenter des timeouts (attendre soit un "
                "résultat, soit l'expiration d'un délai) ou pour réagir au premier de plusieurs "
                "événements possibles.",
            "Contrairement à tokio::spawn, ni join! ni select! ne créent de tâche indépendante : "
                "les Future combinées restent gérées dans la fonction courante, ce qui évite le "
                "coût de la création de tâches quand on n'a pas besoin qu'elles survivent "
                "indépendamment.",
          ],
          analogy:
              "tokio::join!, c'est envoyer deux coursiers chercher deux colis différents en même "
              "temps et attendre qu'ils soient tous les deux revenus ; tokio::select!, c'est "
              "plutôt lancer les deux coursiers mais agir dès que le premier revient, sans "
              "attendre l'autre.",
          codeExample: const CodeExample(
            caption: "Récupérer deux informations indépendantes en concurrence",
            code: 'use tokio::time::{sleep, Duration};\n'
                '\n'
                'async fn recuperer_utilisateur() -> String {\n'
                '    sleep(Duration::from_millis(200)).await;\n'
                '    String::from("Alice")\n'
                '}\n'
                '\n'
                'async fn recuperer_solde() -> u32 {\n'
                '    sleep(Duration::from_millis(150)).await;\n'
                '    42\n'
                '}\n'
                '\n'
                '#[tokio::main]\n'
                'async fn main() {\n'
                '    let (utilisateur, solde) = tokio::join!(recuperer_utilisateur(), recuperer_solde());\n'
                '    println!("{} a un solde de {} jetons.", utilisateur, solde);\n'
                '}',
            lineNotes: [
              LineNote(line: 3, explanation: "recuperer_utilisateur simule un appel de 200 ms."),
              LineNote(line: 8, explanation: "recuperer_solde simule un appel plus court, de 150 ms."),
              LineNote(
                line: 15,
                explanation: "tokio::join! exécute les deux Future en concurrence et attend qu'elles soient toutes les deux terminées.",
              ),
            ],
          ),
          keyPoints: const [
            "tokio::join!(fut1, fut2) exécute plusieurs Future en concurrence sur la tâche "
                "courante et retourne un tuple de leurs résultats une fois toutes terminées.",
            "Le temps total avec join! est proche du plus long des délais, pas de leur somme, "
                "contrairement à des .await successifs.",
            "tokio::select! s'arrête dès que la première Future se termine, très utile pour des "
                "timeouts.",
          ],
          warnings: const [
            "join! et select! ne créent pas de tâche indépendante (contrairement à spawn) : si la "
                "fonction courante est abandonnée, les Future en cours le sont aussi.",
            "Avec select!, les branches non terminées sont annulées (leur exécution est "
                "interrompue) : assurez-vous que cela ne laisse pas de ressource dans un état "
                "incohérent.",
          ],
          commonMistakes: const [
            "Utiliser plusieurs .await successifs en pensant obtenir de la concurrence, alors que "
                "tokio::join! est nécessaire pour cela sans passer par spawn.",
            "Confondre tokio::join! (attend toutes les Future) avec tokio::select! (s'arrête à la "
                "première terminée) : ce sont deux sémantiques opposées.",
          ],
          devTip:
              "Utilisez tokio::join! quand vous avez besoin de tous les résultats, et "
              "tokio::select! quand vous voulez réagir au premier événement disponible, souvent "
              "combiné à tokio::time::timeout.",
          exerciseId: 'ex-l-14-3-2',
          correction:
              "tokio::join! lance recuperer_utilisateur() et recuperer_solde() en concurrence sur "
              "la même tâche ; comme les deux sleep progressent en parallèle, le programme attend "
              "environ 200 ms (le plus long des deux délais) plutôt que 350 ms, puis affiche les "
              "deux résultats une fois obtenus.",
          summary:
              "tokio::join! exécute plusieurs Future en concurrence et attend tous leurs résultats "
              "; tokio::select! s'arrête dès que la première se termine — deux outils de "
              "composition sans passer par spawn.",
        ),
      ],
    ),
    chapterN14C4,
  ],
);
