import '../../../domain/models/exercise.dart';

final exercisesLevel11 = <Exercise>[
  const Exercise(
    id: 'ex-l-11-1-1',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-11',
    title: 'Fonction ou closure : qui capture quoi ?',
    prompt:
        "Affirmation : « En Rust, une fonction classique déclarée avec fn peut capturer une "
        "variable locale de la fonction qui l'entoure, exactement comme une closure. »",
    choices: ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation:
        "Une fonction fn n'a accès qu'à ses paramètres explicites et aux éléments globaux : elle "
        "ne capture jamais de variable locale de son environnement.",
    detailedCorrection:
        "L'affirmation est fausse. Une fonction déclarée avec `fn` est totalement indépendante du "
        "contexte dans lequel elle est appelée : elle ne peut lire que ses paramètres et des "
        "éléments globaux (constantes, statics, autres fonctions). Seule une closure (`|x| ...`) "
        "peut capturer automatiquement une variable locale de la portée englobante, par référence, "
        "par référence mutable, ou par valeur avec move. C'est précisément cette capacité de "
        "capture qui distingue une closure d'une fonction classique en Rust.",
  ),
  const Exercise(
    id: 'ex-l-11-1-2',
    type: ExerciseType.choisirType,
    levelId: 'niveau-11',
    title: 'Choisir le bon trait de closure',
    prompt:
        "Vous écrivez une fonction générique qui doit appeler une closure une seule fois pour "
        "récupérer une String qu'elle possède déjà (la closure a capturé cette String par move, "
        "et la retourne). Quel trait bound choisir pour le paramètre F ?",
    choices: [
      'Fn() -> String',
      'FnMut() -> String',
      'FnOnce() -> String',
      'Copy() -> String',
    ],
    correctAnswer: 'FnOnce() -> String',
    explanation:
        "Consommer une valeur capturée (move) rend la closure appelable une seule fois : seul FnOnce l'accepte.",
    detailedCorrection:
        "La réponse correcte est FnOnce() -> String. Puisque la closure retourne la String qu'elle "
        "a capturée par move, elle la déplace hors de son environnement au moment de l'appel : "
        "elle ne peut donc être appelée qu'une seule fois, ce qui correspond exactement à FnOnce. "
        "Fn() -> String et FnMut() -> String sont trop restrictifs : ils exigent que la closure "
        "soit rappelable indéfiniment (Fn) ou plusieurs fois (FnMut) sans consommer son "
        "environnement, ce qui est impossible ici puisque la valeur est déplacée dès le premier "
        "appel. Copy n'est pas un trait de closure appelable : c'est un trait marqueur pour des "
        "types copiables bit à bit, il n'a aucun rapport avec l'appel de fonctions ou de closures.",
  ),
  const Exercise(
    id: 'ex-l-11-2-1',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-11',
    title: "Comprendre une erreur d'inférence avec collect()",
    prompt:
        "Ce code ne compile pas ; l'erreur mentionne « type annotations needed for `Vec<i32>` » "
        "(ou un message très proche à propos de collect()). Expliquez la cause et corrigez.",
    codeSnippet: 'fn main() {\n'
        '    let nombres = vec![1, 2, 3, 4, 5];\n'
        '\n'
        '    let carres = nombres.iter().map(|&n| n * n).collect();\n'
        '\n'
        '    println!("{:?}", carres);\n'
        '}',
    correctAnswer:
        "collect() est générique : il peut produire un Vec, un HashSet, une String... Sans "
        "annotation de type sur carres, le compilateur ne peut pas deviner quelle collection "
        "construire. Il faut annoter la variable, par exemple `let carres: Vec<i32> = "
        "nombres.iter().map(|&n| n * n).collect();`, ou utiliser le turbofish "
        "`.collect::<Vec<i32>>()`.",
    explanation:
        "collect() ne peut pas deviner seul quelle collection construire ; il faut une annotation de type ou un turbofish.",
    detailedCorrection:
        "La méthode collect() est délibérément générique sur son type de retour, afin de pouvoir "
        "construire n'importe quelle collection qui implémente FromIterator (Vec, HashSet, "
        "HashMap, String...). Ici, rien n'indique explicitement au compilateur quel type produire "
        ": ni le type de carres (aucune annotation), ni son usage (println!(\"{:?}\", ...) accepte "
        "aussi bien un Vec qu'un HashSet, puisque les deux implémentent Debug). Le compilateur ne "
        "peut donc pas choisir seul, d'où l'erreur E0282 « type annotations needed ». La correction "
        "consiste à préciser le type attendu, soit via une annotation sur la variable (`let carres: "
        "Vec<i32> = ...`), soit via la syntaxe turbofish directement sur l'appel "
        "(`.collect::<Vec<i32>>()`), les deux étant strictement équivalents.",
  ),
  const Exercise(
    id: 'ex-l-11-2-2',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-11',
    title: 'Reconstituer une boucle avec enumerate',
    prompt:
        "Remettez ces lignes dans le bon ordre pour afficher chaque note précédée du numéro de "
        "l'élève, en partant de 1 (grâce à enumerate).",
    orderedLines: [
      'fn main() {',
      '    let notes = vec![12, 15, 8];',
      '    for (index, note) in notes.iter().enumerate() {',
      '        println!("Élève {} : note {}", index + 1, note);',
      '    }',
      '}',
    ],
    correctAnswer:
        'fn main() {|    let notes = vec![12, 15, 8];|    for (index, note) in notes.iter().enumerate() {|        println!("Élève {} : note {}", index + 1, note);|    }|}',
    explanation:
        "enumerate() associe chaque note à son index 0-indexé ; on ajoute 1 pour obtenir une numérotation à partir de 1.",
    detailedCorrection:
        "La déclaration de notes doit précéder la boucle, puisque celle-ci itère dessus. "
        "notes.iter().enumerate() produit des tuples (index, &note), l'index démarrant à 0 ; on "
        "l'affiche avec index + 1 pour obtenir une numérotation humaine commençant à 1. Le corps "
        "de la boucle (le println!) doit se trouver entre les accolades du for, et l'accolade "
        "fermante du for doit précéder celle de main. Placer le println! avant la boucle for, ou "
        "en dehors de ses accolades, produirait soit une erreur de compilation (index et note "
        "n'existeraient pas encore), soit un affichage unique au lieu d'un affichage par élève.",
  ),
  const Exercise(
    id: 'ex-l-11-3-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-11',
    title: 'Un itérateur maison utilisé avec sum()',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: 'struct Compteur {\n'
        '    valeur: u32,\n'
        '    limite: u32,\n'
        '}\n'
        '\n'
        'impl Compteur {\n'
        '    fn jusqua(limite: u32) -> Self {\n'
        '        Compteur { valeur: 0, limite }\n'
        '    }\n'
        '}\n'
        '\n'
        'impl Iterator for Compteur {\n'
        '    type Item = u32;\n'
        '\n'
        '    fn next(&mut self) -> Option<u32> {\n'
        '        if self.valeur < self.limite {\n'
        '            self.valeur += 1;\n'
        '            Some(self.valeur)\n'
        '        } else {\n'
        '            None\n'
        '        }\n'
        '    }\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let somme: u32 = Compteur::jusqua(4).sum();\n'
        '    println!("{}", somme);\n'
        '}',
    correctAnswer: '10',
    explanation:
        "Compteur::jusqua(4) produit successivement 1, 2, 3, 4 via next() ; sum() additionne toutes ces valeurs.",
    detailedCorrection:
        "sum() appelle next() en boucle jusqu'à recevoir None. Au départ, valeur vaut 0 et limite "
        "vaut 4. Premier appel : valeur < limite (0 < 4), donc valeur devient 1 et next() retourne "
        "Some(1). Deuxième appel : valeur devient 2, Some(2). Troisième : valeur devient 3, "
        "Some(3). Quatrième : valeur devient 4, Some(4). Cinquième appel : valeur (4) n'est plus "
        "strictement inférieure à limite (4), donc next() retourne None et sum() s'arrête. La "
        "somme accumulée est 1 + 2 + 3 + 4 = 10, affiché tel quel par println!.",
  ),
  const Exercise(
    id: 'ex-l-11-3-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-11',
    title: "L'ordre de skip et take",
    prompt:
        "Que produit `vec![1, 2, 3, 4, 5].iter().skip(1).take(2).copied().collect::<Vec<i32>>()` ?",
    choices: ['[1, 2]', '[2, 3]', '[4, 5]', '[1, 2, 3, 4, 5]'],
    correctAnswer: '[2, 3]',
    explanation:
        "skip(1) retire le premier élément (1), puis take(2) garde les deux éléments suivants parmi ce qui reste (2 et 3).",
    detailedCorrection:
        "La réponse correcte est [2, 3]. skip(1) parcourt le vecteur [1, 2, 3, 4, 5] et ignore son "
        "premier élément (1), laissant un itérateur qui commence à 2 : [2, 3, 4, 5]. take(2) "
        "prend ensuite les deux premiers éléments de CE qui reste, soit 2 et 3. La réponse [1, 2] "
        "correspondrait à take(2) appliqué directement sans skip. La réponse [4, 5] correspondrait "
        "plutôt à skip(3).take(2), ou à un take appliqué après avoir ignoré trois éléments. La "
        "réponse [1, 2, 3, 4, 5] ignore complètement l'effet de skip et take, qui limitent tous "
        "deux le nombre d'éléments produits par la chaîne.",
  ),
];
