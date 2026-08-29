import '../../../domain/models/exercise.dart';

final exercisesLevel10 = <Exercise>[
  Exercise(
    id: 'ex-l-10-1-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-10',
    title: 'Repérer la dangling reference',
    prompt: 'Pourquoi ce code ne compile-t-il pas ? Identifiez la ligne fautive.',
    codeSnippet: 'fn creer_dangling() -> &String {\n'
        '    let local = String::from("temporaire");\n'
        '    &local\n'
        '}',
    correctAnswer: 'Ligne 3 : &local retourne une référence vers une donnée qui sera détruite à la fin de la fonction.',
    explanation: 'local est une variable locale : elle est détruite à la fin de la fonction. Retourner une référence vers elle produirait une dangling reference.',
    detailedCorrection:
        'local est créé à l\'intérieur de creer_dangling et son scope se termine à la fermeture de la fonction (ligne 4). La ligne 3 tente de retourner &local, une référence vers cette donnée qui va être libérée immédiatement après. Le compilateur refuse ce code avec une erreur de lifetime, précisément pour empêcher que l\'appelant reçoive une référence invalide. Pour corriger, il faudrait retourner la String elle-même (String, propriété transférée) plutôt qu\'une référence.',
  ),
  Exercise(
    id: 'ex-l-10-1-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-10',
    title: 'Que signifie <\'a> dans une signature de fonction ?',
    prompt: 'Que représente le paramètre \'a dans `fn plus_long<\'a>(x: &\'a str, y: &\'a str) -> &\'a str` ?',
    choices: const [
      'Une durée de vie fixe de 1 seconde',
      'Une relation entre les durées de vie de x, y et du retour',
      'Un type générique comme T',
      'Une annotation ignorée par le compilateur',
    ],
    correctAnswer: 'Une relation entre les durées de vie de x, y et du retour',
    explanation: '\'a ne fixe pas une durée précise : il exprime que x, y et le retour partagent une contrainte de durée de vie commune.',
    detailedCorrection:
        '\'a est un paramètre de lifetime générique : à chaque appel de la fonction, le compilateur détermine la valeur concrète de \'a comme étant la plus restrictive parmi les durées de vie de x et y, puis vérifie que le retour respecte cette contrainte. Ce n\'est ni une durée fixe (les lifetimes n\'ont pas d\'unité de temps), ni un type générique (T concerne des types, \'a concerne des durées de vie de références), et certainement pas une annotation ignorée : le compilateur s\'en sert activement pour valider le programme.',
  ),
  Exercise(
    id: 'ex-l-10-2-1',
    type: ExerciseType.completerCode,
    levelId: 'niveau-10',
    title: 'Annoter une struct contenant une référence',
    prompt: 'Complétez la déclaration pour que cette struct compile.',
    codeSnippet: 'struct Extrait_____ {\n'
        '    texte: &_____ str,\n'
        '}',
    correctAnswer: "<'a> puis 'a",
    explanation: "Une struct contenant une référence doit déclarer un paramètre de lifetime, utilisé ensuite sur le champ référencé.",
    detailedCorrection:
        "La déclaration correcte est `struct Extrait<'a> { texte: &'a str }`. Le `<'a>` après le nom de la struct déclare le paramètre de lifetime générique, exactement comme `<T>` déclarerait un paramètre de type. Il est ensuite réutilisé sur le champ `texte: &'a str` pour indiquer que la struct ne peut pas survivre à la donnée référencée par ce champ. Omettre l'un des deux (soit la déclaration, soit son usage sur le champ) provoque une erreur de compilation explicite demandant d'ajouter l'annotation manquante.",
  ),
  Exercise(
    id: 'ex-l-10-2-2',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-10',
    title: "Vrai ou faux : 'static",
    prompt: "Tous les littéraux de chaîne comme \"bonjour\" ont automatiquement le type &'static str.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Les littéraux de chaîne sont intégrés directement dans le binaire compilé : ils existent du début à la fin de l'exécution, donc leur lifetime est 'static.",
    detailedCorrection:
        "C'est vrai : un littéral comme \"bonjour\" n'est pas alloué dynamiquement, il fait partie des données statiques embarquées dans le binaire compilé au même titre que le code lui-même. Il est donc valide pendant toute la durée d'exécution du programme, ce qui correspond exactement à la définition du lifetime 'static. C'est différent d'une String::from(\"bonjour\") qui, elle, alloue dynamiquement sur le heap et a une durée de vie liée à son scope, pas 'static.",
  ),
  Exercise(
    id: 'ex-l-10-2-3',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-10',
    title: 'Lifetimes indépendants : ça compile ou pas ?',
    prompt: "Ce code compile-t-il ? Si oui, qu'affiche-t-il ?",
    codeSnippet: "fn premier<'a, 'b>(x: &'a str, y: &'b str) -> &'a str {\n"
        '    x\n'
        '}\n'
        '\n'
        'fn main() {\n'
        '    let x = String::from("cuivre");\n'
        '    let resultat;\n'
        '    {\n'
        '        let y = String::from("temporaire");\n'
        '        resultat = premier(&x, &y);\n'
        '    }\n'
        '    println!("{}", resultat);\n'
        '}',
    correctAnswer: 'Oui, ça compile et affiche : cuivre',
    explanation:
        "Le retour de premier est annoté &'a str, donc lié uniquement à x : y (et son lifetime 'b, plus court) peut disparaître sans affecter la validité de resultat.",
    detailedCorrection:
        "Ce code compile parfaitement et affiche \"cuivre\". La fonction premier déclare deux lifetimes indépendants <'a, 'b> : x est &'a str, y est &'b str, et le retour est explicitement &'a str, donc lié uniquement à x. Même si y (et sa donnée \"temporaire\") est détruit à la fin du bloc interne, cela n'a aucune incidence puisque resultat ne dépend que de x, qui reste valide jusqu'à la fin de main. Si le retour avait été annoté avec un seul lifetime 'a partagé par x ET y, ce code aurait alors échoué à la compilation.",
  ),
];
