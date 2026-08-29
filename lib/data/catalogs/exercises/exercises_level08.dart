import '../../../domain/models/exercise.dart';

final exercisesLevel08 = <Exercise>[
  Exercise(
    id: 'ex-l-8-1-1',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-8',
    title: 'Mini-problème : éviter un panic',
    prompt:
        'La fonction suivante panique si le Vec est vide. Réécrivez-la pour qu\'elle retourne 0 dans ce cas, sans jamais paniquer.',
    codeSnippet: 'fn premiere_note(notes: &Vec<i32>) -> i32 {\n'
        '    notes[0]\n'
        '}',
    correctAnswer: 'fn premiere_note(notes: &Vec<i32>) -> i32 {\n    *notes.first().unwrap_or(&0)\n}',
    explanation:
        'first() retourne Option<&i32> ; unwrap_or(&0) fournit un repli sûr sans jamais paniquer, même sur un Vec vide.',
    detailedCorrection:
        'Le code original `notes[0]` panique si le Vec est vide, car l\'indexation directe ne '
        'vérifie pas les limites au moment de la compilation. La correction consiste à utiliser '
        'une méthode sûre : `notes.first()` retourne Option<&i32> (Some(&valeur) si le Vec a au '
        'moins un élément, None sinon), puis `.unwrap_or(&0)` fournit une référence de repli vers '
        '0 si l\'Option vaut None, avant de la déréférencer avec *. Une solution équivalente '
        'utiliserait match ou if let, mais unwrap_or est ici la plus concise pour un simple '
        'défaut fixe. Dans tous les cas, l\'idée clé est de ne plus jamais indexer directement un '
        'Vec dont la non-vacuité n\'est pas garantie.',
  ),
  Exercise(
    id: 'ex-l-8-1-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-8',
    title: 'unwrap_or vs unwrap_or_else',
    prompt: 'Quelle affirmation est correcte à propos de unwrap_or et unwrap_or_else sur un Option<T> ?',
    choices: const [
      'Les deux méthodes évaluent systématiquement leur argument, que l\'Option soit Some ou None.',
      'unwrap_or prend une valeur déjà calculée, unwrap_or_else prend une closure évaluée seulement si l\'Option vaut None.',
      'unwrap_or panique si l\'Option vaut None, contrairement à unwrap_or_else.',
      'unwrap_or et unwrap_or_else ne fonctionnent que sur Result<T, E>, jamais sur Option<T>.',
    ],
    correctAnswer: '1',
    explanation:
        'unwrap_or_else n\'évalue sa closure que si nécessaire (évaluation paresseuse), '
        'contrairement à unwrap_or dont l\'argument est déjà une valeur.',
    detailedCorrection:
        'La bonne réponse est la 2e : `unwrap_or(valeur)` attend une valeur déjà calculée, '
        'utilisée directement si l\'Option est None — cette valeur est donc toujours évaluée, '
        'même si l\'Option est Some (ce qui peut être un défaut si son calcul est coûteux). '
        '`unwrap_or_else(|| calcul())` attend une closure, qui n\'est appelée que si l\'Option '
        'vaut réellement None : c\'est une évaluation paresseuse, plus efficace pour un défaut '
        'coûteux à calculer. La 1re proposition est fausse pour unwrap_or_else justement grâce à '
        'cette paresse. La 3e est fausse : aucune des deux méthodes ne panique jamais, c\'est '
        'justement leur intérêt face à unwrap(). La 4e est fausse : ces deux méthodes existent '
        'aussi bien sur Option<T> que sur Result<T, E>.',
  ),
  Exercise(
    id: 'ex-l-8-2-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-8',
    title: 'Prédire la sortie : Result et match',
    prompt: 'Que va afficher ce programme, ligne par ligne ?',
    codeSnippet: 'fn diviser(a: i32, b: i32) -> Result<i32, String> {\n'
        '    if b == 0 {\n'
        '        return Err(String::from("division par zéro"));\n'
        '    }\n'
        '    Ok(a / b)\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    match diviser(20, 4) {\n'
        '        Ok(r) => println!("OK: {r}"),\n'
        '        Err(e) => println!("ERR: {e}"),\n'
        '    }\n'
        '\n'
        '    match diviser(20, 0) {\n'
        '        Ok(r) => println!("OK: {r}"),\n'
        '        Err(e) => println!("ERR: {e}"),\n'
        '    }\n'
        '}',
    correctAnswer: 'OK: 5\nERR: division par zéro',
    explanation:
        'diviser(20, 4) réussit et retourne Ok(5) ; diviser(20, 0) échoue et retourne Err("division par zéro").',
    detailedCorrection:
        'Le premier appel diviser(20, 4) : b vaut 4, différent de 0, donc la fonction retourne '
        'Ok(20 / 4) = Ok(5). Le match correspondant affiche donc "OK: 5". Le second appel '
        'diviser(20, 0) : b vaut 0, la condition if b == 0 est vraie, donc la fonction retourne '
        'immédiatement Err(String::from("division par zéro")) sans jamais atteindre Ok(a / b) — ce '
        'qui évite d\'ailleurs une division par zéro qui, sur des entiers, provoquerait '
        'normalement un panic. Le match correspondant affiche donc "ERR: division par zéro". Le '
        'résultat final est donc deux lignes : "OK: 5" puis "ERR: division par zéro".',
  ),
  Exercise(
    id: 'ex-l-8-2-2',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-8',
    title: 'Vrai ou faux : l\'opérateur ?',
    prompt: 'Vrai ou faux : on peut utiliser l\'opérateur ? dans n\'importe quelle fonction, quel que soit son type de retour.',
    choices: const ['Vrai', 'Faux'],
    correctAnswer: '1',
    explanation:
        'L\'opérateur ? exige que la fonction englobante retourne un Result (ou Option) compatible avec l\'erreur propagée.',
    detailedCorrection:
        'C\'est faux. L\'opérateur ? ne peut être utilisé que dans une fonction dont le type de '
        'retour est lui-même un Result<T, E> (ou un Option<T>) compatible avec ce qui est '
        'propagé. Par exemple, on ne peut pas écrire `valeur.parse()?` à l\'intérieur d\'une '
        'fonction qui retourne i32 directement : le compilateur refuse, car il ne saurait pas '
        'quoi faire de l\'erreur potentielle en cas d\'échec (il n\'y a pas de « case Err » '
        'possible dans le type de retour). Pour utiliser ? dans une fonction, il faut donc que sa '
        'signature prévoie explicitement la possibilité d\'un échec, via -> Result<T, E> ou -> '
        'Option<T> (ou, cas particulier, fn main() -> Result<(), E>).',
  ),
];
