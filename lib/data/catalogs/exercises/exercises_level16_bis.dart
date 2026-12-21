import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 16 (2 par leçon).
final exercisesLevel16Bis = <Exercise>[
  // l-16-1-1 — #[test] et les macros assert!
  Exercise(
    id: 'ex-l-16-1-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-16',
    lessonId: 'l-16-1-1',
    title: "Un test qui ne s'exécute jamais",
    prompt: "cargo test affiche « running 1 test » alors que le module contient deux tests. Trouvez pourquoi.",
    codeSnippet: r'''pub fn doubler(x: i32) -> i32 {
    x * 2
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn doubler_positif() {
        assert_eq!(doubler(3), 6);
    }

    fn doubler_negatif() {
        assert_eq!(doubler(-4), -8);
    }
}''',
    correctAnswer: "Il manque #[test] au-dessus de doubler_negatif : sans cet attribut, c'est une fonction ordinaire, jamais exécutée par cargo test.",
    explanation: "Seules les fonctions marquées #[test] sont lancées par cargo test ; les autres sont ignorées sans erreur.",
    detailedCorrection:
        "Le compilateur ne signale aucune erreur, tout au plus un avertissement function `doubler_negatif` is never used. Le test semble exister mais ne protège rien : s'il échouait, personne ne le verrait. En ajoutant #[test], cargo test annonce « running 2 tests ». Ce piège est fréquent après un copier-coller : vérifiez toujours que le nombre de tests annoncé correspond à ce que vous attendez.",
  ),
  Exercise(
    id: 'ex-l-16-1-1-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-16',
    lessonId: 'l-16-1-1',
    title: "Vérifier une différence",
    prompt: "Complétez la ligne pour vérifier que deux identifiants générés successivement sont différents, avec un message d'échec qui affiche les deux valeurs.",
    codeSnippet: r'''#[test]
fn identifiants_uniques() {
    let a = nouvel_identifiant();
    let b = nouvel_identifiant();
    ___;
}''',
    correctAnswer: "assert_ne!(a, b)",
    explanation: "assert_ne! échoue si les deux valeurs sont égales, et les affiche alors dans le message.",
    detailedCorrection:
        "assert_ne!(a, b) est le pendant de assert_eq! : le test échoue si a == b, avec un message qui montre la valeur commune. assert!(a != b) fonctionnerait aussi, mais n'afficherait pas les valeurs en cas d'échec. Comme pour assert_eq!, le type comparé doit implémenter PartialEq et Debug. On peut ajouter un message personnalisé : assert_ne!(a, b, \"deux appels ont donné le même identifiant\").",
  ),

  // l-16-1-2 — #[should_panic], Result et #[cfg(test)]
  Exercise(
    id: 'ex-l-16-1-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-16',
    lessonId: 'l-16-1-2',
    title: "Le filtre expected",
    prompt: "La fonction diviser(a, 0) panique avec le message « division par zéro interdite ». Lequel de ces tests réussit ?",
    choices: const [
      "#[test] #[should_panic(expected = \"division par zéro\")] fn t() { diviser(1, 0); }",
      "#[test] #[should_panic(expected = \"zéro est interdit\")] fn t() { diviser(1, 0); }",
      "#[test] #[should_panic] fn t() { diviser(4, 2); }",
      "#[test] fn t() { diviser(1, 0); }",
    ],
    correctAnswer: "#[test] #[should_panic(expected = \"division par zéro\")] fn t() { diviser(1, 0); }",
    explanation: "expected vérifie que le message de panique CONTIENT le texte donné.",
    detailedCorrection:
        "« division par zéro » est une sous-chaîne de « division par zéro interdite » : le premier test réussit. « zéro est interdit » n'apparaît pas tel quel dans le message, donc le deuxième échoue. Le troisième échoue car diviser(4, 2) ne panique pas, alors que should_panic l'exige. Le dernier échoue car la panique n'est pas attendue. expected évite qu'un test passe à cause d'une panique sans rapport.",
  ),
  Exercise(
    id: 'ex-l-16-1-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-16',
    lessonId: 'l-16-1-2',
    title: "Un module de tests aveugle",
    prompt: "Ce code ne compile pas avec cargo test. Trouvez l'erreur.",
    codeSnippet: r'''pub fn est_pair(n: u32) -> bool {
    n % 2 == 0
}

#[cfg(test)]
mod tests {
    #[test]
    fn quatre_est_pair() {
        assert!(est_pair(4));
    }
}''',
    correctAnswer: "Le module tests ne voit pas est_pair (error[E0425]: cannot find function `est_pair` in this scope). Il faut ajouter use super::*; au début du module tests.",
    explanation: "Un module est une portée séparée : les éléments du module parent doivent être importés.",
    detailedCorrection:
        "mod tests est un sous-module : est_pair, définie dans le module parent, n'y est pas visible directement. use super::*; importe tout ce que contient le parent, y compris ses fonctions privées, car un module enfant a le droit d'y accéder. On pourrait aussi écrire super::est_pair(4). #[cfg(test)] fait que ce module n'est compilé que pour cargo test, et n'alourdit pas le binaire final.",
  ),

  // l-16-2-1 — Tests d'intégration
  Exercise(
    id: 'ex-l-16-2-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-16',
    lessonId: 'l-16-2-1',
    title: "Ce que voit un test d'intégration",
    prompt: "Un fichier tests/api.rs teste le crate bibliothèque calcul. À quoi a-t-il accès ?",
    choices: const [
      "Uniquement aux éléments publics (pub) de calcul, comme n'importe quel utilisateur du crate",
      "À toutes les fonctions de calcul, même privées",
      "Uniquement aux fonctions marquées #[test] de calcul",
      "Au contenu de src/main.rs",
    ],
    correctAnswer: "Uniquement aux éléments publics (pub) de calcul, comme n'importe quel utilisateur du crate",
    explanation: "Chaque fichier de tests/ est compilé comme un crate séparé qui utilise la bibliothèque de l'extérieur.",
    detailedCorrection:
        "Un test d'intégration importe la bibliothèque avec use calcul::...; et ne voit que son API publique : c'est tout son intérêt, il vérifie le crate tel que ses utilisateurs le verront. Les fonctions privées se testent avec des tests unitaires, dans un mod tests du même fichier. Un crate purement binaire (seulement src/main.rs) ne peut pas être importé ainsi : on déplace alors la logique dans src/lib.rs.",
  ),
  Exercise(
    id: 'ex-l-16-2-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-16',
    lessonId: 'l-16-2-1',
    title: "Le code partagé entre tests d'intégration",
    prompt: "Vrai ou faux ? Pour partager des fonctions d'aide entre plusieurs tests d'intégration, on les place dans tests/common/mod.rs plutôt que dans tests/common.rs.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Chaque fichier à la racine de tests/ devient un crate de test ; un sous-dossier n'est pas compilé comme tel.",
    detailedCorrection:
        "C'est vrai. Cargo compile chaque fichier tests/*.rs comme un crate de test à part : tests/common.rs apparaîtrait dans la sortie de cargo test avec « running 0 tests ». Avec tests/common/mod.rs, Cargo ne le traite pas comme un test ; chaque fichier qui en a besoin écrit mod common; puis appelle common::preparer().",
  ),

  // l-16-2-2 — Organiser et filtrer ses tests
  Exercise(
    id: 'ex-l-16-2-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-16',
    lessonId: 'l-16-2-2',
    title: "Filtrer par nom",
    prompt: "Un crate contient les tests ajout_simple, ajout_negatif et retrait_simple. Que lance cargo test ajout ?",
    choices: const [
      "ajout_simple et ajout_negatif",
      "Seulement un test nommé exactement ajout",
      "Les trois tests",
      "Aucun : il faut écrire cargo test -- ajout",
    ],
    correctAnswer: "ajout_simple et ajout_negatif",
    explanation: "Le filtre garde les tests dont le nom complet contient le texte donné.",
    detailedCorrection:
        "cargo test ajout exécute tous les tests dont le chemin contient « ajout » ; les autres sont comptés comme filtered out. Le chemin inclut le module : cargo test tests::ajout_simple fonctionne aussi. Pour n'exécuter qu'un nom exact, on ajoute -- --exact. Les arguments placés après -- sont transmis au programme de test, par exemple --ignored ou --test-threads=1.",
  ),
  Exercise(
    id: 'ex-l-16-2-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-16',
    lessonId: 'l-16-2-2',
    title: "Des tests qui échouent au hasard",
    prompt: "Ces deux tests réussissent quand on les lance un par un, mais échouent parfois avec cargo test. Trouvez la cause et proposez une solution.",
    codeSnippet: r'''use std::fs;

#[test]
fn ecrit_bonjour() {
    fs::write("tmp_test.txt", "bonjour").unwrap();
    assert_eq!(fs::read_to_string("tmp_test.txt").unwrap(), "bonjour");
}

#[test]
fn ecrit_salut() {
    fs::write("tmp_test.txt", "salut").unwrap();
    assert_eq!(fs::read_to_string("tmp_test.txt").unwrap(), "salut");
}''',
    correctAnswer: "Les tests s'exécutent en parallèle et écrivent dans le même fichier : l'un peut écraser le contenu de l'autre entre l'écriture et la lecture. Il faut un fichier différent par test (idéalement un dossier temporaire), ou en dernier recours cargo test -- --test-threads=1.",
    explanation: "Par défaut, cargo test lance les tests sur plusieurs threads : ils ne doivent pas partager d'état.",
    detailedCorrection:
        "Si ecrit_salut écrit « salut » juste après l'écriture de ecrit_bonjour, la lecture de ecrit_bonjour obtient « salut » et l'assertion échoue. Ce genre d'échec intermittent est difficile à diagnostiquer. La vraie correction est d'isoler les tests : un nom de fichier propre à chacun, ou un dossier temporaire unique (par exemple avec le crate tempfile). --test-threads=1 masque le problème en ralentissant toute la suite.",
  ),

  // l-16-3-1 — Qu'est-ce qu'un bon test unitaire ?
  Exercise(
    id: 'ex-l-16-3-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-16',
    lessonId: 'l-16-3-1',
    title: "Le meilleur nom de test",
    prompt: "Quel nom de test est le plus utile quand il apparaît dans un rapport d'échec ?",
    choices: const [
      "panier_vide_donne_un_total_de_zero",
      "test1",
      "test_panier",
      "verifier_que_tout_marche",
    ],
    correctAnswer: "panier_vide_donne_un_total_de_zero",
    explanation: "Un bon nom décrit la situation et le résultat attendu : l'échec se comprend sans ouvrir le code.",
    detailedCorrection:
        "Lire « panier_vide_donne_un_total_de_zero ... FAILED » dit immédiatement ce qui est cassé. test1 et test_panier ne disent rien du comportement vérifié. verifier_que_tout_marche suggère un test qui vérifie trop de choses à la fois : un bon test unitaire se concentre sur un seul comportement, ce qui rend son échec précis.",
  ),
  Exercise(
    id: 'ex-l-16-3-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-16',
    lessonId: 'l-16-3-1',
    title: "Un test qui dépend de l'heure",
    prompt: "Vrai ou faux ? Un test qui appelle directement l'horloge du système pour vérifier qu'une offre est « encore valable aujourd'hui » est un bon test unitaire.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Un bon test est déterministe : il donne le même résultat à chaque exécution.",
    detailedCorrection:
        "C'est faux. Ce test réussira aujourd'hui et échouera après la date d'expiration, sans que le code ait changé. Il vaut mieux concevoir la fonction pour qu'elle reçoive la date en paramètre, par exemple est_valable(offre, aujourd_hui), et passer une date fixe dans le test. Le test devient rapide, reproductible et indépendant de l'environnement.",
  ),
];
