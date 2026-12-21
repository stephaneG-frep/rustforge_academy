import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 10 (2 par leçon).
final exercisesLevel10Bis = <Exercise>[
  // l-10-1-1 — Le problème que résolvent les lifetimes
  Exercise(
    id: 'ex-l-10-1-1-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-10',
    lessonId: 'l-10-1-1',
    title: "Les lifetimes ont-elles un coût ?",
    prompt: "Vrai ou faux ? Les annotations de lifetime ajoutent des vérifications pendant l'exécution, ce qui ralentit légèrement le programme.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Les lifetimes sont vérifiées uniquement à la compilation, puis disparaissent : aucun coût à l'exécution.",
    detailedCorrection:
        "C'est faux. Les lifetimes sont des informations pour le compilateur : le borrow checker s'en sert pour prouver qu'aucune référence ne survit à sa donnée, puis elles sont effacées. Le binaire produit ne contient aucune vérification supplémentaire. C'est tout l'intérêt de l'approche de Rust : la sécurité mémoire d'un langage à garbage collector, sans son coût.",
  ),
  Exercise(
    id: 'ex-l-10-1-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-10',
    lessonId: 'l-10-1-1',
    title: "Ce que garantissent les lifetimes",
    prompt: "Que garantit le système de lifetimes de Rust ?",
    choices: const [
      "Qu'aucune référence ne peut pointer vers une donnée déjà libérée",
      "Que toutes les variables vivent jusqu'à la fin du programme",
      "Que la mémoire est libérée par un garbage collector",
      "Que les références sont toujours mutables",
    ],
    correctAnswer: "Qu'aucune référence ne peut pointer vers une donnée déjà libérée",
    explanation: "Les lifetimes servent à éliminer les dangling references, dès la compilation.",
    detailedCorrection:
        "Le compilateur compare la durée de vie de chaque référence à celle de la donnée qu'elle désigne : si la référence risque de lui survivre, le code est refusé. Les variables ne vivent pas jusqu'à la fin du programme (elles sont libérées à la fin de leur scope), Rust n'a pas de garbage collector, et les lifetimes n'ont rien à voir avec la mutabilité (& et &mut).",
  ),

  // l-10-1-2 — Annotations de lifetime et elision
  Exercise(
    id: 'ex-l-10-1-2-b',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-10',
    lessonId: 'l-10-1-2',
    title: "missing lifetime specifier",
    prompt: "Le compilateur affiche error[E0106]: missing lifetime specifier sur le type de retour. Pourquoi l'elision ne suffit-elle pas ici, et comment corriger ?",
    codeSnippet: r'''fn plus_long(x: &str, y: &str) -> &str {
    if x.len() >= y.len() { x } else { y }
}''',
    correctAnswer: "Il y a deux références en entrée : le compilateur ne peut pas deviner de laquelle dépend le résultat. Il faut annoter : fn plus_long<'a>(x: &'a str, y: &'a str) -> &'a str.",
    explanation: "L'elision ne s'applique que si le lien entre entrées et sortie est évident (par exemple une seule référence en entrée).",
    detailedCorrection:
        "Avec une seule référence en entrée, le compilateur suppose que la sortie en dépend. Ici, il y en a deux, et le résultat peut être x ou y selon les longueurs : il faut donc dire explicitement que la sortie vit au plus aussi longtemps que les deux entrées. <'a> sur les trois références exprime exactement cela. À chaque appel, 'a prend la plus courte des deux durées de vie.",
  ),
  Exercise(
    id: 'ex-l-10-1-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-10',
    lessonId: 'l-10-1-2',
    title: "Une seule référence en entrée",
    prompt: "Vrai ou faux ? La signature fn premier_mot(s: &str) -> &str compile sans aucune annotation de lifetime.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Avec une seule référence en entrée, les règles d'elision relient automatiquement la sortie à cette entrée.",
    detailedCorrection:
        "C'est vrai. Les règles d'elision donnent à chaque référence d'entrée son propre lifetime ; s'il n'y en a qu'une, la sortie reçoit ce même lifetime. Le compilateur lit donc la signature comme fn premier_mot<'a>(s: &'a str) -> &'a str. C'est pourquoi la plupart des fonctions du quotidien n'ont besoin d'aucune annotation.",
  ),

  // l-10-2-1 — Une struct qui contient une référence
  Exercise(
    id: 'ex-l-10-2-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-10',
    lessonId: 'l-10-2-1',
    title: "Une struct qui emprunte un texte",
    prompt: "Indice : len() compte les octets, et « é » en occupe 2 en UTF-8. Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''struct Extrait<'a> {
    texte: &'a str,
}

impl<'a> Extrait<'a> {
    fn premiers(&self, n: usize) -> &str {
        &self.texte[..n]
    }
}

fn main() {
    let roman = String::from("Il était une fois");
    let e = Extrait { texte: &roman };
    println!("{}", e.premiers(2));
    println!("{}", e.texte.len());
}''',
    correctAnswer: "Il\n18",
    explanation: "Les 2 premiers octets donnent « Il » ; la phrase compte 17 caractères mais 18 octets, à cause du « é ».",
    detailedCorrection:
        "Extrait ne copie pas le texte : il emprunte roman, ce qu'exprime le paramètre <'a>. premiers(2) renvoie la slice des deux premiers octets, « Il ». Pour la longueur : « Il » (2) + espace (1) + « était » (6 octets, car « é » en occupe 2) + espace (1) + « une » (3) + espace (1) + « fois » (4) = 18. len() mesure des octets, pas des caractères : pour compter les caractères, on utiliserait chars().count(), qui donnerait 17.",
  ),
  Exercise(
    id: 'ex-l-10-2-1-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-10',
    lessonId: 'l-10-2-1',
    title: "Une struct qui survit à sa donnée",
    prompt: "Le compilateur affiche error[E0597]: `livre` does not live long enough. Expliquez le problème.",
    codeSnippet: r'''struct Citation<'a> {
    partie: &'a str,
}

