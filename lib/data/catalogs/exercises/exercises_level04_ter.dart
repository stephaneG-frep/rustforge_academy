import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 4 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel04Ter = <Exercise>[
  // l-4-4-1 — Les fonctions récursives
  Exercise(
    id: 'ex-l-4-4-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-4',
    lessonId: 'l-4-4-1',
    title: 'Compte à rebours récursif',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''fn compte(n: u32) {
    if n == 0 {
        println!("décollage");
        return;
    }
    println!("{n}");
    compte(n - 1);
}

fn main() {
    compte(3);
}''',
    correctAnswer: "3\n2\n1\ndécollage",
    explanation: "Chaque appel affiche n puis s'appelle avec n - 1, jusqu'au cas de base n == 0.",
    detailedCorrection:
        "compte(3) n'est pas le cas de base : il affiche 3 puis appelle compte(2), qui affiche 2 et appelle compte(1), qui affiche 1 et appelle compte(0). Là, n == 0 : la fonction affiche « décollage » et s'arrête avec return, sans nouvel appel. Les appels se terminent ensuite les uns après les autres, sans rien afficher de plus, car l'appel récursif est la dernière instruction.",
  ),
  Exercise(
    id: 'ex-l-4-4-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-4',
    lessonId: 'l-4-4-1',
    title: 'Une puissance sans fin',
    prompt: "Cette fonction doit calculer base à la puissance exp, mais puissance(2, 3) ne renvoie jamais de résultat. Quelle est l'erreur ?",
    codeSnippet: r'''fn puissance(base: u64, exp: u32) -> u64 {
    base * puissance(base, exp - 1)
}

fn main() {
    println!("{}", puissance(2, 3));
}''',
    correctAnswer: "Il manque le cas de base : rien n'arrête les appels quand exp atteint 0. Il faut ajouter au début if exp == 0 { return 1; }",
    explanation: "Sans cas de base, la fonction s'appelle indéfiniment ; le compilateur avertit d'ailleurs « function cannot return without recursing ».",
    detailedCorrection:
        "Chaque appel en lance un autre, sans exception : la fonction ne peut jamais renvoyer de valeur. En mode debug, exp - 1 finit même par paniquer quand exp vaut 0, car un u32 ne peut pas passer sous zéro ; en mode release, les appels continuent jusqu'au débordement de la pile. Avec le cas de base if exp == 0 { return 1; }, puissance(2, 3) calcule 2 × 2 × 2 × 1 = 8.",
  ),
  Exercise(
    id: 'ex-l-4-4-1-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-4',
    lessonId: 'l-4-4-1',
    title: 'La suite de Fibonacci',
    prompt: "Dans la suite de Fibonacci, chaque terme est la somme des deux précédents, et fib(0) = 0, fib(1) = 1. Complétez le cas récursif.",
    codeSnippet: r'''fn fib(n: u32) -> u64 {
    if n < 2 {
        return n as u64;
    }
    ___
}''',
    correctAnswer: "fib(n - 1) + fib(n - 2)",
    explanation: "Le cas récursif additionne les deux termes précédents ; n < 2 couvre les deux cas de base.",
    detailedCorrection:
        "fib(n - 1) + fib(n - 2), sans point-virgule, est la valeur renvoyée par la fonction. Les deux cas de base, fib(0) et fib(1), sont traités par if n < 2, qui renvoie n converti en u64. Cette version est correcte mais lente : fib(40) fait des centaines de millions d'appels, car les mêmes termes sont recalculés sans cesse. Une boucle qui garde les deux derniers termes est bien plus rapide.",
  ),

  // l-4-4-2 — Premiers tests unitaires avec #[test]
  Exercise(
    id: 'ex-l-4-4-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-4',
    lessonId: 'l-4-4-2',
    title: 'À quoi sert #[cfg(test)] ?',
    prompt: "Que signifie l'attribut #[cfg(test)] placé devant mod tests ?",
    choices: const [
      'Le module n\'est compilé que pour cargo test',
      'Les tests du module sont lancés au démarrage du programme',
      'Le module est caché de la documentation',
      'Chaque fonction du module devient un test',
    ],
    correctAnswer: 'Le module n\'est compilé que pour cargo test',
    explanation: "cfg(test) est une compilation conditionnelle : le module n'existe que lorsque l'on compile les tests.",
    detailedCorrection:
        "#[cfg(test)] dit au compilateur d'ignorer le module, sauf quand il compile en mode test, ce que fait cargo test. Le programme final n'embarque donc ni les tests ni leurs éventuelles fonctions utilitaires. Les tests ne sont jamais lancés au démarrage du programme, et ce n'est pas cfg(test) qui fait d'une fonction un test : chacune doit porter son propre #[test].",
  ),
  Exercise(
    id: 'ex-l-4-4-2-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-4',
    lessonId: 'l-4-4-2',
    title: 'Quand un test réussit-il ?',
    prompt: "Vrai ou faux ? Une fonction #[test] qui ne contient aucun assert! réussit, du moment qu'elle ne panique pas.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Un test échoue uniquement s'il panique ; sans assertion, il réussit dès qu'il se termine.",
    detailedCorrection:
        "C'est vrai : cargo test ne regarde qu'une chose, la fonction a-t-elle paniqué ? assert! et assert_eq! ne sont que des façons pratiques de paniquer quand un résultat est faux. Un test sans assertion vérifie donc seulement que le code s'exécute sans panique. C'est parfois utile, mais un test qui ne vérifie aucun résultat ne détectera pas un calcul faux.",
  ),
  Exercise(
    id: 'ex-l-4-4-2-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-4',
    lessonId: 'l-4-4-2',
    title: 'Un test qui échoue',
    prompt: "cargo test affiche : thread 'tests::double_de_trois' panicked at src/main.rs:13:9: assertion `left == right` failed, left: 5, right: 6. Que s'est-il passé ?",
    codeSnippet: r'''fn double(n: i32) -> i32 {
    n + 2
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn double_de_trois() {
        let resultat = double(3);
        println!("calcul terminé");
        assert_eq!(resultat, 6);
    }
}''',
    correctAnswer: "Le test a détecté un bug : double(3) renvoie 5 (left, la valeur obtenue) au lieu de 6 (right, la valeur attendue), car la fonction calcule n + 2 au lieu de n * 2.",
    explanation: "assert_eq! affiche les deux valeurs : left est la première (obtenue), right la seconde (attendue).",
    detailedCorrection:
        "Le message indique le test en échec (tests::double_de_trois), la ligne de l'assertion, puis les deux valeurs comparées. left vaut 5 : c'est resultat, le premier argument d'assert_eq!. right vaut 6 : la valeur attendue. Le test est juste, c'est la fonction qui est fausse : n + 2 et n * 2 ne donnent le même résultat que pour n = 2, un test avec double(2) serait donc passé sans rien voir. En écrivant n * 2, le test passe. Notez que cargo test masque les println! des tests qui réussissent, et ne les affiche que pour ceux qui échouent.",
  ),
];
