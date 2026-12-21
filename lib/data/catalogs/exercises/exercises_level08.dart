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
    correctAnswer: 'unwrap_or prend une valeur déjà calculée, unwrap_or_else prend une closure évaluée seulement si l\'Option vaut None.',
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
    correctAnswer: 'Faux',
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
  Exercise(
    id: 'ex-l-8-3-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-8',
    title: 'Trouver l\'erreur : Display non implémenté',
    prompt: 'Ce code ne compile pas. Identifiez la ligne fautive et expliquez pourquoi.',
    codeSnippet: '#[derive(Debug)]\n'
        'struct ErreurValidation {\n'
        '    message: String,\n'
        '}\n'
        '\n'
        'fn valider(nom: &str) -> Result<(), ErreurValidation> {\n'
        '    if nom.is_empty() {\n'
        '        return Err(ErreurValidation { message: String::from("nom vide") });\n'
        '    }\n'
        '    Ok(())\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    if let Err(e) = valider("") {\n'
        '        println!("Erreur : {}", e);\n'
        '    }\n'
        '}',
    correctAnswer:
        'Ligne 14 : println!("Erreur : {}", e) utilise {} (Display) alors qu\'ErreurValidation ne dérive/n\'implémente que Debug, pas Display.',
    explanation:
        '{} exige le trait Display, que la struct ne possède pas ; seul {:?} (Debug) est disponible ici via derive.',
    detailedCorrection:
        'L\'erreur se situe à la ligne 14 : `println!("Erreur : {}", e)` utilise le format `{}`, '
        'qui nécessite que le type implémente le trait std::fmt::Display. Or, ErreurValidation ne '
        'dérive que Debug (ligne 1, #[derive(Debug)]) : Debug permet {:?}, pas {}. Le compilateur '
        'affiche une erreur du type « ErreurValidation doesn\'t implement std::fmt::Display ». '
        'Deux corrections possibles : remplacer {} par {:?} à la ligne 14 pour utiliser Debug '
        '(rapide, mais message technique), ou implémenter manuellement `impl fmt::Display for '
        'ErreurValidation { ... }` pour offrir un message clair à l\'utilisateur, ce qui est la '
        'solution recommandée pour une erreur destinée à être affichée.',
  ),
  Exercise(
    id: 'ex-l-8-3-2',
    type: ExerciseType.choisirType,
    levelId: 'niveau-8',
    title: 'Choisir le bon type : conversion via ?',
    prompt:
        'Une fonction retourne Result<i32, ErreurApp>. À l\'intérieur, on écrit `let n: i32 = texte.parse()?;` où parse() retourne Result<i32, ParseIntError>. Quel trait doit être implémenté pour que ce ? compile ?',
    choices: const [
      'Debug pour ParseIntError',
      'From<ParseIntError> for ErreurApp',
      'Clone pour ErreurApp',
      'Display pour i32',
    ],
    correctAnswer: 'From<ParseIntError> for ErreurApp',
    explanation:
        '? convertit automatiquement l\'erreur via From si les types d\'erreur diffèrent ; il faut donc un From<ParseIntError> for ErreurApp.',
    detailedCorrection:
        'La bonne réponse est From<ParseIntError> for ErreurApp. Quand ? rencontre une Err(e) '
        'dont le type (ici ParseIntError) diffère du type d\'erreur attendu par la fonction (ici '
        'ErreurApp), Rust tente de convertir automatiquement e via le trait From : il faut donc '
        'que `impl From<ParseIntError> for ErreurApp` existe. Debug pour ParseIntError (1re '
        'réponse) n\'a aucun rapport avec cette conversion. Clone pour ErreurApp (3e réponse) '
        'permettrait de dupliquer une ErreurApp mais ne convertit rien. Display pour i32 (4e '
        'réponse) concerne l\'affichage d\'un entier, sans rapport avec la propagation d\'erreur ici.',
  ),
  Exercise(
    id: 'ex-l-8-3-3',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-8',
    title: 'Comprendre une erreur : ? sans From compatible',
    prompt:
        'Ce code ne compile pas avec une erreur proche de « the trait `From<ParseIntError>` is not implemented for `String` » (ou similaire selon les versions). Expliquez pourquoi et proposez une correction.',
    codeSnippet: 'fn lire_double(texte: &str) -> Result<i32, String> {\n'
        '    let n: i32 = texte.parse()?;\n'
        '    Ok(n * 2)\n'
        '}',
    correctAnswer:
        'Utiliser .map_err(|e| e.to_string())? pour convertir explicitement ParseIntError en String avant le ?, ou changer le type d\'erreur de la fonction.',
    explanation:
        'texte.parse() retourne Result<i32, ParseIntError>, mais la fonction retourne '
        'Result<i32, String> : sans conversion, ? ne sait pas transformer une ParseIntError en '
        'String automatiquement (String n\'implémente pas From<ParseIntError>).',
    detailedCorrection:
        'Le problème vient du fait que `texte.parse::<i32>()` retourne un Result<i32, '
        'ParseIntError>, alors que la fonction lire_double retourne un Result<i32, String>. Pour '
        'que ? fonctionne, il faudrait que String implémente From<ParseIntError> — ce qui n\'est '
        'PAS le cas dans la bibliothèque standard (String n\'a pas ce From générique pour les '
        'erreurs de parsing). Le compilateur refuse donc de compiler. La correction la plus '
        'simple consiste à convertir explicitement l\'erreur avant le ? : `let n: i32 = '
        'texte.parse().map_err(|e| e.to_string())?;`, qui transforme la ParseIntError en un '
        'message String via .to_string() (disponible car ParseIntError implémente Display). Une '
        'alternative plus robuste serait de définir un vrai type d\'erreur personnalisé avec un '
        'impl From<ParseIntError> dédié, comme vu dans la leçon précédente.',
  ),
  Exercise(
    id: 'ex-l-8-3-4',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-8',
    title: 'Remettre en ordre : propager une recherche avec ok_or_else',
    prompt:
        'Remettez ces lignes dans l\'ordre pour obtenir une fonction qui cherche un produit dans une HashMap et retourne une erreur claire s\'il est absent.',
    orderedLines: const [
      'fn prix_produit(catalogue: &HashMap<&str, f64>, nom: &str) -> Result<f64, String> {',
      '    let prix = catalogue',
      '        .get(nom)',
      '        .ok_or_else(|| format!("produit inconnu : {nom}"))?;',
      '    Ok(*prix)',
      '}',
    ],
    correctAnswer:
        'fn prix_produit(catalogue: &HashMap<&str, f64>, nom: &str) -> Result<f64, String> {|    let prix = catalogue|        .get(nom)|        .ok_or_else(|| format!("produit inconnu : {nom}"))?;|    Ok(*prix)|}',
    explanation:
        'La signature doit annoncer un Result<f64, String> ; get(nom) cherche la clé, ok_or_else '
        'convertit l\'absence en erreur, et ? propage cette erreur avant de retourner Ok(*prix).',
    detailedCorrection:
        'L\'ordre logique est : (1) la signature de la fonction, qui annonce explicitement un '
        'retour Result<f64, String> — nécessaire pour pouvoir utiliser ? à l\'intérieur ; (2) '
        'l\'appel à catalogue.get(nom), qui retourne Option<&f64> ; (3) .ok_or_else(|| format!'
        '(...)) qui transforme cette Option en Result<&f64, String>, en ne construisant le '
        'message d\'erreur que si nécessaire ; (4) le ? final qui extrait la valeur si elle existe '
        'ou retourne immédiatement l\'erreur vers l\'appelant ; (5) Ok(*prix) qui déréférence et '
        'enveloppe la valeur trouvée en cas de succès. Inverser get et ok_or_else, ou placer le ? '
        'avant ok_or_else, ne compilerait pas : ok_or_else doit s\'appliquer sur l\'Option '
        'retournée par get avant que ? puisse agir sur le Result qui en résulte.',
  ),
];
