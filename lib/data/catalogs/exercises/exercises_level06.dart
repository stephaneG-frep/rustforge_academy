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
    correctAnswer: 'Une struct à champs nommés accède à ses données par nom (.champ), une tuple struct y accède par position (.0, .1...).',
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
    correctAnswer: 'Faux',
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
  Exercise(
    id: 'ex-l-6-3-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-6',
    title: 'Trouver l\'erreur : clone oublié avant ..',
    prompt: 'Ce code ne compile pas. Identifiez la ligne fautive et expliquez pourquoi.',
    codeSnippet: '#[derive(Debug)]\n'
        'struct Config {\n'
        '    nom: String,\n'
        '    plein_ecran: bool,\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let defaut = Config { nom: String::from("standard"), plein_ecran: false };\n'
        '    let mode_jeu = Config { plein_ecran: true, ..defaut };\n'
        '    println!("{:?} et {:?}", defaut, mode_jeu);\n'
        '}',
    correctAnswer:
        'Ligne 10 : println!("{:?} et {:?}", defaut, mode_jeu) utilise defaut après que son champ nom a été déplacé (move) par ..defaut à la ligne 9.',
    explanation:
        '..defaut déplace le champ nom (String, non-Copy) hors de defaut ; defaut est donc '
        'partiellement invalide pour toute utilisation ultérieure de ce champ.',
    detailedCorrection:
        'Le problème vient de la ligne 9 : `Config { plein_ecran: true, ..defaut }` construit '
        'mode_jeu en copiant plein_ecran (un bool, type Copy) mais en DÉPLAÇANT nom (un String, '
        'qui n\'implémente pas Copy) hors de defaut. À partir de cet instant, defaut est '
        'partiellement invalide : son champ nom n\'existe plus. La ligne 10 tente pourtant de '
        'réafficher defaut en entier avec {:?}, ce qui échoue à la compilation avec une erreur du '
        'type « borrow of partially moved value: `defaut` ». Pour corriger, il faudrait soit '
        'dériver Clone sur Config et écrire ..defaut.clone(), soit réorganiser le code pour '
        'afficher defaut avant de créer mode_jeu.',
  ),
  Exercise(
    id: 'ex-l-6-3-2',
    type: ExerciseType.choisirType,
    levelId: 'niveau-6',
    title: 'Choisir le bon type : constante associée',
    prompt:
        'Dans `impl Rectangle { const AIRE_MAXIMALE: f64 = 10_000.0; }`, quel est le type de l\'expression Rectangle::AIRE_MAXIMALE ?',
    choices: const ['f64', 'Rectangle', '&f64', 'Option<f64>'],
    correctAnswer: 'f64',
    explanation:
        'AIRE_MAXIMALE est déclarée avec le type f64 ; y accéder via Rectangle::AIRE_MAXIMALE renvoie directement une valeur de ce type.',
    detailedCorrection:
        'La bonne réponse est f64. La déclaration `const AIRE_MAXIMALE: f64 = 10_000.0;` fixe '
        'explicitement le type de la constante à f64. Y accéder avec `Rectangle::AIRE_MAXIMALE` '
        '(via le type, pas une instance) renvoie directement cette valeur f64, pas une instance de '
        'Rectangle (2e réponse, qui confond la constante avec le type qui la porte), pas une '
        'référence &f64 (3e réponse : une constante associée n\'est pas empruntée, elle est '
        'directement accessible par valeur, les f64 étant de toute façon Copy), et pas un '
        'Option<f64> (4e réponse : rien dans la déclaration n\'indique une possible absence de '
        'valeur, contrairement à Option<T>).',
  ),
  Exercise(
    id: 'ex-l-6-3-3',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-6',
    title: 'Remettre en ordre : impl sur un enum',
    prompt: 'Remettez ces lignes dans l\'ordre pour définir un enum Direction avec une méthode opposee() et l\'utiliser dans main.',
    orderedLines: const [
      'enum Direction {',
      '    Nord,',
      '    Sud,',
      '}',
      'impl Direction {',
      '    fn opposee(&self) -> Direction {',
      '        match self {',
      '            Direction::Nord => Direction::Sud,',
      '            Direction::Sud => Direction::Nord,',
      '        }',
      '    }',
      '}',
      'fn main() {',
      '    let d = Direction::Nord.opposee();',
      '}',
    ],
    correctAnswer:
        'enum Direction {|    Nord,|    Sud,|}|impl Direction {|    fn opposee(&self) -> Direction {|        match self {|            Direction::Nord => Direction::Sud,|            Direction::Sud => Direction::Nord,|        }|    }|}|fn main() {|    let d = Direction::Nord.opposee();|}',
    explanation:
        'L\'enum doit être défini avant son impl, qui doit lui-même précéder son utilisation dans main.',
    detailedCorrection:
        'L\'ordre logique impose de : (1) définir l\'enum Direction et ses variantes ; (2) écrire '
        'le bloc impl Direction contenant la méthode opposee, qui utilise match self pour '
        'retourner la variante opposée de façon exhaustive (Nord -> Sud, Sud -> Nord) ; (3) enfin '
        'utiliser cette méthode dans main via Direction::Nord.opposee(). Écrire impl Direction '
        'avant la définition de l\'enum, ou appeler opposee() dans main avant que la méthode soit '
        'définie, ne compilerait pas forcément à cause de l\'ordre : en Rust, l\'ordre des '
        'déclarations au sein d\'un même module n\'a en réalité pas d\'importance stricte pour le '
        'compilateur (contrairement à certains langages), mais respecter cet ordre logique (type, '
        'puis comportement, puis usage) reste la convention de lisibilité universellement adoptée.',
  ),
  Exercise(
    id: 'ex-l-6-3-4',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-6',
    title: 'Comprendre une erreur : move partiel via ..',
    prompt:
        'Ce code ne compile pas avec une erreur proche de « borrow of partially moved value: `config` ». Expliquez pourquoi et proposez une correction.',
    codeSnippet: '#[derive(Debug)]\n'
        'struct Config {\n'
        '    nom: String,\n'
        '    largeur: u32,\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let config = Config { nom: String::from("jeu"), largeur: 1920 };\n'
        '    let Config { nom, .. } = config;\n'
        '    println!("{} - {:?}", nom, config);\n'
        '}',
    correctAnswer:
        'Retirer l\'usage de config dans son ensemble après la déstructuration : afficher config.largeur séparément plutôt que {:?} sur config entier.',
    explanation:
        'let Config { nom, .. } = config; déplace nom hors de config ; réutiliser ensuite config '
        'comme un tout (ici via {:?} qui a besoin de tous les champs) échoue car config est '
        'partiellement déplacé.',
    detailedCorrection:
        'La déstructuration `let Config { nom, .. } = config;` déplace (move) le champ nom, de '
        'type String (non-Copy), hors de la variable config. À ce stade, config est considéré '
        'comme « partiellement déplacé » : Rust autorise encore d\'accéder individuellement aux '
        'champs qui n\'ont pas été déplacés (ici, config.largeur resterait utilisable seul, car '
        'u32 est Copy), mais interdit d\'utiliser config comme un tout — par exemple pour un '
        'affichage {:?} qui nécessite d\'emprunter (ou lire) l\'intégralité de la struct, y '
        'compris le champ nom qui n\'existe plus. D\'où l\'erreur « borrow of partially moved '
        'value: `config` ». La correction la plus simple consiste à n\'accéder qu\'aux champs '
        'individuels restants (config.largeur) plutôt qu\'à config entier, ou à restructurer le '
        'code pour effectuer tous les affichages nécessitant le nom AVANT la déstructuration partielle.',
  ),
];
