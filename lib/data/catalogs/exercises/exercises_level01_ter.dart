import '../../../domain/models/exercise.dart';
import 'exercise_builders.dart';

/// Exercices des leçons complémentaires du niveau 1 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel01Ter = <Exercise>[
  // l-1-3-1 — Afficher avec println! et format!
  Exercise(
    id: 'ex-l-1-3-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-1',
    lessonId: 'l-1-3-1',
    title: 'Aligner et arrondir',
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let x = 7;
    let pi = 3.14159;
    println!("[{:>4}]", x);
    println!("{:.1}", pi);
    println!("{x}{x}");
}''',
    correctAnswer: "[   7]\n3.1\n77",
    explanation: "{:>4} aligne à droite sur 4 caractères, {:.1} garde une décimale, et {x}{x} insère deux fois x.",
    detailedCorrection:
        "{:>4} réserve 4 caractères et place 7 à droite : trois espaces puis 7, entre les crochets écrits dans la chaîne. {:.1} arrondit 3.14159 à une décimale : 3.1. Dans {x}{x}, rien ne sépare les deux accolades, donc les deux 7 sont collés : 77.",
  ),
  Exercise(
    id: 'ex-l-1-3-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-1',
    lessonId: 'l-1-3-1',
    title: 'Afficher un tableau',
    prompt: "Complétez la chaîne de format pour que ce programme affiche [1, 2, 3].",
    codeSnippet: r'''fn main() {
    let nombres = [1, 2, 3];
    println!("___", nombres);
}''',
    correctAnswer: "{:?}",
    explanation: "Un tableau n'implémente pas Display : on l'affiche avec {:?}, l'affichage de débogage.",
    detailedCorrection:
        "Avec {}, le compilateur refuse : « [i32; 3] doesn't implement std::fmt::Display ». Il n'existe pas de présentation « pour l'utilisateur » évidente d'un tableau, alors Rust n'en fournit pas. L'affichage Debug, obtenu avec {:?}, existe lui pour les tableaux et donne [1, 2, 3]. {:#?} donnerait la même chose sur plusieurs lignes.",
  ),
  Exercise(
    id: 'ex-l-1-3-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-1',
    lessonId: 'l-1-3-1',
    title: 'Lequel ne compile pas ?',
    prompt: "La variable x vaut 5 et v est un tableau. Lequel de ces appels ne compile pas ?",
    choices: const [
      'println!("{}", x);',
      'println!("{x}");',
      'println!("{v.len()}");',
      'println!("{:?}", v);',
    ],
    correctAnswer: 'println!("{v.len()}");',
    explanation: "Entre les accolades, on ne peut écrire qu'un nom de variable, pas une expression comme v.len().",
    detailedCorrection:
        "{x} est accepté car x est un simple nom de variable. v.len() est un appel de méthode : il faut l'écrire en argument, println!(\"{}\", v.len()). Les deux autres appels sont corrects : {} avec l'argument x, et {:?} pour afficher le tableau v.",
  ),

  // l-1-3-2 — Lire un message d'erreur du compilateur
  Exercise(
    id: 'ex-l-1-3-2',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-1',
    lessonId: 'l-1-3-2',
    title: 'Une valeur introuvable',
    prompt: "Le compilateur affiche error[E0425]: cannot find value `compteure` in this scope, avec la suggestion help: a local variable with a similar name exists: `compteur`. Que s'est-il passé ?",
    codeSnippet: r'''fn main() {
    let compteur = 3;
    println!("{}", compteure);
}''',
    correctAnswer: "Une faute de frappe : la variable s'appelle compteur, mais elle est utilisée sous le nom compteure, qui n'existe pas.",
    explanation: "E0425 signifie qu'aucune valeur ne porte ce nom à cet endroit ; la suggestion help: donne le bon nom.",
    detailedCorrection:
        "« cannot find value … in this scope » : le compilateur cherche une variable nommée compteure et n'en trouve aucune. Il remarque qu'une variable au nom très proche existe, compteur, et le suggère. Il suffit d'écrire println!(\"{}\", compteur);. Le compilateur signalera aussi un warning « unused variable: compteur », conséquence de la même faute : c'est pour cela qu'on corrige la première erreur avant le reste.",
  ),
  Exercise(
    id: 'ex-l-1-3-2-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-1',
    lessonId: 'l-1-3-2',
    title: 'Un warning bloque-t-il ?',
    prompt: "Vrai ou faux ? Si le compilateur affiche un warning, le programme n'est pas compilé.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Seules les erreurs (error) bloquent la compilation ; un warning signale du code suspect, mais le programme est produit.",
    detailedCorrection:
        "Un warning, comme « unused variable », n'empêche pas cargo run de lancer le programme. Il mérite pourtant toujours d'être lu : une variable inutilisée cache souvent une faute de frappe, ou un calcul oublié. Les projets sérieux corrigent tous les warnings, et l'intégration continue les transforme parfois en erreurs.",
  ),
  remettreEnOrdre(
    id: 'ex-l-1-3-2-c',
    levelId: 'niveau-1',
    lessonId: 'l-1-3-2',
    title: 'La bonne méthode face à une erreur',
    prompt: "Remettez dans l'ordre les étapes pour traiter un message d'erreur du compilateur.",
    lines: const [
      "Lire le code et le résumé de la première erreur",
      "Aller au fichier et à la ligne indiqués par -->",
      "Regarder le code souligné par ^^^",
      "Lire la suggestion help:",
      "Corriger, puis relancer cargo check",
    ],
    explanation: "On comprend d'abord quoi, puis où, puis comment corriger, et on recompile avant de s'attaquer aux erreurs suivantes.",
    detailedCorrection:
        "Le résumé dit la nature du problème, la ligne --> mène au bon endroit, les ^^^ montrent précisément le code en cause, et help: propose souvent la correction. Après avoir corrigé, on recompile tout de suite : plusieurs des erreurs suivantes disparaissent souvent, car elles découlaient de la première.",
  ),
];
