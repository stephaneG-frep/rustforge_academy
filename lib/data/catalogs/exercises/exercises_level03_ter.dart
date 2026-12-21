import '../../../domain/models/exercise.dart';
import 'exercise_builders.dart';

/// Exercices des leçons complémentaires du niveau 3 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel03Ter = <Exercise>[
  // l-3-4-1 — while let : boucler tant qu'un motif correspond
  Exercise(
    id: 'ex-l-3-4-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-3',
    lessonId: 'l-3-4-1',
    title: 'Dépiler jusqu\'au 2',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''fn main() {
    let mut pile = vec![1, 2, 3, 4];
    let mut somme = 0;
    while let Some(x) = pile.pop() {
        if x == 2 {
            break;
        }
        somme += x;
    }
    println!("{somme} {}", pile.len());
}''',
    correctAnswer: "7 1",
    explanation: "pop retire 4 puis 3 (somme 7), puis 2 qui déclenche break ; il reste un élément, 1.",
    detailedCorrection:
        "pop retire toujours le dernier élément. Premier tour : x vaut 4, somme passe à 4. Deuxième tour : x vaut 3, somme passe à 7. Troisième tour : x vaut 2, break arrête la boucle avant l'ajout. Le 2 a bien été retiré de la pile par pop, il ne reste donc que 1 : pile.len() vaut 1. La sortie est « 7 1 ».",
  ),
  Exercise(
    id: 'ex-l-3-4-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-3',
    lessonId: 'l-3-4-1',
    title: 'Vider la pile',
    prompt: "Complétez la boucle pour qu'elle affiche les éléments de la pile jusqu'à ce qu'elle soit vide.",
    codeSnippet: r'''fn main() {
    let mut pile = vec![10, 20, 30];
    ___ Some(x) = pile.pop() {
        println!("{x}");
    }
}''',
    correctAnswer: "while let",
    explanation: "while let Some(x) = pile.pop() répète la boucle tant que pop renvoie un Some.",
    detailedCorrection:
        "while let réévalue pile.pop() à chaque tour. Tant qu'il reste un élément, pop renvoie Some(élément), qui correspond au motif Some(x) : x reçoit la valeur et le corps s'exécute. Quand la pile est vide, pop renvoie None, le motif ne correspond plus, et la boucle s'arrête. Le programme affiche 30, 20 puis 10. if let ne ferait qu'un seul tour, et while seul n'accepte pas de motif.",
  ),
  Exercise(
    id: 'ex-l-3-4-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-3',
    lessonId: 'l-3-4-1',
    title: 'Dans quel ordre ?',
    prompt: "Vrai ou faux ? while let Some(x) = pile.pop() parcourt la pile de son premier élément jusqu'au dernier.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "pop retire le dernier élément : la pile est parcourue du dernier élément au premier.",
    detailedCorrection:
        "C'est faux. Une pile fonctionne comme une pile d'assiettes : on prend toujours celle du dessus, c'est-à-dire la dernière ajoutée. Avec vec![1, 2, 3], la boucle obtient 3, puis 2, puis 1. Pour traiter les éléments dans l'ordre sans les retirer, on utilise simplement for x in pile.",
  ),

  // l-3-4-2 — Algorithmes classiques avec des boucles
  Exercise(
    id: 'ex-l-3-4-2',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-3',
    lessonId: 'l-3-4-2',
    title: 'Compter les admis',
    prompt: "Le tableau notes vaut [12, 7, 15, 9, 10]. Écrivez le code qui compte, avec une boucle for, les notes supérieures ou égales à 10, puis affiche ce nombre.",
    correctAnswer: "let notes = [12, 7, 15, 9, 10];\nlet mut admis = 0;\nfor note in notes {\n    if note >= 10 {\n        admis += 1;\n    }\n}\nprintln!(\"{admis}\"); // affiche 3",
    explanation: "Un compteur part de 0 et n'augmente de 1 que pour les notes qui vérifient la condition.",
    detailedCorrection:
        "Le compteur admis est déclaré avant la boucle, avec mut puisqu'il va changer. À chaque note, la condition note >= 10 décide s'il faut ajouter 1. 12, 15 et 10 conviennent (10 compris, grâce à >=), 7 et 9 non : le programme affiche 3. Déclarer admis dans la boucle le remettrait à 0 à chaque tour. Au niveau 11, vous écrirez la même chose en une ligne : notes.iter().filter(|n| **n >= 10).count().",
  ),
  Exercise(
    id: 'ex-l-3-4-2-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-3',
    lessonId: 'l-3-4-2',
    title: 'Un maximum bien chaud',
    prompt: "Ce programme doit afficher la plus haute température d'une semaine d'hiver, mais il affiche 0. Quelle est l'erreur ?",
    codeSnippet: r'''fn main() {
    let temperatures = [-5, -2, -8, -3];
    let mut max = 0;
    for t in temperatures {
        if t > max {
            max = t;
        }
    }
    println!("{max}");
}''',
    correctAnswer: "max est initialisé à 0, qui est plus grand que toutes les températures : il n'est jamais remplacé. Il faut partir du premier élément : let mut max = temperatures[0];",
    explanation: "Un maximum doit partir d'une valeur du tableau, pas de 0 : sinon des valeurs toutes négatives ne le battent jamais.",
    detailedCorrection:
        "Aucune température n'est supérieure à 0, donc la condition t > max n'est jamais vraie et max reste à 0, une valeur qui n'existe même pas dans le tableau. En partant de temperatures[0], c'est-à-dire -5, la boucle remplace max par -2, qui n'est ensuite battu par aucune autre valeur : le programme affiche -2, la bonne réponse. Une autre solution correcte est de partir de i32::MIN, la plus petite valeur possible.",
  ),
  remettreEnOrdre(
    id: 'ex-l-3-4-2-c',
    levelId: 'niveau-3',
    lessonId: 'l-3-4-2',
    title: 'Rechercher un mot',
    prompt: "Remettez dans l'ordre ce programme qui cherche la position du premier mot de plus de 5 lettres.",
    lines: const [
      'let mots = ["chat", "rivière", "lune"];',
      'let mut trouve = None;',
      'for i in 0..mots.len() {',
      '    if mots[i].len() > 5 {',
      '        trouve = Some(i);',
      '        break;',
      '    }',
      '}',
      'println!("{trouve:?}");',
    ],
    explanation: "On initialise le résultat à None, on parcourt les positions, et on s'arrête au premier mot qui convient.",
    detailedCorrection:
        "trouve doit exister avant la boucle pour être utilisé après, d'où sa déclaration avec None. La boucle parcourt les positions de 0 à 2 ; au premier mot de plus de 5 octets, on range sa position dans Some puis on quitte la boucle avec break. « rivière » est à la position 1 : le programme affiche Some(1). Attention, len() compte des octets, pas des lettres : « è » en occupe deux, « rivière » mesure donc 8 octets.",
  ),
];