fn main() {
    let c;
    {
        let livre = String::from("Appelez-moi Ismaël.");
        c = Citation { partie: &livre[..11] };
    }
    println!("{}", c.partie);
}''',
    correctAnswer: "c contient une référence vers livre, mais livre est libérée à la fin du bloc intérieur, alors que c est encore utilisée après : la struct survivrait à la donnée qu'elle référence.",
    explanation: "Une instance de Citation<'a> ne peut pas vivre plus longtemps que la donnée référencée par son champ.",
    detailedCorrection:
        "Le paramètre <'a> relie la durée de vie de Citation à celle de la chaîne empruntée. livre n'existe que dans le bloc intérieur, mais c.partie est lue dans le println!, après ce bloc : la référence pointerait vers une mémoire libérée. Correction : déclarer livre au même niveau que c (avant elle), pour qu'elle vive au moins aussi longtemps. Une fois corrigé, le programme affiche « Appelez-moi ».",
  ),

  // l-10-2-2 — 'static et les erreurs fréquentes
  Exercise(
    id: 'ex-l-10-2-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-10',
    lessonId: 'l-10-2-2',
    title: "Qu'est-ce qui est 'static ?",
    prompt: "Laquelle de ces valeurs a le type &'static str ?",
    choices: const [
      "Le littéral \"bonjour\"",
      "La slice &texte[..3] d'une String locale texte",
      "Une référence &nom vers une String locale nom",
      "Le résultat de String::from(\"bonjour\")",
    ],
    correctAnswer: "Le littéral \"bonjour\"",
    explanation: "Un littéral de chaîne est stocké dans le binaire : il est valide pendant toute l'exécution.",
    detailedCorrection:
        "Les littéraux de chaîne sont inscrits dans l'exécutable lui-même : une référence vers eux reste valide jusqu'à la fin du programme, d'où le type &'static str. Une slice ou une référence vers une String locale ne vit que tant que cette String existe : son lifetime est limité au scope. String::from(\"bonjour\") produit une String possédée, pas une référence.",
  ),
  Exercise(
    id: 'ex-l-10-2-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-10',
    lessonId: 'l-10-2-2',
    title: "'static ajouté par réflexe",
    prompt: "Pour faire taire une erreur, quelqu'un a mis 'static partout. Le code ne compile toujours pas. Pourquoi, et quelle est la bonne signature ?",
    codeSnippet: r'''fn plus_long(x: &'static str, y: &'static str) -> &'static str {
    if x.len() >= y.len() { x } else { y }
}

