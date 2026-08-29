import '../../../domain/models/lesson.dart';

final level20 = LearningLevel(
  id: 'niveau-20',
  index: 20,
  title: 'Expert',
  subtitle: 'Performance, profiling et bonnes pratiques pour écrire du Rust de niveau expert, prêt pour la production.',
  chapters: [
    Chapter(
      id: 'n20-c1',
      levelId: 'niveau-20',
      title: 'Performance et allocations mémoire',
      description: 'Comprendre le coût réel des allocations sur le tas et les abstractions Rust qui ne coûtent rien à l\'exécution.',
      lessons: [
        Lesson(
          id: 'l-20-1-1',
          chapterId: 'n20-c1',
          title: 'Stack, heap et coût réel des allocations',
          objective: 'Comprendre quand Rust alloue sur le tas et comment réduire les allocations inutiles dans du code sensible à la performance.',
          estimatedMinutes: 10,
          introduction: 'Chaque Box, Vec, String ou Rc alloue sur le tas : comprendre ce coût est essentiel pour écrire du code Rust réellement performant, pas seulement du code qui compile.',
          explanation: const [
            'Sur la pile (stack), la taille est connue à la compilation et l\'allocation ou la désallocation revient à déplacer un simple pointeur : c\'est quasi gratuit. Sur le tas (heap), l\'allocation passe par l\'allocateur système, doit trouver un bloc libre de la bonne taille, et peut fragmenter la mémoire au fil du temps : c\'est nettement plus coûteux.',
            'En Rust, Vec<T>, String, Box<T>, Rc<T>, Arc<T> et HashMap allouent tous sur le tas dès qu\'ils contiennent réellement des données. Connaître cette liste guide les choix de conception dans du code sensible à la performance.',
            'Pour réduire les allocations, on peut réutiliser des buffers existants avec .clear() suivi d\'une réutilisation au lieu de recréer une nouvelle collection, pré-allouer avec with_capacity quand la taille finale est connue à l\'avance, ou emprunter un &str plutôt que de cloner une String.',
            'Rc et surtout Arc ont un coût additionnel à chaque clonage : incrémenter le compteur de références (une opération atomique pour Arc, plus coûteuse qu\'un simple entier) n\'est pas gratuit. Il ne faut pas les utiliser par réflexe là où un simple emprunt (&T) suffirait.',
          ],
          analogy: 'Le stack, c\'est comme empiler des plateaux dans un self-service : poser et retirer un plateau est instantané. Le heap, c\'est comme commander un meuble sur mesure : il faut trouver de la place en réserve, potentiellement réorganiser l\'entrepôt, et ça prend du temps.',
          codeExample: const CodeExample(
            caption: 'Pré-allouer pour éviter des réallocations répétées',
            code: 'fn sans_capacite(n: usize) -> Vec<u32> {\n'
                '    let mut v = Vec::new();\n'
                '    for i in 0..n {\n'
                '        v.push(i as u32);\n'
                '    }\n'
                '    v\n'
                '}\n'
                '\n'
                'fn avec_capacite(n: usize) -> Vec<u32> {\n'
                '    let mut v = Vec::with_capacity(n);\n'
                '    for i in 0..n {\n'
                '        v.push(i as u32);\n'
                '    }\n'
                '    v\n'
                '}',
            lineNotes: [
              LineNote(line: 2, explanation: 'Vec::new() ne fait aucune allocation immédiate : la première allocation survient au premier push, avec une capacité initiale faible.'),
              LineNote(line: 4, explanation: 'Chaque fois que la capacité est dépassée, Vec réalloue un buffer plus grand, généralement en doublant, et copie les éléments existants : coûteux si répété n fois.'),
              LineNote(line: 10, explanation: 'with_capacity(n) alloue une seule fois un buffer de taille suffisante : aucune réallocation ni copie intermédiaire pendant la boucle.'),
            ],
          ),
          keyPoints: const [
            'Le stack est quasi gratuit ; le heap a un coût réel, entre recherche de bloc libre et potentielle fragmentation.',
            'Vec, String, Box, Rc, Arc et HashMap allouent sur le tas ; connaître leur coût guide les choix de conception.',
            'with_capacity évite les réallocations répétées quand la taille finale est connue ou estimable à l\'avance.',
          ],
          warnings: const [
            'Ne micro-optimisez pas prématurément : mesurez d\'abord, avec les outils du chapitre suivant, avant de complexifier du code pour un gain de performance hypothétique.',
          ],
          commonMistakes: const [
            'Cloner une String ou un Vec par réflexe pour satisfaire le borrow checker au lieu de restructurer le code pour emprunter avec &  : ça compile, mais ça multiplie les allocations inutiles.',
          ],
          devTip: 'En cas de doute sur le coût d\'une allocation dans une boucle chaude, demandez-vous d\'abord si with_capacity, un &str à la place d\'un String, ou un emprunt à la place d\'un clone suffiraient : ce sont les trois optimisations les plus rentables avant d\'envisager quoi que ce soit de plus complexe.',
          exerciseId: 'ex-l-20-1-1',
          correction: 'Faux : Vec::new() (comme String::new()) est conçu pour être gratuit, avec une capacité de 0 et sans toucher l\'allocateur ; la première allocation réelle n\'a lieu qu\'au premier push, reserve ou with_capacity explicite.',
          summary: 'Le stack est quasi gratuit, le heap a un coût réel ; with_capacity et l\'emprunt plutôt que le clone sont les premiers réflexes pour réduire les allocations inutiles.',
        ),
        Lesson(
          id: 'l-20-1-2',
          chapterId: 'n20-c1',
          title: 'Zero-cost abstractions : itérateurs et monomorphisation',
          objective: 'Comprendre pourquoi les itérateurs Rust compilent aussi vite qu\'une boucle manuelle grâce à la monomorphisation et à l\'inlining.',
          estimatedMinutes: 10,
          introduction: '« Zero-cost abstraction » signifie qu\'une abstraction de haut niveau, comme un itérateur ou un générique, ne coûte rien de plus à l\'exécution qu\'un code bas niveau écrit à la main.',
          explanation: const [
            'Les itérateurs, avec map, filter, sum et les autres, sont des structs génériques implémentant le trait Iterator. Enchaîner .map().filter().sum() construit un type composé connu à la compilation, pas une liste de callbacks appelés dynamiquement.',
            'Le compilateur inline agressivement les appels à next() et les closures passées à map ou filter : le code machine généré, une fois optimisé en mode release, ressemble à une boucle for manuelle équivalente.',
            'La monomorphisation duplique une fonction générique par type concret utilisé à l\'appel : pas de vtable, pas d\'indirection à l\'exécution, contrairement à dyn Trait qui, lui, a un coût réel via une table de méthodes virtuelles.',
            'Nuance importante : ces garanties ne valent qu\'en mode release, avec cargo build --release et les optimisations activées. En mode debug, les itérateurs peuvent être significativement plus lents qu\'une boucle manuelle, car rien n\'est inliné.',
          ],
          analogy: 'Une abstraction zero-cost, c\'est comme un plan d\'architecte détaillé qui, une fois le bâtiment construit en mode release, disparaît complètement : il ne reste que les murs, le code machine optimisé, pas le papier du plan.',
          codeExample: const CodeExample(
            caption: 'Deux façons équivalentes de sommer les carrés des nombres pairs',
            code: 'fn version_iterateur(nombres: &[i32]) -> i32 {\n'
                '    nombres.iter()\n'
                '        .filter(|&&n| n % 2 == 0)\n'
                '        .map(|&n| n * n)\n'
                '        .sum()\n'
                '}\n'
                '\n'
                'fn version_boucle(nombres: &[i32]) -> i32 {\n'
                '    let mut total = 0;\n'
                '    for &n in nombres {\n'
                '        if n % 2 == 0 {\n'
                '            total += n * n;\n'
                '        }\n'
                '    }\n'
                '    total\n'
                '}',
            lineNotes: [
              LineNote(line: 2, explanation: 'En mode release, le compilateur inline filter, map et sum jusqu\'à produire un code machine quasiment identique à la boucle manuelle ci-dessous.'),
              LineNote(line: 3, explanation: 'Le double & dans |&&n| déréférence l\'Item de iter(), qui donne &i32, puis le motif reçu par le filtre.'),
              LineNote(line: 9, explanation: 'version_boucle fait exactement le même travail écrit à la main : c\'est, en substance, ce que produit le compilateur à partir de la version itérateur optimisée.'),
            ],
          ),
          keyPoints: const [
            'Les itérateurs Rust sont des types génériques statiquement connus, pas des objets dynamiques : le compilateur peut les inliner entièrement.',
            'La monomorphisation duplique le code générique par type concret, éliminant toute indirection à l\'exécution, contrairement à dyn Trait qui utilise une vtable.',
            'Les garanties zero-cost ne s\'observent qu\'en mode release : le mode debug n\'inline pas et peut donc être plus lent avec des itérateurs qu\'avec une boucle manuelle.',
          ],
          warnings: const [
            'Ne jugez jamais la performance d\'un code Rust en mode debug : comparez toujours en --release, seul mode où les optimisations comme l\'inlining et la monomorphisation sont actives.',
          ],
          commonMistakes: const [
            'Éviter les itérateurs par crainte de perte de performance : en pratique, le code idiomatique avec itérateurs est aussi rapide qu\'une boucle manuelle en release, et souvent plus facile à vérifier correct.',
          ],
          devTip: 'Si vous devez absolument comparer deux implémentations, ne vous fiez pas à votre intuition : utilisez criterion, présenté dans le chapitre suivant, qui élimine le bruit de mesure et confirme ou infirme objectivement laquelle est plus rapide.',
          exerciseId: 'ex-l-20-1-2',
          correction: 'fn traiter<T: IntoIterator<Item = i32>>(donnees: T) est monomorphisée pour chaque type concret appelant, sans aucune indirection à l\'exécution, alors que dyn Iterator introduit une vtable et donc un coût réel à chaque appel.',
          summary: 'Les itérateurs et les génériques Rust sont des abstractions zero-cost grâce à la monomorphisation et à l\'inlining, à condition de mesurer en mode release.',
        ),
      ],
    ),
    Chapter(
      id: 'n20-c2',
      levelId: 'niveau-20',
      title: 'Profiling et benchmarks',
      description: 'Mesurer avant d\'optimiser : benchmarks fiables avec criterion et identification des points chauds avec un profileur.',
      lessons: [
        Lesson(
          id: 'l-20-2-1',
          chapterId: 'n20-c2',
          title: 'Benchmarks fiables avec criterion',
          objective: 'Écrire des benchmarks reproductibles avec le crate criterion plutôt que de mesurer à la main avec Instant::now().',
          estimatedMinutes: 10,
          introduction: 'Mesurer la performance à la main avec un chronomètre artisanal donne des résultats bruités et trompeurs ; criterion automatise des mesures statistiquement fiables.',
          explanation: const [
            'Un seul appel à Instant::now() autour d\'un bloc de code ne dit presque rien : bruit du système d\'exploitation, cache CPU pas encore chaud, variance d\'une seule exécution, aucune détection de régression d\'une version à l\'autre.',
            'criterion exécute la fonction mesurée des centaines ou des milliers de fois, calcule une distribution statistique, détecte automatiquement les valeurs aberrantes, et compare avec le run précédent pour signaler une régression ou une amélioration.',
            'La structure attendue est un dossier benches/ à la racine du crate, criterion en dev-dependency, et les macros criterion_group! et criterion_main! qui déclarent le point d\'entrée du binaire de benchmark, lancé avec cargo bench.',
            'std::hint::black_box empêche le compilateur d\'optimiser complètement un calcul dont le résultat n\'est jamais utilisé ensuite, ce qui fausserait le benchmark en supprimant purement et simplement le travail à mesurer.',
          ],
          analogy: 'Chronométrer une fois avec Instant::now(), c\'est comme juger la forme d\'un coureur sur un seul sprint un jour de vent ; criterion, c\'est le faire courir la même distance des centaines de fois dans des conditions contrôlées et en tirer une moyenne statistiquement fiable.',
          codeExample: const CodeExample(
            caption: 'Un benchmark criterion pour une fonction de tri',
            code: 'use criterion::{black_box, criterion_group, criterion_main, Criterion};\n'
                '\n'
                'fn tri_bulle(donnees: &mut Vec<i32>) {\n'
                '    let n = donnees.len();\n'
                '    for i in 0..n {\n'
                '        for j in 0..n - i - 1 {\n'
                '            if donnees[j] > donnees[j + 1] {\n'
                '                donnees.swap(j, j + 1);\n'
                '            }\n'
                '        }\n'
                '    }\n'
                '}\n'
                '\n'
                'fn bench_tri(c: &mut Criterion) {\n'
                '    c.bench_function("tri_bulle_1000", |b| {\n'
                '        b.iter(|| {\n'
                '            let mut v: Vec<i32> = (0..1000).rev().collect();\n'
                '            tri_bulle(black_box(&mut v));\n'
                '        });\n'
                '    });\n'
                '}\n'
                '\n'
                'criterion_group!(benches, bench_tri);\n'
                'criterion_main!(benches);',
            lineNotes: [
              LineNote(line: 15, explanation: 'bench_function nomme le benchmark, visible dans le rapport HTML généré, et reçoit une closure exécutée un grand nombre de fois.'),
              LineNote(line: 17, explanation: 'Les données sont recréées à chaque itération à l\'intérieur de b.iter() : sinon on mesurerait le tri d\'un vecteur déjà trié après la première itération.'),
              LineNote(line: 18, explanation: 'black_box empêche le compilateur de constater que le résultat n\'est jamais lu et d\'éliminer l\'appel entier par optimisation morte.'),
              LineNote(line: 23, explanation: 'criterion_group! regroupe les fonctions de benchmark, criterion_main! génère le point d\'entrée du binaire de benchmark, lancé via cargo bench.'),
            ],
          ),
          keyPoints: const [
            'criterion exécute chaque benchmark un grand nombre de fois et fournit une analyse statistique avec détection de régression.',
            'black_box empêche le compilateur d\'optimiser un calcul dont le résultat semble inutilisé, ce qui fausserait la mesure.',
            'Les données à mesurer doivent être régénérées à l\'intérieur de b.iter() pour ne pas mesurer un cas déjà favorable après la première itération.',
          ],
          warnings: const [
            'Toujours interpréter les résultats de cargo bench en gardant à l\'esprit que criterion compile déjà en mode optimisé : benchmarker du code non optimisé ne dit rien de la performance réelle.',
          ],
          commonMistakes: const [
            'Placer la préparation des données, comme l\'allocation ou la génération, en dehors de b.iter() alors qu\'elle devrait en faire partie : mal placé, on mesure autre chose que ce qu\'on croit mesurer.',
          ],
          devTip: 'Comparez systématiquement les rapports générés par criterion dans target/criterion/ entre deux branches avant de fusionner une optimisation : criterion signale explicitement les régressions de performance d\'un run à l\'autre.',
          exerciseId: 'ex-l-20-2-1',
          correction: 'L\'ordre correct part de la configuration vers l\'exécution : déclarer la dépendance, créer le fichier de benchmark, écrire la fonction de mesure avec black_box, déclarer les macros de point d\'entrée qui la référencent, puis lancer cargo bench.',
          summary: 'criterion remplace les mesures artisanales par des benchmarks statistiquement fiables, à condition de bien isoler ce que b.iter() mesure réellement.',
        ),
        Lesson(
          id: 'l-20-2-2',
          chapterId: 'n20-c2',
          title: 'Profiler pour trouver les vrais points chauds',
          objective: 'Utiliser un profileur, comme perf associé à cargo-flamegraph, pour identifier où le temps est réellement passé, plutôt que de deviner.',
          estimatedMinutes: 11,
          introduction: 'L\'intuition sur l\'endroit où un programme passe son temps est souvent fausse : un profileur mesure la réalité au lieu de la supposer.',
          explanation: const [
            'Le profiling échantillonne périodiquement la pile d\'appels pendant l\'exécution, par exemple avec perf record sous Linux, pour construire une image statistique de là où le CPU passe réellement son temps.',
            'cargo-flamegraph génère une visualisation à partir de ces échantillons : chaque barre horizontale est une fonction, sa largeur est proportionnelle au temps passé en elle et dans ses appels ; les tours les plus larges en haut de la pile sont les vrais points chauds.',
            'Un profil exploitable exige de conserver les symboles de débogage même en release, avec debug = true dans le profil release de Cargo.toml : sans eux, les noms de fonctions n\'apparaissent pas et le flamegraph devient illisible.',
            'La règle d\'or est de ne jamais optimiser à l\'instinct : profiler d\'abord, optimiser la fonction qui apparaît réellement en haut du flamegraph, puis re-profiler pour vérifier le gain réel, car l\'optimisation la plus intuitive n\'est pas toujours celle qui compte le plus.',
          ],
          analogy: 'Optimiser sans profiler, c\'est comme réparer une voiture bruyante en changeant des pièces au hasard ; un flamegraph, c\'est le diagnostic du garagiste qui branche l\'ordinateur de bord et indique exactement quelle pièce use le plus.',
          codeExample: const CodeExample(
            caption: 'Configurer un profil release exploitable par un profileur',
            code: '# Cargo.toml : conserver les symboles en release\n'
                '[profile.release]\n'
                'debug = true\n'
                'codegen-units = 1\n'
                '\n'
                '# Générer le flamegraph du binaire\n'
                'cargo flamegraph --bin mon_serveur',
            lineNotes: [
              LineNote(line: 3, explanation: 'debug = true conserve les symboles de débogage même en release : sans eux, le flamegraph affiche des adresses mémoire illisibles au lieu de noms de fonctions.'),
              LineNote(line: 4, explanation: 'codegen-units = 1 réduit le parallélisme de compilation mais permet des optimisations inter-fonctions plus agressives, plus proches du binaire réellement distribué.'),
              LineNote(line: 7, explanation: 'cargo flamegraph lance le binaire sous perf, échantillonne la pile d\'appels, et génère un SVG interactif du temps passé par fonction.'),
            ],
          ),
          keyPoints: const [
            'Un profileur mesure la réalité de l\'exécution ; l\'intuition sur les points chauds est fréquemment fausse.',
            'Un flamegraph exploitable exige des symboles de debug conservés en profil release, avec debug = true.',
            'La méthode correcte est de profiler, d\'optimiser la fonction réellement en haut du graphe, puis de re-profiler pour confirmer le gain.',
          ],
          warnings: const [
            'Ne profilez jamais un build debug, lancé sans --release : les temps mesurés n\'ont aucun rapport avec ceux du binaire réellement livré aux utilisateurs.',
          ],
          commonMistakes: const [
            'Optimiser la première fonction qui semble lente en lisant simplement le code, sans avoir vérifié sur le flamegraph qu\'elle représente une part significative du temps total.',
          ],
          devTip: 'Gardez un flamegraph de référence, pris avant optimisation, archivé quelque part : c\'est la meilleure preuve, lors d\'une revue de code, qu\'une optimisation apporte un gain réel et non un simple ressenti.',
          exerciseId: 'ex-l-20-2-2',
          correction: 'strip = true supprime les symboles de débogage du binaire release, empêchant le profileur de résoudre les noms de fonctions ; il faut le retirer, ou créer un profil de profiling dédié qui n\'active pas strip et active debug = true.',
          summary: 'Un profileur comme cargo-flamegraph révèle les vrais points chauds d\'un programme, à condition de compiler en release avec les symboles de débogage conservés.',
        ),
      ],
    ),
    Chapter(
      id: 'n20-c3',
      levelId: 'niveau-20',
      title: 'Design patterns Rust et code production-ready',
      description: 'Builder, newtype, typestate, et les réflexes de qualité, tests et sécurité qui rendent un code prêt pour la production.',
      lessons: [
        Lesson(
          id: 'l-20-3-1',
          chapterId: 'n20-c3',
          title: 'Design patterns idiomatiques : builder, newtype, typestate',
          objective: 'Reconnaître et utiliser trois patterns Rust courants : builder pattern, newtype pattern et typestate pattern.',
          estimatedMinutes: 12,
          introduction: 'Rust n\'a pas d\'héritage ni de constructeurs surchargés : certains patterns se sont imposés dans l\'écosystème pour compenser, tout en tirant parti du système de types.',
          explanation: const [
            'Le builder pattern construit un objet complexe étape par étape via des méthodes chaînées, chacune prenant self et retournant Self : c\'est utile quand une struct a beaucoup de champs optionnels, pour éviter des constructeurs à de nombreux paramètres positionnels.',
            'Le newtype pattern enveloppe un type existant dans une tuple struct à un champ, comme struct Meters(f64), pour lui donner une identité de type distincte et empêcher les erreurs de confusion entre unités ou domaines, sans coût à l\'exécution.',
            'Le typestate pattern encode un état dans le système de types via un paramètre générique marqueur, par exemple Connexion<NonAuthentifiee> face à Connexion<Authentifiee>, pour qu\'une opération invalide dans un état donné devienne une erreur de compilation plutôt qu\'une erreur à l\'exécution.',
            'Le fil conducteur des trois patterns est le même : déplacer la validation d\'une erreur potentielle à l\'exécution vers une impossibilité d\'écrire du code invalide, que le compilateur refuse directement.',
          ],
          analogy: 'Le typestate pattern, c\'est comme un tourniquet de métro qui ne s\'ouvre physiquement qu\'une fois le ticket validé : l\'erreur, passer sans ticket, n\'est pas gérée après coup, elle est rendue impossible par construction.',
          codeExample: const CodeExample(
            caption: 'Newtype et builder combinés pour une configuration serveur',
            code: 'struct Port(u16);\n'
                '\n'
                'struct ServeurConfig {\n'
                '    hote: String,\n'
                '    port: Port,\n'
                '    max_connexions: u32,\n'
                '}\n'
                '\n'
                'struct ServeurConfigBuilder {\n'
                '    hote: String,\n'
                '    port: u16,\n'
                '    max_connexions: u32,\n'
                '}\n'
                '\n'
                'impl ServeurConfigBuilder {\n'
                '    fn new(hote: &str) -> Self {\n'
                '        ServeurConfigBuilder { hote: hote.to_string(), port: 8080, max_connexions: 100 }\n'
                '    }\n'
                '\n'
                '    fn port(mut self, port: u16) -> Self {\n'
                '        self.port = port;\n'
                '        self\n'
                '    }\n'
                '\n'
                '    fn build(self) -> ServeurConfig {\n'
                '        ServeurConfig {\n'
                '            hote: self.hote,\n'
                '            port: Port(self.port),\n'
                '            max_connexions: self.max_connexions,\n'
                '        }\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: 'Port(u16) est un newtype : impossible de passer accidentellement un u16 représentant autre chose, comme un timeout, là où un port est attendu.'),
              LineNote(line: 16, explanation: 'new() fixe des valeurs par défaut raisonnables, port 8080 et 100 connexions max : l\'appelant ne renseigne que ce qu\'il veut personnaliser.'),
              LineNote(line: 20, explanation: 'Chaque méthode du builder consomme self et retourne Self, ce qui permet de chaîner .port(9000).build() de façon fluide.'),
              LineNote(line: 25, explanation: 'build() consomme le builder, self et non &self, et produit la struct finale : le builder ne peut plus être réutilisé après, ce qui est voulu.'),
            ],
          ),
          keyPoints: const [
            'Le builder pattern évite les constructeurs à trop de paramètres et rend la construction lisible via un enchaînement de méthodes.',
            'Le newtype pattern crée une distinction de type sans coût à l\'exécution, évitant des bugs de confusion d\'unités ou de sens.',
            'Le typestate pattern encode un état dans le type lui-même, transformant une erreur d\'usage potentielle en erreur de compilation.',
          ],
          warnings: const [
            'Un builder qui prend self, et non &mut self, par méthode interdit de le réutiliser après build() : c\'est voulu, mais surprend les développeurs venant d\'autres langages où le builder mute un objet partagé.',
          ],
          commonMistakes: const [
            'Utiliser un HashMap<String, String> générique pour une configuration plutôt qu\'une struct typée avec un builder : on perd toute vérification à la compilation au profit d\'erreurs qui ne se révèlent qu\'à l\'exécution.',
          ],
          devTip: 'Avant d\'ajouter un pattern, demandez-vous ce qu\'il rend impossible à exprimer en code invalide : si la réponse est « rien de plus qu\'une struct simple », le pattern ajoute de la complexité sans bénéfice.',
          exerciseId: 'ex-l-20-3-1',
          correction: 'Le typestate pattern résout le problème : Connexion<NonAuthentifiee> et Connexion<Authentifiee> sont deux types distincts via un paramètre générique marqueur, et envoyer() n\'est défini que dans impl Connexion<Authentifiee>, rendant l\'oubli de vérification impossible à la compilation.',
          summary: 'Builder, newtype et typestate sont trois patterns Rust qui déplacent des erreurs potentielles à l\'exécution vers des erreurs de compilation, sans coût supplémentaire.',
        ),
        Lesson(
          id: 'l-20-3-2',
          chapterId: 'n20-c3',
          title: 'Code prêt pour la production : tests, clippy, CI et sécurité',
          objective: 'Connaître les réflexes qui distinguent un code Rust qui compile d\'un code Rust prêt pour la production.',
          estimatedMinutes: 11,
          introduction: 'Faire compiler du Rust est la partie facile : le rendre maintenable, sûr et fiable en production demande une discipline supplémentaire, désormais standard dans l\'industrie.',
          explanation: const [
            'cargo clippy va au-delà du compilateur : il détecte des anti-patterns, des inefficacités et des pièges idiomatiques que rustc ne signale pas. L\'intégrer en CI avec -D warnings empêche toute régression de qualité au fil des contributions.',
            'Les tests unitaires vivent dans le même fichier via #[cfg(test)] mod tests, les tests d\'intégration dans tests/ n\'utilisent que l\'API publique, et les doctests, les exemples dans les commentaires ///, sont exécutés automatiquement par cargo test : une documentation qui ment devient une erreur de CI.',
            'Le code unsafe doit être minimisé et isolé ; chaque bloc unsafe devrait être accompagné d\'un commentaire // SAFETY: expliquant pourquoi l\'invariant requis est respecté, et idéalement encapsulé derrière une API sûre pour que le reste du code n\'ait jamais besoin d\'unsafe.',
            'cargo audit vérifie les dépendances par rapport à une base de vulnérabilités connues, RUSTSEC ; cargo deny peut en plus bannir certaines licences ou des crates dupliqués. Les deux s\'intègrent facilement en CI pour un projet destiné à la production.',
          ],
          analogy: 'clippy est comme un relecteur senior qui repère les mauvaises habitudes qu\'un compilateur, focalisé sur la seule correction du code, laisse passer ; cargo audit est le contrôle sanitaire qui vérifie que rien dans les ingrédients, les dépendances, n\'est listé comme dangereux.',
          codeExample: const CodeExample(
            caption: 'Isoler et documenter un bloc unsafe minimal',
            code: '/// Retourne le premier élément d\'un slice non vide.\n'
                '///\n'
                '/// # Panics\n'
                '/// Panique si `donnees` est vide.\n'
                'fn premier_rapide(donnees: &[i32]) -> i32 {\n'
                '    assert!(!donnees.is_empty(), "donnees ne doit pas être vide");\n'
                '\n'
                '    // SAFETY: on vient de vérifier que donnees.len() >= 1,\n'
                '    // l\'accès à l\'index 0 est donc toujours dans les bornes.\n'
                '    unsafe { *donnees.get_unchecked(0) }\n'
                '}',
            lineNotes: [
              LineNote(line: 3, explanation: 'Le commentaire /// # Panics documente le contrat de la fonction : c\'est une convention forte de l\'écosystème Rust pour tout ce qui peut paniquer.'),
              LineNote(line: 6, explanation: 'L\'assertion transforme un bug silencieux potentiel, une lecture hors bornes, en panique explicite et immédiate si l\'invariant n\'est pas respecté.'),
              LineNote(line: 8, explanation: 'Le commentaire SAFETY est une convention, vérifiable par le lint clippy undocumented_unsafe_blocks, qui explique pourquoi l\'invariant requis par get_unchecked est garanti ici.'),
              LineNote(line: 10, explanation: 'get_unchecked évite la vérification de borne de l\'indexation classique, un vrai gain de performance, mais un comportement indéfini si l\'invariant SAFETY n\'est pas garanti.'),
            ],
          ),
          keyPoints: const [
            'cargo clippy détecte des anti-patterns invisibles pour rustc ; -D warnings en CI empêche toute régression de qualité.',
            'Tests unitaires, tests d\'intégration et doctests forment ensemble un filet de sécurité exécuté par cargo test.',
            'Chaque bloc unsafe doit être minimal, isolé, et accompagné d\'un commentaire SAFETY expliquant l\'invariant garanti.',
          ],
          warnings: const [
            'get_unchecked, et unsafe en général, ne doit être utilisé qu\'après avoir mesuré un vrai gain de performance : dans l\'immense majorité du code applicatif, l\'indexation sûre normale est largement assez rapide.',
          ],
          commonMistakes: const [
            'Ajouter #[allow(clippy::all)] globalement pour faire taire des avertissements au lieu de les traiter un par un : cela masque aussi les vrais problèmes que clippy aurait détectés plus tard dans le même fichier.',
          ],
          devTip: 'Ajoutez cargo clippy -- -D warnings, cargo test et cargo audit comme étapes obligatoires de votre pipeline CI dès le premier commit d\'un nouveau projet : c\'est bien plus facile à maintenir que de les ajouter après coup sur une base de code déjà volumineuse.',
          exerciseId: 'ex-l-20-3-2',
          correction: 'Le unsafe sans commentaire SAFETY est le point le plus critique, car ici aucun code ne garantit réellement que valeurs n\'est pas vide ; l\'absence de clippy en CI est un problème structurel qui laisse passer ce genre de cas ; l\'absence de doctest est une question de qualité de documentation, moins bloquante.',
          summary: 'Un code Rust prêt pour la production combine clippy en CI, une pyramide de tests complète, et des blocs unsafe minimaux, isolés et documentés.',
        ),
      ],
    ),
  ],
);
