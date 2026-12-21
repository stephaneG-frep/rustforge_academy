import '../../../domain/models/exercise.dart';
import 'exercise_builders.dart';

/// Exercices d'entraînement supplémentaires du niveau 4 (2 par leçon).
final exercisesLevel04Bis = <Exercise>[
  // l-4-1-1 — Déclarer des fonctions et leurs paramètres
  Exercise(
    id: 'ex-l-4-1-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-4',
    lessonId: 'l-4-1-1',
    title: "Des paramètres sans type",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''fn multiplier(a, b) -> i32 {
    a * b
}

fn main() {
    println!("{}", multiplier(3, 4));
}''',
    correctAnswer: "Chaque paramètre doit avoir un type explicite : fn multiplier(a: i32, b: i32) -> i32",
    explanation: "Rust n'infère jamais le type des paramètres d'une fonction : la signature doit être complète.",
    detailedCorrection:
        "À l'intérieur d'une fonction, le compilateur sait déduire le type des variables, mais la signature d'une fonction doit toujours être explicite : c'est un contrat lisible par les appelants et par le compilateur. Il faut donc écrire fn multiplier(a: i32, b: i32) -> i32. Le programme affiche alors 12.",
  ),
  Exercise(
    id: 'ex-l-4-1-1-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-4',
    lessonId: 'l-4-1-1',
    title: "Composer deux fonctions",
    prompt: "Ces fonctions sont déclarées après main. Ce programme compile-t-il, et que va-t-il afficher ?",
    codeSnippet: r'''fn main() {
    let resultat = triple(ajouter_un(4));
    println!("{}", resultat);
}

fn ajouter_un(n: i32) -> i32 {
    n + 1
}

fn triple(n: i32) -> i32 {
    n * 3
}''',
    correctAnswer: "Il compile et affiche 15.",
    explanation: "L'ordre de déclaration n'a pas d'importance ; ajouter_un(4) vaut 5, et triple(5) vaut 15.",
    detailedCorrection:
        "Contrairement au C, Rust n'exige pas de déclarer une fonction avant de l'utiliser : le compilateur connaît toutes les fonctions du module. L'appel le plus interne est évalué en premier : ajouter_un(4) renvoie 5, puis triple(5) renvoie 15. Le programme compile donc et affiche 15.",
  ),

  // l-4-1-2 — Expressions, statements et retour implicite
  Exercise(
    id: 'ex-l-4-1-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-4',
    lessonId: 'l-4-1-2',
    title: "Un bloc qui produit une valeur",
    prompt: "Que va afficher ce programme ?",
    codeSnippet: r'''fn main() {
    let y = {
        let x = 3;
        x * x + 1
    };
    println!("{}", y);
}''',
    correctAnswer: "10",
    explanation: "Un bloc { } est une expression : il vaut sa dernière expression sans point-virgule, ici 3 * 3 + 1.",
    detailedCorrection:
        "Le bloc entre accolades crée une portée dans laquelle x vaut 3. Sa dernière ligne, x * x + 1, n'a pas de point-virgule : c'est donc la valeur du bloc tout entier, soit 10, affectée à y. Si l'on ajoutait un point-virgule (x * x + 1;), le bloc vaudrait () et le println! ne compilerait plus, car () n'implémente pas l'affichage. La variable x, elle, n'existe plus après le bloc.",
  ),
  remettreEnOrdre(
    id: 'ex-l-4-1-2-c',
    levelId: 'niveau-4',
    lessonId: 'l-4-1-2',
    title: "Retour anticipé et retour implicite",
    prompt: "Remettez ces lignes dans l'ordre pour obtenir une fonction qui renvoie la valeur absolue de n, avec un return anticipé pour les nombres négatifs.",
    lines: const [
      'fn valeur_absolue(n: i32) -> i32 {',
      '    if n < 0 {',
      '        return -n;',
      '    }',
      '    n',
      '}',
    ],
    explanation: "Le cas négatif sort tôt avec return ; sinon, la dernière expression n (sans point-virgule) est renvoyée.",
    detailedCorrection:
        "La fonction commence par traiter le cas particulier : si n est négatif, return -n; quitte immédiatement la fonction avec l'opposé de n. Sinon, l'exécution continue jusqu'à la dernière ligne, n, écrite sans point-virgule : c'est le retour implicite, la façon idiomatique de renvoyer la valeur finale en Rust. return ne sert qu'à sortir avant la fin.",
  ),

  // l-4-2-1 — Modules avec mod, pub et use
  Exercise(
    id: 'ex-l-4-2-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-4',
    lessonId: 'l-4-2-1',
    title: "Exposer une fonction d'un module",
    prompt: "Complétez le trou pour que main puisse appeler aire_rectangle.",
    codeSnippet: r'''mod geometrie {
    ___ fn aire_rectangle(l: u32, h: u32) -> u32 {
        l * h
    }
}

use geometrie::aire_rectangle;

fn main() {
    println!("{}", aire_rectangle(3, 4));
}''',
    correctAnswer: "pub fn aire_rectangle(l: u32, h: u32) -> u32 {",
    explanation: "Tout ce qui est dans un module est privé par défaut : pub le rend accessible de l'extérieur.",
    detailedCorrection:
        "Sans pub, aire_rectangle ne serait visible qu'à l'intérieur du module geometrie, et le use comme l'appel depuis main seraient refusés (« function `aire_rectangle` is private »). Avec pub fn, la fonction fait partie de l'interface publique du module. Le programme affiche alors 12.",
  ),
  Exercise(
    id: 'ex-l-4-2-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-4',
    lessonId: 'l-4-2-1',
    title: "Appeler une fonction importée",
    prompt: "Un fichier contient use outils::formatage::titre;. Quel appel est valide dans ce fichier ?",
    choices: const [
      'titre("Bonjour")',
      'formatage::titre("Bonjour")',
      'outils::titre("Bonjour")',
      'use::titre("Bonjour")',
    ],
    correctAnswer: 'titre("Bonjour")',
    explanation: "use importe le dernier élément du chemin, titre, qu'on peut ensuite appeler par son nom court.",
    detailedCorrection:
        "use outils::formatage::titre; rend le nom titre disponible directement dans la portée courante : titre(\"Bonjour\") est valide. formatage::titre ne fonctionne pas, car seul titre a été importé, pas le module formatage. outils::titre est faux, car titre se trouve dans outils::formatage, pas directement dans outils. Le chemin complet outils::formatage::titre(\"Bonjour\") resterait, lui, toujours valide.",
  ),

  // l-4-2-2 — Crates, packages et organisation du code
  Exercise(
    id: 'ex-l-4-2-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-4',
    lessonId: 'l-4-2-2',
    title: "Faire compiler un nouveau fichier",
    prompt: "Vous venez de créer src/outils.rs. Que faut-il écrire dans src/main.rs pour que ce fichier fasse partie du programme ?",
    choices: const [
      'mod outils;',
      'use outils;',
      'include outils.rs;',
      "Rien : Cargo compile automatiquement tous les fichiers de src/",
    ],
    correctAnswer: 'mod outils;',
    explanation: "mod outils; déclare le module et indique au compilateur de charger src/outils.rs.",
    detailedCorrection:
        "Un fichier .rs n'est compilé que s'il est déclaré comme module : mod outils; (avec point-virgule, sans accolades) dit au compilateur d'aller chercher le contenu dans src/outils.rs ou src/outils/mod.rs. use ne fait qu'importer un nom déjà existant : il ne déclare pas de module. Et contrairement à une idée reçue, Cargo ne compile pas tous les fichiers du dossier src/ : un fichier non déclaré est tout simplement ignoré.",
  ),
  Exercise(
    id: 'ex-l-4-2-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-4',
    lessonId: 'l-4-2-2',
    title: "Combien de crates dans un package ?",
    prompt: "Vrai ou faux ? Un package Cargo peut contenir plusieurs crates binaires, mais au plus un crate bibliothèque.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Un package a au plus une bibliothèque (src/lib.rs), mais autant de binaires que nécessaire (src/main.rs, src/bin/*.rs).",
    detailedCorrection:
        "C'est vrai. Le crate bibliothèque d'un package a pour racine src/lib.rs, et il ne peut y en avoir qu'un. En revanche, un package peut fournir plusieurs exécutables : src/main.rs, plus un binaire par fichier placé dans src/bin/. Chaque crate est compilé séparément ; les binaires peuvent utiliser la bibliothèque du même package.",
  ),

  // l-4-3-1 — Retour multiple et sortie anticipée
  Exercise(
    id: 'ex-l-4-3-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-4',
    lessonId: 'l-4-3-1',
    title: "Renvoyer deux valeurs avec un tuple",
    prompt: "Que va afficher ce programme ?",
    codeSnippet: r'''fn min_max(valeurs: &[i32]) -> (i32, i32) {
    let mut min = valeurs[0];
    let mut max = valeurs[0];
    for &v in valeurs {
        if v < min {
            min = v;
        }
        if v > max {
            max = v;
        }
    }
    (min, max)
}

fn main() {
    let (petit, grand) = min_max(&[4, -2, 9, 1]);
    println!("min = {}, max = {}", petit, grand);
}''',
    correctAnswer: "min = -2, max = 9",
    explanation: "La fonction renvoie un tuple (min, max), immédiatement déstructuré en petit et grand.",
    detailedCorrection:
        "min_max parcourt le tableau en gardant la plus petite et la plus grande valeur rencontrées : -2 et 9. Elle renvoie les deux d'un coup dans un tuple (min, max), dernière expression de la fonction. Dans main, let (petit, grand) = ... déstructure ce tuple. Attention : avec un tableau vide, valeurs[0] paniquerait ; une version robuste renverrait un Option<(i32, i32)> avec une clause de garde.",
  ),
  Exercise(
    id: 'ex-l-4-3-1-c',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-4',
    lessonId: 'l-4-3-1',
    title: "Une division protégée",
    prompt: "Écrivez une fonction diviser(a: i32, b: i32) -> Option<i32> qui renvoie None si b vaut 0 (avec une clause de garde en début de fonction), et le quotient dans Some sinon.",
    correctAnswer: "fn diviser(a: i32, b: i32) -> Option<i32> {\n    if b == 0 {\n        return None;\n    }\n    Some(a / b)\n}",
    explanation: "La clause de garde traite le cas interdit en premier ; le cas normal reste au premier niveau d'indentation.",
    detailedCorrection:
        "La division par zéro ferait paniquer le programme. La clause de garde if b == 0 { return None; } élimine ce cas dès le début : comme la fonction renvoie un Option<i32>, le return doit renvoyer une valeur de ce type, ici None (un simple return; ne compilerait pas). Le reste de la fonction ne gère plus que le cas normal : Some(a / b), en retour implicite. L'appelant est ensuite obligé de traiter le None, par exemple avec un match.",
  ),

  // l-4-3-2 — Visibilité restreinte et regroupement des imports
  Exercise(
    id: 'ex-l-4-3-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-4',
    lessonId: 'l-4-3-2',
    title: "Visible dans le crate, pas au-delà",
    prompt: "Quelle visibilité rend une fonction utilisable partout dans votre crate, mais invisible pour les crates qui dépendent du vôtre ?",
    choices: const ['pub', 'pub(crate)', 'pub(super)', 'Aucun mot-clé (privé)'],
    correctAnswer: 'pub(crate)',
    explanation: "pub(crate) ouvre l'accès à tout le crate courant sans l'ajouter à l'API publique.",
    detailedCorrection:
        "pub(crate) est la bonne réponse : tous les modules du crate peuvent utiliser la fonction, mais elle n'apparaît pas dans l'API publique pour les utilisateurs de votre bibliothèque. pub l'exposerait au monde entier. pub(super) la limite au module parent direct. Sans mot-clé, elle n'est visible que dans son propre module (et ses sous-modules). pub(crate) est idéal pour les utilitaires internes partagés entre plusieurs modules.",
  ),
  Exercise(
    id: 'ex-l-4-3-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-4',
    lessonId: 'l-4-3-2',
    title: "Un import groupé mal écrit",
    prompt: "Ce code ne compile pas à cause de la première ligne. Trouvez l'erreur.",
    codeSnippet: r'''use std::collections::(HashMap, HashSet);

fn main() {
    let mut notes: HashMap<&str, u32> = HashMap::new();
    notes.insert("Alice", 15);
    let mut vus: HashSet<u32> = HashSet::new();
    vus.insert(15);
    println!("{} {}", notes.len(), vus.len());
}''',
    correctAnswer: "Un import groupé s'écrit avec des accolades, pas des parenthèses : use std::collections::{HashMap, HashSet};",
    explanation: "La syntaxe de regroupement de use utilise { } pour lister plusieurs éléments d'un même chemin.",
    detailedCorrection:
        "Pour importer plusieurs éléments d'un même module en une seule ligne, on écrit use chemin::{a, b};. Les parenthèses ne sont pas acceptées à cet endroit et provoquent une erreur de syntaxe. Une fois corrigée avec use std::collections::{HashMap, HashSet};, la ligne équivaut à deux use séparés, et le programme affiche « 1 1 ».",
  ),
];
