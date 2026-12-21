import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 2 (2 par leçon).
final exercisesLevel02Bis = <Exercise>[
  // l-2-1-1 — let et l'immutabilité par défaut
  Exercise(
    id: 'ex-l-2-1-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-2',
    lessonId: 'l-2-1-1',
    title: "mut ne change pas le type",
    prompt: "La variable est bien déclarée avec mut, et pourtant ce code ne compile pas. Pourquoi ?",
    codeSnippet: r'''fn main() {
    let mut total = 10;
    total = "dix";
    println!("{}", total);
}''',
    correctAnswer: "total est un entier (i32) : mut autorise à changer sa valeur, pas son type. On ne peut pas lui affecter la chaîne \"dix\".",
    explanation: "mut rend la valeur modifiable, mais le type d'une variable est fixé une fois pour toutes.",
    detailedCorrection:
        "À la déclaration, le compilateur déduit que total est un i32 (à partir de 10). mut permet ensuite de lui donner une autre valeur entière, par exemple total = 20;, mais pas une valeur d'un autre type : \"dix\" est un &str, d'où l'erreur E0308 (mismatched types). Si l'on veut vraiment une variable du même nom contenant du texte, il faut du shadowing : let total = \"dix\"; crée une nouvelle variable, qui peut avoir un autre type.",
  ),
  Exercise(
    id: 'ex-l-2-1-1-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-2',
    lessonId: 'l-2-1-1',
    title: "Rendre un compteur modifiable",
    prompt: "Complétez le trou pour que ce programme compile et affiche 1.",
    codeSnippet: r'''fn main() {
    let ___ compteur = 0;
    compteur += 1;
    println!("{}", compteur);
}''',
    correctAnswer: "let mut compteur = 0;",
    explanation: "Sans mut, compteur serait immuable et compteur += 1 serait refusé.",
    detailedCorrection:
        "Les variables Rust sont immuables par défaut. Comme la ligne suivante modifie compteur (compteur += 1), il faut le déclarer explicitement modifiable avec let mut compteur = 0;. Sans mut, le compilateur affiche l'erreur E0384 (cannot assign twice to immutable variable) et propose lui-même d'ajouter mut.",
  ),

  // l-2-1-2 — Constantes et shadowing
  Exercise(
    id: 'ex-l-2-1-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-2',
    lessonId: 'l-2-1-2',
    title: "Shadowing avec changement de type",
    prompt: "Indice : parse().unwrap() convertit le texte \"42\" en nombre. Que va afficher ce programme ?",
    codeSnippet: r'''fn main() {
    let saisie = "42";
    let saisie: i32 = saisie.parse().unwrap();
    let saisie = saisie + 8;
    println!("{}", saisie);
}''',
    correctAnswer: "50",
    explanation: "Chaque let crée une nouvelle variable saisie : d'abord du texte, puis l'entier 42, puis 42 + 8 = 50.",
    detailedCorrection:
        "Le shadowing permet de réutiliser le nom saisie à chaque étape de transformation. La première saisie est un &str (\"42\"), la deuxième un i32 obtenu par conversion (42), la troisième vaut 42 + 8 = 50. Ce changement de type est impossible avec mut, mais parfaitement valide avec le shadowing, car chaque let déclare une nouvelle variable. Le programme affiche donc 50.",
  ),
  Exercise(
    id: 'ex-l-2-1-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-2',
    lessonId: 'l-2-1-2',
    title: "Une constante incomplète",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''const VITESSE_MAX = 130;

fn main() {
    println!("Limite : {} km/h", VITESSE_MAX);
}''',
    correctAnswer: "Une constante exige un type explicite : const VITESSE_MAX: u32 = 130;",
    explanation: "Contrairement à let, const n'infère jamais le type : il doit être écrit.",
    detailedCorrection:
        "Pour une variable, let vitesse = 130; suffit : le compilateur déduit le type. Pour une constante, l'annotation de type est obligatoire, et le compilateur signale « missing type for `const` item ». La correction est const VITESSE_MAX: u32 = 130; (u32 convient pour une vitesse positive). Par convention, le nom d'une constante s'écrit en MAJUSCULES_AVEC_TIRETS_BAS, ce qui est déjà le cas ici.",
  ),

  // l-2-2-1 — Types scalaires et conversions
  Exercise(
    id: 'ex-l-2-2-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-2',
    lessonId: 'l-2-2-1',
    title: "Additionner deux types différents",
    prompt: "Ce code ne compile pas. Pourquoi, et comment le corriger ?",
    codeSnippet: r'''fn main() {
    let a: i32 = 10;
    let b: u8 = 5;
    let somme = a + b;
    println!("{}", somme);
}''',
    correctAnswer: "a est un i32 et b un u8 : Rust ne convertit jamais implicitement. Il faut écrire let somme = a + b as i32;",
    explanation: "Les deux opérandes d'une addition doivent avoir le même type ; la conversion se fait explicitement avec as.",
    detailedCorrection:
        "En Rust, aucune conversion numérique n'est implicite, même sans risque de perte (un u8 tient toujours dans un i32). Le compilateur refuse donc i32 + u8 avec une erreur de types (expected `i32`, found `u8`). La correction est a + b as i32 : as est prioritaire sur +, donc seul b est converti. Cette rigueur évite les conversions silencieuses qui causent des bugs dans d'autres langages.",
  ),
  Exercise(
    id: 'ex-l-2-2-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-2',
    lessonId: 'l-2-2-1',
    title: "Un char valide",
    prompt: "Lequel de ces littéraux est un char valide en Rust ?",
    choices: const ["'é'", "\"é\"", "'ab'", "é"],
    correctAnswer: "'é'",
    explanation: "Un char s'écrit entre guillemets simples et contient exactement un caractère Unicode, accents compris.",
    detailedCorrection:
        "'é' est un char valide : les guillemets simples délimitent un seul caractère Unicode, et un char Rust occupe 4 octets, ce qui permet de représenter n'importe quel caractère, y compris accentué ou un emoji. \"é\" (guillemets doubles) est une chaîne &str, pas un char. 'ab' contient deux caractères : c'est une erreur de compilation. Enfin, é sans guillemets serait lu comme un nom de variable.",
  ),

  // l-2-2-2 — Tuples et tableaux
  Exercise(
    id: 'ex-l-2-2-2-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-2',
    lessonId: 'l-2-2-2',
    title: "Accéder à un tuple et à un tableau",
    prompt: "Complétez les deux trous pour afficher le deuxième élément du tuple (sans déstructuration) et la dernière couleur du tableau.",
    codeSnippet: r'''fn main() {
    let point = (3, -2);
    let couleurs = ["rouge", "vert", "bleu"];
    println!("y = {}", ___);
    println!("Dernière couleur : {}", ___);
}''',
    correctAnswer: "point.1 et couleurs[2]",
    explanation: "Un tuple s'indexe avec .0, .1… ; un tableau avec [index], en commençant à 0.",
    detailedCorrection:
        "Le deuxième élément d'un tuple est point.1, car la numérotation commence à 0 (point.0 vaut 3). Pour un tableau, on utilise des crochets : le tableau a 3 éléments, d'indices 0, 1 et 2, donc la dernière couleur est couleurs[2] (\"bleu\"). Écrire couleurs[3] serait refusé ici : l'indice étant une constante, le compilateur détecte le dépassement. Avec un indice calculé pendant l'exécution, ce serait une panique (index out of bounds).",
  ),
  Exercise(
    id: 'ex-l-2-2-2-c',
    type: ExerciseType.choisirType,
    levelId: 'niveau-2',
    lessonId: 'l-2-2-2',
    title: "Regrouper un nom et un âge",
    prompt: "Vous voulez regrouper dans une seule valeur le nom d'une personne (texte) et son âge (nombre), sans définir de struct. Quel type choisissez-vous ?",
    choices: const ['(&str, u32)', '[&str; 2]', '[u32; 2]', 'char'],
    correctAnswer: '(&str, u32)',
    explanation: "Seul un tuple peut regrouper des valeurs de types différents.",
    detailedCorrection:
        "Un tuple (&str, u32) associe un texte et un nombre, par exemple (\"Ada\", 36). Un tableau exige que tous ses éléments aient le même type : [&str; 2] ne peut contenir que du texte, [u32; 2] que des nombres. char ne représente qu'un seul caractère. Dès que les données deviennent plus riches, une struct avec des champs nommés sera plus lisible, mais pour regrouper rapidement deux valeurs, le tuple est l'outil adapté.",
  ),

  // l-2-3-1 — Opérateurs arithmétiques, de comparaison et logiques
  Exercise(
    id: 'ex-l-2-3-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-2',
    lessonId: 'l-2-3-1',
    title: "Division, reste et priorité",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let a = 7 / 2;
    let b = 7.0 / 2.0;
    let c = 7 % 3;
    let d = 2 + 3 * 4;
    println!("{} {} {} {}", a, b, c, d);
}''',
    correctAnswer: "3 3.5 1 14",
    explanation: "7 / 2 entre entiers tronque à 3 ; entre flottants on obtient 3.5 ; 7 % 3 vaut 1 ; * passe avant +.",
    detailedCorrection:
        "a = 7 / 2 est une division entière (deux i32) : le résultat est tronqué à 3. b = 7.0 / 2.0 divise deux f64 : le résultat exact est 3.5. c = 7 % 3 est le reste de la division entière de 7 par 3, soit 1. d = 2 + 3 * 4 : la multiplication est prioritaire, donc 2 + 12 = 14. Le programme affiche « 3 3.5 1 14 ».",
  ),
  Exercise(
    id: 'ex-l-2-3-1-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-2',
    lessonId: 'l-2-3-1',
    title: "Un réflexe venu d'autres langages",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''fn main() {
    let mut x = 5;
    x++;
    println!("{}", x);
}''',
    correctAnswer: "Rust n'a pas d'opérateur ++ : il faut écrire x += 1;",
    explanation: "Les opérateurs ++ et -- n'existent pas en Rust ; on utilise += 1 et -= 1.",
    detailedCorrection:
        "x++ vient du C, de Java ou de JavaScript, mais Rust ne le propose pas, volontairement : la différence entre x++ et ++x est une source classique de confusion. Le compilateur refuse la ligne (et suggère lui-même x += 1). La correction est x += 1;, qui exige toujours que x soit déclaré mut, ce qui est le cas ici.",
  ),

  // l-2-3-2 — Entiers et flottants : limites, précision et dépassement
  Exercise(
    id: 'ex-l-2-3-2-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-2',
    lessonId: 'l-2-3-2',
    title: "0.1 + 0.2 == 0.3 ?",
    prompt: "Vrai ou faux ? En Rust, l'expression 0.1 + 0.2 == 0.3 (sur des f64) vaut true.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "0.1 et 0.2 ne sont pas représentables exactement en binaire : leur somme vaut 0.30000000000000004.",
    detailedCorrection:
        "C'est faux, et ce n'est pas propre à Rust : tous les langages qui utilisent les flottants IEEE 754 donnent le même résultat. 0.1 + 0.2 vaut en réalité 0.30000000000000004, donc la comparaison == échoue. Pour comparer des flottants, on vérifie que leur écart est inférieur à une tolérance : (a - b).abs() < 1e-9. Pour de l'argent, on préfère souvent compter en centimes avec des entiers.",
  ),
  Exercise(
    id: 'ex-l-2-3-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-2',
    lessonId: 'l-2-3-2',
    title: "Bloquer au maximum",
    prompt: "Vous additionnez des points dans un u8 et voulez que le total reste bloqué à 255 au lieu de déborder. Quelle méthode utilisez-vous ?",
    choices: const ['saturating_add', 'wrapping_add', 'checked_add', 'L\'opérateur + suffit'],
    correctAnswer: 'saturating_add',
    explanation: "saturating_add s'arrête à la borne du type : 250u8.saturating_add(10) vaut 255.",
    detailedCorrection:
        "saturating_add « sature » : en cas de dépassement, le résultat est la valeur maximale du type (255 pour un u8). wrapping_add reboucle (250 + 10 donnerait 4). checked_add renvoie None en cas de dépassement, ce qui oblige à traiter le cas, mais ne bloque pas à 255. L'opérateur + provoque une panique en mode debug et reboucle silencieusement en release : à éviter quand un dépassement est possible.",
  ),

  // l-2-3-3 — Booléens et caractères
  Exercise(
    id: 'ex-l-2-3-3-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-2',
    lessonId: 'l-2-3-3',
    title: "Méthodes de char",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let c = 'A';
    println!("{}", c as u32);
    println!("{}", '7'.is_numeric());
    println!("{}", ' '.is_whitespace() && !c.is_alphabetic());
}''',
    correctAnswer: "65\ntrue\nfalse",
    explanation: "'A' a pour code Unicode 65 ; '7' est numérique ; 'A' est alphabétique, donc !c.is_alphabetic() est faux.",
    detailedCorrection:
        "c as u32 donne le code Unicode du caractère 'A', soit 65. '7'.is_numeric() vaut true. Pour la dernière ligne, ' '.is_whitespace() vaut true, mais c.is_alphabetic() vaut aussi true, donc !c.is_alphabetic() vaut false, et true && false donne false. Le programme affiche donc 65, puis true, puis false.",
  ),
  Exercise(
    id: 'ex-l-2-3-3-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-2',
    lessonId: 'l-2-3-3',
    title: "char::from_u32 ne renvoie pas un char",
    prompt: "Le compilateur refuse ce code avec error[E0308]: mismatched types. Que signifie l'erreur et comment la corriger ?",
    codeSnippet: r'''fn main() {
    let lettre: char = char::from_u32(66);
    println!("{}", lettre);
}''',
    correctAnswer: "char::from_u32 renvoie un Option<char>, pas un char (expected `char`, found `Option<char>`). Il faut extraire la valeur, par exemple char::from_u32(66).unwrap().",
    explanation: "Tous les nombres ne correspondent pas à un caractère valide : la fonction renvoie donc une Option.",
    detailedCorrection:
        "Certains u32 ne sont pas des codes Unicode valides (par exemple 0xD800). Pour rester sûre, char::from_u32 renvoie Some(caractère) si le code est valide, et None sinon. Le compilateur refuse d'affecter cette Option<char> à une variable de type char. Ici, 66 est valide ('B'), donc char::from_u32(66).unwrap() fonctionne ; dans un vrai programme, on traiterait le cas None avec un match ou un if let pour ne pas risquer de panique.",
  ),
];
