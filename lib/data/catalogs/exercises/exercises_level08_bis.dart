import '../../../domain/models/exercise.dart';
import 'exercise_builders.dart';

/// Exercices d'entraînement supplémentaires du niveau 8 (2 par leçon).
final exercisesLevel08Bis = <Exercise>[
  // l-8-1-1 — panic!, unwrap et expect
  Exercise(
    id: 'ex-l-8-1-1-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-8',
    lessonId: 'l-8-1-1',
    title: "unwrap ou expect ?",
    prompt: "Vrai ou faux ? expect fait la même chose que unwrap, mais permet de choisir le message affiché si le programme panique.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Les deux extraient la valeur ou paniquent ; expect ajoute un message qui explique pourquoi la valeur était attendue.",
    detailedCorrection:
        "C'est vrai. Sur Some(v) ou Ok(v), unwrap et expect renvoient v. Sur None ou Err, les deux paniquent ; la seule différence est le message. unwrap affiche un message générique, expect(\"le fichier de config doit exister\") affiche le vôtre, ce qui fait gagner beaucoup de temps au débogage. Un bon message expect décrit ce qu'on attendait, pas seulement « erreur ».",
  ),
  Exercise(
    id: 'ex-l-8-1-1-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-8',
    lessonId: 'l-8-1-1',
    title: "Une panique à l'exécution",
    prompt: "Ce code compile, mais le programme s'arrête dès son lancement. Quel message s'affiche, et pourquoi ?",
    codeSnippet: r'''fn main() {
    let saisie = "douze";
    let n: i32 = saisie.parse().expect("la saisie doit être un nombre entier");
    println!("{}", n);
}''',
    correctAnswer: "Le programme panique (thread 'main' panicked) avec le message « la saisie doit être un nombre entier: ParseIntError { kind: InvalidDigit } », car \"douze\" ne peut pas être converti en i32.",
    explanation: "parse renvoie un Err pour un texte non numérique, et expect transforme cet Err en panique avec votre message.",
    detailedCorrection:
        "parse::<i32>() sur \"douze\" renvoie Err(ParseIntError { kind: InvalidDigit }). expect panique alors, en affichant votre message suivi de l'erreur d'origine, ainsi que la position dans le fichier source. Le println! n'est jamais exécuté. Pour une saisie utilisateur, mieux vaut traiter l'erreur avec un match (ou renvoyer un Result) et redemander une valeur, plutôt que de faire planter le programme.",
  ),

  // l-8-1-2 — Manipuler Option<T> sans paniquer
  Exercise(
    id: 'ex-l-8-1-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-8',
    lessonId: 'l-8-1-2',
    title: "map et unwrap_or sur une Option",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let a: Option<i32> = Some(4);
    let b: Option<i32> = None;
    println!("{:?}", a.map(|x| x * 2));
    println!("{:?}", b.map(|x| x * 2));
    println!("{}", b.unwrap_or(-1));
    println!("{}", a.unwrap_or(-1));
}''',
    correctAnswer: "Some(8)\nNone\n-1\n4",
    explanation: "map ne transforme que la valeur présente ; unwrap_or renvoie la valeur ou le repli.",
    detailedCorrection:
        "a.map(|x| x * 2) applique la closure à 4 et garde l'enveloppe : Some(8). b.map(...) ne fait rien sur None et renvoie None. b.unwrap_or(-1) renvoie la valeur de repli -1, car b est vide. a.unwrap_or(-1) renvoie la valeur contenue, 4. Aucune de ces opérations ne peut paniquer. Option<i32> étant Copy, a et b restent utilisables après chaque appel.",
  ),
  Exercise(
    id: 'ex-l-8-1-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-8',
    lessonId: 'l-8-1-2',
    title: "Comparer au lieu de déstructurer",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''fn main() {
    let valeur: Option<u32> = Some(3);
    if valeur == Some(x) {
        println!("trouvé : {}", x);
    }
}''',
    correctAnswer: "x n'est déclarée nulle part (error[E0425]: cannot find value `x`) : == compare, il n'extrait rien. Il faut un motif : if let Some(x) = valeur { ... }",
    explanation: "Seul un motif (if let, match) peut extraire la valeur d'une Option dans une nouvelle variable.",
    detailedCorrection:
        "valeur == Some(x) est une comparaison : Rust cherche une variable x existante pour construire Some(x), et n'en trouve pas (E0425). Pour extraire la valeur, il faut une déstructuration : if let Some(x) = valeur { println!(\"trouvé : {}\", x); }. Ici, le motif correspond et le programme affiche « trouvé : 3 ».",
  ),

  // l-8-2-1 — Result<T, E>
  Exercise(
    id: 'ex-l-8-2-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-8',
    lessonId: 'l-8-2-1',
    title: "Le type de retour d'une fonction faillible",
    prompt: "Complétez le type de retour de la fonction.",
    codeSnippet: r'''fn diviser(a: f64, b: f64) -> ___ {
    if b == 0.0 {
        Err(String::from("division par zéro"))
    } else {
        Ok(a / b)
    }
}''',
    correctAnswer: "Result<f64, String>",
    explanation: "Le succès porte un f64 (a / b), l'échec une String : Result<f64, String>.",
    detailedCorrection:
        "Result<T, E> a deux variantes : Ok(T) pour le succès et Err(E) pour l'échec. Ici, Ok contient a / b, un f64, et Err contient une String : le type de retour est Result<f64, String>. Sans cette annotation, le compilateur ne pourrait pas deviner T et E. Dans un vrai projet, on remplacerait souvent la String par un enum d'erreur, plus précis.",
  ),
  Exercise(
    id: 'ex-l-8-2-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-8',
    lessonId: 'l-8-2-1',
    title: "Pourquoi un type d'erreur personnalisé ?",
    prompt: "Pourquoi préférer un enum d'erreur personnalisé à une simple String comme type E d'un Result ?",
    choices: const [
      "L'appelant peut traiter chaque cas d'erreur avec un match précis",
      "Le programme compile plus vite",
      "Il évite d'avoir à utiliser Result",
      "Il est obligatoire pour utiliser l'opérateur ?",
    ],
    correctAnswer: "L'appelant peut traiter chaque cas d'erreur avec un match précis",
    explanation: "Un enum liste les échecs possibles ; le compilateur vérifie que l'appelant les traite tous.",
    detailedCorrection:
        "Avec Err(String), l'appelant ne reçoit qu'un texte : pour réagir différemment selon l'erreur, il devrait analyser ce texte, ce qui est fragile. Avec un enum comme ErreurCompte { SoldeInsuffisant, CompteBloque }, il peut faire un match exhaustif et réagir à chaque cas. Ce choix n'a aucun effet sur la vitesse de compilation, ne remplace pas Result, et ? fonctionne aussi avec une String.",
  ),

  // l-8-2-2 — L'opérateur ?
  Exercise(
    id: 'ex-l-8-2-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-8',
    lessonId: 'l-8-2-2',
    title: "Propager une erreur de conversion",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn doubler(texte: &str) -> Result<i32, std::num::ParseIntError> {
    let n: i32 = texte.parse()?;
    Ok(n * 2)
}

fn main() {
    println!("{:?}", doubler("21"));
    println!("{}", doubler("abc").is_err());
}''',
    correctAnswer: "Ok(42)\ntrue",
    explanation: "Avec « 21 », parse réussit et la fonction renvoie Ok(42) ; avec « abc », ? renvoie immédiatement l'Err.",
    detailedCorrection:
        "Pour \"21\", parse renvoie Ok(21) : ? en extrait 21, et la fonction renvoie Ok(42). Pour \"abc\", parse renvoie Err(...) : ? interrompt la fonction et renvoie cette erreur à l'appelant, sans exécuter la ligne Ok(n * 2). is_err() vaut donc true. ? remplace un match complet qui renverrait l'Err à la main.",
  ),
  remettreEnOrdre(
    id: 'ex-l-8-2-2-c',
    levelId: 'niveau-8',
    lessonId: 'l-8-2-2',
    title: "Une fonction qui propage avec ?",
    prompt: "Remettez ces lignes dans l'ordre pour obtenir une fonction qui convertit un âge saisi en années, puis renvoie l'âge en mois.",
    lines: const [
      'fn age_en_mois(texte: &str) -> Result<u32, std::num::ParseIntError> {',
      '    let annees: u32 = texte.trim().parse()?;',
      '    let mois = annees * 12;',
      '    Ok(mois)',
      '}',
    ],
    explanation: "La signature annonce un Result ; ? propage l'éventuelle erreur de parse ; le succès est enveloppé dans Ok.",
    detailedCorrection:
        "La fonction doit renvoyer un Result dont le type d'erreur est compatible avec celui de parse (ParseIntError), sinon ? ne compilerait pas. trim() retire les espaces autour de la saisie, puis parse()? convertit ou sort immédiatement de la fonction en cas d'erreur. Le calcul n'est fait que si la conversion a réussi, et le résultat final est renvoyé dans Ok(mois).",
  ),

  // l-8-3-1 — Display et Error pour un type d'erreur
  Exercise(
    id: 'ex-l-8-3-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-8',
    lessonId: 'l-8-3-1',
    title: "Écrire le message d'une erreur",
    prompt: "Complétez le corps de fmt pour qu'une ErreurAge(200) s'affiche « âge invalide : 200 » avec {}.",
    codeSnippet: r'''use std::fmt;

#[derive(Debug)]
struct ErreurAge(u32);

impl fmt::Display for ErreurAge {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        ___
    }
}''',
    correctAnswer: "write!(f, \"âge invalide : {}\", self.0)",
    explanation: "write! écrit dans le Formatter avec la même syntaxe que format!, et renvoie le fmt::Result attendu.",
    detailedCorrection:
        "La méthode fmt de Display reçoit un Formatter dans lequel on écrit le texte avec write!(f, ...). self.0 désigne la valeur contenue dans la tuple struct. write! renvoie un fmt::Result : en l'écrivant sans point-virgule, il devient la valeur de retour de fmt. Ensuite, println!(\"{}\", erreur) ou erreur.to_string() produiront « âge invalide : 200 ».",
  ),
  Exercise(
    id: 'ex-l-8-3-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-8',
    lessonId: 'l-8-3-1',
    title: "Les prérequis de std::error::Error",
    prompt: "Pour écrire impl std::error::Error for MonErreur {}, quels traits MonErreur doit-elle déjà implémenter ?",
    choices: const ['Debug et Display', 'Clone et Copy', 'Default seulement', 'PartialEq et Eq'],
    correctAnswer: 'Debug et Display',
    explanation: "Le trait Error exige Debug (pour le développeur) et Display (pour le message lisible).",
    detailedCorrection:
        "std::error::Error est défini avec Debug + Display comme supertraits : une erreur doit pouvoir être affichée de façon technique ({:?}) et lisible ({}). On dérive Debug avec #[derive(Debug)], on implémente Display à la main, puis impl std::error::Error for MonErreur {} peut rester vide, car ses méthodes ont des implémentations par défaut. Clone, Copy, Default et PartialEq ne sont pas requis.",
  ),

  // l-8-3-2 — From et Box<dyn Error>
  Exercise(
    id: 'ex-l-8-3-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-8',
    lessonId: 'l-8-3-2',
    title: "Box<dyn Error> en pratique",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use std::error::Error;

fn somme(a: &str, b: &str) -> Result<i32, Box<dyn Error>> {
    let x: i32 = a.parse()?;
    let y: i32 = b.parse()?;
    Ok(x + y)
}

fn main() {
    match somme("10", "trois") {
        Ok(total) => println!("total = {}", total),
        Err(e) => println!("erreur : {}", e),
    }
}''',
    correctAnswer: "erreur : invalid digit found in string",
    explanation: "« trois » n'est pas un nombre : ? convertit la ParseIntError en Box<dyn Error> et la renvoie ; Display affiche son message.",
    detailedCorrection:
        "\"10\" se convertit sans problème, mais \"trois\" fait échouer le second parse. Le ? convertit automatiquement la ParseIntError en Box<dyn Error> (grâce à un From fourni par la bibliothèque standard) et sort de la fonction. Dans main, le bras Err affiche l'erreur avec {}, c'est-à-dire son Display : « invalid digit found in string ».",
  ),
  Exercise(
    id: 'ex-l-8-3-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-8',
    lessonId: 'l-8-3-2',
    title: "Faire un match sur un Box<dyn Error>",
    prompt: "Vrai ou faux ? Avec un Result<T, Box<dyn Error>>, l'appelant peut faire directement un match sur le type précis de l'erreur d'origine, comme avec un enum d'erreurs.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Le type d'origine est masqué derrière le trait object : il faut un downcast explicite pour le retrouver.",
    detailedCorrection:
        "C'est faux. Box<dyn Error> efface le type concret : on sait seulement qu'il s'agit d'« une erreur », qu'on peut afficher. Pour savoir si c'était une ParseIntError, il faut tenter un downcast (e.downcast_ref::<ParseIntError>()), ce qui est lourd. C'est le compromis : Box<dyn Error> est rapide à écrire (pratique dans main ou un prototype), un enum d'erreurs avec impl From est plus précis pour une bibliothèque.",
  ),

  // l-8-3-3 — Quand paniquer, quand retourner un Result ?
  Exercise(
    id: 'ex-l-8-3-3-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-8',
    lessonId: 'l-8-3-3',
    title: "Une saisie invalide",
    prompt: "Dans une application interactive, l'utilisateur saisit un âge négatif. Quelle est la réaction la plus appropriée ?",
    choices: const [
      "Renvoyer un Err, puis afficher un message et redemander la saisie",
      "Appeler panic! : la saisie est invalide",
      "Appeler unwrap() sur le résultat de la conversion",
      "Remplacer silencieusement la valeur par 0",
    ],
    correctAnswer: "Renvoyer un Err, puis afficher un message et redemander la saisie",
    explanation: "Une saisie incorrecte est une erreur attendue, venant de l'extérieur : elle se traite avec Result, pas avec panic!.",
    detailedCorrection:
        "Les erreurs qui viennent du monde extérieur (saisie, fichier, réseau) sont prévisibles : le programme doit y réagir proprement, d'où un Result et un message clair. panic! et unwrap() feraient planter l'application pour une simple faute de frappe. Remplacer la valeur sans prévenir masquerait le problème et produirait des données fausses. panic! reste réservé aux bugs internes, aux situations qui ne devraient jamais arriver.",
  ),
  Exercise(
    id: 'ex-l-8-3-3-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-8',
    lessonId: 'l-8-3-3',
    title: "panic! et invariants",
    prompt: "Vrai ou faux ? panic! est adapté pour signaler un invariant interne violé, c'est-à-dire une situation qui ne peut se produire que si le code lui-même contient un bug.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Si un état « impossible » survient, continuer serait dangereux : mieux vaut s'arrêter net et signaler le bug.",
    detailedCorrection:
        "C'est vrai. Un invariant interne est une condition que le code garantit lui-même (par exemple, un index calculé qui doit toujours être valide). S'il est violé, c'est un bug : aucun appelant ne pourrait raisonnablement réagir à un Err, et poursuivre risquerait de corrompre des données. panic! (ou unreachable!, assert!) rend ce bug visible immédiatement. Utiliser Result pour ces cas alourdirait inutilement tout le code appelant.",
  ),

  // l-8-3-4 — ok_or et ok_or_else
  Exercise(
    id: 'ex-l-8-3-4-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-8',
    lessonId: 'l-8-3-4',
    title: "Transformer une absence en erreur",
    prompt: "Complétez la ligne pour renvoyer l'erreur « aucun nombre pair » si find ne trouve rien, en utilisant ?.",
    codeSnippet: r'''fn premier_pair(v: &[i32]) -> Result<i32, String> {
    let n = v.iter().find(|&&x| x % 2 == 0)___;
    Ok(*n)
}''',
    correctAnswer: ".ok_or_else(|| String::from(\"aucun nombre pair\"))? (ou .ok_or(String::from(\"aucun nombre pair\"))?)",
    explanation: "find renvoie un Option ; ok_or_else le transforme en Result, que ? peut propager.",
    detailedCorrection:
        "La fonction renvoie un Result, mais find renvoie un Option<&i32> : on ne peut pas utiliser ? directement dessus pour obtenir une erreur de type String. ok_or_else(|| ...) transforme Some(n) en Ok(n) et None en Err(message), puis ? extrait n ou renvoie l'erreur. ok_or(...) fonctionne aussi, mais construit la String même quand un nombre pair est trouvé ; ok_or_else ne la construit qu'en cas d'absence.",
  ),
  Exercise(
    id: 'ex-l-8-3-4-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-8',
    lessonId: 'l-8-3-4',
    title: "Convertir dans les deux sens",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let a: Result<i32, String> = Ok(3);
    let b: Result<i32, String> = Err(String::from("échec"));
    let c: Option<i32> = None;
    println!("{:?}", a.ok());
    println!("{:?}", b.ok());
    println!("{:?}", c.ok_or("absent"));
}''',
    correctAnswer: "Some(3)\nNone\nErr(\"absent\")",
    explanation: ".ok() transforme Ok(v) en Some(v) et Err en None ; ok_or transforme None en Err.",
    detailedCorrection:
        ".ok() convertit un Result en Option : Ok(3) devient Some(3), et Err(\"échec\") devient None, le message d'erreur étant définitivement perdu. Dans l'autre sens, ok_or(\"absent\") convertit un Option en Result : None devient Err(\"absent\"). Avec {:?}, la chaîne d'erreur s'affiche entre guillemets : Err(\"absent\").",
  ),
];
