import '../../../domain/models/lesson.dart';
import 'extra/level08_extra.dart';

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
    Chapter(
      id: 'n8-c3',
      levelId: 'niveau-8',
      title: 'Erreurs personnalisées avancées et bonnes pratiques',
      description: 'Rendre ses erreurs idiomatiques, combiner plusieurs sources d\'erreurs, et choisir entre panic! et Result.',
      lessons: [
        Lesson(
          id: 'l-8-3-1',
          chapterId: 'n8-c3',
          title: 'Implémenter Display et Error pour un type d\'erreur personnalisé',
          objective: 'Rendre un type d\'erreur personnalisé véritablement idiomatique en implémentant std::fmt::Display et std::error::Error.',
          estimatedMinutes: 9,
          introduction:
              'Un type d\'erreur personnalisé devient bien plus utile lorsqu\'il sait s\'afficher '
              'proprement pour un utilisateur et qu\'il s\'intègre à l\'écosystème standard des erreurs Rust.',
          explanation: const [
            'Implémenter `std::fmt::Display` pour un type d\'erreur permet de définir précisément '
                'le message affiché avec `{}` (contrairement à `{:?}`, issu de Debug, qui affiche '
                'une représentation technique brute) : `impl fmt::Display for MonErreur { fn '
                'fmt(&self, f: &mut fmt::Formatter) -> fmt::Result { write!(f, "...") } }`.',
            'Le trait `std::error::Error` (souvent simplement `Error`) marque un type comme étant '
                'une véritable erreur au sens de la bibliothèque standard. Il exige que le type '
                'implémente aussi Debug et Display, mais n\'ajoute lui-même aucune méthode '
                'obligatoire dans le cas simple — on peut l\'implémenter avec un bloc vide `impl '
                'std::error::Error for MonErreur {}`.',
            'Un type qui implémente Display + Debug + Error peut être utilisé partout où '
                'l\'écosystème Rust attend « une erreur générique », notamment converti en `Box<dyn '
                'std::error::Error>`, ce qui permet de combiner facilement plusieurs types '
                'd\'erreurs différents dans une même fonction (voir la leçon suivante).',
            'Cette démarche (Display + Error) est la convention standard pour toute erreur '
                'destinée à être vue par un humain ou propagée au-delà d\'une seule fonction '
                'interne ; pour un usage strictement local, une simple String ou un enum sans ces '
                'traits reste suffisant.',
          ],
          analogy:
              'Debug (via derive) est comme le rapport technique brut destiné à un développeur qui '
              'déboggue ; Display est comme le message clair affiché à un utilisateur final. '
              'Implémenter Error, c\'est apposer un tampon officiel « ceci est une vraie erreur » '
              'reconnu par tout l\'écosystème Rust.',
          codeExample: const CodeExample(
            caption: 'Une erreur personnalisée avec Display et Error',
            code: 'use std::fmt;\n'
                '\n'
                '#[derive(Debug)]\n'
                'enum ErreurValidation {\n'
                '    Vide,\n'
                '    TropLong(usize),\n'
                '}\n'
                '\n'
                'impl fmt::Display for ErreurValidation {\n'
                '    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {\n'
                '        match self {\n'
                '            ErreurValidation::Vide => write!(f, "le champ est vide"),\n'
                '            ErreurValidation::TropLong(n) => write!(f, "le champ dépasse {n} caractères"),\n'
                '        }\n'
                '    }\n'
                '}\n'
                '\n'
                'impl std::error::Error for ErreurValidation {}\n'
                '\n'
                'fn valider(nom: &str) -> Result<(), ErreurValidation> {\n'
                '    if nom.is_empty() {\n'
                '        return Err(ErreurValidation::Vide);\n'
                '    }\n'
                '    if nom.len() > 20 {\n'
                '        return Err(ErreurValidation::TropLong(nom.len()));\n'
                '    }\n'
                '    Ok(())\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    match valider("") {\n'
                '        Ok(()) => println!("Nom valide"),\n'
                '        Err(e) => println!("Erreur : {e}"),\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 9, explanation: 'impl fmt::Display définit le message affiché avec {}, distinct du {:?} généré par derive(Debug).'),
              LineNote(line: 12, explanation: 'write!(f, ...) écrit le message dans le formatter, comme println! mais vers la destination fournie par f.'),
              LineNote(line: 18, explanation: 'impl std::error::Error avec un corps vide suffit dès que Debug et Display sont déjà implémentés.'),
              LineNote(line: 33, explanation: '{e} utilise l\'implémentation Display : affiche le message clair, pas la représentation Debug.'),
            ],
          ),
          keyPoints: const [
            'Display définit le message affiché avec {} ; Debug (dérivé) affiche une représentation technique avec {:?}.',
            'std::error::Error marque un type comme une véritable erreur reconnue par l\'écosystème standard ; il exige Debug + Display.',
            'Un type Display + Debug + Error peut être converti en Box<dyn std::error::Error> pour combiner plusieurs types d\'erreurs.',
          ],
          warnings: const [
            'Error exige que le type implémente aussi Debug ET Display : oublier l\'un des deux '
                'empêche impl std::error::Error for ... de compiler.',
          ],
          commonMistakes: const [
            'Utiliser {:?} pour un message destiné à l\'utilisateur final au lieu d\'implémenter '
                'Display, produisant un message technique peu clair (ex. TropLong(25) au lieu de '
                '« le champ dépasse 25 caractères »).',
            'Oublier le use std::fmt; ou écrire fmt::Formatter sans l\'import correspondant, '
                'provoquant une erreur de type introuvable.',
          ],
          devTip:
              'Dès qu\'un type d\'erreur personnalisé sort du cadre d\'une seule fonction interne '
              '(il est retourné par une fonction publique, ou affiché à un utilisateur), prenez '
              'l\'habitude de lui implémenter Display et Error : c\'est peu de code pour une '
              'meilleure intégration dans tout l\'écosystème Rust.',
          exerciseId: 'ex-l-8-3-1',
          correction:
              'println!("Erreur : {}", e) utilise {} (Display) alors qu\'ErreurValidation ne '
              'dérive que Debug : seul {:?} est disponible sans implémenter Display manuellement.',
          summary:
              'Display personnalise le message d\'erreur affiché avec {} ; implémenter '
              'std::error::Error rend le type reconnu comme une véritable erreur par l\'écosystème Rust.',
        ),
        Lesson(
          id: 'l-8-3-2',
          chapterId: 'n8-c3',
          title: 'Propager des erreurs de types différents avec From et Box<dyn Error>',
          objective: 'Combiner plusieurs sources d\'erreurs différentes dans une même fonction grâce à la conversion automatique de ? via From, ou à Box<dyn Error>.',
          estimatedMinutes: 9,
          introduction:
              'Une fonction qui enchaîne plusieurs opérations pouvant échouer de façons '
              'différentes (parsing, E/S...) a besoin d\'un moyen de combiner ces erreurs de types '
              'distincts sous un seul type de retour.',
          explanation: const [
            'Quand l\'opérateur `?` rencontre une Err(e) dont le type ne correspond pas exactement '
                'au type d\'erreur de la fonction, Rust essaie automatiquement de convertir e vers '
                'ce type via le trait `From` : si `impl From<ErreurA> for ErreurB` existe, un `?` '
                'sur un Result<_, ErreurA> dans une fonction retournant Result<_, ErreurB> '
                'convertit silencieusement l\'erreur au passage.',
            'Cela permet de définir un enum d\'erreur englobant (ex. `enum ErreurApp { '
                'Parsing(ParseIntError), Validation(ErreurValidation) }`) avec un `impl '
                'From<ParseIntError> for ErreurApp` pour chaque source, puis d\'utiliser `?` '
                'librement sur les deux sources d\'erreurs dans une même fonction retournant '
                'Result<_, ErreurApp>.',
            'Quand on ne souhaite pas définir un enum englobant pour chaque combinaison d\'erreurs '
                '(par exemple dans un petit script), `Box<dyn std::error::Error>` est une '
                'alternative pratique : c\'est un type unique capable de contenir n\'importe quelle '
                'erreur implémentant le trait Error, au prix de perdre l\'information précise du '
                'type d\'erreur d\'origine (on ne peut plus faire un match exhaustif dessus aussi '
                'facilement).',
            'En résumé : un enum d\'erreur + From est préférable quand l\'appelant doit pouvoir '
                'réagir différemment selon le type d\'erreur (via match) ; Box<dyn Error> convient '
                'pour une propagation rapide où seul le message d\'erreur final compte, typiquement '
                'dans fn main() ou un petit outil.',
          ],
          analogy:
              'Un enum d\'erreur avec From est comme un standard téléphonique qui redirige chaque '
              'type d\'appel (réclamation, commande, panne) vers un poste dédié, en gardant la '
              'trace du motif exact ; Box<dyn Error> est comme une boîte aux lettres unique où tout '
              'courrier atterrit pêle-mêle : pratique pour tout centraliser, mais on perd le tri '
              'automatique par type.',
          codeExample: const CodeExample(
            caption: 'Combiner deux types d\'erreurs avec From',
            code: 'use std::fmt;\n'
                'use std::num::ParseIntError;\n'
                '\n'
                '#[derive(Debug)]\n'
                'enum ErreurApp {\n'
                '    Parsing(ParseIntError),\n'
                '    Negatif,\n'
                '}\n'
                '\n'
                'impl fmt::Display for ErreurApp {\n'
                '    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {\n'
                '        match self {\n'
                '            ErreurApp::Parsing(e) => write!(f, "erreur de conversion : {e}"),\n'
                '            ErreurApp::Negatif => write!(f, "le nombre doit être positif"),\n'
                '        }\n'
                '    }\n'
                '}\n'
                '\n'
                'impl From<ParseIntError> for ErreurApp {\n'
                '    fn from(e: ParseIntError) -> Self {\n'
                '        ErreurApp::Parsing(e)\n'
                '    }\n'
                '}\n'
                '\n'
                'fn lire_positif(texte: &str) -> Result<i32, ErreurApp> {\n'
                '    let n: i32 = texte.parse()?;\n'
                '    if n < 0 {\n'
                '        return Err(ErreurApp::Negatif);\n'
                '    }\n'
                '    Ok(n)\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    match lire_positif("abc") {\n'
                '        Ok(n) => println!("Valeur : {n}"),\n'
                '        Err(e) => println!("Erreur : {e}"),\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 19, explanation: 'impl From<ParseIntError> for ErreurApp indique comment convertir une ParseIntError en ErreurApp.'),
              LineNote(line: 26, explanation: '? convertit automatiquement une éventuelle ParseIntError en ErreurApp grâce au From défini plus haut.'),
              LineNote(line: 28, explanation: 'Une erreur métier (Negatif) peut coexister avec une erreur technique (Parsing) dans le même enum englobant.'),
              LineNote(line: 36, explanation: '{e} utilise Display : le message diffère selon la variante réellement rencontrée.'),
            ],
          ),
          keyPoints: const [
            '? convertit automatiquement une erreur vers le type de retour de la fonction si un From approprié existe.',
            'Un enum d\'erreur englobant + impl From par source permet de combiner plusieurs origines d\'erreurs sous un seul type Result.',
            'Box<dyn std::error::Error> est une alternative plus rapide à écrire, au prix de perdre la possibilité de match précis sur le type d\'erreur.',
          ],
          warnings: const [
            'Sans impl From<ErreurSource> for ErreurCible, ? ne convertit rien automatiquement : le '
                'compilateur affiche une erreur de type expliquant que les types d\'erreur ne '
                'correspondent pas.',
          ],
          commonMistakes: const [
            'Écrire manuellement .map_err(|e| ErreurApp::Parsing(e))? à chaque appel alors qu\'un '
                'seul impl From, écrit une fois, permettrait d\'utiliser ? directement partout dans le fichier.',
            'Utiliser Box<dyn Error> puis essayer de faire un match précis dessus comme sur un '
                'enum : l\'information du type d\'origine est masquée derrière le trait object, cela '
                'nécessite un downcast explicite, bien plus lourd.',
          ],
          devTip:
              'Dès qu\'une fonction combine deux sources d\'erreurs ou plus (parsing, validation, '
              'E/S...), écrivez les impl From correspondants une bonne fois pour toutes : tous les '
              '? de la fonction deviennent alors directement utilisables, sans conversion manuelle répétée.',
          exerciseId: 'ex-l-8-3-2',
          correction:
              'Pour qu\'un ? convertisse une ParseIntError en ErreurApp, il faut un '
              'impl From<ParseIntError> for ErreurApp : c\'est ce trait, et lui seul, que ? utilise pour la conversion automatique.',
          summary:
              'L\'opérateur ? convertit automatiquement une erreur via From vers le type de retour '
              'de la fonction ; un enum d\'erreur englobant + From (ou Box<dyn Error> pour un usage '
              'plus rapide) permet de combiner plusieurs sources d\'erreurs proprement.',
        ),
        Lesson(
          id: 'l-8-3-3',
          chapterId: 'n8-c3',
          title: 'Quand paniquer, quand retourner un Result ?',
          objective: 'Choisir consciemment entre panic! et Result<T, E> selon la nature de l\'erreur et le contexte du code.',
          estimatedMinutes: 7,
          introduction:
              'Rust met à disposition deux façons fondamentalement différentes de réagir à un '
              'problème : arrêter le programme (panic!) ou le signaler à l\'appelant (Result) — '
              'savoir choisir est une compétence à part entière.',
          explanation: const [
            'panic! est approprié pour des erreurs qui indiquent un bug dans le programme '
                'lui-même : un invariant violé, un état interne incohérent que le code ne devrait '
                'jamais atteindre si la logique est correcte. Continuer l\'exécution dans un tel '
                'état serait plus dangereux que de s\'arrêter.',
            'Result<T, E> est approprié pour des erreurs attendues, qui font partie du '
                'fonctionnement normal du programme face au monde extérieur : un fichier absent, '
                'une entrée utilisateur invalide, une connexion réseau qui échoue. Ce sont des '
                'situations que l\'appelant doit pouvoir anticiper et traiter.',
            'Une bonne règle empirique : dans une bibliothèque destinée à être réutilisée par '
                'd\'autres, préférez presque toujours Result — vous ne savez pas comment l\'appelant '
                'voudra réagir à l\'échec, panic! lui retirerait ce choix. Dans un binaire final '
                '(une application), panic! peut être acceptable pour des erreurs vraiment '
                'irrécupérables (configuration manquante au démarrage, par exemple).',
            'Les tests unitaires sont un cas particulier où unwrap()/expect() sont parfaitement '
                'légitimes : un test qui panique en cas d\'échec est précisément le comportement '
                'attendu, puisqu\'un test doit échouer bruyamment.',
          ],
          analogy:
              'panic! est le bouton d\'arrêt d\'urgence d\'une machine, à n\'actionner que pour un '
              'danger réel et imprévu ; Result est le formulaire de réclamation normal, prévu pour '
              'gérer les situations qui arrivent régulièrement et pour lesquelles il existe une '
              'procédure de traitement connue.',
          codeExample: const CodeExample(
            caption: 'panic! pour un bug interne, Result pour une erreur attendue',
            code: 'fn diviseur_interne(a: i32, b: i32) -> i32 {\n'
                '    if b == 0 {\n'
                '        panic!("bug interne : diviseur_interne ne doit jamais recevoir 0");\n'
                '    }\n'
                '    a / b\n'
                '}\n'
                '\n'
                'fn lire_age(texte: &str) -> Result<u8, String> {\n'
                '    texte\n'
                '        .trim()\n'
                '        .parse::<u8>()\n'
                '        .map_err(|_| format!("« {texte} » n\'est pas un âge valide"))\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    match lire_age("trente") {\n'
                '        Ok(age) => println!("Âge : {age}"),\n'
                '        Err(e) => println!("Entrée invalide : {e}"),\n'
                '    }\n'
                '    println!("Calcul interne : {}", diviseur_interne(10, 2));\n'
                '}',
            lineNotes: [
              LineNote(line: 3, explanation: 'panic! signale un bug de programmation : cette fonction ne devrait jamais être appelée avec b = 0 si le reste du code est correct.'),
              LineNote(line: 8, explanation: 'Result<u8, String> signale une erreur attendue : une saisie utilisateur peut légitimement être invalide.'),
              LineNote(line: 12, explanation: 'map_err transforme l\'erreur technique (ParseIntError) en un message clair, sans jamais paniquer.'),
              LineNote(line: 20, explanation: 'diviseur_interne est appelée ici avec des valeurs garanties valides par le code lui-même : le panic! reste un filet de sécurité, pas un comportement attendu.'),
            ],
          ),
          keyPoints: const [
            'panic! convient aux bugs internes et aux états qui ne devraient jamais se produire si le code est correct.',
            'Result convient aux erreurs attendues venant du monde extérieur : entrée utilisateur, fichiers, réseau.',
            'Une bibliothèque réutilisable préfère presque toujours Result ; un binaire final peut tolérer quelques panic! bien justifiés.',
          ],
          warnings: const [
            'Faire paniquer une bibliothèque sur une erreur d\'entrée utilisateur retire à '
                'l\'appelant toute possibilité de réagir proprement (par exemple, afficher un '
                'message et redemander une saisie) : c\'est presque toujours le mauvais choix pour '
                'du code réutilisable.',
          ],
          commonMistakes: const [
            'Utiliser Result partout, y compris pour des invariants internes qui ne devraient '
                'jamais échouer, ce qui alourdit inutilement le code appelant avec des cas '
                'd\'erreur qui ne devraient jamais se produire en pratique.',
            'Utiliser panic! pour une erreur de saisie utilisateur dans une application '
                'interactive, provoquant un plantage brutal là où un message d\'erreur clair et une '
                'nouvelle tentative seraient bien plus appropriés.',
          ],
          devTip:
              'Posez-vous systématiquement la question : « cette erreur peut-elle arriver à cause '
              'd\'une donnée extérieure imprévisible, ou uniquement à cause d\'un bug dans mon '
              'propre code ? » La première appelle un Result, la seconde peut légitimement '
              'justifier un panic!.',
          exerciseId: 'ex-l-8-3-3',
          correction:
              'texte.parse() retourne Result<i32, ParseIntError>, incompatible avec le '
              'Result<i32, String> de la fonction : il faut convertir explicitement l\'erreur '
              'avec .map_err(|e| e.to_string())? avant de la propager.',
          summary:
              'panic! signale un bug interne irrécupérable, Result signale une erreur attendue que '
              'l\'appelant doit pouvoir gérer ; le bon choix dépend de l\'origine de l\'erreur et du '
              'contexte (bibliothèque vs application).',
        ),
        Lesson(
          id: 'l-8-3-4',
          chapterId: 'n8-c3',
          title: 'Convertir entre Option<T> et Result<T, E> : ok_or et ok_or_else',
          objective: 'Utiliser ok_or/ok_or_else pour transformer un Option<T> en Result<T, E>, et ok() pour l\'inverse.',
          estimatedMinutes: 7,
          introduction:
              'Il est fréquent de devoir faire dialoguer Option<T> et Result<T, E> dans une même '
              'fonction, par exemple pour utiliser l\'opérateur ? sur une recherche qui retourne un Option.',
          explanation: const [
            '`.ok_or(erreur)` transforme un Option<T> en Result<T, E> : Some(v) devient Ok(v), et '
                'None devient Err(erreur) — la valeur d\'erreur fournie est utilisée directement, '
                'donc toujours évaluée même si l\'Option est Some.',
            '`.ok_or_else(|| calcul_erreur())` fait la même conversion mais avec une closure '
                'évaluée seulement si l\'Option vaut None, ce qui évite de construire une erreur '
                'inutilement quand la valeur est déjà présente.',
            'Cette conversion est très utile pour propager avec `?` une recherche qui retourne un '
                'Option (comme .iter().find(...) ou HashMap::get) dans une fonction dont le type de '
                'retour est un Result : `let v = carte.get(&cle).ok_or("clé introuvable")?;`.',
            'Dans l\'autre sens, `.ok()` transforme un Result<T, E> en Option<T>, en jetant '
                'l\'information d\'erreur (Ok(v) devient Some(v), Err(_) devient None) — pratique '
                'quand on ne s\'intéresse qu\'au succès, sans vouloir traiter le détail de l\'échec.',
          ],
          analogy:
              'ok_or est comme transformer un simple « absent » en un motif de refus explicite sur '
              'un formulaire administratif, pour que le dossier puisse continuer son parcours '
              'normal (via ?) ; .ok() fait l\'inverse, en résumant un refus détaillé à un simple '
              '« ça n\'a pas marché », sans en garder la raison précise.',
          codeExample: const CodeExample(
            caption: 'ok_or_else pour propager une recherche avec ?',
            code: 'use std::collections::HashMap;\n'
                '\n'
                'fn prix_produit(catalogue: &HashMap<&str, f64>, nom: &str) -> Result<f64, String> {\n'
                '    let prix = catalogue\n'
                '        .get(nom)\n'
                '        .ok_or_else(|| format!("produit inconnu : {nom}"))?;\n'
                '    Ok(*prix)\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let mut catalogue = HashMap::new();\n'
                '    catalogue.insert("clavier", 29.99);\n'
                '\n'
                '    match prix_produit(&catalogue, "souris") {\n'
                '        Ok(prix) => println!("Prix : {prix}"),\n'
                '        Err(e) => println!("Erreur : {e}"),\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 5, explanation: 'get(nom) retourne Option<&f64> : Some si le produit existe, None sinon.'),
              LineNote(line: 6, explanation: 'ok_or_else convertit l\'Option en Result, en ne construisant le message d\'erreur que si nécessaire (None).'),
              LineNote(line: 7, explanation: 'Ok(*prix) déréférence la valeur trouvée pour retourner un f64 possédé plutôt qu\'une référence.'),
              LineNote(line: 14, explanation: 'prix_produit retourne un Result exploitable avec match, malgré une recherche initiale basée sur Option.'),
            ],
          ),
          keyPoints: const [
            'ok_or(erreur) et ok_or_else(|| ...) transforment un Option<T> en Result<T, E>, le second évaluant l\'erreur paresseusement.',
            'Cette conversion permet d\'utiliser ? sur une recherche (find, get...) qui retourne naturellement un Option, dans une fonction retournant un Result.',
            '.ok() fait l\'inverse : transforme un Result<T, E> en Option<T>, en perdant le détail de l\'erreur.',
          ],
          warnings: const [
            'ok_or(erreur) évalue toujours erreur, même si l\'Option est Some : préférez '
                'ok_or_else pour un message d\'erreur coûteux à construire (par exemple avec format!).',
          ],
          commonMistakes: const [
            'Utiliser unwrap() après un get() qui retourne un Option, alors qu\'ok_or_else(...)? '
                'permettrait de propager proprement une absence sous forme d\'erreur exploitable '
                'par l\'appelant.',
            'Oublier que .ok() jette définitivement l\'information d\'erreur : ce n\'est pas adapté '
                'si l\'appelant a besoin de savoir pourquoi une opération a échoué.',
          ],
          devTip:
              'Dès qu\'une recherche basée sur Option (get, find...) doit être propagée dans une '
              'fonction qui retourne un Result, enchaînez directement .ok_or_else(|| ...)? plutôt '
              'qu\'un match ou un if let manuel : c\'est l\'idiome le plus concis et le plus lisible.',
          exerciseId: 'ex-l-8-3-4',
          correction:
              'La signature doit annoncer un Result<f64, String> ; get(nom) cherche la clé, '
              'ok_or_else convertit l\'absence en erreur, et ? propage cette erreur avant de '
              'retourner Ok(*prix) en cas de succès.',
          summary:
              'ok_or/ok_or_else convertissent un Option<T> en Result<T, E>, permettant d\'utiliser '
              '? sur des recherches basées sur Option ; .ok() fait l\'inverse en perdant le détail de l\'erreur.',
        ),
      ],
    ),
    chapterN8C4,
  ],
);
