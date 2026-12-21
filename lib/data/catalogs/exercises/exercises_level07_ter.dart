import '../../../domain/models/exercise.dart';
import 'exercise_builders.dart';

/// Exercices des leçons complémentaires du niveau 7 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel07Ter = <Exercise>[
  // l-7-4-1 — HashSet et BTreeMap
  Exercise(
    id: 'ex-l-7-4-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-7',
    lessonId: 'l-7-4-1',
    title: 'Compter les doublons',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''use std::collections::HashSet;

fn main() {
    let mut vus = HashSet::new();
    let mut doublons = 0;
    for n in [4, 1, 4, 2, 1, 4] {
        if !vus.insert(n) {
            doublons += 1;
        }
    }
    println!("{} {}", vus.len(), doublons);
}''',
    correctAnswer: "3 3",
    explanation: "insert renvoie false pour une valeur déjà présente : trois insertions sont des doublons, et l'ensemble garde 3 valeurs.",
    detailedCorrection:
        "4 est nouveau (true), 1 aussi (true), le deuxième 4 est déjà là (false, doublons = 1), 2 est nouveau, le deuxième 1 est un doublon (2), et le troisième 4 aussi (3). L'ensemble contient finalement {1, 2, 4}, soit 3 valeurs. Utiliser la valeur de retour d'insert évite un contains suivi d'un insert, qui calculerait deux fois le hachage.",
  ),
  Exercise(
    id: 'ex-l-7-4-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-7',
    lessonId: 'l-7-4-1',
    title: 'Un classement alphabétique',
    prompt: "Vous comptez les occurrences de chaque mot d'un texte, et vous devez afficher le résultat par ordre alphabétique, identique à chaque exécution. Quelle collection choisir ?",
    choices: const [
      'HashMap<String, u32>',
      'BTreeMap<String, u32>',
      'HashSet<String>',
      'Vec<String>',
    ],
    correctAnswer: 'BTreeMap<String, u32>',
    explanation: "Il faut associer un compteur à chaque mot, et parcourir les mots triés : c'est un BTreeMap.",
    detailedCorrection:
        "Un dictionnaire est nécessaire pour associer un nombre à chaque mot, ce qu'un HashSet ou un Vec de mots ne permettent pas. Un HashMap conviendrait pour compter, mais son parcours donne un ordre imprévisible, différent d'une exécution à l'autre. Un BTreeMap garde ses clés triées : le parcours for (mot, n) in &compteur donne directement l'ordre alphabétique.",
  ),
  Exercise(
    id: 'ex-l-7-4-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-7',
    lessonId: 'l-7-4-1',
    title: 'L\'ordre d\'un HashSet',
    prompt: "Vrai ou faux ? Parcourir un HashSet donne ses éléments dans l'ordre où ils ont été insérés.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "L'ordre de parcours d'un HashSet dépend du hachage : il est imprévisible et peut changer à chaque exécution.",
    detailedCorrection:
        "Un HashSet range ses éléments selon leur hachage, pas selon leur ordre d'arrivée, et Rust ajoute volontairement une part d'aléatoire au hachage pour résister à certaines attaques. Pour un parcours trié, utilisez un BTreeSet. Pour garder l'ordre d'insertion sans doublon, on peut combiner un Vec et un HashSet, ou utiliser la crate indexmap.",
  ),

  // l-7-4-2 — VecDeque et choisir la bonne collection
  Exercise(
    id: 'ex-l-7-4-2',
    type: ExerciseType.choisirType,
    levelId: 'niveau-7',
    lessonId: 'l-7-4-2',
    title: 'Une file d\'impression',
    prompt: "Une imprimante reçoit des documents : chaque nouveau document est ajouté en fin de file, et l'imprimante prend toujours le premier. La file peut contenir des milliers de documents. Quel type choisir ?",
    choices: const [
      'Vec<Document>',
      'VecDeque<Document>',
      'HashSet<Document>',
      'BTreeMap<u32, Document>',
    ],
    correctAnswer: 'VecDeque<Document>',
    explanation: "Ajouter en fin et retirer au début en temps constant, c'est le rôle de VecDeque.",
    detailedCorrection:
        "Avec un Vec, prendre le premier document se fait avec remove(0), qui décale tous les autres : sur des milliers de documents, c'est coûteux à chaque impression. Un HashSet n'a pas d'ordre et refuserait deux documents identiques. Un BTreeMap avec un numéro croissant fonctionnerait, mais avec une complexité inutile. VecDeque fait push_back et pop_front en temps constant.",
  ),
  Exercise(
    id: 'ex-l-7-4-2-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-7',
    lessonId: 'l-7-4-2',
    title: 'Servir le premier client',
    prompt: "Complétez la ligne pour retirer et récupérer le premier client de la file.",
    codeSnippet: r'''use std::collections::VecDeque;

fn main() {
    let mut file = VecDeque::from(["Alice", "Bruno"]);
    file.push_back("Chloé");
    let premier = file.___();
    println!("{premier:?}");
}''',
    correctAnswer: "pop_front",
    explanation: "pop_front retire le premier élément et le renvoie dans un Option : ici Some(\"Alice\").",
    detailedCorrection:
        "La file contient Alice, Bruno puis Chloé. pop_front retire l'élément au début et renvoie Some(\"Alice\"), ou None si la file est vide. pop_back aurait retiré Chloé, la dernière arrivée. front() renverrait Some(&\"Alice\") sans retirer l'élément de la file.",
  ),
  remettreEnOrdre(
    id: 'ex-l-7-4-2-c',
    levelId: 'niveau-7',
    lessonId: 'l-7-4-2',
    title: 'Un historique de 3 pages',
    prompt: "Remettez dans l'ordre ce code qui garde uniquement les 3 dernières pages visitées.",
    lines: const [
      'let mut historique = VecDeque::new();',
      'for page in pages {',
      '    if historique.len() == 3 {',
      '        historique.pop_front();',
      '    }',
      '    historique.push_back(page);',
      '}',
    ],
    explanation: "On retire la page la plus ancienne avant d'ajouter la nouvelle, quand l'historique est plein.",
    detailedCorrection:
        "La VecDeque est créée avant la boucle. Pour chaque page, si l'historique contient déjà 3 pages, on retire la plus ancienne au début avec pop_front, puis on ajoute la nouvelle à la fin avec push_back. Faire le test après l'ajout fonctionnerait aussi avec len() > 3, mais l'historique dépasserait brièvement sa taille maximale.",
  ),
];
