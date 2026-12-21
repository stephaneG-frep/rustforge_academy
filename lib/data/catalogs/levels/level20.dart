import '../../../domain/models/lesson.dart';
import 'extra/level20_extra.dart';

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
    Chapter(
      id: 'n20-c4',
      levelId: 'niveau-20',
      title: 'Sécurité, maintenance et optimisation avancée',
      description: 'Durcir un code exposé à des entrées non fiables, le faire évoluer sans casser ses utilisateurs, et choisir la bonne structure de données.',
      lessons: [
        Lesson(
          id: 'l-20-4-1',
          chapterId: 'n20-c4',
          title: 'Sécurité en Rust : dépassements d\'entier, panics et validation des entrées',
          objective: 'Prévenir les dépassements d\'entier, les panics déclenchés par des entrées non fiables, et durcir une fonction exposée à l\'extérieur.',
          estimatedMinutes: 11,
          introduction: 'La sécurité mémoire de Rust ne protège pas automatiquement contre les dépassements d\'entier, les panics sur entrée invalide ou les dépendances vulnérables : ce sont des responsabilités additionnelles du développeur.',
          explanation: const [
            'En mode debug, un dépassement d\'entier déclenche un panic ; en mode release, par défaut, il « wrappe » silencieusement, car overflow-checks vaut false. Ce comportement, différent selon le mode de compilation, est une source fréquente de bugs logiques difficiles à détecter tant qu\'on n\'a pas explicitement testé les bornes.',
            'Les méthodes checked_add, checked_sub, wrapping_add et saturating_add rendent le comportement voulu explicite dans le code, plutôt que de dépendre du mode de compilation : checked_* renvoie Option, None en cas de dépassement, saturating_* plafonne à la borne du type, wrapping_* reboucle intentionnellement.',
            'Toute entrée provenant de l\'extérieur, utilisateur, réseau ou fichier, doit être considérée non fiable : indexer un slice avec un indice non validé peut paniquer, un déni de service potentiel, et désérialiser sans limite de taille peut permettre une attaque par épuisement de mémoire. Valider la longueur, la plage ou le format avant de traiter est un réflexe de sécurité, pas un détail.',
            'cargo audit et cargo deny complètent cette hygiène en vérifiant que les dépendances elles-mêmes ne contiennent pas de vulnérabilités connues, base RUSTSEC, ni de licences incompatibles : la sécurité d\'une application dépend aussi de sa chaîne de dépendances, pas seulement de son propre code.',
          ],
          analogy: 'Ignorer les dépassements d\'entier et les entrées non validées, c\'est comme construire un coffre-fort blindé, la sécurité mémoire de Rust, mais laisser la porte d\'entrée du bâtiment grande ouverte : le blindage ne sert à rien si le point d\'entrée n\'est jamais vérifié.',
          codeExample: const CodeExample(
            caption: 'Rendre explicite la gestion d\'un dépassement possible',
            code: 'fn calculer_total(prix_unitaire: u32, quantite: u32) -> Option<u32> {\n'
                '    prix_unitaire.checked_mul(quantite)\n'
                '}\n'
                '\n'
                'fn traiter_commande(prix_unitaire: u32, quantite: u32) {\n'
                '    match calculer_total(prix_unitaire, quantite) {\n'
                '        Some(total) => println!("Total: {total}"),\n'
                '        None => eprintln!("Quantité ou prix invalide : dépassement de capacité"),\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 2, explanation: 'checked_mul renvoie None en cas de dépassement de capacité au lieu de paniquer (debug) ou de wrapper silencieusement (release) : le comportement est identique quel que soit le mode de compilation.'),
              LineNote(line: 6, explanation: 'Le match force à traiter explicitement le cas de dépassement, plutôt que de laisser le mode de compilation décider silencieusement du comportement.'),
              LineNote(line: 8, explanation: 'None correspond à un dépassement : traiter ce cas comme une erreur métier explicite évite un panic ou un résultat numérique silencieusement faux.'),
            ],
          ),
          keyPoints: const [
            'Le comportement d\'un dépassement d\'entier diffère entre debug (panic) et release (wrap silencieux) par défaut : ne vous fiez jamais à ce comportement implicite dans du code sensible.',
            'checked_*, saturating_* et wrapping_* rendent le comportement voulu explicite dans le code, indépendamment du mode de compilation.',
            'Toute entrée externe doit être validée avant traitement ; cargo audit vérifie en plus que les dépendances ne portent pas de vulnérabilité connue.',
          ],
          warnings: const [
            'Ne testez jamais le comportement d\'un calcul proche des bornes uniquement en mode debug : le passage en release peut faire disparaître silencieusement le panic protecteur et introduire un bug logique en production.',
          ],
          commonMistakes: const [
            'Utiliser l\'opérateur * ou + brut sur des entiers venant d\'une entrée externe sans jamais envisager un dépassement possible, en supposant à tort que Rust protège automatiquement contre ce cas comme il le fait pour la mémoire.',
          ],
          devTip: 'Sur tout calcul impliquant une taille, une quantité ou un prix venant de l\'extérieur, préférez systématiquement checked_* à l\'opérateur arithmétique brut : le coût en lisibilité est minime comparé au bug qu\'il évite.',
          exerciseId: 'ex-l-20-4-1',
          correction: 'wrapping_add calcule la somme modulo 256 pour un u8 : 250 + 10 = 260, et 260 mod 256 = 4, affiché tel quel, un comportement explicite et voulu plutôt qu\'un panic ou un wrap silencieux et implicite.',
          summary: 'checked_*, saturating_* et wrapping_* rendent explicite la gestion des dépassements d\'entier, et toute entrée externe doit être validée avant traitement.',
        ),
        Lesson(
          id: 'l-20-4-2',
          chapterId: 'n20-c4',
          title: 'Maintenance à long terme : versioning sémantique et dépréciation',
          objective: 'Faire évoluer une bibliothèque Rust dans le temps sans casser ses utilisateurs, grâce au versioning sémantique et à la dépréciation progressive.',
          estimatedMinutes: 10,
          introduction: 'Un crate publié n\'est jamais figé : le versioning sémantique et les mécanismes de dépréciation permettent de le faire évoluer sans casser brutalement le code de ceux qui en dépendent.',
          explanation: const [
            'Le versioning sémantique découpe un numéro de version en MAJOR.MINOR.PATCH : PATCH pour un correctif sans changement d\'API, MINOR pour un ajout rétrocompatible, MAJOR pour un changement cassant. Cargo utilise ce contrat pour résoudre automatiquement les dépendances compatibles.',
            'Retirer une fonction publique, changer sa signature, ou même ajouter une variante à un enum public non marqué #[non_exhaustive] sont des changements cassants qui exigent un bump de version MAJOR : les utilisateurs du crate doivent pouvoir anticiper ce genre de rupture.',
            '#[deprecated], avec un message optionnel expliquant le remplacement, permet de signaler qu\'un élément sera retiré dans une future version majeure, sans le retirer immédiatement : le compilateur émet un avertissement chez tous les appelants, qui ont le temps de migrer avant la rupture réelle.',
            '#[non_exhaustive] sur une struct ou un enum public empêche les appelants de faire un pattern matching exhaustif ou une construction par littéral direct, ce qui laisse la liberté d\'ajouter un champ ou une variante plus tard sans que ce soit un changement cassant au sens de semver.',
          ],
          analogy: 'Le versioning sémantique est comme un contrat de location : PATCH, c\'est réparer un robinet qui fuit sans rien changer au bail ; MINOR, c\'est ajouter une prise électrique en plus ; MAJOR, c\'est redessiner le plan de l\'appartement, et le locataire doit être prévenu à l\'avance, jamais découvrir le changement en rentrant chez lui.',
          codeExample: const CodeExample(
            caption: 'Déprécier une fonction avant de la retirer',
            code: 'pub struct Rapport {\n'
                '    pub titre: String,\n'
                '    pub contenu: String,\n'
                '}\n'
                '\n'
                '#[deprecated(since = "2.1.0", note = "utilisez Rapport::generer à la place")]\n'
                'pub fn creer_rapport(titre: &str, contenu: &str) -> Rapport {\n'
                '    Rapport { titre: titre.to_string(), contenu: contenu.to_string() }\n'
                '}\n'
                '\n'
                'impl Rapport {\n'
                '    pub fn generer(titre: &str, contenu: &str) -> Self {\n'
                '        Rapport { titre: titre.to_string(), contenu: contenu.to_string() }\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: 'Les champs pub de Rapport sont eux-mêmes un engagement d\'API : en ajouter est rétrocompatible, mais en retirer un ou changer leur type serait un changement MAJOR.'),
              LineNote(line: 6, explanation: '#[deprecated] déclenche un avertissement du compilateur chez chaque appelant de creer_rapport, avec le message d\'aide indiquant le remplacement recommandé.'),
              LineNote(line: 6, explanation: 'since = "2.1.0" documente la version à partir de laquelle l\'élément est déprécié, utile pour savoir depuis combien de temps la migration est possible avant un retrait en version majeure.'),
              LineNote(line: 11, explanation: 'generer est la nouvelle API recommandée : elle coexiste avec creer_rapport le temps que les utilisateurs migrent, avant que celle-ci ne soit retirée dans une future version MAJOR.'),
            ],
          ),
          keyPoints: const [
            'MAJOR.MINOR.PATCH communique la nature d\'un changement : correctif, ajout rétrocompatible, ou rupture.',
            '#[deprecated] avertit les appelants avant un retrait définitif, en laissant le temps de migrer.',
            '#[non_exhaustive] préserve la liberté d\'ajouter des champs ou variantes plus tard sans que ce soit un changement cassant.',
          ],
          warnings: const [
            'Ajouter une variante à un enum public sans #[non_exhaustive] est un changement cassant caché : tout code appelant qui fait un match exhaustif sur cet enum cesse de compiler dès que la variante est ajoutée.',
          ],
          commonMistakes: const [
            'Retirer directement une fonction publique dès qu\'une meilleure alternative existe, sans période de dépréciation : cela casse immédiatement tous les projets qui l\'utilisaient, sans leur laisser le temps de migrer.',
          ],
          devTip: 'Avant de publier une version MAJOR, utilisez cargo-semver-checks, ou l\'outil équivalent, pour détecter automatiquement les changements cassants qui vous auraient échappé, notamment sur de grosses bibliothèques où il est facile d\'en manquer un.',
          exerciseId: 'ex-l-20-4-2',
          correction: 'Le compilateur émet warning: use of deprecated function `creer_rapport`, suivi du message défini dans note, car #[deprecated] signale l\'usage à chaque site d\'appel sans bloquer la compilation, pour laisser le temps de migrer vers Rapport::generer.',
          summary: 'Le versioning sémantique et #[deprecated] permettent à un crate d\'évoluer dans le temps sans casser brutalement ses utilisateurs.',
        ),
        Lesson(
          id: 'l-20-4-3',
          chapterId: 'n20-c4',
          title: 'Optimisation algorithmique : choisir la bonne structure de données',
          objective: 'Reconnaître quand un choix de structure de données change la complexité algorithmique d\'un programme, avant même de penser aux micro-optimisations.',
          estimatedMinutes: 10,
          introduction: 'La plus grosse victoire de performance vient rarement d\'une micro-optimisation bas niveau : elle vient souvent de remplacer une structure de données par une autre mieux adaptée au problème.',
          explanation: const [
            'Rechercher un élément dans un Vec<T> non trié coûte O(n) : chaque .contains() ou recherche manuelle parcourt potentiellement toute la collection. Le même besoin exprimé avec un HashSet<T> ou un HashMap<K, V> coûte O(1) en moyenne, un changement de complexité qui domine largement tout gain obtenu par ailleurs.',
            'Le choix dépend aussi de l\'usage réel : un Vec reste imbattable pour un parcours séquentiel complet ou de petites collections, où le coût constant plus faible d\'un Vec l\'emporte sur la complexité asymptotique d\'une HashMap ; un BTreeMap garde les clés triées et permet des requêtes par plage, ce qu\'un HashMap ne permet pas.',
            'Avant d\'optimiser à la ligne, il faut d\'abord se demander si l\'algorithme lui-même contient un travail redondant : une recherche répétée dans une boucle, un motif O(n²), peut souvent devenir O(n) en pré-calculant un HashMap une seule fois avant la boucle, plutôt qu\'en refaisant une recherche linéaire à chaque itération.',
            'Cette réflexion doit rester guidée par la mesure, comme dans les leçons précédentes sur le profiling : un algorithme en O(n²) sur une collection de vingt éléments est probablement plus rapide en pratique qu\'un O(n log n) mal implémenté avec beaucoup de surcoût constant. La complexité asymptotique guide l\'intuition, mais ne remplace jamais la mesure sur les tailles de données réelles.',
          ],
          analogy: 'Choisir la bonne structure de données, c\'est comme choisir entre chercher un nom dans un annuaire papier trié, recherche dichotomique dans un BTreeMap, ou dans un répertoire de contacts à recherche instantanée, un HashMap, plutôt que de relire toute une pile de fiches en vrac, un Vec non trié, une par une.',
          codeExample: const CodeExample(
            caption: 'Transformer une recherche répétée O(n²) en O(n) avec un HashMap',
            code: 'use std::collections::HashMap;\n'
                '\n'
                'fn compter_occurrences_lent(mots: &[&str], cible: &str) -> usize {\n'
                '    mots.iter().filter(|&&m| m == cible).count()\n'
                '}\n'
                '\n'
                'fn indexer_occurrences(mots: &[&str]) -> HashMap<&str, usize> {\n'
                '    let mut index = HashMap::new();\n'
                '    for &mot in mots {\n'
                '        *index.entry(mot).or_insert(0) += 1;\n'
                '    }\n'
                '    index\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: 'compter_occurrences_lent parcourt tout le slice à chaque appel : appelée n fois pour n mots différents, elle coûte O(n²) au total.'),
              LineNote(line: 9, explanation: 'entry(mot).or_insert(0) construit l\'index en un seul passage O(n) : chercher ensuite le compte d\'un mot précis dans index coûte O(1) en moyenne, au lieu de reparcourir mots à chaque fois.'),
              LineNote(line: 12, explanation: 'Une fois l\'index construit, toutes les recherches suivantes deviennent quasi instantanées : le coût de construction O(n) n\'est payé qu\'une seule fois.'),
            ],
          ),
          keyPoints: const [
            'Le choix d\'une structure de données peut changer la complexité algorithmique d\'un programme, un gain souvent bien plus important qu\'une micro-optimisation locale.',
            'HashMap et HashSet offrent une recherche O(1) en moyenne ; Vec reste imbattable pour un parcours séquentiel ou de petites collections ; BTreeMap permet des requêtes par plage.',
            'Une recherche répétée dans une boucle est un signal d\'alerte classique de motif O(n²) : pré-calculer un index une seule fois transforme souvent ce motif en O(n).',
          ],
          warnings: const [
            'La complexité asymptotique ignore les constantes : sur une petite collection, un Vec avec une recherche linéaire peut rester plus rapide en pratique qu\'un HashMap à cause du coût du hachage. Mesurez avant de généraliser une règle.',
          ],
          commonMistakes: const [
            'Chercher un élément avec .contains() sur un Vec à l\'intérieur d\'une boucle qui elle-même itère sur une autre collection, créant un motif O(n²) invisible à la lecture rapide du code mais très coûteux dès que les deux collections grandissent.',
          ],
          devTip: 'Quand vous repérez une recherche à l\'intérieur d\'une boucle, posez-vous systématiquement la question : est-ce que je peux pré-calculer une structure d\'index, HashMap ou HashSet, une seule fois avant la boucle plutôt que de refaire cette recherche à chaque itération ?',
          exerciseId: 'ex-l-20-4-3',
          correction: '!vus.insert(mot) détecte un doublon en une seule opération O(1) en moyenne : insert renvoie false si la valeur était déjà présente, combinant vérification et ajout sans recherche séparée.',
          summary: 'Le choix d\'une structure de données adaptée, HashMap ou HashSet plutôt que Vec pour une recherche fréquente, change souvent la complexité algorithmique bien plus qu\'une micro-optimisation.',
        ),
      ],
    ),
    chapterN20C5,
  ],
);
