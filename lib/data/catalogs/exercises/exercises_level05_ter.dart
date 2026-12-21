import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 5 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel05Ter = <Exercise>[
  // l-5-4-1 — Donner et rendre la propriété avec les fonctions
  Exercise(
    id: 'ex-l-5-4-1',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-5',
    lessonId: 'l-5-4-1',
    title: 'Afficher deux fois',
    prompt: "Le compilateur affiche error[E0382]: use of moved value: `s`, en soulignant le premier appel avec « value moved here » et le second avec « value used here after move ». Pourquoi, et comment corriger ?",
    codeSnippet: r'''fn afficher(texte: String) {
    println!("{texte}");
}

fn main() {
    let s = String::from("Rust");
    afficher(s);
    afficher(s);
}''',
    correctAnswer: "Le premier appel déplace s dans le paramètre texte, qui est libéré à la fin de la fonction : s n'est plus utilisable au second appel. Il faut que afficher emprunte le texte : fn afficher(texte: &str), appelée avec afficher(&s).",
    explanation: "Passer une String par valeur la déplace dans la fonction ; une fonction qui ne fait que lire doit l'emprunter.",
    detailedCorrection:
        "Le paramètre texte: String devient propriétaire de la valeur au premier appel. À la fin de afficher, texte sort de portée et la String est libérée : s ne désigne plus rien de valide, d'où l'erreur au second appel. On pourrait écrire afficher(s.clone()) au premier appel, mais cela copie le texte pour rien. La bonne correction est de faire emprunter le texte : fn afficher(texte: &str), puis afficher(&s) deux fois. s reste la propriétaire du début à la fin.",
  ),
  Exercise(
    id: 'ex-l-5-4-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-5',
    lessonId: 'l-5-4-1',
    title: 'Prendre, modifier, rendre',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''fn ajoute(mut s: String) -> String {
    s.push_str(" monde");
    s
}

fn main() {
    let s1 = String::from("bonjour");
    let s2 = ajoute(s1);
    let s3 = ajoute(s2.clone());
    println!("{s2} / {s3}");
}''',
    correctAnswer: "bonjour monde / bonjour monde monde",
    explanation: "s2 reçoit « bonjour monde » ; la copie de s2 est modifiée une seconde fois pour donner s3, sans toucher à s2.",
    detailedCorrection:
        "s1 est déplacée dans ajoute, qui y ajoute « monde » et la rend : s2 vaut « bonjour monde ». Au second appel, c'est une copie de s2 qui est donnée à la fonction : la copie devient « bonjour monde monde » et revient dans s3, tandis que s2, jamais déplacée, est intacte. Afficher s1 à la fin ne compilerait pas : elle a été déplacée au premier appel.",
  ),
  Exercise(
    id: 'ex-l-5-4-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-5',
    lessonId: 'l-5-4-1',
    title: 'Un entier passé à une fonction',
    prompt: "Après let n = 5; puis l'appel doubler(n), où doubler prend un paramètre x: i32, peut-on encore utiliser n ?",
    choices: const [
      'Oui, car i32 est Copy : la fonction a reçu une copie',
      'Non, n a été déplacée dans la fonction',
      'Oui, mais seulement si doubler renvoie n',
      'Non, sauf si on écrit doubler(n.clone())',
    ],
    correctAnswer: 'Oui, car i32 est Copy : la fonction a reçu une copie',
    explanation: "Les entiers sont Copy : les passer à une fonction les copie, l'original reste utilisable.",
    detailedCorrection:
        "Les types simples stockés entièrement sur la pile, comme i32, f64, bool ou char, implémentent Copy : les copier ne coûte presque rien, et Rust les copie au lieu de les déplacer. La fonction travaille sur sa propre copie x, et n reste valable après l'appel. Le déplacement ne concerne que les types non Copy, comme String ou Vec ; clone() ou une valeur renvoyée ne sont donc pas nécessaires ici.",
  ),

  // l-5-4-2 — &str, &mut String ou String : choisir ses paramètres
  Exercise(
    id: 'ex-l-5-4-2',
    type: ExerciseType.choisirType,
    levelId: 'niveau-5',
    lessonId: 'l-5-4-2',
    title: 'Le paramètre d\'une fonction d\'affichage',
    prompt: "La fonction saluer(nom) affiche « Bonjour » suivi du nom, sans le modifier ni le garder. On veut pouvoir l'appeler avec un littéral comme avec une String. Quel type choisir pour nom ?",
    choices: const ['String', '&str', '&mut String', '&String'],
    correctAnswer: '&str',
    explanation: "La fonction ne fait que lire : &str est l'emprunt en lecture qui accepte littéraux, tranches et String.",
    detailedCorrection:
        "Avec nom: &str, on peut écrire saluer(\"Alice\") comme saluer(&prenom), où prenom est une String, grâce à la conversion automatique de &String en &str. String obligerait l'appelant à donner sa valeur, ou à la convertir pour un littéral. &mut String demanderait une variable mutable pour rien, et refuserait les littéraux. &String fonctionnerait avec une String, mais pas avec un littéral.",
  ),
  Exercise(
    id: 'ex-l-5-4-2-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-5',
    lessonId: 'l-5-4-2',
    title: 'Un littéral refusé',
    prompt: "Ce programme ne compile pas : le compilateur signale « expected String, found &str ». Quelle est la meilleure correction ?",
    codeSnippet: r'''fn saluer(nom: String) {
    println!("Bonjour {nom}");
}

fn main() {
    saluer("Alice");
}''',
    correctAnswer: "La fonction attend une String, mais \"Alice\" est un &str. Puisqu'elle ne fait que lire le nom, il faut changer le paramètre en nom: &str.",
    explanation: "Un littéral est un &str ; une fonction qui se contente de lire devrait d'ailleurs prendre un &str.",
    detailedCorrection:
        "Les littéraux sont de type &str : ils sont stockés dans le programme lui-même. Une String n'est pas créée automatiquement à partir d'un &str. On pourrait écrire saluer(\"Alice\".to_string()), et le compilateur le suggère d'ailleurs, mais cela crée une String à chaque appel, uniquement pour l'afficher puis la libérer. Changer le paramètre en nom: &str corrige la cause : la fonction accepte alors les littéraux, et aussi les String avec saluer(&prenom).",
  ),
  Exercise(
    id: 'ex-l-5-4-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-5',
    lessonId: 'l-5-4-2',
    title: 'Trois façons de passer du texte',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''fn longueur(s: &str) -> usize {
    s.len()
}

fn main() {
    let a = String::from("rouille");
    let b = &a[2..5];
    println!("{} {} {}", longueur(&a), longueur(b), longueur("ok"));
}''',
    correctAnswer: "7 3 2",
    explanation: "« rouille » fait 7 octets, la tranche [2..5] contient « uil » (3 octets), et « ok » en fait 2.",
    detailedCorrection:
        "La même fonction accepte trois sortes de texte : &a, un &String converti automatiquement en &str ; b, une tranche qui va de l'octet 2 inclus à l'octet 5 exclu, soit « uil » ; et un littéral. len() renvoie la longueur en octets : 7, 3 et 2. Comme tous ces caractères sont simples (ASCII), le nombre d'octets est ici égal au nombre de lettres.",
  ),
];
