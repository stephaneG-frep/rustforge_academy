import '../../../domain/models/exercise.dart';

final exercisesLevel20 = <Exercise>[
  Exercise(
    id: 'ex-l-20-1-1',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-20',
    title: 'Vec::new() alloue-t-il immédiatement ?',
    prompt: 'Vrai ou faux : l\'appel Vec::new() alloue immédiatement de la mémoire sur le tas, même si aucun élément n\'est ensuite ajouté au vecteur.',
    codeSnippet: null,
    choices: const ['Vrai', 'Faux'],
    orderedLines: const [],
    correctAnswer: 'Faux',
    explanation: 'Vec::new() crée un vecteur de capacité 0 sans aucune allocation ; la première allocation n\'intervient qu\'au premier push.',
    detailedCorrection: 'Vec::new(), comme String::new(), est conçu pour être gratuit : il initialise un pointeur factice, non nul mais dangling, et une capacité de 0, sans toucher l\'allocateur. La première allocation réelle se produit seulement au premier push, ou lors d\'un reserve ou with_capacity explicite. Répondre « Vrai » est une confusion fréquente avec d\'autres langages où toute structure dynamique réserve immédiatement un buffer minimal ; en Rust, ce design évite un coût inutile pour tous les Vec qui finissent par rester vides, un cas fréquent, par exemple un Vec utilisé comme accumulateur optionnel.',
  ),
  Exercise(
    id: 'ex-l-20-1-2',
    type: ExerciseType.choisirType,
    levelId: 'niveau-20',
    title: 'Choisir une signature sans indirection à l\'exécution',
    prompt: 'Vous écrivez une fonction générique qui doit accepter soit un Vec<i32>, soit un tableau [i32; N], et itérer dessus sans aucune indirection à l\'exécution : le type concret doit être connu et inliné à la compilation. Quelle signature choisir ?',
    codeSnippet: null,
    choices: const [
      'fn traiter(donnees: &dyn Iterator<Item = i32>)',
      'fn traiter<T: IntoIterator<Item = i32>>(donnees: T)',
      'fn traiter(donnees: Box<dyn Iterator<Item = i32>>)',
      'fn traiter(donnees: Vec<Box<i32>>)',
    ],
    orderedLines: const [],
    correctAnswer: 'fn traiter<T: IntoIterator<Item = i32>>(donnees: T)',
    explanation: 'Un paramètre générique borné par un trait est monomorphisé pour chaque type concret appelant, donc sans indirection à l\'exécution, contrairement à dyn Iterator qui introduit une vtable.',
    detailedCorrection: 'fn traiter<T: IntoIterator<Item = i32>>(donnees: T) est un générique borné, en « static dispatch » : le compilateur génère une version spécialisée de la fonction pour chaque type concret utilisé, Vec<i32> ou [i32; N], sans aucune indirection à l\'exécution, ce qui est la définition même d\'une abstraction zero-cost. &dyn Iterator<Item = i32> et Box<dyn Iterator<Item = i32>> utilisent du « dynamic dispatch » : chaque appel à next() passe par une vtable, avec un coût réel impossible à inliner complètement, exactement ce qu\'on cherche à éviter ici. Vec<Box<i32>> est hors sujet : cela boxerait individuellement chaque i32 sur le tas, ce qui est à la fois inutile, un i32 est Copy et tient sur la pile, et coûteux en allocations.',
  ),
  Exercise(
    id: 'ex-l-20-2-1',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-20',
    title: 'Mettre en place un benchmark criterion',
    prompt: 'Remettez dans le bon ordre les étapes pour mettre en place un benchmark criterion sur une fonction existante fusionner(a: &[i32], b: &[i32]) -> Vec<i32>.',
    codeSnippet: null,
    choices: const [],
    orderedLines: const [
      'Ajouter criterion en dev-dependency dans Cargo.toml',
      'Créer le fichier benches/fusion.rs',
      'Écrire une fonction bench_fusion(c: &mut Criterion) qui appelle c.bench_function(...)',
      'Appeler black_box sur les arguments passés à fusionner pour éviter l\'optimisation morte',
      'Déclarer criterion_group!(benches, bench_fusion); puis criterion_main!(benches);',
      'Lancer cargo bench et consulter le rapport dans target/criterion/',
    ],
    correctAnswer: 'Ajouter criterion en dev-dependency dans Cargo.toml|Créer le fichier benches/fusion.rs|Écrire une fonction bench_fusion(c: &mut Criterion) qui appelle c.bench_function(...)|Appeler black_box sur les arguments passés à fusionner pour éviter l\'optimisation morte|Déclarer criterion_group!(benches, bench_fusion); puis criterion_main!(benches);|Lancer cargo bench et consulter le rapport dans target/criterion/',
    explanation: 'La dépendance doit être déclarée avant d\'écrire le fichier de benchmark, qui doit lui-même définir la fonction de mesure avant de la déclarer dans les macros de point d\'entrée, avant de pouvoir enfin exécuter cargo bench.',
    detailedCorrection: 'L\'ordre logique part de la configuration, la dépendance dans Cargo.toml, vers l\'exécution, cargo bench. On ne peut pas écrire de code criterion sans que la dépendance soit déclarée, sinon les imports échouent ; on ne peut pas déclarer criterion_group! et criterion_main! avant d\'avoir défini la fonction bench_fusion qu\'ils référencent ; et black_box n\'a de sens qu\'à l\'intérieur de la fonction de benchmark, pas avant qu\'elle existe. Une erreur fréquente est d\'inverser les étapes en pensant qu\'on peut déclarer les macros du point d\'entrée avant d\'avoir écrit la fonction qu\'elles appellent : Rust exige que bench_fusion existe avant d\'être référencée par ces macros.',
  ),
  Exercise(
    id: 'ex-l-20-2-2',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-20',
    title: 'Un flamegraph illisible',
    prompt: 'Un développeur veut profiler son serveur pour trouver un point chaud, mais le flamegraph obtenu n\'affiche que des adresses mémoire, comme 0x55f3a2..., au lieu des noms de fonctions. Voici son Cargo.toml. Trouvez l\'erreur.',
    codeSnippet: '[profile.release]\n'
        'opt-level = 3\n'
        'strip = true\n'
        'lto = true',
    choices: const [],
    orderedLines: const [],
    correctAnswer: 'strip = true supprime les symboles de débogage du binaire release, empêchant le profileur de résoudre les noms de fonctions ; il faut le retirer ou ajouter debug = true',
    explanation: 'strip = true est pensé pour réduire la taille du binaire distribué en supprimant les symboles, mais ces mêmes symboles sont indispensables pour qu\'un profileur affiche des noms de fonctions lisibles.',
    detailedCorrection: 'strip = true retire les symboles de débogage du binaire final, ce qui est utile pour réduire la taille d\'un binaire distribué en production, mais catastrophique pour le profiling : perf, et donc cargo flamegraph, ne peut alors résoudre aucune adresse en nom de fonction, d\'où les adresses illisibles comme 0x55f3a2... dans le flamegraph. La correction consiste à retirer strip = true, ou à créer un profil dédié hérité de release avec debug = true et sans strip, pour les sessions de profiling, tout en gardant strip = true pour le profil réellement distribué aux utilisateurs. opt-level = 3 et lto = true, eux, ne posent aucun problème pour le profiling : ils rapprochent au contraire le profil du binaire réel.',
  ),
  Exercise(
    id: 'ex-l-20-3-1',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-20',
    title: 'Rendre un oubli d\'authentification impossible à la compilation',
    prompt: 'Vous concevez une API de connexion réseau où envoyer(message: &str) ne doit pouvoir être appelée qu\'après une authentification réussie. La version ci-dessous utilise un simple booléen authentifie vérifié au début de envoyer(), ce qui fonctionne mais laisse la possibilité d\'un bug si un développeur oublie la vérification dans une future méthode sensible. Quel pattern Rust permettrait de rendre cet oubli impossible à la compilation, et à quoi ressembleraient les types concernés ?',
    codeSnippet: 'struct Connexion {\n'
        '    authentifie: bool,\n'
        '}\n'
        '\n'
        'impl Connexion {\n'
        '    fn envoyer(&self, message: &str) {\n'
        '        if !self.authentifie {\n'
        '            panic!("non authentifié");\n'
        '        }\n'
        '        println!("Envoi: {message}");\n'
        '    }\n'
        '}',
    choices: const [],
    orderedLines: const [],
    correctAnswer: 'Le typestate pattern : Connexion<NonAuthentifiee> et Connexion<Authentifiee> comme deux types distincts via un paramètre générique marqueur, avec envoyer() défini uniquement dans impl Connexion<Authentifiee>.',
    explanation: 'En encodant l\'état d\'authentification dans le type via un générique marqueur zero-cost, le compilateur refuse tout appel à envoyer() sur une Connexion<NonAuthentifiee> : plus besoin de vérification à l\'exécution.',
    detailedCorrection: 'La solution typestate consiste à définir struct Connexion<Etat> { /* champs communs */, _marker: PhantomData<Etat> } avec deux marker types, struct NonAuthentifiee; et struct Authentifiee;. On implémente ensuite fn authentifier(self) -> Connexion<Authentifiee> uniquement dans impl Connexion<NonAuthentifiee>, et fn envoyer(&self, message: &str) uniquement dans impl Connexion<Authentifiee>. Résultat : connexion.envoyer(...) sur une Connexion<NonAuthentifiee> ne compile tout simplement pas, l\'erreur est déplacée du runtime, un bug potentiel en production si le if authentifie est oublié dans une nouvelle méthode, vers la compilation, où il devient impossible d\'écrire le code incorrect. La version avec un simple bool authentifie fonctionne aussi fonctionnellement, mais reste une vérification manuelle qu\'un développeur peut oublier d\'ajouter dans une nouvelle méthode sensible ; le typestate rend cet oubli structurellement impossible, sans coût à l\'exécution puisque PhantomData n\'occupe aucune mémoire.',
  ),
  Exercise(
    id: 'ex-l-20-3-2',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-20',
    title: 'Trier les problèmes d\'une revue de code de production',
    prompt: 'Une revue de code sur une pull request de production relève trois points sur ce module. Pour chacun, dites s\'il s\'agit d\'un vrai problème à corriger avant de fusionner, et pourquoi : (1) un bloc unsafe sans aucun commentaire, (2) un cargo clippy qui ne tourne pas en CI, (3) une fonction publique sans doctest.',
    codeSnippet: 'pub fn moyenne(valeurs: &[f64]) -> f64 {\n'
        '    let somme: f64 = valeurs.iter().sum();\n'
        '    unsafe {\n'
        '        // aucune explication ici\n'
        '        std::hint::assert_unchecked(!valeurs.is_empty());\n'
        '    }\n'
        '    somme / valeurs.len() as f64\n'
        '}',
    choices: const [],
    orderedLines: const [],
    correctAnswer: '(1) problème réel et bloquant : tout unsafe doit avoir un commentaire SAFETY expliquant l\'invariant garanti, et ici rien ne garantit que valeurs n\'est pas vide. (2) problème réel : sans clippy en CI, des anti-patterns et bugs potentiels passent silencieusement. (3) recommandé mais moins bloquant : un doctest améliore la documentation mais n\'est pas une faille de sécurité mémoire.',
    explanation: 'Les trois sont de vrais axes d\'amélioration, mais avec une gravité différente : l\'unsafe non documenté est le plus critique car il touche potentiellement à la sécurité mémoire, suivi de l\'absence de clippy en CI, puis de l\'absence de doctest.',
    detailedCorrection: 'Un bloc unsafe sans commentaire SAFETY est un vrai problème bloquant en production : ici, std::hint::assert_unchecked(!valeurs.is_empty()) affirme au compilateur, sans le vérifier, que valeurs n\'est jamais vide ; si c\'est faux, le comportement est indéfini, pas seulement un panic. Sans commentaire expliquant pourquoi cet invariant est garanti, un relecteur ne peut pas vérifier que le code est réellement sûr, et pire, ici rien dans la fonction ne garantit que valeurs n\'est pas vide : ce unsafe cache un vrai bug, un comportement indéfini potentiel en plus d\'une division par zéro silencieuse. L\'absence de clippy en CI est un vrai problème structurel : ce n\'est pas cette PR spécifique qui est en cause, mais son absence permet à ce genre de unsafe hasardeux de passer inaperçu, car clippy possède justement un lint qui aurait signalé le point précédent. L\'absence de doctest sur une fonction publique est une recommandation de qualité, pas un problème de sécurité : elle mérite d\'être demandée en revue, mais ne justifie pas à elle seule de bloquer une fusion si le reste est correct, contrairement au unsafe non justifié qui, lui, doit être corrigé avant de fusionner.',
  ),
  Exercise(
    id: 'ex-l-20-4-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-20',
    title: 'Un dépassement d\'entier volontaire',
    prompt: 'Ce code est compilé en mode release (profil par défaut, sans overflow-checks activé explicitement). Que va afficher le programme ?',
    codeSnippet: 'fn main() {\n'
        '    let a: u8 = 250;\n'
        '    let b: u8 = 10;\n'
        '    let total = a.wrapping_add(b);\n'
        '    println!("{total}");\n'
        '}',
    choices: const [],
    orderedLines: const [],
    correctAnswer: '4',
    explanation: 'wrapping_add fait boucler intentionnellement la valeur au-delà de la borne maximale du type : 250 + 10 = 260, qui déborde de u8 (max 255) et revient à 4.',
    detailedCorrection: 'u8 peut représenter des valeurs de 0 à 255. wrapping_add(b) calcule la somme modulo 256 : 250 + 10 = 260, et 260 mod 256 = 4. Ce comportement est explicite et voulu ici, contrairement à l\'opérateur + brut qui, en mode release par défaut, overflow-checks = false, aurait silencieusement le même résultat, 4, mais sans que ce soit visible dans le code comme un choix assumé ; en mode debug, a + b aurait paniqué avec « attempt to add with overflow ». C\'est justement pour cette différence de comportement entre debug et release que checked_add ou wrapping_add sont préférables dès qu\'un dépassement est possible : le résultat est le même quel que soit le mode de compilation, et le code documente explicitement l\'intention.',
  ),
  Exercise(
    id: 'ex-l-20-4-2',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-20',
    title: 'Comprendre un avertissement de dépréciation',
    prompt: 'Ce code compile mais produit un avertissement. Quel est cet avertissement, et pourquoi apparaît-il ?',
    codeSnippet: '// creer_rapport est annotée #[deprecated(since = "2.1.0", note = "utilisez Rapport::generer à la place")]\n'
        'fn main() {\n'
        '    let rapport = creer_rapport("Bilan", "Résultats du trimestre");\n'
        '    println!("{}", rapport.titre);\n'
        '}',
    choices: const [],
    orderedLines: const [],
    correctAnswer: 'warning: use of deprecated function `creer_rapport`: utilisez Rapport::generer à la place',
    explanation: 'L\'attribut #[deprecated(note = "...")] posé sur creer_rapport déclenche un avertissement à chaque site d\'appel, reprenant le message indiqué dans note.',
    detailedCorrection: 'Le compilateur ne bloque pas la compilation pour un élément #[deprecated] : le code continue de fonctionner à l\'identique, mais rustc émet un warning à chaque appel, ici use of deprecated function `creer_rapport`, suivi du message défini dans l\'attribut, note = "utilisez Rapport::generer à la place". C\'est précisément l\'objectif de la dépréciation : donner de la visibilité à la migration nécessaire sans casser immédiatement le code existant. Si le crate est compilé avec #![deny(deprecated)] ou que la CI traite les warnings comme des erreurs, -D warnings, cet avertissement deviendrait bloquant : c\'est une façon pour une équipe de forcer la migration avant une date donnée, plutôt que de laisser l\'avertissement s\'accumuler indéfiniment.',
  ),
  Exercise(
    id: 'ex-l-20-4-3',
    type: ExerciseType.completerCode,
    levelId: 'niveau-20',
    title: 'Détecter des doublons en O(n) avec un HashSet',
    prompt: 'Complétez cette fonction pour qu\'elle détecte les doublons dans une liste de mots en temps O(n) au lieu de O(n²), en utilisant un HashSet.',
    codeSnippet: 'use std::collections::HashSet;\n'
        '\n'
        'fn contient_doublon(mots: &[&str]) -> bool {\n'
        '    let mut vus: HashSet<&str> = HashSet::new();\n'
        '    for &mot in mots {\n'
        '        if ___________ {\n'
        '            return true;\n'
        '        }\n'
        '        vus.insert(mot);\n'
        '    }\n'
        '    false\n'
        '}',
    choices: const [],
    orderedLines: const [],
    correctAnswer: '!vus.insert(mot)',
    explanation: 'HashSet::insert renvoie false si la valeur était déjà présente : !vus.insert(mot) détecte donc un doublon en une seule opération O(1) en moyenne, sans recherche séparée.',
    detailedCorrection: 'insert(mot) ajoute mot au HashSet et renvoie true s\'il a été effectivement ajouté, il n\'y était pas, ou false s\'il était déjà présent. Écrire if !vus.insert(mot) combine donc en une seule opération la vérification de présence et l\'ajout, ce qui est à la fois plus concis et plus efficace qu\'un vus.contains(mot) suivi d\'un vus.insert(mot) séparé, deux recherches au lieu d\'une. L\'alternative naïve, comparer mot à tous les mots déjà vus stockés dans un Vec avec .contains(), fonctionnerait aussi mais retomberait sur une complexité O(n²) globale, exactement le problème que HashSet permet d\'éviter.',
  ),
];
