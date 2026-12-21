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
    correctAnswer: 'Le programme ne compile pas : x est immuable',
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
    correctAnswer: 'Faux',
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
    correctAnswer: 'u8',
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
  Exercise(
    id: 'ex-l-2-3-1',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-2',
    title: 'Comprendre une panique à l\'exécution',
    prompt:
        'Ce programme compile mais plante à l\'exécution avec le message thread \'main\' panicked '
        'at \'attempt to divide by zero\'. Pourquoi, et comment corriger le code pour éviter ce crash ?',
    codeSnippet: '''fn main() {
    let a = 10;
    let b = 0;
    println!("{}", a / b);
}''',
    correctAnswer:
        'La division entière a / b avec b = 0 provoque une panique car diviser un entier par zéro '
        'n\'a pas de résultat défini ; il faut vérifier b != 0 avant de diviser, par exemple avec '
        'if b != 0 { a / b } else { 0 }, ou utiliser une combinaison && comme dans '
        'b != 0 && a / b > seuil.',
    explanation:
        'Contrairement aux flottants (qui produisent NaN ou une valeur infinie), diviser un '
        'entier par zéro en Rust provoque une panique immédiate, qu\'il faut prévenir par une '
        'vérification explicite.',
    detailedCorrection:
        'En Rust, l\'opérateur / appliqué à des entiers (ici a: i32 et b: i32) exige un diviseur '
        'non nul : si b vaut 0, le programme s\'arrête immédiatement avec une panique \'attempt '
        'to divide by zero\', car aucun résultat entier n\'est mathématiquement défini pour cette '
        'opération. Ce n\'est pas une exception qu\'on intercepte comme dans d\'autres langages : '
        'il faut prévenir le problème en amont, par exemple avec if b != 0 { a / b } else { 0 } '
        'ou avec le court-circuit de && (b != 0 && a / b > seuil), qui garantit que a / b n\'est '
        'évalué que lorsque b != 0 est déjà vrai. Utiliser les flottants n\'est pas une bonne '
        'solution ici : cela cacherait le problème (10.0 / 0.0 vaut l\'infini, ce qui peut '
        'propager silencieusement une erreur logique).',
  ),
  Exercise(
    id: 'ex-l-2-3-2',
    type: ExerciseType.completerCode,
    levelId: 'niveau-2',
    title: 'Détecter un dépassement avec checked_add',
    prompt:
        'Complétez le code pour que le programme affiche « depassement detecte ! » lorsque '
        'l\'addition dépasse la capacité du type u8, en utilisant checked_add.',
    codeSnippet: '''fn main() {
    let presque_max: u8 = 255;
    match presque_max.checked_add(1) {
        Some(valeur) => println!("resultat: {}", valeur),
        ___ => println!("depassement detecte !"),
    }
}''',
    correctAnswer: 'None',
    explanation:
        'checked_add renvoie une Option<u8> : Some(valeur) en cas de succès, None quand '
        'l\'addition dépasserait la capacité du type.',
    detailedCorrection:
        'checked_add(1) tente d\'ajouter 1 à presque_max (qui vaut déjà 255, soit u8::MAX). '
        'Comme 256 dépasse la capacité d\'un u8 (0 à 255), la méthode renvoie None plutôt qu\'une '
        'valeur invalide ou une panique silencieuse. Le match doit donc avoir un second bras '
        'None => ... pour traiter ce cas explicitement et afficher le message de dépassement. '
        'Écrire Some(_) à la place ne correspondrait à aucune valeur ici puisque le résultat est '
        'justement None ; oublier ce bras rendrait le match non exhaustif et empêcherait la compilation.',
  ),
  Exercise(
    id: 'ex-l-2-3-3',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-2',
    title: 'Trouver l\'erreur dans cette vérification de lettre',
    prompt:
        'Cette fonction est censée renvoyer true pour n\'importe quelle lettre, y compris '
        'accentuée, mais elle échoue pour certains caractères comme \'é\'. Quelle est l\'erreur ?',
    codeSnippet: '''fn est_une_lettre(c: char) -> bool {
    (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
}

fn main() {
    println!("{}", est_une_lettre('é'));
}''',
    correctAnswer:
        'La comparaison manuelle par plages (\'a\' à \'z\', \'A\' à \'Z\') ne couvre que '
        'l\'alphabet latin de base et exclut les lettres accentuées comme \'é\' ; il faut '
        'utiliser c.is_alphabetic() qui gère correctement tout l\'Unicode.',
    explanation:
        'Les plages \'a\'..\'z\' et \'A\'..\'Z\' ne couvrent que 26 lettres non accentuées '
        'chacune ; \'é\' est en dehors de ces deux plages et la fonction renvoie donc false à tort.',
    detailedCorrection:
        'Les caractères sont comparés selon leur code Unicode. \'é\' a un code numérique situé '
        'en dehors des plages \'a\'..=\'z\' et \'A\'..=\'Z\' (qui ne couvrent que l\'alphabet '
        'latin non accentué), donc aucune des deux conditions n\'est vraie et la fonction renvoie '
        'false alors que \'é\' est bien une lettre. La correction consiste à remplacer le corps '
        'de la fonction par c.is_alphabetic(), une méthode fournie par le type char qui reconnaît '
        'correctement toutes les lettres Unicode, accentuées ou non : fn est_une_lettre(c: char) '
        '-> bool { c.is_alphabetic() }.',
  ),
];
