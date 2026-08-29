import '../../../domain/models/exercise.dart';

final exercisesLevel03 = <Exercise>[
  Exercise(
    id: 'ex-l-3-1-1',
    type: ExerciseType.completerCode,
    levelId: 'niveau-3',
    title: 'Compléter un if-expression',
    prompt:
        'Complétez le code pour que la variable message reçoive "pair" si nombre est pair, ou '
        '"impair" sinon, en utilisant if comme expression (une seule ligne pour la déclaration de '
        'message, sans if séparé suivi d\'une réassignation).',
    codeSnippet: '''fn main() {
    let nombre = 7;
    let message = ___;
    println!("{}", message);
}''',
    correctAnswer: 'if nombre % 2 == 0 { "pair" } else { "impair" }',
    explanation:
        'if nombre % 2 == 0 { "pair" } else { "impair" } est une expression : chaque branche '
        'renvoie une &str, sans point-virgule final, ce qui permet de l\'assigner directement à message.',
    detailedCorrection:
        'nombre % 2 == 0 est une expression booléenne (le reste de la division par 2 vaut 0 pour '
        'un nombre pair). Utilisée comme condition d\'un if-expression, elle sélectionne la branche '
        '"pair" ou "impair", chacune sans point-virgule final pour que le bloc entier produise une '
        'valeur. Cette valeur est directement assignée à message grâce au let message = if ... { '
        '... } else { ... };. Écrire un if classique suivi de deux affectations séparées '
        'fonctionnerait aussi mais nécessiterait de déclarer message avec mut au préalable et '
        'serait moins idiomatique.',
  ),
  Exercise(
    id: 'ex-l-3-1-2',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-3',
    title: 'Trouver l\'erreur dans cette boucle',
    prompt:
        'Ce code est censé afficher un décompte de 3 à 1 puis s\'arrêter, mais il ne se termine '
        'jamais. Quelle est l\'erreur ?',
    codeSnippet: '''fn main() {
    let mut n = 3;
    while n > 0 {
        println!("decompte : {}", n);
    }
}''',
    correctAnswer: 'Il manque n -= 1; dans le corps de la boucle, donc n reste toujours égal à 3 et la condition n > 0 est toujours vraie.',
    explanation: 'n n\'est jamais décrémentée dans le corps de la boucle while : la condition n > 0 reste donc éternellement vraie.',
    detailedCorrection:
        'Une boucle while revérifie sa condition à chaque tour, mais elle ne modifie jamais '
        'automatiquement les variables qu\'elle utilise : c\'est au corps de la boucle de le faire. '
        'Ici, le corps se contente d\'afficher n sans jamais la décrémenter avec n -= 1;. n reste '
        'donc égale à 3 pour toujours, et n > 0 reste vraie indéfiniment : la boucle ne s\'arrête '
        'jamais. La correction consiste à ajouter n -= 1; après le println! : while n > 0 { '
        'println!("decompte : {}", n); n -= 1; }.',
  ),
  Exercise(
    id: 'ex-l-3-2-1',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-3',
    title: 'Remettre en ordre un match',
    prompt:
        'Remettez ces lignes dans le bon ordre pour obtenir un programme valide qui affiche la '
        'mention correspondant à une note de 14.',
    orderedLines: const [
      'fn main() {',
      '    let note = 14;',
      '    let mention = match note {',
      '        0..=9 => "insuffisant",',
      '        10..=13 => "passable",',
      '        14..=20 => "bien",',
      '        _ => "note invalide",',
      '    };',
      '    println!("Mention : {}", mention);',
      '}',
    ],
    correctAnswer:
        'fn main() {|    let note = 14;|    let mention = match note {|        0..=9 => "insuffisant",|        10..=13 => "passable",|        14..=20 => "bien",|        _ => "note invalide",|    };|    println!("Mention : {}", mention);|}',
    explanation:
        'Le programme déclare d\'abord note, puis construit mention via un match exhaustif (des '
        'plages les plus basses aux plus hautes, terminé par _), et affiche enfin le résultat.',
    detailedCorrection:
        'L\'ordre logique est : ouverture de fn main(), déclaration de la variable note, ouverture '
        'du match avec ses bras ordonnés (par lisibilité, du plus petit intervalle au plus grand), '
        'le bras _ qui capture les valeurs hors plage (comme les notes négatives ou supérieures à '
        '20), la fermeture du bloc match avec }; (le point-virgule car match est ici une expression '
        'assignée), puis le println! qui utilise mention, et enfin la fermeture de main. Inverser '
        'la déclaration de note et le match provoquerait une erreur (note utilisée avant d\'être '
        'définie) ; placer le println! avant la fermeture du match afficherait une variable non définie.',
  ),
  Exercise(
    id: 'ex-l-3-2-2',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-3',
    title: 'Comprendre une erreur du compilateur',
    prompt:
        'Ce code ne compile pas, avec l\'erreur suivante : error[E0308]: `else` clause of '
        '`let...else` does not diverge. Que signifie cette erreur et comment la corriger ?',
    codeSnippet: '''fn traiter(peut_etre_un_nombre: Option<i32>) {
    let Some(valeur) = peut_etre_un_nombre else {
        println!("Rien à traiter");
    };
    println!("Valeur : {}", valeur);
}''',
    correctAnswer:
        'Le bloc else d\'un let else doit obligatoirement quitter la fonction (return, break, '
        'continue ou panic!) ; il faut ajouter return; après le println! dans le bloc else.',
    explanation:
        'Le compilateur exige que le bloc else d\'un let else « diverge », c\'est-à-dire qu\'il ne '
        'puisse jamais continuer normalement, car sinon valeur ne serait pas définie pour la suite du code.',
    detailedCorrection:
        'Un let else repose sur une garantie forte : si le motif ne correspond pas, on ne doit '
        'jamais atteindre la ligne suivante avec valeur non définie. Le compilateur impose donc que '
        'le bloc else se termine forcément par une instruction qui interrompt le flux : return, '
        'break, continue, ou panic! (ou tout autre appel qui ne revient jamais, comme '
        'std::process::exit). Ici, le bloc else se contente d\'un println! puis continuerait '
        'normalement vers println!("Valeur : {}", valeur);, où valeur n\'existerait pas si '
        'peut_etre_un_nombre était None. La correction est d\'ajouter un return; (ou équivalent) '
        'après le println! dans le bloc else : else { println!("Rien à traiter"); return; };.',
  ),
  Exercise(
    id: 'ex-l-3-3-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-3',
    title: 'Que va afficher cette boucle étiquetée ?',
    prompt: 'Quelle sera la sortie exacte (dans l\'ordre) de ce programme ?',
    codeSnippet: '''fn main() {
    'lignes: for i in 0..5 {
        for j in 0..5 {
            if i == j {
                continue 'lignes;
            }
            if i + j == 4 {
                break 'lignes;
            }
            println!("i={}, j={}", i, j);
        }
    }
}''',
    correctAnswer: 'i=1, j=0\ni=2, j=0\ni=2, j=1\ni=3, j=0',
    explanation:
        'continue \'lignes; saute directement au i suivant dès que i == j (pour i=0, i=1, i=2) ; '
        'puis à i=3, j=1, la condition i + j == 4 déclenche break \'lignes; qui arrête tout avant '
        'd\'imprimer ce couple.',
    detailedCorrection:
        'À i=0, j=0 : i == j est vrai, continue \'lignes; passe directement à i=1 sans imprimer '
        'ni tester le reste de la boucle interne. À i=1 : j=0 n\'est pas égal à i, i + j = 1 (pas '
        '4), donc "i=1, j=0" est affiché ; j=1 est égal à i, continue \'lignes; passe à i=2. À '
        'i=2 : j=0 affiche "i=2, j=0", j=1 affiche "i=2, j=1", j=2 est égal à i donc continue '
        '\'lignes; passe à i=3. À i=3 : j=0 affiche "i=3, j=0" ; j=1 n\'est pas égal à i mais '
        'i + j = 4, donc break \'lignes; arrête immédiatement les deux boucles avant tout autre '
        'affichage. La sortie complète, dans l\'ordre, est donc : i=1, j=0 puis i=2, j=0 puis '
        'i=2, j=1 puis i=3, j=0.',
  ),
];
