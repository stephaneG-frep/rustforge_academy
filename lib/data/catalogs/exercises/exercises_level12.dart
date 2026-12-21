import '../../../domain/models/exercise.dart';

final exercisesLevel12 = <Exercise>[
  const Exercise(
    id: 'ex-l-12-1-1',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-12',
    title: 'Un arbre binaire qui ne compile pas',
    prompt:
        "On veut définir un arbre binaire simple en Rust. Ce code ne compile pas. Expliquez le "
        "problème et proposez la correction minimale.",
    codeSnippet: 'enum Arbre {\n'
        '    Noeud(i32, Arbre, Arbre),\n'
        '    Feuille,\n'
        '}',
    correctAnswer:
        "Le type Arbre est récursif sans indirection : le compilateur ne peut pas calculer sa "
        "taille, puisque chaque Noeud contiendrait potentiellement une infinité d'autres Noeud. "
        "Il faut envelopper les branches dans Box<Arbre> : "
        "`enum Arbre { Noeud(i32, Box<Arbre>, Box<Arbre>), Feuille }`, ce qui donne une taille "
        "fixe (un i32 plus deux pointeurs) grâce à l'indirection sur le tas.",
    explanation:
        "Un type récursif direct a une taille infinie aux yeux du compilateur ; Box<T> introduit un pointeur de taille fixe qui résout le problème.",
    detailedCorrection:
        "Pour allouer de la mémoire pour une valeur d'un type, Rust doit connaître sa taille "
        "exacte à la compilation. Avec `enum Arbre { Noeud(i32, Arbre, Arbre), Feuille }`, la "
        "taille d'un Noeud dépendrait de la taille de deux autres Arbre, qui eux-mêmes pourraient "
        "être des Noeud, et ainsi de suite indéfiniment : la taille serait donc infinie, ce que le "
        "compilateur refuse avec une erreur du type « recursive type has infinite size ». La "
        "solution consiste à remplacer les branches directes par des Box<Arbre> : un Box est "
        "toujours un pointeur de taille fixe (la taille d'une adresse mémoire), peu importe la "
        "taille réelle de ce qu'il pointe sur le tas. Le type devient alors "
        "`enum Arbre { Noeud(i32, Box<Arbre>, Box<Arbre>), Feuille }`, avec une taille parfaitement "
        "connue à la compilation (un i32 plus deux pointeurs), quelle que soit la profondeur "
        "réelle de l'arbre construit à l'exécution.",
  ),
  const Exercise(
    id: 'ex-l-12-1-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-12',
    title: "Appeler .drop() directement : que se passe-t-il ?",
    prompt:
        "Que se passe-t-il si l'on essaie d'appeler explicitement `ma_valeur.drop()` sur un type "
        "qui implémente le trait Drop ?",
    choices: [
      'Le code compile et exécute drop() immédiatement, comme n\'importe quelle méthode.',
      "Le code ne compile pas : Rust interdit l'appel explicite à la méthode drop() du trait Drop, pour éviter un double nettoyage.",
      "Le code compile mais ne fait rien : drop() n'est appelé qu'automatiquement en fin de portée.",
      'Le code compile uniquement si la valeur est enveloppée dans un Box<T>.',
    ],
    correctAnswer: 'Le code ne compile pas : Rust interdit l\'appel explicite à la méthode drop() du trait Drop, pour éviter un double nettoyage.',
    explanation:
        "Le compilateur bloque volontairement l'appel direct à .drop() ; pour un nettoyage anticipé, on utilise la fonction libre std::mem::drop(valeur).",
    detailedCorrection:
        "La réponse correcte est la 2 : Rust interdit explicitement d'appeler `ma_valeur.drop()` "
        "et produit une erreur de compilation (« explicit destructor calls not allowed »). Cette "
        "interdiction existe pour éviter un double nettoyage : si l'appel manuel était autorisé, "
        "Rust appellerait de toute façon drop() une seconde fois automatiquement en fin de portée, "
        "ce qui serait incorrect (par exemple, libérer deux fois la même mémoire). La réponse 1 "
        "est donc fausse. La réponse 3 est fausse : ce n'est pas que le code « ne fait rien », il "
        "ne compile tout simplement pas. La réponse 4 est fausse : envelopper la valeur dans un "
        "Box<T> ne change rien à cette règle, qui s'applique à toute implémentation du trait Drop. "
        "Pour forcer un nettoyage anticipé, la bonne pratique est d'appeler la fonction libre "
        "`std::mem::drop(ma_valeur)`, qui prend possession de la valeur et déclenche son Drop "
        "immédiatement.",
  ),
  const Exercise(
    id: 'ex-l-12-2-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-12',
    title: 'Suivre le compteur de références de Rc',
    prompt: 'Quelle est la sortie exacte de ce programme (une valeur par ligne) ?',
    codeSnippet: 'use std::rc::Rc;\n'
        '\n'
        'fn main() {\n'
        '    let a = Rc::new(5);\n'
        '    println!("{}", Rc::strong_count(&a));\n'
        '\n'
        '    let b = Rc::clone(&a);\n'
        '    println!("{}", Rc::strong_count(&a));\n'
        '\n'
        '    {\n'
        '        let c = Rc::clone(&a);\n'
        '        println!("{}", Rc::strong_count(&a));\n'
        '    }\n'
        '\n'
        '    println!("{}", Rc::strong_count(&a));\n'
        '}',
    correctAnswer: '1\n2\n3\n2',
    explanation:
        "Le compteur augmente à chaque Rc::clone et diminue automatiquement quand une variable (comme c) sort de portée.",
    detailedCorrection:
        "Rc::new(5) crée un Rc avec un compteur de références qui démarre à 1 (a est l'unique "
        "propriétaire), d'où le premier affichage « 1 ». Rc::clone(&a) crée un second propriétaire "
        "(b) : le compteur passe à 2. À l'intérieur du bloc interne, Rc::clone(&a) crée un "
        "troisième propriétaire (c) : le compteur passe à 3, affiché à l'intérieur du bloc. À la "
        "fin de ce bloc interne, c sort de portée et son Drop décrémente automatiquement le "
        "compteur : il retombe à 2 pour le dernier affichage, puisqu'il ne reste plus que a et b "
        "comme propriétaires actifs.",
  ),
  const Exercise(
    id: 'ex-l-12-2-2',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-12',
    title: 'Un emprunt RefCell qui panique',
    prompt:
        "Ce code compile, mais panique à l'exécution avec un message proche de « already "
        "borrowed: BorrowMutError » (ou l'inverse selon l'ordre des emprunts). Pourquoi, et "
        "comment corriger ?",
    codeSnippet: 'use std::cell::RefCell;\n'
        '\n'
        'fn main() {\n'
        '    let valeur = RefCell::new(10);\n'
        '\n'
        '    let mut emprunt_mutable = valeur.borrow_mut();\n'
        '    *emprunt_mutable += 5;\n'
        '\n'
        '    let lecture = valeur.borrow();\n'
        '    println!("Valeur : {}", lecture);\n'
        '}',
    correctAnswer:
        "emprunt_mutable (un borrow_mut) reste actif — la variable existe toujours — au moment "
        "où l'on tente valeur.borrow() : RefCell interdit un emprunt immuable pendant qu'un "
        "emprunt mutable est actif, et cette règle est vérifiée à l'exécution, pas à la "
        "compilation. Il faut limiter la portée du borrow_mut, par exemple avec un bloc "
        "`{ *valeur.borrow_mut() += 5; }`, qui le libère avant le borrow() suivant.",
    explanation:
        "RefCell applique les règles d'emprunt de Rust à l'exécution : un borrow_mut actif interdit tout autre emprunt simultané, sous peine de panique.",
    detailedCorrection:
        "RefCell<T> reproduit à l'exécution les règles normalement vérifiées par le borrow "
        "checker à la compilation : une seule référence mutable, ou plusieurs références "
        "immuables, jamais les deux en même temps. Ici, `emprunt_mutable` est une variable qui "
        "reste vivante après la ligne `*emprunt_mutable += 5;` (elle n'est jamais explicitement "
        "libérée avant la fin de main), donc son emprunt mutable est toujours considéré actif "
        "quand `valeur.borrow()` est appelé pour créer `lecture`. RefCell détecte ce conflit et "
        "panique plutôt que de laisser une référence mutable et une référence immuable coexister. "
        "La correction consiste à réduire la portée du borrow_mut, par exemple en l'enfermant dans "
        "un bloc `{ *valeur.borrow_mut() += 5; }` : l'emprunt mutable est alors relâché "
        "automatiquement à la fin du bloc, avant que le borrow() suivant ne soit tenté.",
  ),
  const Exercise(
    id: 'ex-l-12-3-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-12',
    title: 'Rc<T> refusé par thread::spawn',
    prompt:
        "Ce code ne compile pas ; l'erreur mentionne que `Rc<Vec<i32>>` n'implémente pas `Send`. "
        "Expliquez pourquoi, et corrigez.",
    codeSnippet: 'use std::rc::Rc;\n'
        'use std::thread;\n'
        '\n'
        'fn main() {\n'
        '    let donnees = Rc::new(vec![1, 2, 3]);\n'
        '    let donnees_clone = Rc::clone(&donnees);\n'
        '\n'
        '    let poignee = thread::spawn(move || {\n'
        '        println!("{:?}", donnees_clone);\n'
        '    });\n'
        '\n'
        '    poignee.join().unwrap();\n'
        '}',
    correctAnswer:
        "Rc<T> utilise un compteur de références non atomique, non sûr en cas d'accès concurrent "
        ": pour cette raison, Rc<T> n'implémente pas le trait marqueur Send et ne peut donc pas "
        "être déplacé (move) dans une closure envoyée à un autre thread. Il faut remplacer Rc par "
        "Arc (use std::sync::Arc ; Arc::new(...), Arc::clone(...)), dont le compteur atomique est "
        "thread-safe.",
    explanation:
        "thread::spawn exige que tout ce qui est déplacé dans la closure soit Send ; Rc<T> ne l'est pas, contrairement à Arc<T>.",
    detailedCorrection:
        "thread::spawn exécute la closure fournie sur un nouveau thread : tout ce qu'elle capture "
        "par move doit donc pouvoir être transféré en toute sécurité vers ce thread, ce que le "
        "compilateur vérifie via le trait marqueur Send. Rc<T> incrémente et décrémente son "
        "compteur de références sans aucune synchronisation (pas d'opération atomique) : si deux "
        "threads le manipulaient en même temps, le compteur pourrait se corrompre, menant à une "
        "libération mémoire incorrecte. Pour éviter ce danger, la bibliothèque standard "
        "n'implémente délibérément pas Send pour Rc<T>, ce qui fait échouer la compilation dès "
        "qu'on tente de le déplacer dans une closure de thread::spawn. La correction consiste à "
        "remplacer Rc par Arc, dont l'API est identique (Arc::new, Arc::clone) mais dont le "
        "compteur utilise des opérations atomiques, donc thread-safe et Send.",
  ),
  const Exercise(
    id: 'ex-l-12-3-2',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-12',
    title: 'Cell<T> peut-il paniquer comme RefCell<T> ?',
    prompt:
        "Affirmation : « Comme RefCell<T>, un usage incorrect de Cell<T> peut provoquer une "
        "panique à l'exécution du type « already borrowed ». »",
    choices: ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation:
        "Cell<T> ne distribue jamais de référence vers son contenu : il n'y a donc rien à vérifier à l'exécution, et aucune panique « already borrowed » n'est possible.",
    detailedCorrection:
        "L'affirmation est fausse. RefCell<T> peut paniquer parce qu'il distribue de véritables "
        "références (via .borrow() et .borrow_mut()) et doit donc vérifier à l'exécution qu'aucune "
        "référence mutable ne coexiste avec une autre référence : c'est cette vérification qui "
        "peut échouer et déclencher une panique. Cell<T>, à l'inverse, ne distribue jamais de "
        "référence vers l'intérieur : .get() retourne une copie de la valeur, et .set() la "
        "remplace entièrement, sans jamais créer de référence empruntée. N'ayant aucune règle "
        "d'emprunt à vérifier à l'exécution, Cell<T> ne peut tout simplement pas paniquer de cette "
        "façon — c'est précisément ce qui en fait une alternative plus légère et plus sûre que "
        "RefCell<T>, au prix de ne fonctionner correctement que pour des types Copy dans son usage "
        "get/set.",
  ),
];
