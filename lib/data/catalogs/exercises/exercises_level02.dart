import '../../../domain/models/exercise.dart';

final exercisesLevel02 = <Exercise>[
  Exercise(
    id: 'ex-l-2-1-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-2',
    title: 'Immutabilité par défaut',
    prompt: 'Quel est le résultat de la compilation du code suivant ?',
    codeSnippet: '''fn main() {
    let x = 5;
    x = 6;
    println!("{}", x);
}''',
    choices: const [
      'Le programme compile et affiche 6',
      'Le programme compile et affiche 5',
      'Le programme ne compile pas : x est immuable',
      'Le programme compile mais plante à l\'exécution',
    ],
    correctAnswer: '2',
    explanation: 'x est déclarée avec let sans mut : elle est immuable, donc x = 6; est refusé à la compilation.',
    detailedCorrection:
        'x est déclarée avec let x = 5; sans le mot-clé mut, ce qui la rend immuable dès son '
        'initialisation. La ligne x = 6; tente de la réassigner, ce que le compilateur refuse avec '
        'l\'erreur « cannot assign twice to immutable variable ». Les deux premières propositions '
        'sont fausses car le programme ne compile pas du tout, donc n\'affiche rien. La quatrième '
        'proposition est fausse aussi : ce n\'est pas une erreur d\'exécution (comme une panique), '
        'mais une erreur détectée avant même de produire un binaire. Pour corriger, il aurait fallu '
        'écrire let mut x = 5; dès le départ.',
  ),
  Exercise(
    id: 'ex-l-2-1-2',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-2',
    title: 'Shadowing dans un bloc',
    prompt: 'Vrai ou faux ? Dans le code suivant, le dernier println! affiche « compteur externe : 10 ».',
    codeSnippet: '''fn main() {
    let compteur = 5;
    {
        let compteur = compteur * 2;
        println!("compteur interne : {}", compteur);
    }
    println!("compteur externe : {}", compteur);
}''',
    choices: const ['Vrai', 'Faux'],
    correctAnswer: '1',
    explanation: 'Faux : le shadowing dans le bloc { } ne modifie que la copie locale au bloc ; à l\'extérieur, compteur vaut toujours 5.',
    detailedCorrection:
        'Le let compteur = compteur * 2; à l\'intérieur des accolades crée une nouvelle variable '
        'compteur qui n\'existe que dans ce bloc, avec la valeur 10. Une fois le bloc terminé, '
        'cette variable disparaît et c\'est l\'ancienne variable compteur (valeur 5, déclarée en '
        'dehors du bloc) qui redevient visible. Le dernier println! affiche donc « compteur '
        'externe : 5 », pas 10. Ce serait vrai seulement si le shadowing avait eu lieu au même '
        'niveau de portée que le second println!.',
  ),
  Exercise(
    id: 'ex-l-2-2-1',
    type: ExerciseType.choisirType,
    levelId: 'niveau-2',
    title: 'Quel type choisir ?',
    prompt: 'Vous voulez stocker l\'âge d\'une personne (toujours positif, jamais supérieur à 150). Quel est le type le plus approprié parmi les propositions ?',
    choices: const ['i64', 'u8', 'f64', 'char'],
    correctAnswer: '1',
    explanation: 'u8 (0 à 255) suffit largement pour un âge humain, toujours positif et borné : c\'est le plus économe en mémoire et le plus précis sémantiquement.',
    detailedCorrection:
        'u8 est le bon choix : un âge est toujours positif (pas besoin de signe) et ne dépasse '
        'jamais 255, donc u8 (0-255) suffit et documente l\'intention. i64 fonctionnerait mais '
        'gaspille de la mémoire (8 octets pour une valeur qui tient sur 1) et autorise à tort des '
        'valeurs négatives. f64 est incorrect car un âge est une valeur entière, pas décimale : '
        'cela ouvrirait la porte à des âges comme 30.7 qui n\'ont pas de sens. char est incorrect '
        'car il représente un caractère, pas un nombre : on ne pourrait pas faire de calcul dessus.',
  ),
  Exercise(
    id: 'ex-l-2-2-2',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-2',
    title: 'Que va afficher ce programme ?',
    prompt: 'Quelle sera la sortie exacte de ce programme ?',
    codeSnippet: '''fn main() {
    let notes: [i32; 3] = [12, 15, 18];
    let moyenne = (notes[0] + notes[1] + notes[2]) / 3;
    println!("Notes: {:?}, moyenne: {}", notes, moyenne);
}''',
    correctAnswer: 'Notes: [12, 15, 18], moyenne: 15',
    explanation: 'La somme 12 + 15 + 18 = 45, divisée par 3 (division entière) donne exactement 15, et {:?} affiche le tableau sous la forme [12, 15, 18].',
    detailedCorrection:
        '{:?} est le format de débogage : il affiche un tableau entre crochets avec ses éléments '
        'séparés par des virgules, ici [12, 15, 18]. Le calcul de moyenne est 12 + 15 + 18 = 45, '
        'puis 45 / 3 = 15 exactement (division entière sans reste, donc pas de piège d\'arrondi '
        'ici). La sortie complète est donc « Notes: [12, 15, 18], moyenne: 15 ».',
  ),
];
