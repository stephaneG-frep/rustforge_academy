import '../../../domain/models/lesson.dart';

final level08 = LearningLevel(
  id: 'niveau-8',
  index: 8,
  title: 'Gestion des erreurs',
  subtitle: 'panic!, Option<T>, Result<T, E> et l\'opérateur ? pour écrire du code robuste.',
  chapters: [
    Chapter(
      id: 'n8-c1',
      levelId: 'niveau-8',
      title: 'panic! et Option<T>',
      description: 'Comprendre les arrêts brutaux du programme, et les éviter en gérant l\'absence de valeur.',
      lessons: [
        Lesson(
          id: 'l-8-1-1',
          chapterId: 'n8-c1',
          title: 'panic!, unwrap et expect',
          objective: 'Comprendre quand un programme Rust panique, et l\'usage (et les limites) de unwrap/expect.',
          estimatedMinutes: 7,
          introduction:
              'panic! arrête immédiatement le programme en cas d\'erreur jugée irrécupérable ; '
              'unwrap et expect sont deux façons rapides (mais risquées) de déclencher ce comportement.',
          explanation: const [
            'La macro `panic!("message")` interrompt immédiatement l\'exécution du programme (par '
                'défaut, en déroulant la pile), affiche un message d\'erreur et le point '
                'd\'origine. Certaines opérations déclenchent un panic implicitement : diviser par '
                'zéro un entier, accéder à un index de tableau hors limites, etc.',
            '`.unwrap()` s\'utilise sur un Option<T> ou un Result<T, E> : s\'il y a une valeur '
                '(Some ou Ok), il la retourne directement ; sinon (None ou Err), il déclenche un '
                'panic! avec un message générique et peu informatif.',
            '`.expect("message")` fait exactement la même chose que unwrap, mais permet de '
                'personnaliser le message affiché en cas de panic — ce qui facilite grandement le '
                'débogage en production ou pendant les tests.',
            'unwrap et expect sont légitimes dans des prototypes, des tests, ou quand on est '
                'absolument certain (par construction du programme) que la valeur est présente. En '
                'code de production robuste, on préfère généralement gérer explicitement le cas '
                'd\'échec (via match, if let, ou l\'opérateur ?) plutôt que de risquer un arrêt brutal.',
          ],
          analogy:
              'panic! est comme le disjoncteur d\'un logement qui coupe tout le courant dès qu\'un '
              'court-circuit est détecté : plutôt que de continuer dans un état dangereux et '
              'imprévisible, le système préfère s\'arrêter net. unwrap, c\'est parier que le '
              'court-circuit n\'arrivera jamais — un pari risqué en production.',
          codeExample: const CodeExample(
            caption: 'unwrap, expect, et une gestion sûre de valeurs présentes',
            code: 'fn main() {\n'
                '    let valeurs = vec![10, 20, 30];\n'
                '\n'
                '    let premier: Option<&i32> = valeurs.first();\n'
                '    let v = premier.expect("le vecteur ne devrait jamais être vide ici");\n'
                '    println!("Premier élément : {v}");\n'
                '\n'
                '    let resultat: Result<i32, String> = Ok(42);\n'
                '    let n = resultat.unwrap();\n'
                '    println!("Résultat : {n}");\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: 'first() retourne Option<&i32> : Some si le Vec a au moins un élément, None sinon.'),
              LineNote(line: 5, explanation: 'expect extrait la valeur ou panique avec le message fourni, plus informatif qu\'un unwrap générique.'),
              LineNote(line: 9, explanation: 'unwrap sur un Result : extrait la valeur Ok, ou panique en affichant l\'erreur Err si présente.'),
            ],
          ),
          keyPoints: const [
            'panic! arrête immédiatement le programme ; certaines opérations (division par zéro, index hors limites) le déclenchent implicitement.',
            'unwrap extrait la valeur d\'un Option/Result ou panique avec un message générique.',
            'expect fait la même chose que unwrap mais avec un message personnalisé, précieux pour le débogage.',
          ],
          warnings: const [
            'Utiliser unwrap partout dans du code destiné à la production revient à parier que '
                'rien ne tournera jamais mal : chaque unwrap est un point d\'arrêt brutal potentiel.',
          ],
          commonMistakes: const [
            'Utiliser unwrap() sans réfléchir « juste pour que ça compile », en repoussant la '
                'vraie gestion d\'erreur à plus tard — et en l\'oubliant ensuite.',
            'Écrire un message expect peu utile (« erreur ») au lieu d\'expliquer pourquoi on '
                's\'attendait à une valeur présente à cet endroit précis du code.',
          ],
          devTip:
              'Préférez systématiquement expect("message explicite") à unwrap() nu : le jour où '
              'le panic se produit réellement (souvent en production, au pire moment), le message '
              'vous fera gagner un temps précieux.',
          exerciseId: 'ex-l-8-1-1',
          correction:
              'notes[0] panique si le Vec est vide car l\'indexation directe ne vérifie pas les '
              'limites ; notes.first().unwrap_or(&0) déréférencé fournit un repli sûr sans jamais paniquer.',
          summary:
              'panic! arrête le programme face à une erreur jugée fatale ; unwrap/expect '
              'extraient une valeur d\'Option/Result en prenant le risque d\'un panic si elle est absente.',
        ),
        Lesson(
          id: 'l-8-1-2',
          chapterId: 'n8-c1',
          title: 'Manipuler Option<T> sans paniquer',
          objective: 'Utiliser match, if let et les méthodes utiles d\'Option<T> pour gérer une valeur potentiellement absente sans risquer de panic.',
          estimatedMinutes: 8,
          introduction:
              'Plutôt que d\'extraire brutalement la valeur d\'un Option avec unwrap, Rust offre '
              'plusieurs façons sûres de la traiter selon qu\'elle soit présente ou non.',
          explanation: const [
            'match reste l\'outil le plus explicite : `match option { Some(v) => ..., None => '
                '... }` traite les deux cas sans risque d\'oubli, puisque le compilateur exige l\'exhaustivité.',
            '`if let Some(v) = option { ... } else { ... }` est une alternative plus légère quand '
                'on ne veut réagir qu\'au cas Some, avec un else optionnel pour le cas None.',
            'Plusieurs méthodes évitent complètement le panic : `unwrap_or(defaut)` retourne la '
                'valeur ou un défaut fourni ; `unwrap_or_else(|| calcul())` fait pareil mais calcule '
                'le défaut paresseusement (utile si son calcul est coûteux) ; `is_some()`/`is_none()` '
                'testent la présence sans extraire la valeur.',
            '`map(|v| ...)` transforme la valeur seulement si elle est présente, en conservant la '
                'structure Option (Some devient Some transformé, None reste None) — ce qui permet '
                'd\'enchaîner des opérations sans jamais paniquer accidentellement.',
          ],
          analogy:
              'Utiliser unwrap sur un Option, c\'est ouvrir une boîte les yeux fermés en espérant '
              'qu\'elle ne soit pas vide. Utiliser match, if let ou unwrap_or, c\'est ouvrir la '
              'boîte les yeux ouverts et avoir un plan pour les deux cas : elle contient quelque '
              'chose, ou elle est vide.',
          codeExample: const CodeExample(
            caption: 'Gérer un Option<T> sans jamais paniquer',
            code: 'fn note_de(eleve: &str) -> Option<i32> {\n'
                '    match eleve {\n'
                '        "Alice" => Some(18),\n'
                '        "Bob" => Some(12),\n'
                '        _ => None,\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let note_alice = note_de("Alice").unwrap_or(0);\n'
                '    let note_zoe = note_de("Zoé").unwrap_or(0);\n'
                '\n'
                '    println!("Alice : {note_alice}, Zoé : {note_zoe}");\n'
                '\n'
                '    if let Some(n) = note_de("Bob") {\n'
                '        println!("Bob a obtenu {n}");\n'
                '    } else {\n'
                '        println!("Bob n\'est pas dans la liste");\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 5, explanation: 'Le joker _ couvre tous les élèves non listés explicitement, retournant None.'),
              LineNote(line: 10, explanation: 'unwrap_or(0) fournit une valeur par défaut sans jamais paniquer, même si Option vaut None.'),
              LineNote(line: 15, explanation: 'if let Some(n) = ... ne réagit qu\'au cas où une note existe.'),
              LineNote(line: 17, explanation: 'else gère explicitement le cas None, ici pour signaler l\'absence.'),
            ],
          ),
          keyPoints: const [
            'match et if let traitent Option<T> sans jamais risquer de panic.',
            'unwrap_or(defaut) et unwrap_or_else(|| ...) fournissent une valeur de repli sûre.',
            'map(|v| ...) transforme la valeur uniquement si elle est présente, en conservant la structure Option.',
          ],
          warnings: const [
            'unwrap_or(calcul_couteux()) évalue systématiquement calcul_couteux(), même si '
                'l\'Option est Some : préférez unwrap_or_else pour un calcul de repli coûteux ou '
                'avec effets de bord.',
          ],
          commonMistakes: const [
            'Enchaîner if let sans else alors que le cas None mérite un traitement explicite (même un simple message).',
            'Utiliser is_some() puis unwrap() juste après, en deux étapes, alors qu\'un simple '
                'match ou if let fait le travail en une seule fois, de façon plus sûre et plus idiomatique.',
          ],
          devTip:
              'Avant d\'écrire unwrap(), demandez-vous toujours : « que doit-il se passer si '
              'cette valeur est absente ? » Si vous avez une vraie réponse, c\'est le signe qu\'un '
              'match, if let ou unwrap_or est plus approprié qu\'un panic.',
          exerciseId: 'ex-l-8-1-2',
          correction:
              'unwrap_or_else n\'évalue sa closure que si l\'Option vaut None (évaluation '
              'paresseuse), contrairement à unwrap_or dont l\'argument, une valeur déjà calculée, '
              'est toujours évalué.',
          summary:
              'match, if let, unwrap_or et map permettent de traiter un Option<T> de façon sûre, '
              'sans jamais risquer de panic sur une valeur absente.',
        ),
      ],
    ),
    Chapter(
      id: 'n8-c2',
      levelId: 'niveau-8',
      title: 'Result<T, E> et l\'opérateur ?',
      description: 'Représenter les échecs de façon typée et propager les erreurs sans répétition.',
      lessons: [
        Lesson(
          id: 'l-8-2-1',
          chapterId: 'n8-c2',
          title: 'Result<T, E> et les erreurs personnalisées',
          objective: 'Utiliser Result<T, E> pour représenter une opération qui peut échouer, avec un message d\'erreur exploitable.',
          estimatedMinutes: 8,
          introduction:
              'Result<T, E> est l\'enum standard pour représenter une opération qui peut soit '
              'réussir avec une valeur, soit échouer avec une erreur explicite.',
          explanation: const [
            'Result est défini comme `enum Result<T, E> { Ok(T), Err(E) }`. T est le type de la '
                'valeur de succès, E le type de l\'erreur — souvent une String ou un type d\'erreur '
                'personnalisé, mais cela peut être n\'importe quel type.',
            'Contrairement à Option (qui indique juste une absence), Result transporte une '
                'information sur la nature de l\'échec via E, ce qui permet à l\'appelant de savoir '
                'précisément ce qui s\'est mal passé, et éventuellement de réagir différemment selon '
                'le type d\'erreur.',
            'On traite un Result avec match (exhaustif, comme pour tout enum) : `match resultat { '
                'Ok(v) => ..., Err(e) => ... }`. Les méthodes unwrap/expect existent aussi sur '
                'Result, avec le même risque de panic que sur Option en cas d\'Err.',
            'Définir sa propre erreur est courant : une struct ou un enum simple (par exemple '
                '`enum ErreurDivision { DiviseurNul }`) documente précisément les cas d\'échec '
                'possibles d\'une fonction, bien mieux qu\'une simple String peu structurée.',
          ],
          analogy:
              'Option<T> répond à la question « y a-t-il quelque chose ? » (oui/non). Result<T, '
              'E> répond à la question plus riche « est-ce que ça a marché, et si non, pourquoi ? » '
              '— un peu comme un formulaire administratif qui, en cas de refus, doit '
              'obligatoirement préciser le motif du refus.',
          codeExample: const CodeExample(
            caption: 'Une fonction qui peut échouer, avec une erreur personnalisée',
            code: '#[derive(Debug)]\n'
                'enum ErreurDivision {\n'
                '    DiviseurNul,\n'
                '}\n'
                '\n'
                'fn diviser(a: f64, b: f64) -> Result<f64, ErreurDivision> {\n'
                '    if b == 0.0 {\n'
                '        return Err(ErreurDivision::DiviseurNul);\n'
                '    }\n'
                '    Ok(a / b)\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    match diviser(10.0, 2.0) {\n'
                '        Ok(resultat) => println!("Résultat : {resultat}"),\n'
                '        Err(e) => println!("Erreur : {e:?}"),\n'
                '    }\n'
                '\n'
                '    match diviser(5.0, 0.0) {\n'
                '        Ok(resultat) => println!("Résultat : {resultat}"),\n'
                '        Err(e) => println!("Erreur : {e:?}"),\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: '#[derive(Debug)] permet d\'afficher l\'erreur avec {:?}, pratique pour le débogage.'),
              LineNote(line: 6, explanation: 'La signature annonce explicitement que la fonction peut échouer, avec le type d\'erreur précis.'),
              LineNote(line: 8, explanation: 'Err(...) enveloppe l\'erreur personnalisée et interrompt la fonction via return.'),
              LineNote(line: 10, explanation: 'Ok(...) enveloppe la valeur de succès quand tout se passe bien.'),
            ],
          ),
          keyPoints: const [
            'Result<T, E> = Ok(T) | Err(E) représente une opération qui peut réussir avec une valeur ou échouer avec une erreur typée.',
            'Un type d\'erreur personnalisé (struct ou enum) documente précisément les échecs possibles, mieux qu\'une String générique.',
            'match sur un Result traite Ok et Err de façon exhaustive, sans oubli possible.',
          ],
          warnings: const [
            'Faire pointer un type d\'erreur trop générique (comme String) sur toutes les '
                'fonctions perd l\'information structurée qu\'un enum d\'erreurs dédié pourrait '
                'offrir à l\'appelant.',
          ],
          commonMistakes: const [
            'Retourner Ok(valeur) et Err(erreur) sans annoter le type de retour Result<T, E> de '
                'la fonction, ce qui empêche le compilateur d\'inférer T et E correctement.',
            'Oublier #[derive(Debug)] sur un type d\'erreur personnalisé, ce qui empêche de '
                'l\'afficher avec {:?} lors du débogage.',
          ],
          devTip:
              'Dès qu\'une fonction peut échouer de plusieurs façons distinctes, préférez un enum '
              'd\'erreurs dédié à une simple String : cela permet à l\'appelant de réagir '
              'différemment selon le cas (avec un match), plutôt que de seulement afficher un message.',
          exerciseId: 'ex-l-8-2-1',
          correction:
              'diviser(20, 4) réussit et retourne Ok(5) ; diviser(20, 0) échoue et retourne '
              'Err("division par zéro") sans jamais exécuter la division, ce qui évite un panic sur entiers.',
          summary:
              'Result<T, E> représente une opération qui peut échouer avec une erreur typée et '
              'exploitable ; un type d\'erreur personnalisé rend les échecs explicites et faciles à traiter.',
        ),
        Lesson(
          id: 'l-8-2-2',
          chapterId: 'n8-c2',
          title: 'Propager les erreurs avec l\'opérateur ?',
          objective: 'Utiliser l\'opérateur ? pour propager une erreur automatiquement, sans match répétitif.',
          estimatedMinutes: 9,
          introduction:
              'L\'opérateur ? simplifie énormément la propagation d\'erreurs : au lieu d\'écrire '
              'un match à chaque appel qui peut échouer, une seule syntaxe fait le travail.',
          explanation: const [
            'Placé après une expression de type Result<T, E> (ou Option<T>), `?` extrait la '
                'valeur si c\'est Ok(v) (ou Some(v)) et continue l\'exécution normalement ; si c\'est '
                'Err(e) (ou None), il retourne immédiatement cette erreur depuis la fonction '
                'courante, comme un return anticipé.',
            'La fonction qui utilise `?` doit elle-même retourner un Result (ou Option) '
                'compatible avec l\'erreur propagée : on ne peut pas utiliser `?` dans une fonction '
                'qui retourne, par exemple, i32 directement.',
            'Ceci permet d\'enchaîner plusieurs opérations qui peuvent échouer sans pyramide de '
                'match imbriqués : chaque `?` gère silencieusement le cas d\'erreur en le remontant '
                'à l\'appelant, ce qui garde le « chemin heureux » (le cas de succès) lisible en '
                'haut du code.',
            '`?` peut convertir automatiquement le type d\'erreur via le trait From, si le type '
                'd\'erreur de la fonction appelée diffère de celui de la fonction appelante mais '
                'qu\'une conversion existe — pratique pour combiner plusieurs sources d\'erreurs '
                'différentes dans une même fonction.',
          ],
          analogy:
              'L\'opérateur ? est comme un poste de contrôle automatique sur une chaîne de '
              'production : si la pièce passe le contrôle, elle continue son chemin normalement ; '
              'si elle échoue, elle est immédiatement redirigée vers la sortie « défaut » sans '
              'qu\'un humain (le code) ait à intervenir manuellement à chaque étape.',
          codeExample: const CodeExample(
            caption: 'Propager des erreurs avec ? à travers plusieurs étapes',
            code: 'use std::num::ParseIntError;\n'
                '\n'
                'fn additionner_textes(a: &str, b: &str) -> Result<i32, ParseIntError> {\n'
                '    let x: i32 = a.parse()?;\n'
                '    let y: i32 = b.parse()?;\n'
                '    Ok(x + y)\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    match additionner_textes("12", "30") {\n'
                '        Ok(somme) => println!("Somme : {somme}"),\n'
                '        Err(e) => println!("Erreur de conversion : {e}"),\n'
                '    }\n'
                '\n'
                '    match additionner_textes("12", "abc") {\n'
                '        Ok(somme) => println!("Somme : {somme}"),\n'
                '        Err(e) => println!("Erreur de conversion : {e}"),\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 3, explanation: 'La fonction doit retourner un Result pour pouvoir utiliser ? en son sein.'),
              LineNote(line: 4, explanation: 'parse() retourne un Result<i32, ParseIntError> ; ? extrait i32 ou retourne l\'erreur immédiatement.'),
              LineNote(line: 5, explanation: 'Si a.parse() a déjà échoué, cette ligne n\'est jamais atteinte : la fonction est déjà sortie via le ? précédent.'),
              LineNote(line: 6, explanation: 'Ok(...) enveloppe le résultat final uniquement si les deux parse() ont réussi.'),
            ],
          ),
          keyPoints: const [
            '? extrait la valeur d\'un Ok/Some, ou retourne immédiatement l\'Err/None depuis la fonction courante.',
            'La fonction utilisant ? doit retourner un Result (ou Option) compatible avec l\'erreur propagée.',
            '? évite les pyramides de match imbriqués et garde le chemin de succès lisible.',
          ],
          warnings: const [
            'Utiliser ? dans fn main() { ... } sans changer sa signature ne compile pas : il faut '
                'soit gérer l\'erreur avec match, soit faire de main un `fn main() -> Result<(), E>`.',
          ],
          commonMistakes: const [
            'Mélanger ? et unwrap() dans la même fonction sans raison claire, perdant la cohérence de la gestion d\'erreur.',
            'Oublier que ? retourne depuis la fonction courante, pas seulement depuis le bloc '
                'englobant (if, match...) : le code après un ? qui échoue n\'est jamais exécuté dans cette fonction.',
          ],
          devTip:
              'Dès que vous voyez trois `match resultat { Ok(v) => v, Err(e) => return Err(e) }` '
              'd\'affilée, c\'est le signal parfait pour les remplacer par trois `?` : c\'est '
              'exactement le problème que cet opérateur résout.',
          exerciseId: 'ex-l-8-2-2',
          correction:
              '? ne peut être utilisé que dans une fonction dont le type de retour est un Result '
              'ou un Option compatible avec l\'erreur propagée, jamais dans une fonction qui '
              'retourne un type simple comme i32.',
          summary:
              'L\'opérateur ? propage automatiquement une erreur (Err ou None) vers l\'appelant, '
              'en gardant le code du cas de succès lisible et sans match répétitif.',
        ),
      ],
    ),
  ],
);
