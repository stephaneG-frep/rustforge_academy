import '../../../domain/models/exercise.dart';

final exercisesLevel07 = <Exercise>[
  Exercise(
    id: 'ex-l-7-1-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-7',
    title: 'Trouver l\'erreur : Vec non mutable',
    prompt: 'Ce code ne compile pas. Identifiez la ligne fautive et expliquez pourquoi.',
    codeSnippet: 'fn main() {\n'
        '    let notes = vec![10, 12, 14];\n'
        '    notes.push(16);\n'
        '    println!("{:?}", notes);\n'
        '}',
    correctAnswer: 'Ligne 2 : let notes = vec![...] doit être let mut notes = vec![...]',
    explanation: 'push modifie le Vec ; il faut donc le déclarer mutable avec mut.',
    detailedCorrection:
        'L\'erreur se situe à la ligne 2 : `let notes = vec![10, 12, 14];` déclare notes comme '
        'immuable par défaut (comme toute variable en Rust). Or, à la ligne 3, '
        '`notes.push(16);` tente de modifier le Vec en lui ajoutant un élément. Le compilateur '
        'refuse cette modification et affiche une erreur du type « cannot borrow `notes` as '
        'mutable, as it is not declared as mutable ». La correction consiste à écrire `let mut '
        'notes = vec![10, 12, 14];` pour autoriser explicitement les modifications ultérieures.',
  ),
  Exercise(
    id: 'ex-l-7-1-2',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-7',
    title: 'Remettre en ordre : construire une String pas à pas',
    prompt: 'Remettez ces lignes dans l\'ordre pour construire la chaîne "Bonjour, RustForge !" puis l\'afficher.',
    orderedLines: const [
      'let mut message = String::from("Bonjour");',
      'message.push_str(", RustForge");',
      'message.push(\'!\');',
      'println!("{}", message);',
    ],
    correctAnswer:
        'let mut message = String::from("Bonjour");|message.push_str(", RustForge");|message.push(\'!\');|println!("{}", message);',
    explanation:
        'On construit la String étape par étape : création, puis push_str pour une chaîne, puis '
        'push pour un seul caractère, enfin affichage.',
    detailedCorrection:
        'L\'ordre logique est : (1) créer la String de base avec String::from("Bonjour") — il '
        'faut mut car on va la modifier ensuite ; (2) ajouter la suite du texte avec '
        'push_str(", RustForge") qui prend une &str ; (3) ajouter le point d\'exclamation final '
        'avec push(\'!\') qui prend un seul char (guillemets simples, pas doubles) ; (4) afficher '
        'le résultat avec println!. Inverser push et push_str fonctionnerait syntaxiquement mais '
        'ne produirait pas la phrase attendue dans le bon ordre ; appeler println! avant les push '
        'afficherait un message incomplet ("Bonjour" seul).',
  ),
  Exercise(
    id: 'ex-l-7-2-1',
    type: ExerciseType.choisirType,
    levelId: 'niveau-7',
    title: 'Choisir le bon type : que retourne or_insert ?',
    prompt: 'Dans `let compte = carte.entry(cle).or_insert(0);`, quel est le type de compte si carte est une HashMap<String, i32> ?',
    choices: const ['i32', '&mut i32', 'Option<i32>', 'String'],
    correctAnswer: '1',
    explanation:
        'or_insert retourne une référence mutable vers la valeur (existante ou tout juste insérée), pas la valeur elle-même.',
    detailedCorrection:
        'La bonne réponse est &mut i32. entry(cle) renvoie une « vue » sur l\'emplacement de la '
        'clé dans la map ; or_insert(0) garantit qu\'une valeur existe à cet emplacement (en '
        'l\'insérant à 0 si besoin) puis retourne une référence mutable directement vers cette '
        'valeur, pour permettre de la modifier sur place (par exemple avec *compte += 1). Ce '
        'n\'est donc pas i32 (ce serait une copie, inutile pour modifier la map), ni Option<i32> '
        '(get(&cle) renverrait ça, mais pas entry().or_insert()), ni String (ça n\'a aucun rapport '
        'avec le type de valeur de cette HashMap, qui est i32).',
  ),
  Exercise(
    id: 'ex-l-7-2-2',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-7',
    title: 'Comprendre une erreur : collect sans type',
    prompt:
        'Ce code ne compile pas et produit l\'erreur « type annotations needed for `Vec<_>` » (ou similaire). Expliquez pourquoi et proposez une correction.',
    codeSnippet: 'fn main() {\n'
        '    let notes = vec![12, 7, 18, 9];\n'
        '    let admis = notes.iter().filter(|&&n| n >= 10).collect();\n'
        '    println!("{:?}", admis);\n'
        '}',
    correctAnswer:
        'Ajouter une annotation de type, ex. let admis: Vec<&i32> = notes.iter().filter(...).collect();',
    explanation:
        'collect() est générique : sans indication, le compilateur ne peut pas déduire dans quel type de collection ranger les résultats.',
    detailedCorrection:
        'collect() peut construire de nombreux types de collections (Vec, HashSet, String, '
        'HashMap...) selon le contexte : c\'est une méthode générique sur le type de retour '
        'attendu. Ici, rien n\'indique quel type choisir : la variable admis n\'a pas '
        'd\'annotation, et println!("{:?}", admis) ne contraint pas non plus le type. Le '
        'compilateur ne peut donc pas déduire s\'il faut produire un Vec<&i32>, un HashSet<&i32>, '
        'etc., et refuse de deviner. La correction consiste à annoter explicitement le type, par '
        'exemple `let admis: Vec<&i32> = notes.iter().filter(|&&n| n >= 10).collect();`, ou à '
        'utiliser la syntaxe turbofish `collect::<Vec<&i32>>()`. Une fois l\'un des deux ajouté, '
        'le compilateur sait précisément quoi construire.',
  ),
];