fn main() {
    let a = String::from("abcd");
    let resultat = plus_long(&a, "xyz");
    println!("{}", resultat);
}''',
    correctAnswer: "&a ne vit que le temps de main, pas toute l'exécution : il ne peut pas être 'static (`a` does not live long enough). Il faut un lifetime générique : fn plus_long<'a>(x: &'a str, y: &'a str) -> &'a str.",
    explanation: "'static exige que la donnée vive jusqu'à la fin du programme, ce qui exclut toute variable locale.",
    detailedCorrection:
        "En imposant &'static str, la signature refuse tout ce qui n'est pas valide pendant toute l'exécution : un littéral passerait, mais pas une référence vers la String a, qui sera libérée. Le compilateur signale que a ne vit pas assez longtemps (« argument requires that `a` is borrowed for `'static` »). La vraie intention est « le résultat vit aussi longtemps que les entrées », ce qu'exprime un lifetime générique <'a>. Le programme affiche alors « abcd ».",
  ),

  // l-10-2-3 — Plusieurs références, plusieurs lifetimes
  Exercise(
    id: 'ex-l-10-2-3-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-10',
    lessonId: 'l-10-2-3',
    title: "Lire une signature à deux lifetimes",
    prompt: "Que garantit la signature fn premier<'a, 'b>(x: &'a str, y: &'b str) -> &'a str ?",
    choices: const [
      "Le résultat ne dépend que de x : y peut être libéré avant que le résultat ne soit utilisé",
      "Le résultat peut provenir de x ou de y",
      "x et y doivent vivre exactement aussi longtemps l'un que l'autre",
      "Le résultat est valide pendant toute l'exécution du programme",
    ],
    correctAnswer: "Le résultat ne dépend que de x : y peut être libéré avant que le résultat ne soit utilisé",
    explanation: "La sortie porte le lifetime 'a, celui de x uniquement : y n'est lié à rien dans le résultat.",
    detailedCorrection:
        "Le type de retour &'a str indique que le résultat emprunte x, et seulement x. y a son propre lifetime 'b, indépendant : l'appelant peut donc libérer y juste après l'appel et continuer à utiliser le résultat. Si la fonction essayait de renvoyer y, elle ne compilerait pas. Utiliser 'a partout aurait sur-contraint l'appelant, en l'obligeant à garder y vivant inutilement.",
  ),
  Exercise(
    id: 'ex-l-10-2-3-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-10',
    lessonId: 'l-10-2-3',
    title: "Déclarer deux lifetimes",
    prompt: "Complétez la liste des paramètres de lifetime. Le résultat ne dépend que de texte ; separateur ne sert qu'à la recherche.",
    codeSnippet: r'''fn avant_separateur<___>(texte: &'a str, separateur: &'b str) -> &'a str {
    match texte.find(separateur) {
        Some(i) => &texte[..i],
        None => texte,
    }
}''',
    correctAnswer: "fn avant_separateur<'a, 'b>(texte: &'a str, separateur: &'b str) -> &'a str",
    explanation: "Chaque lifetime utilisé dans la signature doit être déclaré entre chevrons : ici 'a et 'b.",
    detailedCorrection:
        "La signature utilise deux lifetimes, 'a et 'b : ils doivent être déclarés, comme des paramètres génériques, dans <'a, 'b>. Le résultat est une slice de texte, d'où -> &'a str. separateur, avec son lifetime indépendant 'b, peut être une chaîne temporaire : l'appelant n'a pas à la garder vivante après l'appel. Par exemple, avant_separateur(\"clé=valeur\", \"=\") renvoie « clé ».",
  ),
];
