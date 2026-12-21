import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 3 (2 par leçon).
final exercisesLevel03Bis = <Exercise>[
  // l-3-1-1 — if / else en tant qu'expression
  Exercise(
    id: 'ex-l-3-1-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-3',
    lessonId: 'l-3-1-1',
    title: "Choisir une tenue",
    prompt: "Que va afficher ce programme ?",
    codeSnippet: r'''fn main() {
    let temperature = 18;
    let tenue = if temperature > 25 {
        "t-shirt"
    } else if temperature > 15 {
        "pull"
    } else {
        "manteau"
    };
    println!("{}", tenue);
}''',
    correctAnswer: "pull",
    explanation: "18 n'est pas supérieur à 25, mais il est supérieur à 15 : c'est la deuxième branche qui produit la valeur.",
    detailedCorrection:
        "Le if est ici une expression : la valeur de la branche choisie est affectée à tenue. Les conditions sont testées dans l'ordre : 18 > 25 est faux, 18 > 15 est vrai, donc tenue vaut \"pull\" et les branches suivantes ne sont pas évaluées. Notez l'absence de point-virgule après chaque chaîne, et le point-virgule final après l'accolade, qui termine l'instruction let.",
  ),
  Exercise(
    id: 'ex-l-3-1-1-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-3',
    lessonId: 'l-3-1-1',
    title: "Des branches de types différents",
    prompt: "Le compilateur affiche error[E0308]: `if` and `else` have incompatible types. Que signifie cette erreur ?",
    codeSnippet: r'''fn main() {
    let n = 3;
    let resultat = if n > 0 { "positif" } else { 0 };
    println!("{}", resultat);
}''',
    correctAnswer: "Les deux branches d'un if utilisé comme expression doivent produire le même type : ici l'une renvoie un &str (\"positif\"), l'autre un entier (0).",
    explanation: "resultat doit avoir un type unique, connu à la compilation : les deux branches doivent donc être du même type.",
    detailedCorrection:
        "Comme resultat reçoit la valeur du if, son type doit être le même quelle que soit la branche exécutée. La branche if produit un &str et la branche else un entier : le compilateur ne peut pas choisir et signale E0308. Pour corriger, il faut harmoniser les types, par exemple else { \"négatif ou nul\" } pour avoir deux &str, ou renvoyer un nombre dans les deux branches.",
  ),

  // l-3-1-2 — loop, while, for et les intervalles
  Exercise(
    id: 'ex-l-3-1-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-3',
    lessonId: 'l-3-1-2',
    title: "Une valeur renvoyée par loop",
    prompt: "Que va afficher ce programme ?",
    codeSnippet: r'''fn main() {
    let mut n = 1;
    let resultat = loop {
        n *= 2;
        if n > 20 {
            break n;
        }
    };
    println!("{}", resultat);
}''',
    correctAnswer: "32",
    explanation: "n double à chaque tour : 2, 4, 8, 16, 32. Le premier dépassant 20 est 32, renvoyé par break n.",
    detailedCorrection:
        "loop répète son corps jusqu'à un break. À chaque tour, n est multiplié par 2 : il vaut successivement 2, 4, 8, 16 puis 32. Tant que n reste inférieur ou égal à 20, la boucle continue ; à 32, la condition n > 20 est vraie et break n; sort de la boucle en renvoyant 32, qui devient la valeur de l'expression loop, affectée à resultat.",
  ),
  Exercise(
    id: 'ex-l-3-1-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-3',
    lessonId: 'l-3-1-2',
    title: "Les bornes d'un intervalle",
    prompt: "Combien de nombres la boucle for i in 0..5 { println!(\"{}\", i); } affiche-t-elle, et quel est le dernier ?",
    choices: const [
      "5 nombres, le dernier est 4",
      "5 nombres, le dernier est 5",
      "6 nombres, le dernier est 5",
      "4 nombres, le dernier est 4",
    ],
    correctAnswer: "5 nombres, le dernier est 4",
    explanation: "0..5 va de 0 inclus à 5 exclu : 0, 1, 2, 3, 4.",
    detailedCorrection:
        "L'intervalle a..b inclut a mais exclut b : 0..5 produit 0, 1, 2, 3 et 4, soit 5 nombres. Pour inclure la borne supérieure, on écrit 0..=5, qui produit 6 nombres (de 0 à 5). Cette borne exclusive est pratique pour parcourir des indices : for i in 0..tableau.len() ne dépasse jamais le dernier indice valide.",
  ),

  // l-3-2-1 — match et l'exhaustivité
  Exercise(
    id: 'ex-l-3-2-1-b',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-3',
    lessonId: 'l-3-2-1',
    title: "Un match incomplet",
    prompt: "Le compilateur affiche error[E0004]: non-exhaustive patterns: `i32::MIN..=0_i32` and `4_i32..=i32::MAX` not covered. Que signifie cette erreur et comment la corriger ?",
    codeSnippet: r'''fn main() {
    let jour = 3;
    let nom = match jour {
        1 => "lundi",
        2 => "mardi",
        3 => "mercredi",
    };
    println!("{}", nom);
}''',
    correctAnswer: "Le match ne couvre pas toutes les valeurs possibles d'un i32 (0 et moins, 4 et plus). Il faut ajouter un bras par défaut, par exemple _ => \"autre\".",
    explanation: "match doit être exhaustif : chaque valeur possible du type doit correspondre à un bras.",
    detailedCorrection:
        "jour est un i32, qui peut valoir de i32::MIN à i32::MAX. Les trois bras ne couvrent que 1, 2 et 3 ; le compilateur indique précisément les plages oubliées. Que se passerait-il pour jour = 7 ? Rust refuse de laisser ce cas sans réponse. On ajoute donc un dernier bras _ => \"autre\" (le _ capture toutes les valeurs restantes), ou l'on liste explicitement tous les jours de 1 à 7 avec un _ pour les valeurs invalides.",
  ),
  Exercise(
    id: 'ex-l-3-2-1-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-3',
    lessonId: 'l-3-2-1',
    title: "Motifs multiples et intervalles",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    for n in [1, 5, 9] {
        let categorie = match n {
            1 | 2 => "petit",
            3..=6 => "moyen",
            _ => "grand",
        };
        println!("{} : {}", n, categorie);
    }
}''',
    correctAnswer: "1 : petit\n5 : moyen\n9 : grand",
    explanation: "1 correspond à 1 | 2, 5 est dans 3..=6, 9 ne correspond qu'au bras _.",
    detailedCorrection:
        "Le motif 1 | 2 accepte 1 ou 2 ; 3..=6 accepte toute valeur de 3 à 6 inclus ; _ capture le reste. Pour n = 1, le premier bras correspond (« petit ») ; pour 5, c'est l'intervalle (« moyen ») ; pour 9, aucun des deux premiers bras ne correspond, c'est donc _ (« grand »). Les bras sont testés dans l'ordre, et le premier qui correspond l'emporte : il n'y a pas de « fall-through » vers les suivants.",
  ),

  // l-3-2-2 — if let et let else
  Exercise(
    id: 'ex-l-3-2-2-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-3',
    lessonId: 'l-3-2-2',
    title: "Traiter un seul cas qui nous intéresse",
    prompt: "Complétez le trou pour afficher la valeur seulement si elle est présente, et « Rien » sinon.",
    codeSnippet: r'''fn main() {
    let peut_etre: Option<u32> = Some(7);
    ___ Some(valeur) = peut_etre {
        println!("Valeur : {}", valeur);
    } else {
        println!("Rien");
    }
}''',
    correctAnswer: "if let Some(valeur) = peut_etre {",
    explanation: "if let exécute le bloc seulement si le motif Some(valeur) correspond, en extrayant valeur au passage.",
    detailedCorrection:
        "if let Some(valeur) = peut_etre teste si peut_etre correspond au motif Some(...) et, si oui, lie la valeur contenue à la variable valeur dans le bloc. Le else gère le cas None. C'est l'équivalent compact d'un match à deux bras : match peut_etre { Some(valeur) => ..., None => ... }. Ici, le programme affiche « Valeur : 7 ».",
  ),
  Exercise(
    id: 'ex-l-3-2-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-3',
    lessonId: 'l-3-2-2',
    title: "let else en sortie anticipée",
    prompt: "Indice : split_whitespace().next() renvoie Some(premier mot), ou None s'il n'y a aucun mot. Que va afficher ce programme ?",
    codeSnippet: r'''fn premier_mot(texte: &str) -> &str {
    let Some(mot) = texte.split_whitespace().next() else {
        return "(vide)";
    };
    mot
}

fn main() {
    println!("{}", premier_mot("bonjour le monde"));
    println!("{}", premier_mot("   "));
}''',
    correctAnswer: "bonjour\n(vide)",
    explanation: "Pour la première phrase, le motif Some(mot) correspond ; pour la chaîne d'espaces, il n'y a aucun mot et le else sort de la fonction.",
    detailedCorrection:
        "let Some(mot) = ... else { ... }; extrait mot si le motif correspond, au même niveau d'indentation que le reste de la fonction. Pour \"bonjour le monde\", le premier mot est \"bonjour\", qui est renvoyé. Pour \"   \", split_whitespace ne trouve aucun mot, next() renvoie None, le motif échoue et le bloc else s'exécute : il doit obligatoirement quitter la fonction (ici avec return), ce qui renvoie \"(vide)\".",
  ),

  // l-3-3-1 — break, continue et étiquettes de boucle
  Exercise(
    id: 'ex-l-3-3-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-3',
    lessonId: 'l-3-3-1',
    title: "continue puis break",
    prompt: "Quels nombres ce programme affiche-t-il ?",
    codeSnippet: r'''fn main() {
    for i in 1..=6 {
        if i % 2 == 0 {
            continue;
        }
        if i == 5 {
            break;
        }
        println!("{}", i);
    }
}''',
    choices: const ['1 et 3', '1, 3 et 5', '1 seulement', '2, 4 et 6'],
    correctAnswer: '1 et 3',
    explanation: "Les nombres pairs sont sautés par continue ; à i = 5, break arrête la boucle avant l'affichage.",
    detailedCorrection:
        "i = 1 : impair, différent de 5, affiché. i = 2 : pair, continue passe directement au tour suivant. i = 3 : affiché. i = 4 : sauté. i = 5 : impair, mais égal à 5, donc break arrête complètement la boucle avant le println!. i = 6 n'est jamais atteint. La sortie est donc 1 puis 3.",
  ),
  Exercise(
    id: 'ex-l-3-3-1-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-3',
    lessonId: 'l-3-3-1',
    title: "Une étiquette mal écrite",
    prompt: "Ce code veut sortir des deux boucles d'un coup, mais il ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''fn main() {
    exterieur: for i in 0..3 {
        for j in 0..3 {
            if i + j == 3 {
                break exterieur;
            }
            println!("{} {}", i, j);
        }
    }
}''',
    correctAnswer: "Une étiquette de boucle commence par une apostrophe : 'exterieur: for ... et break 'exterieur;",
    explanation: "Sans apostrophe, exterieur est lu comme un identifiant ordinaire, pas comme une étiquette.",
    detailedCorrection:
        "En Rust, les étiquettes de boucle s'écrivent avec une apostrophe en préfixe : 'exterieur: for i in 0..3 { ... }, puis break 'exterieur; pour sortir de la boucle externe depuis la boucle interne. Sans l'apostrophe, le compilateur ne reconnaît ni la déclaration ni la cible du break. Une fois corrigé, le programme affiche les couples dont la somme est inférieure à 3, puis s'arrête complètement au premier couple dont la somme vaut 3 (i = 1, j = 2).",
  ),
];
