import '../../../domain/models/exercise.dart';

final exercisesLevel09 = <Exercise>[
  const Exercise(
    id: 'ex-l-9-1-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-9',
    title: 'Comprendre la monomorphisation',
    prompt:
        "Quelle affirmation est correcte à propos d'une fonction générique "
        "`fn plus_grand<T: PartialOrd + Copy>(liste: &[T]) -> T` en Rust ?",
    choices: [
      "Le compilateur génère une seule version de la fonction, capable de gérer n'importe quel type à l'exécution.",
      "Le compilateur génère une version spécialisée de la fonction pour chaque type concret réellement utilisé (monomorphisation), sans coût supplémentaire à l'exécution.",
      "Cette fonction ne peut être appelée qu'avec des types numériques comme i32 ou f64.",
      "Le trait bound PartialOrd + Copy est optionnel : Rust déduit automatiquement les opérations nécessaires.",
    ],
    correctAnswer: 'Le compilateur génère une version spécialisée de la fonction pour chaque type concret réellement utilisé (monomorphisation), sans coût supplémentaire à l\'exécution.',
    explanation:
        "Rust monomorphise les génériques : chaque type utilisé produit du code spécialisé au moment de la compilation.",
    detailedCorrection:
        "La réponse correcte est la 2 : Rust génère une version compilée dédiée de plus_grand "
        "pour chaque type concret rencontré (ici i32 par exemple), exactement comme si vous "
        "l'aviez écrite à la main pour ce type — sans dispatch à l'exécution. La réponse 1 décrit "
        "plutôt un mécanisme de langage à typage dynamique, pas Rust. La réponse 3 est fausse : "
        "n'importe quel type implémentant PartialOrd + Copy convient (y compris char par exemple), "
        "pas seulement les types numériques. La réponse 4 est fausse : sans le trait bound, "
        "l'opérateur > sur item > max ne compilerait pas, car le compilateur ne peut pas supposer "
        "qu'un T quelconque sait se comparer.",
  ),
  const Exercise(
    id: 'ex-l-9-1-2',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-9',
    title: 'Prédire la sortie avec where',
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: 'use std::fmt::Display;\n'
        '\n'
        'fn afficher_paire<T, U>(a: T, b: U)\n'
        'where\n'
        '    T: Display,\n'
        '    U: Display,\n'
        '{\n'
        '    println!("({}, {})", a, b);\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    afficher_paire(7, "sept");\n'
        "    afficher_paire(3.5, 'x');\n"
        '}',
    correctAnswer: '(7, sept)\n(3.5, x)',
    explanation:
        "afficher_paire accepte deux types différents (T et U), tant que chacun implémente Display.",
    detailedCorrection:
        "Chaque appel à afficher_paire instancie T et U avec des types différents : le premier "
        "appel utilise T=i32 et U=&str, le second T=f64 et U=char. Comme i32, &str, f64 et char "
        "implémentent tous Display, les deux appels compilent et affichent respectivement "
        "« (7, sept) » puis « (3.5, x) », chacun suivi d'un retour à la ligne ajouté par println!.",
  ),
  const Exercise(
    id: 'ex-l-9-2-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-9',
    title: "Trouver l'erreur de compilation",
    prompt: "Ce code ne compile pas. Quelle est l'erreur, précisément ?",
    codeSnippet: 'trait Decrire {\n'
        '    fn decrire(&self) -> String;\n'
        '    fn resume(&self) -> String {\n'
        '        format!("Résumé : {}", self.decrire())\n'
        '    }\n'
        '}\n'
        '\n'
        'struct Article {\n'
        '    titre: String,\n'
        '}\n'
        '\n'
        'impl Decrire for Article {\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let a = Article { titre: String::from("Rust") };\n'
        '    println!("{}", a.resume());\n'
        '}',
    correctAnswer:
        "Le bloc impl Decrire for Article est vide : il doit fournir une implémentation de "
        "decrire(), la seule méthode du trait sans corps par défaut.",
    explanation:
        "resume() a un corps par défaut, mais decrire() n'en a pas : chaque type implémentant "
        "Decrire doit le fournir explicitement.",
    detailedCorrection:
        "Un trait peut mélanger des méthodes obligatoires (sans corps, comme decrire) et des "
        "méthodes avec un corps par défaut (comme resume, qui appelle self.decrire()). Le "
        "compilateur exige une implémentation pour toutes les méthodes obligatoires : ici, "
        "`impl Decrire for Article { }` est vide, donc decrire() manque, et l'erreur produite est "
        "du type « not all trait items implemented, missing: `decrire` ». La correction consiste "
        "à ajouter `fn decrire(&self) -> String { self.titre.clone() }` (ou équivalent) dans le "
        "bloc impl.",
  ),
  const Exercise(
    id: 'ex-l-9-2-2',
    type: ExerciseType.completerCode,
    levelId: 'niveau-9',
    title: 'Compléter une collection hétérogène',
    prompt:
        "Complétez le type de la Vec pour qu'elle puisse contenir des Box de n'importe quel "
        "type implémentant Forme.",
    codeSnippet: 'trait Forme {\n'
        '    fn aire(&self) -> f64;\n'
        '}\n'
        '\n'
        'struct Carre { cote: f64 }\n'
        '\n'
        'impl Forme for Carre {\n'
        '    fn aire(&self) -> f64 {\n'
        '        self.cote * self.cote\n'
        '    }\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let formes: Vec<___________> = vec![\n'
        '        Box::new(Carre { cote: 3.0 }),\n'
        '    ];\n'
        '    println!("{}", formes[0].aire());\n'
        '}',
    correctAnswer: 'Box<dyn Forme>',
    explanation:
        "Box<dyn Forme> permet le dispatch dynamique et donc l'hétérogénéité dans la collection.",
    detailedCorrection:
        "Il faut écrire `Vec<Box<dyn Forme>>`. `Vec<Carre>` serait trop spécifique : la Vec ne "
        "pourrait alors contenir que des Carre, jamais un Rectangle ou un Cercle. `Box<Forme>` "
        "sans le mot-clé `dyn` n'est plus une syntaxe valide en Rust moderne (l'édition 2018 a "
        "rendu `dyn` obligatoire pour lever toute ambiguïté avec un type générique). `dyn Forme` "
        "seul, sans Box, ne fonctionnerait pas non plus : un trait object nu n'a pas de taille "
        "connue à la compilation, il doit être placé derrière un pointeur comme Box, &, ou Rc.",
  ),
  const Exercise(
    id: 'ex-l-9-3-1',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-9',
    title: 'Fonction associée ou méthode ?',
    prompt:
        "Affirmation : « En Rust, on peut appeler une fonction associée comme une méthode, avec "
        "la syntaxe valeur.fonction_associee(), du moment qu'elle est définie dans le bloc impl "
        "du type. »",
    choices: ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation:
        "Une fonction associée n'a pas de paramètre self : elle ne peut être appelée que via Type::fonction(), jamais via une instance.",
    detailedCorrection:
        "L'affirmation est fausse. Ce qui distingue une fonction associée d'une méthode n'est pas "
        "l'endroit où elle est déclarée (les deux vivent dans le même bloc impl), mais la présence "
        "ou non d'un paramètre self. Une fonction associée comme `fn new(largeur: f64, hauteur: "
        "f64) -> Self` n'a pas de self : elle s'appelle uniquement via le type, `Rectangle::new(4.0, "
        "3.0)`. Écrire `rect.new(4.0, 3.0)` ne compile pas, car Rust chercherait une méthode nommée "
        "new prenant self en premier paramètre, ce qui n'existe pas ici. Seules les fonctions qui "
        "prennent self, &self ou &mut self peuvent être appelées avec la syntaxe valeur.methode().",
  ),
  const Exercise(
    id: 'ex-l-9-3-2',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-9',
    title: "Comprendre une erreur : Display manquant",
    prompt:
        "Ce code ne compile pas ; l'erreur mentionne « `Temperature` doesn't implement "
        "`std::fmt::Display` ». Expliquez pourquoi, et proposez deux corrections possibles.",
    codeSnippet: 'struct Temperature {\n'
        '    celsius: f64,\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let mesure = Temperature { celsius: 36.6 };\n'
        '    println!("{}", mesure);\n'
        '}',
    correctAnswer:
        "Temperature n'implémente ni Display ni Debug : println!(\"{}\", ...) exige "
        "spécifiquement Display. Deux corrections possibles : (1) implémenter manuellement `impl "
        "fmt::Display for Temperature { ... }` si l'on veut garder {} ; (2) ajouter "
        "#[derive(Debug)] sur Temperature et afficher avec {:?} au lieu de {} si un simple rendu "
        "de débogage suffit.",
    explanation:
        "{} appelle Display, qui doit toujours être implémenté manuellement ; {:?} appelle Debug, qui peut être dérivé automatiquement.",
    detailedCorrection:
        "La macro println! avec {} exige que le type affiché implémente le trait Display. Ici, "
        "Temperature n'implémente ni Display ni Debug : aucun des deux n'a été ajouté (pas de "
        "#[derive(Debug)], pas d'impl fmt::Display manuel). Le compilateur refuse donc de "
        "compiler et indique précisément quel trait manque. Il existe deux corrections idiomatiques "
        ": écrire soi-même `impl fmt::Display for Temperature { fn fmt(&self, f: &mut "
        "fmt::Formatter) -> fmt::Result { write!(f, \"{:.1}°C\", self.celsius) } }` pour garder un "
        "affichage {} soigné destiné à l'utilisateur ; ou, si un simple affichage de débogage "
        "suffit, ajouter #[derive(Debug)] au-dessus de la struct et remplacer {} par {:?} dans "
        "println!. Les deux solutions sont valides, le choix dépend de si l'affichage est destiné "
        "au développeur (Debug) ou à l'utilisateur final (Display).",
  ),
];
