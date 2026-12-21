import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 20 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel20Ter = <Exercise>[
  // l-20-5-1 — Miri et le fuzzing
  Exercise(
    id: 'ex-l-20-5-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-20',
    lessonId: 'l-20-5-1',
    title: 'Ce que Miri détecte',
    prompt: "Lequel de ces problèmes Miri ne peut-il pas détecter ?",
    choices: const [
      'Une formule de calcul fausse, qui renvoie un mauvais résultat',
      'Une lecture au-delà de la fin d\'un tableau dans un bloc unsafe',
      'Deux références &mut vers la même donnée, créées avec unsafe',
      'La lecture d\'une mémoire jamais initialisée',
    ],
    correctAnswer: 'Une formule de calcul fausse, qui renvoie un mauvais résultat',
    explanation: "Miri détecte les comportements indéfinis, pas les erreurs de logique.",
    detailedCorrection:
        "Miri vérifie que chaque opération mémoire respecte les règles de Rust : pas d'accès hors limites, pas de mémoire non initialisée, pas d'aliasing interdit entre références mutables. Une formule fausse, elle, est parfaitement définie : le programme fait exactement ce qui est écrit, mais pas ce qui était voulu. Seuls les tests, qui comparent le résultat à la valeur attendue, peuvent la détecter.",
  ),
  Exercise(
    id: 'ex-l-20-5-1-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-20',
    lessonId: 'l-20-5-1',
    title: 'Des tests verts suffisent-ils ?',
    prompt: "Vrai ou faux ? Si tous les tests d'une fonction unsafe passent, en debug comme en release, elle ne contient aucun comportement indéfini.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Un comportement indéfini peut produire le résultat attendu par hasard, sur une machine et un compilateur donnés.",
    detailedCorrection:
        "C'est faux. Un comportement indéfini signifie que le compilateur peut supposer que la situation n'arrive jamais, et optimiser en conséquence. Le programme peut donc fonctionner aujourd'hui, puis donner un résultat faux avec une autre version du compilateur, d'autres options ou un autre processeur. C'est le cas de la fonction de la leçon avec une slice d'un seul élément : les tests passent, mais Miri signale l'erreur.",
  ),
  Exercise(
    id: 'ex-l-20-5-1-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-20',
    lessonId: 'l-20-5-1',
    title: 'Lancer les tests sous Miri',
    prompt: "Complétez la commande qui exécute les tests du projet sous le contrôle de Miri.",
    codeSnippet: r'''rustup +nightly component add miri
cargo +nightly ___ test''',
    correctAnswer: "miri",
    explanation: "cargo miri test compile les tests pour Miri et les exécute dans son interpréteur.",
    detailedCorrection:
        "Miri n'est disponible qu'avec la chaîne nightly, d'où le +nightly. cargo miri test fonctionne comme cargo test, mais chaque test est interprété avec une vérification de chaque accès mémoire : beaucoup plus lent, mais capable de signaler un comportement indéfini avec l'endroit exact où il se produit. On peut ne lancer que certains tests : cargo +nightly miri test un_seul_element.",
  ),

  // l-20-5-2 — no_std et WebAssembly
  Exercise(
    id: 'ex-l-20-5-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-20',
    lessonId: 'l-20-5-2',
    title: 'Disponible sans allocateur',
    prompt: "Dans une crate #![no_std] sans allocateur, lequel de ces éléments reste disponible ?",
    choices: const [
      'Option, Result et les itérateurs',
      'Vec et String',
      'std::fs::File',
      'HashMap',
    ],
    correctAnswer: 'Option, Result et les itérateurs',
    explanation: "Option, Result et les itérateurs appartiennent à core, toujours disponible.",
    detailedCorrection:
        "core ne demande ni système d'exploitation ni allocation : Option, Result, les itérateurs, les slices et le formatage y sont. Vec et String allouent sur le tas : ils viennent de alloc, qui exige un allocateur. File dépend du système de fichiers, donc de std. HashMap n'existe que dans std, car son hachage a besoin d'une source d'aléatoire fournie par le système.",
  ),
  Exercise(
    id: 'ex-l-20-5-2-b',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-20',
    lessonId: 'l-20-5-2',
    title: 'Une String introuvable',
    prompt: "Le compilateur affiche error[E0412]: cannot find type `String` in this scope. Pourquoi, et quelles sont les solutions ?",
    codeSnippet: r'''#![no_std]

pub fn saluer(nom: &str) -> String {
    let mut texte = String::from("Bonjour ");
    texte.push_str(nom);
    texte
}''',
    correctAnswer: "String vient de alloc, absent d'une crate no_std par défaut. Si un allocateur est disponible, on ajoute extern crate alloc; et use alloc::string::String;. Sinon, il faut éviter l'allocation, par exemple en écrivant dans un tampon fourni par l'appelant.",
    explanation: "#![no_std] ne donne accès qu'à core ; String demande la couche alloc.",
    detailedCorrection:
        "Dans une crate normale, String est importé automatiquement par le prélude de std. Avec #![no_std], seul le prélude de core s'applique, et core ne contient aucun type qui alloue. extern crate alloc; rend la crate alloc utilisable, à condition que le programme final fournisse un allocateur global. Sur un microcontrôleur sans allocateur, on remplace la String par un tampon de taille fixe, ou par une crate comme heapless.",
  ),
  Exercise(
    id: 'ex-l-20-5-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-20',
    lessonId: 'l-20-5-2',
    title: 'Une bibliothèque no_std partout ?',
    prompt: "Vrai ou faux ? Une bibliothèque #![no_std] peut être utilisée comme dépendance par un programme ordinaire qui utilise std.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "core fait partie de std : une crate no_std fonctionne aussi bien avec que sans système.",
    detailedCorrection:
        "C'est vrai : std réexporte tout core, et une crate no_std n'utilise que core. Elle fonctionne donc partout, d'un microcontrôleur à un serveur. C'est pourquoi tant de crates populaires sont no_std, avec une feature std optionnelle qui ajoute, par exemple, l'implémentation de std::error::Error ou des fonctions qui lisent des fichiers.",
  ),
];
