import '../../../domain/models/exercise.dart';

final exercisesLevel18 = <Exercise>[
  Exercise(
    id: 'ex-l-18-1-1',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-18',
    title: 'Comprendre une erreur liée à un pointeur brut',
    prompt: 'Ce code ne compile pas. Le compilateur affiche : error[E0133]: dereference of raw pointer is unsafe and requires unsafe function or block. Expliquez pourquoi cette erreur apparaît, et corrigez le code.',
    codeSnippet:
        'fn main() {\n'
        '    let valeur = 42;\n'
        '    let pointeur: *const i32 = &valeur;\n'
        '\n'
        '    println!("Valeur : {}", *pointeur);\n'
        '}',
    correctAnswer:
        'Il faut entourer *pointeur d\'un bloc unsafe { ... } : déréférencer un pointeur brut (*const T ou '
        '*mut T) fait partie des opérations que le compilateur refuse en dehors d\'un bloc unsafe, car il ne '
        'peut garantir que le pointeur est valide, aligné et non pendouillant.',
    explanation: 'Créer un pointeur brut est sûr, mais le DÉRÉFÉRENCER exige toujours un bloc unsafe, car le compilateur ne peut plus vérifier sa validité.',
    detailedCorrection:
        'L\'erreur E0133 apparaît précisément parce que la ligne println!("Valeur : {}", *pointeur); '
        'déréférence un pointeur brut (*pointeur) en dehors de tout bloc unsafe. Contrairement à une '
        'référence classique (&i32), un pointeur brut (*const i32) n\'offre AUCUNE garantie vérifiée par le '
        'compilateur : il pourrait être nul, non aligné, ou pointer vers de la mémoire déjà libérée. Le '
        'compilateur exige donc explicitement un bloc unsafe { ... } autour du déréférencement, pour que le '
        'développeur atteste manuellement que ces conditions sont respectées ici. Important : ajouter unsafe '
        'ne « corrige » rien par magie et ne désactive PAS le borrow checker sur le reste du code — cela '
        'indique simplement au compilateur que VOUS, le développeur, garantissez que ce déréférencement '
        'précis est valide (le pointeur vient bien de &valeur, qui est vivant et aligné, donc c\'est '
        'effectivement sûr ici). Le code corrigé est : unsafe { println!("Valeur : {}", *pointeur); }. Une '
        'erreur fréquente serait de mettre unsafe sur toute la fonction main() « pour être sûr » : il vaut '
        'mieux limiter le bloc unsafe strictement à la ligne qui en a besoin, pour que le code reste lisible '
        'et que la zone à auditer en cas de bug reste la plus petite possible.',
  ),
  Exercise(
    id: 'ex-l-18-1-2',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-18',
    title: 'Prédire la sortie d\'un appel FFI',
    prompt: 'Que va afficher ce programme sur la sortie standard ?',
    codeSnippet:
        'extern "C" {\n'
        '    fn abs(entree: i32) -> i32;\n'
        '}\n'
        '\n'
        '#[no_mangle]\n'
        'pub extern "C" fn double(valeur: i32) -> i32 {\n'
        '    valeur * 2\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let a = unsafe { abs(-7) };\n'
        '    let b = double(a);\n'
        '    println!("a = {}, b = {}", a, b);\n'
        '}',
    choices: const [
      'a = -7, b = -14',
      'a = 7, b = 14',
      'Erreur de compilation : abs n\'existe pas',
      'a = 7, b = 7',
    ],
    correctAnswer: '1',
    explanation:
        'abs(-7) renvoie 7 (valeur absolue), puis double(7) renvoie 14.',
    detailedCorrection:
        'La réponse correcte est B (index 1) : a = 7, b = 14. abs est la fonction C standard de la libc qui '
        'calcule la valeur absolue d\'un entier : abs(-7) vaut 7 (l\'appel est licite car il est fait à '
        'l\'intérieur d\'un bloc unsafe, obligatoire pour toute fonction déclarée dans un bloc extern "C"). '
        'Ensuite double(a) est un appel à une fonction Rust normale (elle est aussi exposée en extern "C" '
        'avec #[no_mangle] pour être appelable depuis du code C, mais l\'appeler depuis du Rust ne nécessite '
        'PAS unsafe, car son corps est du Rust classique dont les garanties sont vérifiées normalement) : '
        'double(7) vaut 14. La réponse A serait correcte si on avait oublié d\'appliquer abs() (valeur '
        'absolue), en gardant -7 tel quel. La réponse C est fausse : le bloc extern "C" est une déclaration '
        'parfaitement valide en Rust dès lors que la fonction existe réellement dans la libc liée au '
        'programme, donc pas d\'erreur de compilation ici. La réponse D est fausse : elle applique deux fois '
        'abs (donnant 7 sans le doubler), un contresens sur ce que fait double().',
  ),
  Exercise(
    id: 'ex-l-18-2-1',
    type: ExerciseType.completerCode,
    levelId: 'niveau-18',
    title: 'Compléter une macro déclarative récursive',
    prompt: 'Cette macro min_de! doit renvoyer le plus petit de N nombres, en se rappelant elle-même récursivement. Complétez la ligne manquante (____) pour gérer le cas récursif (plus d\'un argument).',
    codeSnippet:
        'macro_rules! min_de {\n'
        '    (\$premier:expr) => { \$premier };\n'
        '    (\$premier:expr, \$(\$reste:expr),+) => {\n'
        '        {\n'
        '            let min_reste = ____;\n'
        '            if \$premier < min_reste { \$premier } else { min_reste }\n'
        '        }\n'
        '    };\n'
        '}',
    correctAnswer: 'min_de!(\$(\$reste),+)',
    explanation: 'Le cas récursif rappelle la macro sur le reste des arguments (\$(\$reste),+) pour calculer le minimum des éléments restants, puis le compare au premier.',
    detailedCorrection:
        'La ligne manquante est min_de!(\$(\$reste),+) : c\'est un appel récursif de la macro elle-même sur '
        'tous les arguments capturés par la répétition \$(\$reste:expr),+ (c\'est-à-dire tous les arguments '
        'SAUF le premier). Ce motif suit exactement la même logique qu\'une fonction récursive classique : un '
        'cas de base ((\$premier:expr) => { \$premier }, un seul argument, on le retourne tel quel) et un cas '
        'récursif qui réduit le problème (ici, on compare \$premier au minimum de TOUS les autres, calculé en '
        'rappelant min_de! sur le reste de la liste). À la compilation, min_de!(8, 3, 9, 1) s\'étend ainsi en '
        'cascade : comparer 8 au minimum de (3, 9, 1), qui lui-même compare 3 au minimum de (9, 1), et ainsi '
        'de suite jusqu\'au cas de base min_de!(1) qui retourne simplement 1. Une erreur fréquente serait '
        'd\'écrire min_de!(\$reste) sans les \$(...) de répétition : cela ne compile pas, car \$reste capture '
        'PLUSIEURS expressions (une répétition), et il faut donc répéter \$(...) correctement pour les '
        'réinjecter toutes dans l\'appel récursif.',
  ),
  Exercise(
    id: 'ex-l-18-2-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-18',
    title: 'Les trois formes de macros procédurales',
    prompt: 'Parmi les affirmations suivantes sur les macros procédurales, laquelle est correcte ?',
    choices: const [
      'Il n\'existe qu\'une seule forme de macro procédurale : les macros derive comme #[derive(Debug)].',
      'Une macro procédurale reçoit et produit un TokenStream, et peut prendre la forme d\'une macro derive, d\'une macro attribut, ou d\'une macro de type fonction.',
      'Les macros procédurales s\'exécutent au moment de l\'exécution du programme final, comme des fonctions normales.',
      '#[derive(Clone)] écrit littéralement le code source de l\'implémentation dans le fichier .rs d\'origine, visible par un simple Ctrl+F.',
    ],
    correctAnswer: '1',
    explanation: 'Il existe trois formes de macros procédurales (derive, attribut, fonction-like), toutes basées sur une transformation de TokenStream en TokenStream réalisée à la compilation.',
    detailedCorrection:
        'La réponse correcte est B (index 1). Rust distingue trois formes de macros procédurales, toutes '
        'définies dans un crate spécial (proc-macro = true) et manipulant un TokenStream en entrée pour '
        'produire un TokenStream en sortie : les macros derive (#[derive(MonTrait)]), les macros attribut '
        '(#[mon_attribut]) et les macros de type fonction (mon_macro!(...)). La réponse A est fausse : les '
        'macros derive ne sont qu\'UNE des trois formes, pas la seule. La réponse C est fausse : toute macro, '
        'procédurale ou déclarative, s\'exécute intégralement À LA COMPILATION pour générer du code source '
        'Rust supplémentaire — il ne reste plus aucune trace de la macro elle-même dans le binaire final '
        'compilé, seulement le code qu\'elle a généré. La réponse D est fausse : le code généré par '
        '#[derive(Clone)] n\'est PAS écrit dans votre fichier .rs source (rien à chercher au Ctrl+F) ; il est '
        'généré en mémoire lors de la compilation et injecté directement dans l\'arbre syntaxique compilé — '
        'pour le voir, il faut un outil dédié comme cargo expand.',
  ),
];
