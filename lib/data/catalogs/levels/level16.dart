import '../../../domain/models/lesson.dart';
import 'extra/level16_extra.dart';

final level16 = LearningLevel(
  id: 'niveau-16',
  index: 16,
  title: 'Tests',
  subtitle: 'Écrire des tests unitaires et des tests d\'intégration fiables avec Cargo.',
  chapters: [
    Chapter(
      id: 'n16-c1',
      levelId: 'niveau-16',
      title: 'Écrire des tests unitaires',
      description: 'Le mot-clé #[test], les macros assert!, assert_eq!, assert_ne!, #[should_panic] et l\'organisation avec #[cfg(test)].',
      lessons: [
        Lesson(
          id: 'l-16-1-1',
          chapterId: 'n16-c1',
          title: 'Le mot-clé #[test] et les macros assert!',
          objective: 'Écrire son premier test unitaire avec #[test] et vérifier des valeurs avec assert!, assert_eq! et assert_ne!.',
          estimatedMinutes: 6,
          introduction:
              'Rust intègre un framework de tests directement dans le langage : il suffit d\'annoter '
              'une fonction avec #[test] pour qu\'elle soit reconnue et exécutée par cargo test.',
          explanation: const [
            'Toute fonction annotée #[test] est compilée uniquement en mode test et exécutée par '
                'la commande cargo test. Une fonction de test réussit si elle se termine normalement, '
                'et échoue si elle panique (panic!) à un moment de son exécution.',
            'assert!(condition) panique avec un message générique si la condition est fausse. '
                'assert_eq!(gauche, droite) et assert_ne!(gauche, droite) sont préférables pour comparer '
                'deux valeurs : en cas d\'échec, elles affichent automatiquement les deux valeurs comparées '
                '(left et right), ce qui accélère énormément le diagnostic.',
            'Ces trois macros reposent sur les traits PartialEq (pour comparer) et Debug (pour afficher '
                'les valeurs en cas d\'échec) : toute valeur comparée avec assert_eq! doit implémenter ces '
                'deux traits, souvent via #[derive(Debug, PartialEq)].',
            'Par défaut, cargo test exécute tous les tests en parallèle dans des threads séparés, pour '
                'aller vite sur de gros projets. Chaque test doit donc être indépendant des autres.',
          ],
          analogy:
              'Un test unitaire est comme un contrôleur qualité posté en bout de chaîne de montage : '
              'il vérifie une pièce précise contre une spécification connue, et déclenche une alarme '
              'immédiate dès qu\'une pièce ne correspond pas à l\'attendu.',
          codeExample: const CodeExample(
            caption: 'Deux tests unitaires simples pour une fonction addition',
            code:
                'fn addition(a: i32, b: i32) -> i32 {\n'
                '    a + b\n'
                '}\n'
                '\n'
                '#[test]\n'
                'fn addition_de_deux_nombres() {\n'
                '    assert_eq!(addition(2, 3), 5);\n'
                '}\n'
                '\n'
                '#[test]\n'
                'fn addition_est_commutative() {\n'
                '    assert_eq!(addition(2, 3), addition(3, 2));\n'
                '}',
            lineNotes: [
              LineNote(
                line: 5,
                explanation: '#[test] marque la fonction suivante comme un test exécuté par cargo test.',
              ),
              LineNote(
                line: 7,
                explanation: 'assert_eq! compare les deux valeurs et affiche les deux côtés en cas d\'échec.',
              ),
              LineNote(
                line: 12,
                explanation: 'Un test peut aussi vérifier une propriété (ici, la commutativité) plutôt qu\'une seule valeur fixe.',
              ),
            ],
          ),
          keyPoints: const [
            '#[test] marque une fonction comme test, compilée et exécutée uniquement par cargo test.',
            'assert_eq! et assert_ne! affichent les deux valeurs comparées en cas d\'échec, contrairement à assert!.',
            'Les valeurs comparées doivent implémenter Debug et PartialEq.',
          ],
          warnings: const [
            'Les tests s\'exécutent en parallèle par défaut : évitez tout état partagé mutable global '
                '(fichier, variable statique) sans synchronisation, sous peine de résultats aléatoires.',
          ],
          commonMistakes: const [
            'Oublier ou mal orthographier #[test] : la fonction devient alors une fonction normale, jamais exécutée par cargo test, sans aucune erreur signalée.',
            'Utiliser assert!(a == b) plutôt que assert_eq!(a, b) : le message d\'échec de assert! ne montre pas les valeurs, ce qui rend le diagnostic bien plus difficile.',
          ],
          devTip:
              'Lancez cargo test -- --nocapture quand vous voulez voir les println! de vos tests même '
              'pour ceux qui réussissent : par défaut, cargo test masque leur sortie standard.',
          exerciseId: 'ex-l-16-1-1',
          correction:
              'assert_eq!(resultat, 5) panique et fait échouer le test si resultat ne vaut pas 5, en '
              'affichant explicitement les deux valeurs comparées pour faciliter le diagnostic.',
          summary: '#[test] déclare un test, assert_eq!/assert_ne! comparent des valeurs avec un message d\'échec explicite.',
        ),
        Lesson(
          id: 'l-16-1-2',
          chapterId: 'n16-c1',
          title: '#[should_panic], tests avec Result et #[cfg(test)]',
          objective: 'Tester qu\'une fonction panique avec #[should_panic] et écrire des tests renvoyant Result<(), E>.',
          estimatedMinutes: 7,
          introduction:
              'Certains tests doivent vérifier qu\'une erreur survient bien plutôt qu\'une valeur précise, '
              'et l\'opérateur ? peut rendre le code de test bien plus lisible.',
          explanation: const [
            'L\'attribut #[should_panic] indique qu\'un test est considéré comme réussi UNIQUEMENT si la '
                'fonction panique. On peut préciser expected = "..." pour vérifier qu\'un extrait précis '
                'du message de panic apparaît, et ainsi s\'assurer que c\'est bien LE bon panic qui a eu lieu.',
            'Une fonction de test peut aussi retourner Result<(), E> au lieu de (). Cela permet d\'utiliser '
                'l\'opérateur ? à l\'intérieur du test : Ok(()) signale un succès, tout Err(_) fait échouer '
                'le test en affichant l\'erreur.',
            'Par convention, les tests unitaires vivent dans le même fichier que le code testé, regroupés '
                'dans un sous-module annoté #[cfg(test)]. Cet attribut indique au compilateur de ne compiler '
                'ce module QUE lors d\'un cargo test, jamais dans le binaire final livré.',
            'À l\'intérieur de ce module, use super::*; importe tous les éléments du module parent, y compris '
                'ceux qui sont privés — c\'est ce qui permet de tester directement des fonctions non publiques.',
          ],
          analogy:
              'Tester un panic avec #[should_panic] revient à un crash-test automobile : on ne cherche pas '
              'à éviter la collision, on vérifie au contraire qu\'elle se produit bien, dans les conditions '
              'précises attendues (d\'où l\'intérêt de préciser expected pour cibler LE bon scénario de choc).',
          codeExample: const CodeExample(
            caption:
                'Tester un panic attendu et un test qui utilise l\'opérateur ?',
            code:
                'fn diviser(a: i32, b: i32) -> i32 {\n'
                '    if b == 0 {\n'
                '        panic!("division par zero");\n'
                '    }\n'
                '    a / b\n'
                '}\n'
                '\n'
                '#[cfg(test)]\n'
                'mod tests {\n'
                '    use super::*;\n'
                '\n'
                '    #[test]\n'
                '    #[should_panic(expected = "division par zero")]\n'
                '    fn diviser_par_zero_panique() {\n'
                '        diviser(10, 0);\n'
                '    }\n'
                '\n'
                '    #[test]\n'
                '    fn diviser_fonctionne() -> Result<(), String> {\n'
                '        if diviser(10, 2) == 5 {\n'
                '            Ok(())\n'
                '        } else {\n'
                '            Err(String::from("le resultat attendu etait 5"))\n'
                '        }\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(
                line: 8,
                explanation: '#[cfg(test)] exclut ce module du binaire final, il n\'est compilé que pour cargo test.',
              ),
              LineNote(
                line: 10,
                explanation: 'use super::*; rend visibles les éléments du module parent, y compris les privés.',
              ),
              LineNote(
                line: 13,
                explanation: 'expected filtre le message de panic : le test échoue si un AUTRE panic survient.',
              ),
              LineNote(
                line: 19,
                explanation: 'Le test renvoie Result<(), String> : Ok(()) = succès, Err(_) = échec affiché.',
              ),
            ],
          ),
          keyPoints: const [
            '#[should_panic] valide qu\'un panic! survient ; expected filtre le message attendu.',
            'Un test peut renvoyer Result<(), E> pour profiter de l\'opérateur ?.',
            '#[cfg(test)] mod tests { use super::*; ... } est la convention standard pour les tests unitaires.',
          ],
          warnings: const [
            '#[should_panic] sans expected valide N\'IMPORTE QUEL panic, même un panic totalement étranger '
                'au comportement testé : précisez toujours expected pour cibler le bon scénario.',
          ],
          commonMistakes: const [
            'Combiner #[should_panic] avec un retour Result<(), E> : les deux mécanismes sont incompatibles sur le même test.',
            'Oublier use super::*; dans le module tests, ce qui rend invisibles les fonctions du module parent qu\'on veut tester.',
          ],
          devTip:
              'Rédigez toujours expected avec un extrait court et stable du message de panic, pas la phrase '
              'entière : cela évite de casser vos tests au moindre reformulage du message d\'erreur.',
          exerciseId: 'ex-l-16-1-2',
          correction:
              'Une fonction de test utilisant l\'opérateur ? doit renvoyer Result<(), E> : Ok(()) est interprété '
              'comme un succès, tout Err(_) comme un échec affiché par cargo test.',
          summary: '#[should_panic(expected = "...")] teste un panic précis ; Result<(), E> permet d\'utiliser ? dans un test.',
        ),
      ],
    ),
    Chapter(
      id: 'n16-c2',
      levelId: 'niveau-16',
      title: 'Tests d\'intégration et organisation',
      description: 'Le dossier tests/, la différence avec les tests unitaires, et les options de filtrage de cargo test.',
      lessons: [
        Lesson(
          id: 'l-16-2-1',
          chapterId: 'n16-c2',
          title: 'Tests d\'intégration : le dossier tests/',
          objective: 'Comprendre la différence entre tests unitaires et tests d\'intégration, et écrire un test d\'intégration.',
          estimatedMinutes: 7,
          introduction:
              'Les tests d\'intégration vivent dans un dossier tests/ séparé et testent la bibliothèque '
              'comme le ferait un utilisateur externe, uniquement via son API publique.',
          explanation: const [
            'Cargo reconnaît automatiquement tout fichier .rs placé dans un dossier tests/ à la racine '
                'du projet. Chacun de ces fichiers est compilé comme un crate séparé, lié à votre '
                'bibliothèque exactement comme le ferait un utilisateur externe via use.',
            'Conséquence directe : seuls les éléments marqués pub sont visibles et testables depuis '
                'tests/. C\'est un excellent garde-fou pédagogique qui force à concevoir une API publique '
                'cohérente, puisque les tests d\'intégration ne peuvent jamais « tricher » en accédant à '
                'des détails internes.',
            'cargo test exécute dans l\'ordre les tests unitaires (dans src/), puis les tests '
                'd\'intégration (dans tests/), puis les tests de documentation (doctests des commentaires ///).',
            'Pour du code partagé entre plusieurs fichiers de tests d\'intégration (fonctions utilitaires '
                'communes), on le place dans tests/common/mod.rs : ce nom particulier indique à Cargo de ne '
                'PAS le traiter comme un fichier de test à part entière.',
          ],
          analogy:
              'Un test unitaire, c\'est le contrôle qualité fait À L\'INTÉRIEUR de l\'usine, pièce par pièce. '
              'Un test d\'intégration, c\'est un client qui reçoit le produit fini et ne peut appuyer que '
              'sur les boutons visibles depuis l\'extérieur du boîtier.',
          codeExample: const CodeExample(
            caption:
                'Une fonction publique testée depuis un test d\'intégration',
            code:
                '// src/lib.rs\n'
                'pub fn addition(a: i32, b: i32) -> i32 {\n'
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
            lineNotes: [
              LineNote(
                line: 2,
                explanation: 'pub est indispensable : sans lui, la fonction serait invisible depuis tests/.',
              ),
              LineNote(
                line: 7,
                explanation: 'Le test importe la fonction exactement comme le ferait un crate externe utilisateur.',
              ),
              LineNote(
                line: 11,
                explanation: 'Le test vérifie le comportement observable depuis l\'extérieur du crate.',
              ),
            ],
          ),
          keyPoints: const [
            'Chaque fichier de tests/ est compilé comme un crate externe séparé, lié à la bibliothèque.',
            'Seuls les éléments pub du crate sont visibles depuis un test d\'intégration.',
            'tests/common/mod.rs est la convention pour du code utilitaire partagé, non traité comme test.',
          ],
          warnings: const [
            'Un dossier tests/ nécessite que le projet expose une cible bibliothèque (src/lib.rs) : '
                'un projet purement binaire (src/main.rs seul) n\'a pas d\'API publique à importer depuis tests/.',
          ],
          commonMistakes: const [
            'Oublier pub sur une fonction que l\'on veut couvrir par un test d\'intégration.',
            'Nommer un fichier utilitaire tests/helpers.rs au lieu de tests/common/mod.rs : Cargo le traiterait alors comme un fichier de test à part entière, sans aucun #[test] dedans, ce qui n\'a pas de sens.',
          ],
          devTip:
              'Utilisez cargo test --test integration_addition pour exécuter uniquement les tests d\'un '
              'fichier précis du dossier tests/, plutôt que toute la suite.',
          exerciseId: 'ex-l-16-2-1',
          correction:
              'La fonction addition doit être déclarée pub fn addition(...) dans src/lib.rs : un test '
              'd\'intégration ne voit que l\'API publique du crate testé, jamais ses éléments privés.',
          summary: 'Les tests d\'intégration (dossier tests/) valident l\'API publique du crate, comme le ferait un utilisateur externe.',
        ),
        Lesson(
          id: 'l-16-2-2',
          chapterId: 'n16-c2',
          title: 'Organiser et filtrer ses tests',
          objective: 'Filtrer l\'exécution des tests avec cargo test <nom>, ignorer certains tests avec #[ignore], et contrôler la parallélisation.',
          estimatedMinutes: 6,
          introduction:
              'Sur un projet comptant des centaines de tests, on a rarement besoin de tous les relancer '
              'à chaque fois : cargo test propose des filtres et des options fines pour cibler précisément.',
          explanation: const [
            'cargo test <sous-chaine> n\'exécute que les tests dont le nom contient cette sous-chaîne. '
                'C\'est le moyen le plus rapide de ne relancer qu\'un test précis pendant le développement.',
            'L\'attribut #[ignore], placé juste après #[test], marque un test comme lent ou coûteux : '
                'il est sauté par défaut, mais reste exécutable explicitement avec cargo test -- --ignored '
                '(ou cargo test -- --include-ignored pour tout exécuter, ignorés compris).',
            'cargo test -- --test-threads=1 force une exécution séquentielle plutôt que parallèle : '
                'indispensable quand plusieurs tests partagent un état externe (fichier temporaire, variable '
                'd\'environnement) qui ne supporte pas des accès concurrents.',
            'cargo test -- --nocapture désactive la capture de la sortie standard : les println! des '
                'tests, y compris ceux qui réussissent, s\'affichent alors dans la console.',
          ],
          analogy:
              'C\'est comme un plateau d\'analyses médicales : les examens rapides et routiniers tournent à '
              'chaque visite, tandis que les examens lourds (comme un scanner complet) sont mis de côté '
              '(#[ignore]) et ne sont déclenchés que sur demande explicite.',
          codeExample: const CodeExample(
            caption: 'Un test rapide et un test lent marqué #[ignore]',
            code:
                '#[test]\n'
                'fn test_rapide() {\n'
                '    assert_eq!(2 + 2, 4);\n'
                '}\n'
                '\n'
                '#[test]\n'
                '#[ignore]\n'
                'fn test_lent_calcul_lourd() {\n'
                '    let resultat = (1..=1_000_000).sum::<u64>();\n'
                '    assert_eq!(resultat, 500_000_500_000);\n'
                '}',
            lineNotes: [
              LineNote(
                line: 7,
                explanation: '#[ignore] exclut ce test de l\'exécution par défaut de cargo test.',
              ),
              LineNote(
                line: 9,
                explanation: 'Un calcul volontairement lourd, typique d\'un test qu\'on ne veut pas relancer en boucle.',
              ),
            ],
          ),
          keyPoints: const [
            'cargo test <sous-chaine> filtre les tests exécutés par leur nom.',
            '#[ignore] saute un test par défaut ; cargo test -- --ignored l\'exécute explicitement.',
            'cargo test -- --test-threads=1 force une exécution séquentielle en cas d\'état partagé.',
          ],
          warnings: const [
            'Un test ignoré (#[ignore]) reste du code compilé et vérifié : il n\'est pas commenté, seulement '
                'sauté à l\'exécution. Une régression dans un test ignoré passe silencieusement inaperçue tant qu\'on ne le lance pas explicitement.',
          ],
          commonMistakes: const [
            'Marquer trop de tests #[ignore] « pour aller plus vite » et finir par ne plus jamais les relancer du tout.',
            'Oublier les deux tirets -- avant les options de l\'exécutable de test : cargo test --ignored (sans le --) est interprété différemment par Cargo lui-même.',
          ],
          devTip:
              'Ajoutez systématiquement un commentaire au-dessus de tout #[ignore] expliquant POURQUOI '
              'le test est ignoré (lenteur, dépendance réseau...), pour que l\'équipe sache s\'il faut le lancer manuellement.',
          exerciseId: 'ex-l-16-2-2',
          correction:
              'L\'attribut #[ignore], placé juste après #[test], exclut la fonction de l\'exécution par '
              'défaut ; cargo test -- --ignored permet de la lancer explicitement malgré tout.',
          summary: 'cargo test filtre par nom, #[ignore] met de côté les tests lents, --test-threads=1 sérialise l\'exécution.',
        ),
      ],
    ),
    Chapter(
      id: 'n16-c3',
      levelId: 'niveau-16',
      title: 'Bonnes pratiques des tests unitaires',
      description: 'Ce qui distingue un bon test unitaire : isolation, structure Arrange-Act-Assert, et noms descriptifs.',
      lessons: [
        Lesson(
          id: 'l-16-3-1',
          chapterId: 'n16-c3',
          title: 'Qu\'est-ce qu\'un bon test unitaire ?',
          objective: 'Identifier les caractéristiques d\'un bon test unitaire et appliquer la structure Arrange-Act-Assert pour écrire des tests clairs et maintenables.',
          estimatedMinutes: 7,
          introduction:
              'Savoir écrire #[test] ne suffit pas : un test mal conçu peut être aussi trompeur qu\'utile. '
              'La qualité d\'un test unitaire se juge à sa clarté, son isolation et sa capacité à échouer pour une seule raison précise.',
          explanation: const [
            'Un test unitaire vérifie UNE unité de comportement, isolée du reste du système : pas d\'accès '
                'réseau, pas de fichier sur le disque, pas d\'état mutable partagé entre tests. Cette isolation '
                'le rend rapide et parfaitement déterministe — il donne toujours le même résultat, quel que soit '
                'l\'ordre ou le moment où il s\'exécute.',
            'La structure Arrange-Act-Assert (préparer, agir, vérifier) organise visuellement un test en trois '
                'phases distinctes : on prépare l\'état initial (Arrange), on déclenche une action unique sur le '
                'code testé (Act), puis on vérifie le résultat obtenu (Assert). Séparer ces trois phases rend un '
                'test lisible d\'un coup d\'œil, même pour quelqu\'un qui ne l\'a jamais vu.',
            'Le nom d\'une fonction de test doit décrire précisément CE QUI est vérifié et DANS QUELLES '
                'CONDITIONS, par exemple retirer_plus_que_le_solde_echoue plutôt que test1 ou test_retrait. '
                'Dans un rapport d\'échec de cargo test, le nom du test est souvent la première (et parfois la '
                'seule) information lue : il doit à lui seul orienter vers la cause probable du problème.',
            'Un test doit rester focalisé sur un seul scénario logique. Plusieurs assert! qui vérifient le '
                'MÊME résultat sont acceptables dans un test, mais empiler plusieurs scénarios indépendants dans '
                'une seule fonction de test est à éviter : au premier échec, l\'exécution s\'arrête, masquant '
                'l\'état de toutes les vérifications suivantes.',
          ],
          analogy:
              'Un bon test unitaire est comme une question d\'examen bien posée : elle porte sur une seule '
              'notion précise, formulée sans ambiguïté, de sorte qu\'une mauvaise réponse indique exactement ce '
              'qui n\'a pas été compris — plutôt qu\'une question fourre-tout où un échec ne révèle rien de précis.',
          codeExample: const CodeExample(
            caption: 'Deux tests isolés, structurés selon Arrange-Act-Assert',
            code:
                'struct CompteBancaire {\n'
                '    solde: i64,\n'
                '}\n'
                '\n'
                'impl CompteBancaire {\n'
                '    fn retirer(&mut self, montant: i64) -> Result<(), String> {\n'
                '        if montant > self.solde {\n'
                '            return Err(String::from("solde insuffisant"));\n'
                '        }\n'
                '        self.solde -= montant;\n'
                '        Ok(())\n'
                '    }\n'
                '}\n'
                '\n'
                '#[cfg(test)]\n'
                'mod tests {\n'
                '    use super::*;\n'
                '\n'
                '    #[test]\n'
                '    fn retirer_un_montant_valide_diminue_le_solde() {\n'
                '        // Arrange\n'
                '        let mut compte = CompteBancaire { solde: 100 };\n'
                '\n'
                '        // Act\n'
                '        let resultat = compte.retirer(30);\n'
                '\n'
                '        // Assert\n'
                '        assert!(resultat.is_ok());\n'
                '        assert_eq!(compte.solde, 70);\n'
                '    }\n'
                '\n'
                '    #[test]\n'
                '    fn retirer_plus_que_le_solde_echoue() {\n'
                '        let mut compte = CompteBancaire { solde: 50 };\n'
                '\n'
                '        let resultat = compte.retirer(80);\n'
                '\n'
                '        assert!(resultat.is_err());\n'
                '        assert_eq!(compte.solde, 50);\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(
                line: 22,
                explanation: '// Arrange marque la phase de préparation : on construit l\'état initial nécessaire au test.',
              ),
              LineNote(
                line: 25,
                explanation: '// Act : un seul appel à la méthode testée, jamais plusieurs actions mélangées.',
              ),
              LineNote(
                line: 28,
                explanation: '// Assert vérifie le résultat ET l\'effet de bord attendu (le solde a bien changé).',
              ),
              LineNote(
                line: 37,
                explanation: 'Un second test isole un scénario différent (retrait refusé) plutôt que de l\'ajouter au premier test.',
              ),
            ],
          ),
          keyPoints: const [
            'Un test unitaire vérifie UNE unité de comportement, isolée, rapide et déterministe (pas d\'accès réseau/disque).',
            'La structure Arrange-Act-Assert rend un test lisible en un coup d\'œil : préparation, action, vérification.',
            'Un nom de test descriptif (retirer_plus_que_le_solde_echoue) documente à lui seul ce qui est vérifié.',
          ],
          warnings: const [
            'Un test qui dépend de l\'ordre d\'exécution des autres tests (état global partagé) est fragile : '
                'cargo test exécute les tests en parallèle par défaut, un tel test peut passer ou échouer de façon incohérente.',
          ],
          commonMistakes: const [
            'Écrire un unique test géant qui vérifie dix scénarios différents à la suite : au premier assert! qui échoue, le test s\'arrête, masquant l\'état des vérifications suivantes.',
            'Copier-coller un test existant en changeant juste une valeur, sans renommer la fonction de façon descriptive : impossible ensuite de savoir, dans un rapport d\'échec, quel scénario a été testé.',
          ],
          devTip:
              'Quand un test échoue, son seul nom devrait déjà vous orienter vers la cause probable, avant '
              'même d\'ouvrir le code : investissez dans des noms de tests aussi précis que des titres de bug report.',
          exerciseId: 'ex-l-16-3-1',
          correction:
              'Le test retirer_plus_que_le_solde_echoue vérifie un unique scénario (retrait refusé) via la '
              'structure Arrange-Act-Assert : préparation d\'un compte à 50, tentative de retrait de 80, puis '
              'vérification que l\'opération échoue et que le solde reste inchangé.',
          summary: 'Un bon test unitaire est isolé, rapide, nommé de façon descriptive, et suit la structure Arrange-Act-Assert pour rester lisible.',
        ),
      ],
    ),
    chapterN16C4,
  ],
);
