import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 5 (2 par leçon).
final exercisesLevel05Bis = <Exercise>[
  // l-5-1-1 — Qui possède la valeur ? (ownership)
  Exercise(
    id: 'ex-l-5-1-1-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-5',
    lessonId: 'l-5-1-1',
    title: "Libération automatique",
    prompt: "Vrai ou faux ? Une String est libérée automatiquement dès que la variable qui la possède sort de son scope, sans aucun appel explicite à free ni passage d'un garbage collector.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "À la fin du scope, Rust appelle automatiquement drop sur le propriétaire, ce qui libère la mémoire.",
    detailedCorrection:
        "C'est vrai, et c'est le cœur de l'ownership. Chaque valeur a un unique propriétaire ; quand ce propriétaire sort de son scope (l'accolade fermante du bloc), Rust insère automatiquement un appel à drop, qui libère la mémoire du tas. Pas de free manuel comme en C (donc pas d'oubli ni de double libération), et pas de garbage collector qui tourne pendant l'exécution.",
  ),
  Exercise(
    id: 'ex-l-5-1-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-5',
    lessonId: 'l-5-1-1',
    title: "Où vivent les caractères d'une String ?",
    prompt: "Où sont stockés les caractères d'une String créée avec String::from(\"bonjour\") ?",
    choices: const [
      "Sur la pile (stack)",
      "Sur le tas (heap)",
      "Dans un registre du processeur",
      "Uniquement dans le fichier exécutable",
    ],
    correctAnswer: "Sur le tas (heap)",
    explanation: "Une String peut grandir : ses caractères sont sur le tas, tandis que la pile ne garde qu'un pointeur, une longueur et une capacité.",
    detailedCorrection:
        "La taille d'une String n'est pas connue à la compilation (on peut lui ajouter du texte), donc son contenu est alloué sur le tas. Sur la pile, la variable ne contient que trois valeurs de taille fixe : un pointeur vers les données du tas, la longueur et la capacité. C'est justement cette mémoire du tas que l'ownership gère : un seul propriétaire, libération à la fin de son scope. Le littéral \"bonjour\" est bien dans l'exécutable, mais String::from en copie les caractères sur le tas.",
  ),

  // l-5-1-2 — Move, Clone et Copy
  Exercise(
    id: 'ex-l-5-1-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-5',
    lessonId: 'l-5-1-2',
    title: "Copie et clone",
    prompt: "Ce programme compile-t-il ? Si oui, qu'affiche-t-il ?",
    codeSnippet: r'''fn main() {
    let x = 5;
    let y = x;
    let s1 = String::from("hello");
    let s2 = s1.clone();
    println!("{} {} {} {}", x, y, s1, s2);
}''',
    correctAnswer: "Il compile et affiche : 5 5 hello hello",
    explanation: "i32 est Copy : x reste valide. s1 est cloné, pas déplacé : s1 et s2 restent valides.",
    detailedCorrection:
        "let y = x; copie l'entier, car i32 implémente Copy : x et y sont tous deux utilisables. Pour la String, s1.clone() crée une copie profonde des données du tas : s2 possède sa propre chaîne, et s1 garde la sienne. Aucune variable n'a été déplacée, donc les quatre sont utilisables et le programme affiche « 5 5 hello hello ». Sans .clone(), let s2 = s1; aurait déplacé s1, et le println! ne compilerait plus.",
  ),
  Exercise(
    id: 'ex-l-5-1-2-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-5',
    lessonId: 'l-5-1-2',
    title: "Utiliser une valeur déplacée",
    prompt: "Le compilateur affiche error[E0382]: borrow of moved value: `nom`. Que s'est-il passé, et comment corriger ?",
    codeSnippet: r'''fn main() {
    let nom = String::from("Ferris");
    let autre = nom;
    println!("{}", nom);
}''',
    correctAnswer: "let autre = nom; a déplacé la String dans autre : nom n'est plus valide. Il faut utiliser autre, ou écrire let autre = nom.clone(); si l'on a besoin des deux.",
    explanation: "Une String n'est pas Copy : l'affectation transfère la propriété, et l'ancienne variable devient inutilisable.",
    detailedCorrection:
        "Après let autre = nom;, c'est autre qui possède la chaîne ; nom est considéré comme déplacé (moved). Le println! essaie ensuite d'emprunter nom pour l'afficher, ce que le compilateur refuse (E0382). Trois corrections possibles selon l'intention : afficher autre à la place ; cloner (let autre = nom.clone();) si deux chaînes indépendantes sont nécessaires ; ou emprunter (let autre = &nom;) si autre doit seulement lire la chaîne.",
  ),

  // l-5-2-1 — Emprunter sans posséder : les références
  Exercise(
    id: 'ex-l-5-2-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-5',
    lessonId: 'l-5-2-1',
    title: "Le bon type de paramètre",
    prompt: "Complétez le type du paramètre s pour que la fonction lise la chaîne sans en prendre la propriété, et que texte reste utilisable ensuite.",
    codeSnippet: r'''fn longueur(s: ___) -> usize {
    s.len()
}

fn main() {
    let texte = String::from("ownership");
    let n = longueur(&texte);
    println!("{} fait {} octets", texte, n);
}''',
    correctAnswer: "&str (ou &String) : fn longueur(s: &str) -> usize",
    explanation: "Une référence permet d'emprunter la chaîne : la propriété reste à texte.",
    detailedCorrection:
        "L'appel longueur(&texte) passe une référence : le paramètre doit donc être une référence. &String fonctionne, mais &str est préférable : il accepte aussi bien un &String (converti automatiquement) qu'un littéral comme \"abc\". Comme seule une référence est passée, texte garde la propriété de sa chaîne et reste utilisable dans le println!. Le programme affiche « ownership fait 9 octets ».",
  ),
  Exercise(
    id: 'ex-l-5-2-1-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-5',
    lessonId: 'l-5-2-1',
    title: "Modifier à travers une référence",
    prompt: "Ce code ne compile pas. Trouvez l'erreur et corrigez-la.",
    codeSnippet: r'''fn ajouter_point(s: &String) {
    s.push_str(".");
}

fn main() {
    let mut phrase = String::from("Bonjour");
    ajouter_point(&phrase);
    println!("{}", phrase);
}''',
    correctAnswer: "&String est une référence immuable : pour modifier la chaîne, il faut fn ajouter_point(s: &mut String) et l'appel ajouter_point(&mut phrase);",
    explanation: "On ne peut pas modifier une valeur à travers une référence &T ; il faut une référence mutable &mut T.",
    detailedCorrection:
        "push_str modifie la chaîne, mais s est un &String, une référence en lecture seule : le compilateur refuse (E0596, cannot borrow `*s` as mutable). La correction se fait aux deux endroits : la signature devient fn ajouter_point(s: &mut String), et l'appel devient ajouter_point(&mut phrase). phrase est déjà déclarée mut, ce qui est indispensable pour en créer une référence mutable. Le programme affiche alors « Bonjour. ».",
  ),

  // l-5-2-2 — Les règles du borrow checker
  Exercise(
    id: 'ex-l-5-2-2-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-5',
    lessonId: 'l-5-2-2',
    title: "Une référence qui n'est plus utilisée",
    prompt: "Vrai ou faux ? Ce code compile, car la référence premier n'est plus utilisée au moment du push.",
    codeSnippet: r'''fn main() {
    let mut v = vec![1, 2, 3];
    let premier = &v[0];
    println!("{}", premier);
    v.push(4);
    println!("{:?}", v);
}''',
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Un emprunt dure jusqu'à sa dernière utilisation : après le premier println!, premier n'est plus actif.",
    detailedCorrection:
        "C'est vrai. Le borrow checker ne regarde pas la fin du bloc, mais la dernière utilisation de chaque référence. premier (emprunt immuable de v) est utilisé pour la dernière fois dans le premier println! ; ensuite, v.push(4) peut emprunter v de façon mutable sans conflit. Si l'on déplaçait le println!(\"{}\", premier) après le push, le code ne compilerait plus (E0502) : push pourrait réallouer le vecteur et laisser premier pointer vers une mémoire libérée.",
  ),
  Exercise(
    id: 'ex-l-5-2-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-5',
    lessonId: 'l-5-2-2',
    title: "Deux emprunts mutables",
    prompt: "Ce code ne compile pas. Quelle règle du borrow checker est violée ?",
    codeSnippet: r'''fn main() {
    let mut compte = 100;
    let a = &mut compte;
    let b = &mut compte;
    *a += 10;
    *b += 20;
    println!("{}", compte);
}''',
    correctAnswer: "Il ne peut exister qu'une seule référence mutable à la fois : a est encore utilisée quand b est créée (E0499). Il faut utiliser a jusqu'au bout avant de créer b.",
    explanation: "Deux &mut actives sur la même donnée sont interdites, même dans un programme sans threads.",
    detailedCorrection:
        "a et b sont deux références mutables vers compte, et a est encore utilisée (*a += 10) après la création de b : les deux emprunts se chevauchent, ce que Rust refuse (E0499, cannot borrow `compte` as mutable more than once at a time). Cette règle empêche les modifications concurrentes incohérentes. Correction : terminer d'utiliser a avant de créer b (let a = &mut compte; *a += 10; let b = &mut compte; *b += 20;), ou plus simplement modifier compte directement. Le programme affiche alors 130.",
  ),

  // l-5-2-3 — Les dangling references
  Exercise(
    id: 'ex-l-5-2-3-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-5',
    lessonId: 'l-5-2-3',
    title: "Corriger une fonction qui renvoie une référence",
    prompt: "La fonction fn creer() -> &String { let s = String::from(\"salut\"); &s } ne compile pas. Quelle est la bonne correction ?",
    choices: const [
      "Renvoyer la String elle-même : fn creer() -> String { String::from(\"salut\") }",
      "Déclarer s avec mut",
      "Renvoyer &&s à la place de &s",
      "Appeler drop(s) juste avant de renvoyer &s",
    ],
    correctAnswer: "Renvoyer la String elle-même : fn creer() -> String { String::from(\"salut\") }",
    explanation: "s est libérée à la fin de la fonction : on ne peut pas renvoyer une référence vers elle, mais on peut la renvoyer elle-même.",
    detailedCorrection:
        "s est créée dans la fonction et détruite à sa fin : une référence vers s pointerait vers de la mémoire libérée (une dangling reference), ce que Rust refuse. La solution est de transférer la propriété à l'appelant en renvoyant la String par valeur : rien n'est copié, la chaîne change simplement de propriétaire. mut ne change rien à la durée de vie, &&s aggrave le problème, et drop(s) libère la chaîne encore plus tôt.",
  ),
  Exercise(
    id: 'ex-l-5-2-3-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-5',
    lessonId: 'l-5-2-3',
    title: "Une valeur qui ne vit pas assez longtemps",
    prompt: "Le compilateur affiche error[E0597]: `x` does not live long enough. Expliquez le problème.",
    codeSnippet: r'''fn main() {
    let r;
    {
        let x = 5;
        r = &x;
    }
    println!("{}", r);
}''',
    correctAnswer: "x est détruite à la fin du bloc intérieur, alors que r, qui la référence, est encore utilisée après : r serait une dangling reference.",
    explanation: "Une référence ne peut pas survivre à la valeur qu'elle désigne ; ici, x meurt avant la dernière utilisation de r.",
    detailedCorrection:
        "x n'existe que dans le bloc intérieur ; à l'accolade fermante, elle est libérée. Or r = &x continue d'être utilisée dans le println!, après la fin du bloc : elle pointerait vers une valeur disparue. Le compilateur détecte que la durée de vie de x est plus courte que celle de l'emprunt et refuse (E0597). Correction : déclarer x dans le même bloc que r (avant lui), ou utiliser r uniquement à l'intérieur du bloc.",
  ),

  // l-5-3-1 — Les string slices (&str)
  Exercise(
    id: 'ex-l-5-3-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-5',
    lessonId: 'l-5-3-1',
    title: "Découper une phrase en slices",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let s = String::from("bonjour le monde");
    let a = &s[0..7];
    let b = &s[8..10];
    let c = &s[11..];
    println!("{}|{}|{}", a, b, c);
}''',
    correctAnswer: "bonjour|le|monde",
    explanation: "[0..7] prend les octets 0 à 6 (« bonjour »), [8..10] les octets 8 et 9 (« le »), [11..] tout depuis l'octet 11 (« monde »).",
    detailedCorrection:
        "Les indices d'une slice sont des positions d'octets, borne de fin exclue. Dans \"bonjour le monde\", « bonjour » occupe les octets 0 à 6 (d'où 0..7), l'espace est à l'indice 7, « le » occupe 8 et 9 (d'où 8..10), un espace à 10, et « monde » commence à 11 ; [11..] va jusqu'à la fin. Aucune slice ne copie de texte : ce sont des vues sur la String s. Attention aux caractères accentués, qui occupent plusieurs octets : couper au milieu de l'un d'eux provoque une panique.",
  ),
  Exercise(
    id: 'ex-l-5-3-1-c',
    type: ExerciseType.choisirType,
    levelId: 'niveau-5',
    lessonId: 'l-5-3-1',
    title: "Le paramètre texte idéal",
    prompt: "Quel type de paramètre préférer pour une fonction qui lit un texte sans le modifier, et qui doit accepter aussi bien une String qu'un littéral \"...\" ?",
    choices: const ['&str', 'String', '&String', '&mut String'],
    correctAnswer: '&str',
    explanation: "&str accepte un littéral directement et un &String par conversion automatique, sans prendre la propriété.",
    detailedCorrection:
        "&str est le type le plus général pour lire du texte : un littéral comme \"abc\" est déjà un &str, et un &String se convertit automatiquement en &str. String prendrait la propriété (l'appelant perdrait sa chaîne, ou devrait la cloner). &String refuserait les littéraux. &mut String demanderait un accès en écriture, inutile ici, et interdirait les autres emprunts pendant l'appel.",
  ),

  // l-5-3-2 — Les slices de tableaux
  Exercise(
    id: 'ex-l-5-3-2-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-5',
    lessonId: 'l-5-3-2',
    title: "Une fonction pour Vec et tableaux",
    prompt: "Complétez le type du paramètre pour que moyenne accepte à la fois un Vec<i32> et un tableau [i32; N].",
    codeSnippet: r'''fn moyenne(valeurs: ___) -> f64 {
    let somme: i32 = valeurs.iter().sum();
    somme as f64 / valeurs.len() as f64
}

fn main() {
    let notes = vec![12, 15, 18];
    let tableau = [10, 20];
    println!("{}", moyenne(&notes));
    println!("{}", moyenne(&tableau));
}''',
    correctAnswer: "&[i32] : fn moyenne(valeurs: &[i32]) -> f64",
    explanation: "Une slice &[i32] accepte une référence vers un Vec<i32> comme vers un tableau d'i32.",
    detailedCorrection:
        "&notes (un &Vec<i32>) et &tableau (un &[i32; 2]) se convertissent tous deux automatiquement en slice &[i32]. Avec &Vec<i32>, l'appel avec le tableau serait refusé ; avec &[i32; 3], celui avec le Vec. La slice est donc le type le plus réutilisable. Les deux appels affichent 15 : (12 + 15 + 18) / 3 et (10 + 20) / 2.",
  ),
  Exercise(
    id: 'ex-l-5-3-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-5',
    lessonId: 'l-5-3-2',
    title: "Une portion de tableau",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let nombres = [10, 20, 30, 40, 50];
    let milieu = &nombres[1..4];
    println!("{:?}", milieu);
    println!("{}", milieu.len());
    println!("{}", milieu[0]);
}''',
    correctAnswer: "[20, 30, 40]\n3\n20",
    explanation: "[1..4] prend les indices 1, 2 et 3 ; dans la slice, l'indice 0 correspond à nombres[1].",
    detailedCorrection:
        "&nombres[1..4] est une slice qui commence à l'indice 1 et s'arrête avant l'indice 4 : elle contient 20, 30 et 40, soit 3 éléments. {:?} affiche la slice sous forme de liste. Une slice a sa propre numérotation : milieu[0] désigne son premier élément, c'est-à-dire nombres[1], qui vaut 20. Aucune donnée n'est copiée : milieu est une vue (pointeur + longueur) sur le tableau d'origine.",
  ),
];
