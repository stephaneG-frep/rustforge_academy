import '../../../domain/models/exercise.dart';

final exercisesLevel16 = <Exercise>[
  Exercise(
    id: 'ex-l-16-1-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-16',
    title: 'Le rôle de assert_eq!',
    prompt: 'Dans un test Rust, que se passe-t-il quand on écrit assert_eq!(resultat, 5) et que resultat vaut 4 ?',
    codeSnippet:
        '#[test]\n'
        'fn mon_test() {\n'
        '    let resultat = addition(2, 2);\n'
        '    assert_eq!(resultat, 5);\n'
        '}',
    choices: const [
      'Rien : Rust affiche juste un avertissement dans la console.',
      'Le test panique et échoue, en affichant les deux valeurs comparées (left et right).',
      'Le test réussit quand même, car assert_eq! ne fait que comparer les types.',
      'Le programme s\'arrête immédiatement à la compilation, avant même l\'exécution des tests.',
    ],
    correctAnswer: 'Le test panique et échoue, en affichant les deux valeurs comparées (left et right).',
    explanation: 'assert_eq! panique dès que les deux valeurs comparées diffèrent, en affichant clairement les deux côtés (left et right) pour faciliter le diagnostic.',
    detailedCorrection:
        'La réponse correcte est B (index 1). Quand resultat (4) est différent de 5, assert_eq! déclenche '
        'un panic!, ce qui marque le test comme échoué ; le message d\'erreur affiche explicitement left: 4 '
        'et right: 5. La réponse A est fausse : un assert échoué n\'est jamais un simple avertissement '
        'silencieux, c\'est un échec de test. La réponse C est fausse : assert_eq! compare les VALEURS (via '
        'PartialEq), pas seulement les types — deux i32 différents ne sont jamais égaux au sens de assert_eq!. '
        'La réponse D est fausse : la comparaison a lieu à l\'EXÉCUTION du test (cargo test compile puis '
        'exécute), pas à la compilation ; le code compile très bien, seule l\'exécution du test échoue.',
  ),
  Exercise(
    id: 'ex-l-16-1-2',
    type: ExerciseType.choisirType,
    levelId: 'niveau-16',
    title: 'Le bon type de retour pour un test avec ?',
    prompt: 'Vous voulez écrire un test qui utilise l\'opérateur ? pour propager une erreur. Quel type de retour la fonction de test doit-elle avoir à la place de ____ ?',
    codeSnippet:
        '#[test]\n'
        'fn test_avec_resultat() -> ____ {\n'
        '    let octets = vec![72, 101, 108, 108, 111];\n'
        '    let texte = String::from_utf8(octets).map_err(|e| e.to_string())?;\n'
        '    assert_eq!(texte, "Hello");\n'
        '    Ok(())\n'
        '}',
    choices: const ['()', 'Result<(), String>', 'Option<String>', 'bool'],
    correctAnswer: 'Result<(), String>',
    explanation: 'Un test qui utilise ? doit retourner un Result<(), E> : Ok(()) signale un succès, Err(e) fait échouer le test en affichant e.',
    detailedCorrection:
        'La réponse correcte est B (index 1), Result<(), String> : cargo test reconnaît spécifiquement les '
        'fonctions de test retournant un Result — Ok(()) vaut pour un succès, tout Err(_) vaut pour un échec '
        'affiché dans la console. La réponse A, (), est le cas « classique » sans ?, incompatible ici car il '
        'faut un chemin de retour d\'erreur explicite pour que ? compile. La réponse C, Option<String>, n\'est '
        'pas reconnue par le framework de test de cargo test comme un statut succès/échec. La réponse D, bool, '
        'n\'est pas non plus un type de retour supporté pour #[test] et ne permettrait pas d\'utiliser ? de toute façon.',
  ),
  Exercise(
    id: 'ex-l-16-2-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-16',
    title: 'Pourquoi ce test d\'intégration ne compile pas',
    prompt: 'Ce projet a un crate mon_projet avec le fichier suivant et un test d\'intégration. La compilation échoue avec une erreur de visibilité. Identifiez le problème et corrigez-le.',
    codeSnippet:
        '// src/lib.rs\n'
        'fn addition(a: i32, b: i32) -> i32 {\n'
        '    a + b\n'
        '}\n'
        '\n'
        '// tests/integration_addition.rs\n'
        'use mon_projet::addition;\n'
        '\n'
        '#[test]\n'
        'fn addition_fonctionne_depuis_lexterieur() {\n'
        '    assert_eq!(addition(2, 2), 4);\n'
        '}',
    correctAnswer:
        'La fonction addition doit être déclarée pub fn addition(...) dans src/lib.rs : un test d\'intégration '
        '(dossier tests/) compile comme un crate externe et ne voit que l\'API publique du crate testé, jamais ses éléments privés.',
    explanation: 'Un test d\'intégration n\'a accès qu\'aux éléments pub du crate : ici addition est privée, donc invisible depuis tests/.',
    detailedCorrection:
        'Le dossier tests/ est traité par Cargo comme un ensemble de crates externes séparés, chacun lié à la '
        'bibliothèque via use mon_projet::..., exactement comme le ferait un utilisateur externe du crate. '
        'Comme fn addition n\'a pas le mot-clé pub, elle est privée au module racine de la bibliothèque et donc '
        'invisible depuis l\'extérieur, provoquant une erreur de compilation du type « function `addition` is '
        'private ». La correction consiste à ajouter pub devant fn addition. Ce comportement est volontaire et '
        'pédagogique : il force les tests d\'intégration à valider le comportement de l\'API PUBLIQUE telle '
        'qu\'un vrai utilisateur du crate l\'utiliserait, contrairement aux tests unitaires (#[cfg(test)] mod '
        'tests avec use super::*) qui, eux, peuvent tester des fonctions privées.',
  ),
  Exercise(
    id: 'ex-l-16-2-2',
    type: ExerciseType.completerCode,
    levelId: 'niveau-16',
    title: 'Ignorer un test lent',
    prompt: 'Complétez ce code pour que test_lent_calcul_lourd soit ignoré par défaut lors d\'un cargo test classique, mais reste exécutable explicitement avec cargo test -- --ignored.',
    codeSnippet:
        '#[test]\n'
        '____\n'
        'fn test_lent_calcul_lourd() {\n'
        '    let resultat = (1..=1_000_000).sum::<u64>();\n'
        '    assert_eq!(resultat, 500_000_500_000);\n'
        '}',
    correctAnswer: '#[ignore]',
    explanation: 'L\'attribut #[ignore], placé juste après #[test], exclut la fonction de l\'exécution par défaut de cargo test.',
    detailedCorrection:
        '#[ignore] est l\'attribut exact attendu : il se place sur la ligne suivant #[test] et indique à '
        'cargo test de sauter cette fonction lors d\'une exécution normale. Pour la lancer malgré tout, il '
        'faut la commande explicite cargo test -- --ignored (ou cargo test -- --include-ignored pour tout '
        'exécuter, ignorés compris). C\'est l\'outil idéal pour des tests lents (calculs lourds, accès réseau...) '
        'que l\'on ne veut pas relancer à chaque cargo test pendant le développement quotidien, tout en '
        'gardant la possibilité de les exécuter volontairement, par exemple dans une pipeline d\'intégration '
        'continue nocturne.',
  ),
  Exercise(
    id: 'ex-l-16-3-1',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-16',
    title: 'Structurer un test avec Arrange-Act-Assert',
    prompt: 'Remettez dans l\'ordre logique ces lignes pour former un test bien structuré selon le principe Arrange-Act-Assert.',
    orderedLines: const [
      'let mut compte = CompteBancaire { solde: 100 };',
      'let resultat = compte.retirer(30);',
      'assert!(resultat.is_ok());',
      'assert_eq!(compte.solde, 70);',
    ],
    correctAnswer:
        'let mut compte = CompteBancaire { solde: 100 };|'
        'let resultat = compte.retirer(30);|'
        'assert!(resultat.is_ok());|'
        'assert_eq!(compte.solde, 70);',
    explanation: 'Arrange prépare l\'état initial, Act déclenche l\'action unique testée, Assert vérifie le résultat obtenu.',
    detailedCorrection:
        'L\'ordre logique reproduit exactement les trois phases Arrange-Act-Assert. D\'abord Arrange : '
        'let mut compte = CompteBancaire { solde: 100 }; construit l\'état initial nécessaire, sans lequel '
        'aucune des lignes suivantes n\'aurait de sens (on ne peut pas retirer d\'argent d\'un compte qui '
        'n\'existe pas encore). Ensuite Act : let resultat = compte.retirer(30); déclenche l\'unique action '
        'testée et capture son résultat dans une variable, pour pouvoir l\'examiner ensuite. Enfin Assert, en '
        'deux temps : assert!(resultat.is_ok()); vérifie que l\'opération a réussi, puis assert_eq!(compte.solde, '
        '70); vérifie l\'effet de bord attendu (le solde a bien diminué de 30). Inverser Act et Assert n\'aurait '
        'aucun sens : on ne peut pas vérifier resultat avant que compte.retirer(30) ait été appelé et ait '
        'produit une valeur à examiner. De même, vérifier le solde avant d\'avoir appelé retirer testerait '
        'l\'état initial au lieu de l\'effet de l\'opération.',
  ),
];
