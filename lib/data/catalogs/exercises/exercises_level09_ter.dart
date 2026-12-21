import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 9 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel09Ter = <Exercise>[
  // l-9-4-1 — Comparer et trier ses types
  Exercise(
    id: 'ex-l-9-4-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-9',
    lessonId: 'l-9-4-1',
    title: 'Trier des versions',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''#[derive(Debug, PartialEq, Eq, PartialOrd, Ord)]
struct Version {
    majeure: u32,
    mineure: u32,
}

fn main() {
    let a = Version { majeure: 1, mineure: 9 };
    let b = Version { majeure: 2, mineure: 0 };
    println!("{}", a < b);
    let mut v = vec![b, Version { majeure: 1, mineure: 10 }, a];
    v.sort();
    let mineures: Vec<u32> = v.iter().map(|x| x.mineure).collect();
    println!("{mineures:?}");
}''',
    correctAnswer: "true\n[9, 10, 0]",
    explanation: "L'ordre dérivé compare majeure d'abord, puis mineure : 1.9 < 1.10 < 2.0.",
    detailedCorrection:
        "a < b compare d'abord les champs majeure : 1 < 2, la comparaison s'arrête là et donne true, même si 9 > 0. Le tri range donc les deux versions 1.x avant 2.0 ; entre 1.9 et 1.10, majeure est égale et mineure départage, en nombres : 9 < 10. L'ordre final est 1.9, 1.10, 2.0, et les mineures affichées sont [9, 10, 0]. Comparer les versions sous forme de texte aurait donné un mauvais ordre, car \"1.10\" < \"1.9\".",
  ),
  Exercise(
    id: 'ex-l-9-4-1-b',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-9',
    lessonId: 'l-9-4-1',
    title: 'Trier des flottants',
    prompt: "Le compilateur affiche error[E0277]: the trait bound `f64: Ord` is not satisfied. Pourquoi, et comment trier ce vecteur ?",
    codeSnippet: r'''fn main() {
    let mut notes = vec![12.5, 8.0, 15.25];
    notes.sort();
    println!("{notes:?}");
}''',
    correctAnswer: "sort exige un ordre total (Ord), mais f64 n'implémente que PartialOrd, car NaN n'est comparable à rien. Il faut écrire notes.sort_by(|a, b| a.total_cmp(b));",
    explanation: "f64 n'est pas Ord à cause de NaN ; total_cmp fournit un ordre total utilisable avec sort_by.",
    detailedCorrection:
        "Pour les flottants, NaN < 1.0, NaN > 1.0 et NaN == NaN sont tous faux : partial_cmp renvoie None, et aucun ordre total n'existe avec les opérateurs habituels. sort ne peut donc pas être appelé. f64::total_cmp définit un ordre total (les NaN sont placés aux extrémités), et sort_by l'utilise. On voit aussi sort_by(|a, b| a.partial_cmp(b).unwrap()), qui panique en présence d'un NaN.",
  ),
  Exercise(
    id: 'ex-l-9-4-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-9',
    lessonId: 'l-9-4-1',
    title: 'L\'ordre des variantes',
    prompt: "Vrai ou faux ? Avec #[derive(PartialOrd)] sur un enum, les variantes sont comparées selon leur ordre de déclaration : la première est la plus petite.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "L'ordre dérivé d'un enum suit l'ordre des variantes dans le code.",
    detailedCorrection:
        "C'est vrai : avec enum Priorite { Basse, Normale, Haute }, on a Basse < Normale < Haute. Pour deux valeurs de la même variante, les données qu'elles portent sont ensuite comparées. Conséquence à connaître : réordonner les variantes dans le code change le résultat des comparaisons et des tris, sans aucune erreur de compilation.",
  ),

  // l-9-4-2 — Supertraits et implémentations génériques
  Exercise(
    id: 'ex-l-9-4-2',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-9',
    lessonId: 'l-9-4-2',
    title: 'Un prérequis manquant',
    prompt: "Le compilateur affiche error[E0277]: `Point` doesn't implement `std::fmt::Display`, avec la note « required by a bound in `Decrire` ». Que signifie ce message ?",
    codeSnippet: r'''use std::fmt::Display;

trait Decrire: Display {
    fn decrire(&self) -> String {
        format!("<< {} >>", self)
    }
}

struct Point {
    x: i32,
    y: i32,
}

impl Decrire for Point {}''',
    correctAnswer: "Display est un supertrait de Decrire : pour implémenter Decrire, Point doit d'abord implémenter Display, ce qui n'est pas le cas. Il faut ajouter impl Display for Point.",
    explanation: "trait Decrire: Display fait de Display un prérequis de Decrire.",
    detailedCorrection:
        "La note « required by a bound in Decrire » pointe vers la déclaration trait Decrire: Display. C'est grâce à cette contrainte que la méthode par défaut peut écrire {} avec self. La correction est d'implémenter Display pour Point, par exemple avec write!(f, \"({}, {})\", self.x, self.y) ; ensuite, le bloc vide impl Decrire for Point {} suffit.",
  ),
  Exercise(
    id: 'ex-l-9-4-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-9',
    lessonId: 'l-9-4-2',
    title: 'Lire une blanket impl',
    prompt: "Que signifie impl<T: Display> Crier for T { … } ?",
    choices: const [
      'Crier est implémenté pour tous les types qui implémentent Display',
      'Display est implémenté pour tous les types qui implémentent Crier',
      'Crier devient un supertrait de Display',
      'Seul le type nommé T implémente Crier',
    ],
    correctAnswer: 'Crier est implémenté pour tous les types qui implémentent Display',
    explanation: "C'est une implémentation générique : chaque type T qui vérifie T: Display reçoit Crier.",
    detailedCorrection:
        "Le bloc implémente Crier pour un type générique T, sous la condition T: Display. Tous les types Display, ceux de la bibliothèque standard comme les vôtres, obtiennent donc la méthode crier, sans implémentation individuelle. Le sens n'est pas réversible : un type qui implémente Crier n'obtient pas Display. T n'est pas un type précis, c'est un paramètre générique.",
  ),
  Exercise(
    id: 'ex-l-9-4-2-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-9',
    lessonId: 'l-9-4-2',
    title: 'Exiger Debug',
    prompt: "La méthode par défaut de Journal affiche self avec {:?}. Complétez la déclaration du trait pour que ce soit possible.",
    codeSnippet: r'''trait Journal: ___ {
    fn journaliser(&self) {
        println!("[journal] {:?}", self);
    }
}''',
    correctAnswer: "std::fmt::Debug",
    explanation: "Avec Debug comme supertrait, tout type qui implémente Journal peut être affiché avec {:?}.",
    detailedCorrection:
        "Sans supertrait, rien ne garantit que self implémente Debug, et le compilateur refuserait le {:?}. trait Journal: std::fmt::Debug (ou Debug, après un use std::fmt::Debug;) exige ce trait de tout type qui implémente Journal. Un type qui dérive Debug peut ensuite écrire impl Journal for MonType {} et obtenir journaliser.",
  ),
];
