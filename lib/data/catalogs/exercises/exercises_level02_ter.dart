import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 2 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel02Ter = <Exercise>[
  // l-2-4-1 — Lire une saisie au clavier avec stdin et parse
  Exercise(
    id: 'ex-l-2-4-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-2',
    lessonId: 'l-2-4-1',
    title: 'Le nombre refusé',
    prompt: "L'utilisateur tape 25 puis Entrée, et pourtant le programme s'arrête avec « nombre attendu ». Quelle est l'erreur ?",
    codeSnippet: r'''use std::io;

fn main() {
    let mut saisie = String::new();
    io::stdin().read_line(&mut saisie).expect("lecture impossible");
    let n: i32 = saisie.parse().expect("nombre attendu");
    println!("{}", n * 2);
}''',
    correctAnswer: "Il manque trim() : saisie vaut \"25\\n\", et le retour à la ligne empêche parse de convertir le texte. Il faut écrire saisie.trim().parse().",
    explanation: "read_line garde le retour à la ligne final ; trim() doit l'enlever avant la conversion.",
    detailedCorrection:
        "Quand l'utilisateur appuie sur Entrée, le caractère de retour à la ligne fait partie de ce que read_line ajoute à la String. \"25\\n\" n'est pas un entier valide, donc parse échoue et expect arrête le programme. saisie.trim() renvoie \"25\", que parse convertit sans problème en 25. Sous Windows, la ligne se termine même par \"\\r\\n\" : trim retire les deux.",
  ),
  Exercise(
    id: 'ex-l-2-4-1-b',
    type: ExerciseType.choisirType,
    levelId: 'niveau-2',
    lessonId: 'l-2-4-1',
    title: 'Lire une température',
    prompt: "L'utilisateur doit taper une température comme 21.5 ou -3. Quel type indiquez-vous à parse ?",
    choices: const ['u32', 'i32', 'f64', 'char'],
    correctAnswer: 'f64',
    explanation: "La valeur peut avoir des décimales et être négative : seul f64 accepte les deux.",
    detailedCorrection:
        "Le type annoncé décide de ce que parse accepte. u32 refuserait -3 et 21.5, i32 accepterait -3 mais refuserait 21.5, et char ne contient qu'un seul caractère. f64 accepte les nombres décimaux, négatifs compris : let temperature: f64 = saisie.trim().parse().expect(\"nombre attendu\");. Notez que parse attend un point décimal, pas une virgule : « 21,5 » serait refusé.",
  ),
  Exercise(
    id: 'ex-l-2-4-1-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-2',
    lessonId: 'l-2-4-1',
    title: 'Avant et après trim',
    prompt: "Ce programme simule une saisie. Quelle est sa sortie ?",
    codeSnippet: r'''fn main() {
    let saisie = String::from("  12\n");
    let n: i32 = saisie.trim().parse().expect("nombre");
    println!("{}", n * 2);
    println!("{}", saisie.len());
}''',
    correctAnswer: "24\n5",
    explanation: "trim renvoie un texte nettoyé sans modifier saisie, qui garde ses 5 caractères : 2 espaces, 1, 2 et le retour à la ligne.",
    detailedCorrection:
        "saisie.trim() renvoie \"12\" (sans les espaces de tête ni le retour à la ligne), que parse convertit en 12 ; 12 × 2 affiche 24. Mais trim ne modifie pas saisie : il renvoie une vue sur une partie du texte. saisie contient toujours \"  12\\n\", soit 5 caractères : deux espaces, les chiffres 1 et 2, et le retour à la ligne. len() vaut donc 5.",
  ),

  // l-2-4-2 — Commentaires et conventions de nommage
  Exercise(
    id: 'ex-l-2-4-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-2',
    lessonId: 'l-2-4-2',
    title: 'Nommer une constante',
    prompt: "Quel nom respecte les conventions de Rust pour une constante qui fixe le nombre maximal de joueurs ?",
    choices: const ['maxJoueurs', 'MAX_JOUEURS', 'max_joueurs', 'MaxJoueurs'],
    correctAnswer: 'MAX_JOUEURS',
    explanation: "Les constantes s'écrivent en SCREAMING_SNAKE_CASE : majuscules et tirets bas.",
    detailedCorrection:
        "const MAX_JOUEURS: u32 = 4; respecte la convention des constantes. max_joueurs est le style des variables et des fonctions (snake_case), MaxJoueurs celui des types (UpperCamelCase), et maxJoueurs (camelCase) n'est utilisé nulle part en Rust. Avec un autre nom que MAX_JOUEURS, le programme compile, mais le compilateur affiche un warning « should have an upper case name ».",
  ),
  Exercise(
    id: 'ex-l-2-4-2-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-2',
    lessonId: 'l-2-4-2',
    title: 'Le commentaire à trois barres',
    prompt: "Vrai ou faux ? Un commentaire /// placé juste avant une fonction est repris dans la documentation générée par cargo doc.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "/// est un commentaire de documentation : il décrit l'élément qui le suit.",
    detailedCorrection:
        "C'est vrai. Contrairement à //, que le compilateur ignore entièrement, /// est rattaché à la fonction, au type ou à la constante qui le suit. cargo doc s'en sert pour générer des pages HTML, et les éditeurs l'affichent au survol de l'élément. Il accepte la mise en forme Markdown, et même des exemples de code, que cargo test vérifie (vous le verrez au niveau 16).",
  ),
  Exercise(
    id: 'ex-l-2-4-2-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-2',
    lessonId: 'l-2-4-2',
    title: 'Un nom à la mode Java',
    prompt: "Le compilateur affiche warning: variable `nombreDeJoueurs` should have a snake case name, suivi de help: convert the identifier to snake case: `nombre_de_joueurs`. Que signifie ce message, et le programme est-il compilé ?",
    codeSnippet: r'''fn main() {
    let nombreDeJoueurs = 4;
    println!("{} joueurs", nombreDeJoueurs);
}''',
    correctAnswer: "C'est un warning et non une erreur : le programme est compilé, mais le nom ne respecte pas la convention snake_case des variables. Il faut le renommer nombre_de_joueurs.",
    explanation: "Les conventions de nommage sont vérifiées par des warnings : elles ne bloquent pas la compilation, mais le compilateur propose le bon nom.",
    detailedCorrection:
        "Le mot warning indique un avertissement : le programme s'exécute et affiche « 4 joueurs ». Rust demande néanmoins des variables en snake_case, et la ligne help: donne directement le nom attendu, nombre_de_joueurs. Respecter les conventions rend votre code familier à tous les développeurs Rust, et garde la sortie du compilateur propre, pour que les warnings importants ne passent pas inaperçus.",
  ),
];
