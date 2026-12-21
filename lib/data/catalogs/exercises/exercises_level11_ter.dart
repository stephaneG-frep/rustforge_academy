import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 11 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel11Ter = <Exercise>[
  // l-11-4-1 — flat_map, take_while, peekable
  Exercise(
    id: 'ex-l-11-4-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-11',
    lessonId: 'l-11-4-1',
    title: 'flatten, take_while ou filter ?',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''fn main() {
    let v = vec![vec![1, 2], vec![], vec![3]];
    let plat: Vec<i32> = v.into_iter().flatten().collect();
    let petits: Vec<i32> = [1, 4, 2, 7, 1].into_iter().take_while(|x| *x < 5).collect();
    let filtres: Vec<i32> = [1, 4, 2, 7, 1].into_iter().filter(|x| *x < 5).collect();
    println!("{plat:?} {petits:?} {filtres:?}");
}''',
    correctAnswer: "[1, 2, 3] [1, 4, 2] [1, 4, 2, 1]",
    explanation: "flatten enchaîne les vecteurs ; take_while s'arrête définitivement à 7 ; filter garde aussi le 1 final.",
    detailedCorrection:
        "flatten parcourt chaque vecteur intérieur l'un après l'autre ; le vecteur vide ne produit rien : [1, 2, 3]. take_while donne 1, 4 et 2, puis rencontre 7, qui ne vérifie pas x < 5 : l'itérateur s'arrête définitivement, et le 1 final n'est jamais examiné. filter, lui, examine chaque élément et ne rejette que 7 : [1, 4, 2, 1].",
  ),
  Exercise(
    id: 'ex-l-11-4-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-11',
    lessonId: 'l-11-4-1',
    title: 'Repérer les doublons consécutifs',
    prompt: "Complétez le code pour comparer chaque nombre au suivant, sans consommer ce dernier.",
    codeSnippet: r'''fn main() {
    let mut it = [1, 1, 2, 3, 3].into_iter().peekable();
    while let Some(x) = it.next() {
        if it.___() == Some(&x) {
            println!("doublon : {x}");
        }
    }
}''',
    correctAnswer: "peek",
    explanation: "peek renvoie une référence vers l'élément suivant sans le retirer de l'itérateur.",
    detailedCorrection:
        "peek() renvoie Some(&prochain), ou None à la fin, d'où la comparaison avec Some(&x). Comme l'élément n'est pas consommé, le prochain next() le renverra bien. Le programme affiche « doublon : 1 » puis « doublon : 3 ». Avec next() à la place de peek(), chaque comparaison consommerait un élément, et la moitié des nombres seraient sautés.",
  ),
  Exercise(
    id: 'ex-l-11-4-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-11',
    lessonId: 'l-11-4-1',
    title: 'Tous les mots de toutes les lignes',
    prompt: "lignes est un Vec<String>. Quel adaptateur permet d'obtenir, en un seul itérateur, tous les mots de toutes les lignes : lignes.iter().___(|l| l.split_whitespace()) ?",
    choices: const ['map', 'flat_map', 'filter', 'zip'],
    correctAnswer: 'flat_map',
    explanation: "Chaque ligne produit un itérateur de mots ; flat_map les enchaîne en un seul.",
    detailedCorrection:
        "split_whitespace renvoie un itérateur. Avec map, on obtiendrait un itérateur d'itérateurs, un par ligne. flat_map aplatit le résultat : on obtient directement les mots, ligne après ligne, qu'on peut compter avec count() ou collecter. filter et zip ne transforment pas les éléments de cette façon.",
  ),

  // l-11-4-2 — Renvoyer une closure
  Exercise(
    id: 'ex-l-11-4-2',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-11',
    lessonId: 'l-11-4-2',
    title: 'Une closure qui emprunte trop',
    prompt: "Le compilateur affiche error[E0373]: closure may outlive the current function, but it borrows `facteur`, which is owned by the current function, avec help: to force the closure to take ownership of `facteur`, use the `move` keyword. Expliquez.",
    codeSnippet: r'''fn multiplicateur(facteur: i32) -> impl Fn(i32) -> i32 {
    |x| x * facteur
}''',
    correctAnswer: "La closure emprunte facteur, une variable locale détruite à la fin de multiplicateur, alors que la closure est renvoyée et lui survit. Il faut écrire move |x| x * facteur pour qu'elle possède facteur.",
    explanation: "Une closure renvoyée doit posséder ce qu'elle capture : move le lui transfère.",
    detailedCorrection:
        "Par défaut, une closure capture par référence quand c'est suffisant : ici, elle ne fait que lire facteur, donc elle l'emprunte. Mais facteur est un paramètre, qui disparaît à la fin de la fonction, alors que la closure est renvoyée à l'appelant. La référence deviendrait invalide : le compilateur refuse. move force la capture par valeur ; i32 étant Copy, c'est une simple copie.",
  ),
  Exercise(
    id: 'ex-l-11-4-2-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-11',
    lessonId: 'l-11-4-2',
    title: 'Deux closures, un seul type ?',
    prompt: "Cette fonction ne compile pas : le compilateur signale « match arms have incompatible types » et précise « no two closures, even if identical, have the same type ». Comment la corriger ?",
    codeSnippet: r'''fn operation(nom: &str) -> impl Fn(i32, i32) -> i32 {
    match nom {
        "plus" => |a, b| a + b,
        _ => |a, b| a - b,
    }
}''',
    correctAnswer: "impl Fn ne peut désigner qu'un seul type, or chaque closure a le sien. Il faut renvoyer Box<dyn Fn(i32, i32) -> i32> et écrire Box::new(|a, b| a + b) et Box::new(|a, b| a - b).",
    explanation: "Pour renvoyer l'une ou l'autre de plusieurs closures, il faut les mettre derrière un même type : Box<dyn Fn>.",
    detailedCorrection:
        "impl Fn signifie « un type précis, que je ne nomme pas ». Les deux branches produisent deux types de closures différents, donc la fonction aurait deux types de retour possibles. Avec Box<dyn Fn(i32, i32) -> i32>, les deux closures sont converties vers le même type, un objet trait sur le tas. Ici, comme les closures ne capturent rien, renvoyer un pointeur de fonction fn(i32, i32) -> i32 fonctionnerait aussi, sans allocation.",
  ),
  Exercise(
    id: 'ex-l-11-4-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-11',
    lessonId: 'l-11-4-2',
    title: 'Deux compteurs indépendants',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''fn compteur(depart: u32) -> impl FnMut() -> u32 {
    let mut n = depart;
    move || {
        n += 10;
        n
    }
}

fn main() {
    let mut a = compteur(0);
    let mut b = compteur(5);
    a();
    println!("{} {} {}", a(), b(), a());
}''',
    correctAnswer: "20 15 30",
    explanation: "Chaque closure possède son propre n : a passe de 10 à 20 puis 30, b de 5 à 15.",
    detailedCorrection:
        "compteur(0) et compteur(5) créent deux closures distinctes, chacune avec sa propre copie de n. Le premier a() fait passer le n de a à 10, valeur ignorée. Les arguments du println! sont évalués de gauche à droite : a() donne 20, b() donne 15 (5 + 10), puis a() donne 30. Les deux compteurs n'interfèrent jamais.",
  ),
];
