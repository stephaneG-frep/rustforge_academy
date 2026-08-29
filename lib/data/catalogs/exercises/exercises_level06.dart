import '../../../domain/models/exercise.dart';

final exercisesLevel06 = <Exercise>[
  Exercise(
    id: 'ex-l-6-1-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-6',
    title: 'Struct ou tuple struct ?',
    prompt: 'Quelle affirmation décrit correctement la différence entre une struct à champs nommés et une tuple struct ?',
    choices: const [
      'Une tuple struct ne peut contenir qu\'un seul champ, une struct classique peut en avoir plusieurs.',
      'Une struct à champs nommés accède à ses données par nom (.champ), une tuple struct y accède par position (.0, .1...).',
      'Les tuple structs n\'existent pas en Rust, seules les structs à champs nommés sont valides.',
      'Une tuple struct est identique à un tuple classique, ce n\'est qu\'une question de style d\'écriture.',
    ],
    correctAnswer: '1',
    explanation:
        'Les champs nommés se lisent par nom (.nom), ceux d\'une tuple struct par position (.0, .1...).',
    detailedCorrection:
        'La bonne réponse est la 2e proposition : une struct à champs nommés (`struct Utilisateur '
        '{ nom: String, age: u32 }`) s\'utilise avec `.nom` et `.age`, tandis qu\'une tuple struct '
        '(`struct Point(f64, f64);`) s\'utilise avec `.0` et `.1`. La 1re proposition est fausse : '
        'une tuple struct peut avoir plusieurs champs (Point(f64, f64) en a deux). La 3e est '
        'fausse : les tuple structs existent bel et bien en Rust, elles sont même très utilisées '
        '(ex. Point(f64, f64), Meters(f64)). La 4e est fausse : une tuple struct crée un nouveau '
        'type distinct (nominal), alors qu\'un tuple (f64, f64) reste un type anonyme structurel — '
        'ce ne sont pas interchangeables pour le compilateur.',
  ),
  Exercise(
    id: 'ex-l-6-1-2',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-6',
    title: 'Prédire la sortie : méthodes et fonction associée',
    prompt: 'Que va afficher ce programme ?',
    codeSnippet: 'struct Compteur {\n'
        '    valeur: i32,\n'
        '}\n'
        '\n'
        'impl Compteur {\n'
        '    fn new() -> Self {\n'
        '        Compteur { valeur: 0 }\n'
        '    }\n'
        '\n'
        '    fn incrementer(&mut self, pas: i32) {\n'
        '        self.valeur += pas;\n'
        '    }\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let mut c = Compteur::new();\n'
        '    c.incrementer(3);\n'
        '    c.incrementer(4);\n'
        '    println!("{}", c.valeur);\n'
        '}',
    correctAnswer: '7',
    explanation:
        'Compteur::new() initialise valeur à 0, puis deux appels à incrementer ajoutent 3 puis 4, '
        'soit 0 + 3 + 4 = 7.',
    detailedCorrection:
        'new() crée un Compteur avec valeur: 0. Le premier appel incrementer(3) porte valeur à 3 '
        '(0 + 3). Le second appel incrementer(4) porte valeur à 7 (3 + 4). println! affiche donc '
        '7. Une erreur fréquente serait de répondre 3 (en oubliant le deuxième appel) ou 12 (en '
        'multipliant au lieu d\'additionner) : incrementer utilise +=, une addition cumulative, pas '
        'une multiplication.',
  ),
  Exercise(
    id: 'ex-l-6-2-1',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-6',
    title: 'Option<T> et valeurs nulles',
    prompt: 'Vrai ou faux : en Rust, une variable de type i32 peut valoir None si on ne lui a pas encore assigné de valeur.',
    choices: const ['Vrai', 'Faux'],
    correctAnswer: '1',
    explanation: 'i32 n\'est pas un type « nullable » : seule une valeur de type Option<i32> peut valoir None.',
    detailedCorrection:
        'C\'est faux. En Rust, un i32 est toujours un vrai nombre entier : il n\'existe aucune '
        'valeur « vide » ou « nulle » pour ce type, le compilateur exige d\'ailleurs qu\'une '
        'variable soit initialisée avant d\'être lue. Pour représenter « peut-être un nombre, '
        'peut-être rien », il faut explicitement utiliser le type Option<i32>, dont les deux '
        'seules valeurs possibles sont Some(un_nombre) ou None. C\'est une différence fondamentale '
        'avec des langages où n\'importe quelle variable peut être null : en Rust, l\'absence de '
        'valeur doit être annoncée dans le type lui-même.',
  ),
  Exercise(
    id: 'ex-l-6-2-2',
    type: ExerciseType.completerCode,
    levelId: 'niveau-6',
    title: 'Compléter un match exhaustif',
    prompt: 'Complétez le match ci-dessous pour qu\'il traite les trois variantes de Feu et compile sans erreur.',
    codeSnippet: 'enum Feu {\n'
        '    Rouge,\n'
        '    Orange,\n'
        '    Vert,\n'
        '}\n'
        '\n'
        'fn conseil(f: Feu) -> &\'static str {\n'
        '    match f {\n'
        '        Feu::Rouge => "Stop",\n'
        '        // TODO : compléter les cas Orange et Vert\n'
        '    }\n'
        '}',
    correctAnswer: 'Feu::Orange => "Ralentir",|Feu::Vert => "Avancer",',
    explanation:
        'Il faut ajouter un bras pour chaque variante restante, sinon le match n\'est pas exhaustif et ne compile pas.',
    detailedCorrection:
        'La solution consiste à ajouter `Feu::Orange => "Ralentir",` et `Feu::Vert => "Avancer",` '
        '(ou tout texte cohérent). Le compilateur Rust exige qu\'un match couvre toutes les '
        'variantes possibles de l\'enum : ici Feu a trois variantes (Rouge, Orange, Vert), donc il '
        'faut exactement trois bras (ou un bras générique _ en plus). Oublier Vert, par exemple, '
        'déclencherait une erreur de compilation du type « non-exhaustive patterns: `Feu::Vert` '
        'not covered », précisément pour éviter qu\'un cas soit traité par accident de façon '
        'incorrecte ou pas traité du tout.',
  ),
];
