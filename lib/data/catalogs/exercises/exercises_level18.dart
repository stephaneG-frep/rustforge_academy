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
    correctAnswer: 'Une macro procédurale reçoit et produit un TokenStream, et peut prendre la forme d\'une macro derive, d\'une macro attribut, ou d\'une macro de type fonction.',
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
  Exercise(
    id: 'ex-l-18-3-1',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-18',
    title: 'Sécuriser un appel unsafe fn',
    prompt: 'Cette fonction interne est marquée unsafe fn car elle suppose que l\'indice donné est valide. Expliquez pourquoi la fonction publique moyenne_deux_premiers ci-dessous est sûre à appeler, même si elle utilise unsafe en interne.',
    codeSnippet:
        'unsafe fn element_sans_verification(valeurs: &[i32], indice: usize) -> i32 {\n'
        '    unsafe { *valeurs.get_unchecked(indice) }\n'
        '}\n'
        '\n'
        'pub fn moyenne_deux_premiers(valeurs: &[i32]) -> Option<i32> {\n'
        '    if valeurs.len() < 2 {\n'
        '        return None;\n'
        '    }\n'
        '    // SAFETY: on vient de verifier que valeurs contient au moins 2 elements.\n'
        '    let a = unsafe { element_sans_verification(valeurs, 0) };\n'
        '    let b = unsafe { element_sans_verification(valeurs, 1) };\n'
        '    Some((a + b) / 2)\n'
        '}',
    correctAnswer:
        'moyenne_deux_premiers est sûre car elle vérifie explicitement la précondition (valeurs.len() < 2 '
        'renvoie None avant tout appel unsafe) : au moment où element_sans_verification est appelée avec les '
        'indices 0 et 1, le slice contient garanti au moins 2 éléments, donc aucun accès hors limites n\'est possible.',
    explanation: 'La fonction publique vérifie la précondition exigée par la fonction unsafe interne AVANT de l\'appeler, ce qui rend l\'API externe totalement sûre malgré l\'usage interne d\'unsafe.',
    detailedCorrection:
        'Le principe est celui de l\'encapsulation d\'un contrat unsafe derrière une API publique sûre. '
        'element_sans_verification est unsafe car elle utilise get_unchecked, qui ne vérifie PAS que l\'indice '
        'est dans les limites du slice : l\'appeler avec un indice invalide est un comportement indéfini. '
        'Cependant, moyenne_deux_premiers, elle-même une fonction SÛRE (pas de mot-clé unsafe dans sa '
        'signature), commence par vérifier valeurs.len() < 2 et retourne None immédiatement si cette condition '
        'est vraie. Cela signifie que les deux appels ultérieurs à element_sans_verification(valeurs, 0) et '
        'element_sans_verification(valeurs, 1) ne peuvent être atteints QUE si valeurs.len() >= 2 est garanti '
        '— la précondition de la fonction unsafe est donc toujours respectée au moment de l\'appel. C\'est '
        'exactement l\'idiome recommandé en Rust : borner rigoureusement l\'usage d\'unsafe à l\'intérieur d\'une '
        'fonction, puis exposer publiquement une API sûre qui vérifie tout ce qu\'il faut avant d\'atteindre le '
        'code unsafe, de sorte qu\'aucun appelant externe ne puisse jamais déclencher de comportement indéfini via cette API publique.',
  ),
  Exercise(
    id: 'ex-l-18-3-2',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-18',
    title: 'Résoudre une ambiguïté entre deux traits',
    prompt: 'Ce code ne compile pas : error[E0034]: multiple applicable items in scope. Identifiez la ligne fautive et corrigez-la avec la syntaxe adaptée.',
    codeSnippet:
        'trait Pilote {\n'
        '    fn voler(&self) -> String {\n'
        '        String::from("Le pilote fait voler l\'appareil")\n'
        '    }\n'
        '}\n'
        '\n'
        'trait Copilote {\n'
        '    fn voler(&self) -> String {\n'
        '        String::from("Le copilote prend les commandes")\n'
        '    }\n'
        '}\n'
        '\n'
        'struct Avion;\n'
        'impl Pilote for Avion {}\n'
        'impl Copilote for Avion {}\n'
        '\n'
        'fn main() {\n'
        '    let avion = Avion;\n'
        '    println!("{}", avion.voler());\n'
        '}',
    correctAnswer:
        'avion.voler() est ambigu car Pilote et Copilote définissent tous deux une méthode voler pour Avion ; '
        'il faut appeler explicitement Pilote::voler(&avion) ou Copilote::voler(&avion) (syntaxe pleinement '
        'qualifiée) pour préciser laquelle utiliser.',
    explanation: 'Quand deux traits en portée définissent une méthode de même nom pour le même type, la notation point (avion.voler()) est ambiguë et il faut désigner explicitement le trait voulu.',
    detailedCorrection:
        'La ligne fautive est println!("{}", avion.voler());. Avion implémente à la fois Pilote et Copilote, '
        'et les deux définissent une méthode par défaut nommée voler. Le compilateur ne peut pas deviner '
        'laquelle des deux vous voulez appeler via la simple notation avion.voler() : il rejette le programme '
        'avec l\'erreur E0034 « multiple applicable items in scope ». La correction consiste à utiliser la '
        'syntaxe de disambiguïsation, qui précise explicitement le trait concerné : Pilote::voler(&avion) ou '
        'Copilote::voler(&avion) (équivalent à la syntaxe pleinement qualifiée <Avion as Pilote>::voler(&avion)). '
        'Notez la différence avec un appel de méthode habituel : ici on appelle voler comme une fonction '
        'associée au trait, en passant &avion explicitement comme premier argument (correspondant à &self), '
        'plutôt que d\'utiliser la notation point.',
  ),
  Exercise(
    id: 'ex-l-18-3-3',
    type: ExerciseType.choisirType,
    levelId: 'niveau-18',
    title: 'Newtype ou alias pour empêcher une confusion d\'unités ?',
    prompt: 'Vous voulez que le compilateur refuse tout code qui additionnerait par erreur une distance en kilomètres avec une distance en miles. Quelle déclaration choisir ?',
    choices: const [
      'type Kilometres = f64; et type Miles = f64;',
      'struct Kilometres(f64); et struct Miles(f64);',
      'let kilometres: f64 = 0.0; let miles: f64 = 0.0;',
      'enum Distance { Kilometres(f64), Miles(f64) } utilisé partout sans jamais distinguer les deux variantes dans les signatures',
    ],
    correctAnswer: 'struct Kilometres(f64); et struct Miles(f64);',
    explanation: 'struct Kilometres(f64) et struct Miles(f64) (pattern newtype) créent deux types réellement distincts pour le compilateur, contrairement à un simple alias de type qui reste totalement interchangeable avec f64.',
    detailedCorrection:
        'La réponse correcte est B (index 1) : le pattern newtype, struct Kilometres(f64); et struct '
        'Miles(f64);, crée deux types tuple struct réellement distincts aux yeux du compilateur, même s\'ils ont '
        'exactement la même représentation mémoire (un seul champ f64). Une fonction attendant un paramètre '
        'Kilometres refusera catégoriquement de compiler si on lui passe un Miles, et réciproquement : c\'est '
        'exactement la protection recherchée. La réponse A est fausse : type Kilometres = f64; ne crée qu\'un '
        'ALIAS, un simple synonyme — Kilometres et Miles resteraient tous deux strictement identiques à f64 et '
        'interchangeables entre eux, sans aucune vérification supplémentaire. La réponse C est fausse pour la '
        'même raison : deux variables f64 nommées différemment n\'offrent aucune garantie du compilateur, seul '
        'le nom de variable (une convention humaine) les distingue. La réponse D introduirait un type unique '
        'Distance mélangeant les deux unités dans une seule enum : cela n\'empêche pas non plus, à lui seul, de '
        'comparer ou d\'additionner par erreur deux variantes différentes sans passer par un match explicite, '
        'et complique inutilement l\'API par rapport à deux newtypes séparés et légers.',
  ),
];
