import '../../../domain/models/exercise.dart';

final exercisesLevel05 = <Exercise>[
  Exercise(
    id: 'ex-l-5-1-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-5',
    title: 'Une variable utilisée hors de son scope',
    prompt: 'Ce code ne compile pas. Quelle ligne pose problème, et pourquoi ?',
    codeSnippet: 'fn main() {\n'
        '    let resultat;\n'
        '    {\n'
        '        let message = String::from("forge");\n'
        '        resultat = message;\n'
        '    }\n'
        '    println!("{}", resultat);\n'
        '}',
    correctAnswer:
        'Aucune ligne ne pose problème : ce code compile. resultat récupère la propriété de message par move avant la fin du bloc interne.',
    explanation:
        'Piège classique : on croit que message étant déclaré dans le bloc interne, tout ce qui en dépend meurt avec lui. Mais resultat = message DÉPLACE la propriété avant la fin du scope : resultat, déclaré à l\'extérieur, est le nouveau propriétaire.',
    detailedCorrection:
        'C\'est un exercice piège intentionnel : le code compile parfaitement. `resultat = message;` déplace (move) la propriété de la String vers `resultat`, qui vit dans le scope externe. Quand le bloc interne se termine, c\'est `message` (maintenant invalide, car déplacé) qui « sort du scope » — mais il n\'y a plus rien à libérer puisque la donnée appartient déjà à `resultat`. C\'est exactement pour cette raison que l\'ownership permet de faire remonter des valeurs créées dans un sous-bloc vers un scope englobant, sans copie.',
  ),
  Exercise(
    id: 'ex-l-5-1-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-5',
    title: 'Quels types implémentent Copy ?',
    prompt: 'Parmi ces types, lequel N\'implémente PAS le trait Copy ?',
    choices: const ['i32', 'bool', 'char', 'String'],
    correctAnswer: 'String',
    explanation:
        'String stocke ses données sur le heap et gère une taille variable : elle ne peut pas être copiée à coût nul, contrairement aux types scalaires de taille fixe.',
    detailedCorrection:
        'i32, bool et char sont tous des types scalaires de taille fixe, entièrement stockés sur la stack : Rust les fait implémenter automatiquement le trait Copy, donc l\'affectation les copie sans jamais invalider l\'original. String, en revanche, possède un buffer alloué sur le heap dont la taille peut varier : la copier « gratuitement » impliquerait soit deux propriétaires du même buffer (dangereux), soit une vraie copie profonde (coûteuse) — c\'est justement pour cela que Rust exige un .clone() explicite plutôt que de le faire silencieusement.',
  ),
  Exercise(
    id: 'ex-l-5-2-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-5',
    title: 'Emprunt et propriété après l\'appel',
    prompt: 'Que va afficher ce programme ?',
    codeSnippet: 'fn longueur(texte: &String) -> usize {\n'
        '    texte.len()\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let mot = String::from("cuivre");\n'
        '    let n = longueur(&mot);\n'
        '    println!("{} : {}", mot, n);\n'
        '}',
    correctAnswer: 'cuivre : 6',
    explanation: '&mot emprunte la valeur sans en prendre la propriété : mot reste valide après l\'appel à longueur.',
    detailedCorrection:
        'La fonction longueur reçoit une référence (&String) : elle emprunte la donnée pour la durée de l\'appel, sans jamais en devenir propriétaire. À la fin de l\'appel, mot est toujours valide dans main, et sa longueur en octets (« cuivre » = 6 caractères ASCII) a été correctement calculée : la sortie est donc "cuivre : 6".',
  ),
  Exercise(
    id: 'ex-l-5-2-2',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-5',
    title: 'Interpréter une erreur de borrow checker',
    prompt:
        'Le compilateur affiche : `error[E0502]: cannot borrow `score` as mutable because it is also borrowed as immutable`. Que faire ?',
    codeSnippet: 'let mut score = String::from("10");\n'
        'let lecture = &score;\n'
        'let ecriture = &mut score;\n'
        'println!("{} {}", lecture, ecriture);',
    correctAnswer:
        'Réorganiser le code pour que la dernière utilisation de `lecture` ait lieu avant la création de `ecriture`.',
    explanation:
        'Le problème vient du fait que `lecture` (référence immutable) est encore utilisée après la création de `ecriture` (référence mutable) : les deux emprunts se chevauchent dans le temps.',
    detailedCorrection:
        'Le borrow checker interdit qu\'une référence mutable et une référence immutable de la même donnée coexistent tant que l\'une des deux est encore utilisée. Ici, `println!` utilise `lecture` APRÈS la création de `ecriture` : les deux emprunts se chevauchent, ce qui est interdit. La correction consiste à afficher `lecture` avant de créer `ecriture` (par exemple avec deux println! séparés), ou à ne créer `ecriture` qu\'après la dernière utilisation de `lecture`. Ce n\'est pas une erreur de logique métier, mais une contrainte de sécurité mémoire imposée à la compilation.',
  ),
  Exercise(
    id: 'ex-l-5-2-3',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-5',
    title: 'Repérer une dangling reference',
    prompt: 'Pourquoi cette fonction ne compile-t-elle pas ? Identifiez précisément le problème.',
    codeSnippet: 'fn cree_dangling() -> &String {\n'
        '    let local = String::from("cuivre");\n'
        '    &local\n'
        '}',
    correctAnswer:
        'local est une variable locale détruite à la fin de la fonction : retourner &local créerait une référence vers une mémoire déjà libérée.',
    explanation: 'local sort du scope à la fin de la fonction ; la référence retournée pointerait vers une donnée qui n\'existe plus.',
    detailedCorrection:
        'local est créée à l\'intérieur de cree_dangling et son scope se termine à la fermeture de la fonction. La ligne &local tente de retourner une référence vers cette donnée, qui sera détruite immédiatement après. C\'est exactement la définition d\'une dangling reference, et Rust la refuse à la compilation avec une erreur de lifetime. Pour corriger, il faudrait retourner la String elle-même (type de retour String, propriété transférée à l\'appelant) plutôt qu\'une référence &String.',
  ),
  Exercise(
    id: 'ex-l-5-3-1',
    type: ExerciseType.completerCode,
    levelId: 'niveau-5',
    title: 'Compléter une extraction de slice',
    prompt:
        'Complétez la ligne manquante pour que `debut` contienne les 5 premiers caractères de `phrase` sans copier la chaîne entière.',
    codeSnippet: 'fn main() {\n'
        '    let phrase = String::from("forge de cuivre");\n'
        '    let debut = _____________; // à compléter\n'
        '    println!("{}", debut);\n'
        '}',
    correctAnswer: '&phrase[0..5]',
    explanation: '&phrase[0..5] crée une slice référençant les 5 premiers octets de phrase, sans copie.',
    detailedCorrection:
        '&phrase[0..5] est la syntaxe de slicing : elle produit un &str qui référence les octets d\'index 0 à 4 inclus de phrase (5 exclu), soit "forge". Aucune allocation ni copie n\'est effectuée : debut pointe directement dans le buffer de phrase. Écrire phrase[0..5] sans le & ne compile pas (on ne peut pas manipuler une slice « nue », seulement une référence vers elle), et phrase.clone()[0..5] fonctionnerait mais copierait inutilement toute la chaîne.',
  ),
  Exercise(
    id: 'ex-l-5-3-2',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-5',
    title: 'Reconstituer un programme utilisant des slices',
    prompt: 'Remettez ces lignes dans le bon ordre pour obtenir un programme qui compile et affiche la somme des 3 premiers éléments.',
    orderedLines: const [
      'fn somme(valeurs: &[i32]) -> i32 {',
      '    valeurs.iter().sum()',
      '}',
      'fn main() {',
      '    let nombres = vec![1, 2, 3, 4, 5];',
      '    let total = somme(&nombres[0..3]);',
      '    println!("Total : {}", total);',
      '}',
    ],
    correctAnswer:
        'fn somme(valeurs: &[i32]) -> i32 {|    valeurs.iter().sum()|}|fn main() {|    let nombres = vec![1, 2, 3, 4, 5];|    let total = somme(&nombres[0..3]);|    println!("Total : {}", total);|}',
    explanation:
        'La fonction somme doit être définie avant d\'être appelée dans main, et la slice &nombres[0..3] doit être passée en argument.',
    detailedCorrection:
        'L\'ordre logique est : définir la fonction somme qui prend une slice &[i32] et retourne la somme de ses éléments via .iter().sum(), puis dans main créer le Vec, appeler somme en lui passant une slice des 3 premiers éléments (&nombres[0..3], indices 0 à 2), et enfin afficher le résultat (1+2+3=6). Inverser l\'ordre des déclarations à l\'intérieur de chaque fonction casserait soit la compilation (utiliser total avant sa déclaration), soit la logique (afficher avant de calculer).',
  ),
];
