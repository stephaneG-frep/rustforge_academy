import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 20 (2 par leçon).
final exercisesLevel20Bis = <Exercise>[
  // l-20-1-1 — Stack, heap et allocations
  Exercise(
    id: 'ex-l-20-1-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-20',
    lessonId: 'l-20-1-1',
    title: "Ce qui n'alloue pas",
    prompt: "Laquelle de ces expressions n'effectue AUCUNE allocation sur le tas ?",
    choices: const [
      "let t = [0u8; 64];",
      "let s = String::from(\"abc\");",
      "let b = Box::new(5);",
      "let v = vec![1, 2, 3];",
    ],
    correctAnswer: "let t = [0u8; 64];",
    explanation: "Un tableau de taille fixe vit entièrement sur la pile ; String, Box et vec! réservent de la mémoire sur le tas.",
    detailedCorrection:
        "[0u8; 64] a une taille connue à la compilation (64 octets) : il est placé directement dans le cadre de pile de la fonction, sans appel à l'allocateur. String::from copie le texte dans un tampon alloué sur le tas, Box::new y place l'entier, et vec! y range ses éléments. Dans une boucle très fréquente, éviter ces allocations peut beaucoup compter.",
  ),
  Exercise(
    id: 'ex-l-20-1-1-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-20',
    lessonId: 'l-20-1-1',
    title: "Réserver la place à l'avance",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let mut v: Vec<u32> = Vec::with_capacity(100);
    let capacite_initiale = v.capacity();
    for i in 0..100 {
        v.push(i);
    }
    println!("{} {}", v.len(), v.capacity() == capacite_initiale);
}''',
    correctAnswer: "100 true",
    explanation: "with_capacity(100) réserve d'avance la place de 100 éléments : les 100 push n'entraînent aucune réallocation.",
    detailedCorrection:
        "Vec::with_capacity(100) alloue une fois un tampon d'au moins 100 éléments. Tant que la longueur ne dépasse pas la capacité, push écrit dans la place déjà réservée : la capacité ne change pas. Avec Vec::new(), le vecteur aurait été réalloué plusieurs fois en grandissant (en doublant à peu près sa capacité à chaque fois), avec une copie des éléments à chaque fois.",
  ),

  // l-20-1-2 — Zero-cost abstractions
  Exercise(
    id: 'ex-l-20-1-2-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-20',
    lessonId: 'l-20-1-2',
    title: "Une mesure en mode debug",
    prompt: "Vrai ou faux ? Si une chaîne d'itérateurs est plus lente qu'une boucle manuelle dans un programme compilé avec cargo run (sans --release), elle le sera aussi en production.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Le mode debug n'optimise pas : l'inlining qui rend les itérateurs gratuits n'a lieu qu'en release.",
    detailedCorrection:
        "C'est faux. En mode debug, chaque appel à next(), map ou filter reste un vrai appel de fonction, ce qui pénalise les itérateurs. En release, le compilateur intègre ces appels et produit en général le même code machine que la boucle écrite à la main, parfois mieux, car il peut supprimer des vérifications de bornes. Toute mesure de performance se fait avec --release.",
  ),
  Exercise(
    id: 'ex-l-20-1-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-20',
    lessonId: 'l-20-1-2',
    title: "Ce que fait la monomorphisation",
    prompt: "Une fonction fn total<T: Into<f64>>(x: T) est appelée avec un i32 puis avec un f32. Que produit le compilateur ?",
    choices: const [
      "Deux versions de la fonction, une pour i32 et une pour f32, chacune optimisée pour son type",
      "Une seule version qui consulte une vtable à l'exécution",
      "Une seule version qui convertit tout en texte",
      "Une erreur : une fonction générique ne peut servir qu'à un seul type",
    ],
    correctAnswer: "Deux versions de la fonction, une pour i32 et une pour f32, chacune optimisée pour son type",
    explanation: "La monomorphisation crée une copie spécialisée du code générique pour chaque type concret utilisé.",
    detailedCorrection:
        "À la compilation, total::<i32> et total::<f32> deviennent deux fonctions distinctes : chaque appel est direct et peut être intégré. C'est ce qui rend les génériques sans coût à l'exécution. La contrepartie est un binaire un peu plus gros et une compilation plus longue. La vtable, elle, concerne dyn Trait : une seule version du code, avec un appel indirect.",
  ),

  // l-20-2-1 — criterion
  Exercise(
    id: 'ex-l-20-2-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-20',
    lessonId: 'l-20-2-1',
    title: "Empêcher l'optimiseur de tricher",
    prompt: "Complétez l'appel mesuré pour que le compilateur ne puisse pas précalculer le résultat à partir de données constantes.",
    codeSnippet: r'''use criterion::{criterion_group, criterion_main, Criterion};
use std::hint::black_box;

fn bench_fusion(c: &mut Criterion) {
    let a: Vec<i32> = (0..1000).collect();
    let b: Vec<i32> = (500..1500).collect();
    c.bench_function("fusionner 2 × 1000", |bencher| {
        bencher.iter(|| ___)
    });
}

criterion_group!(benches, bench_fusion);
criterion_main!(benches);''',
    correctAnswer: "fusionner(black_box(&a), black_box(&b))",
    explanation: "black_box cache la valeur à l'optimiseur : il doit vraiment exécuter fusionner à chaque itération.",
    detailedCorrection:
        "Sans black_box, le compilateur voit que a et b ne changent jamais, et pourrait déplacer ou simplifier le calcul : on mesurerait alors presque rien. black_box(&a) se comporte comme une fonction opaque qui renvoie sa valeur sans que l'optimiseur sache ce qu'elle contient. Le résultat renvoyé par la closure de iter est aussi consommé par criterion, ce qui empêche de supprimer l'appel.",
  ),
  Exercise(
    id: 'ex-l-20-2-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-20',
    lessonId: 'l-20-2-1',
    title: "Pourquoi pas Instant::now() ?",
    prompt: "Pourquoi un benchmark criterion est-il plus fiable qu'une mesure unique avec Instant::now() avant et après l'appel ?",
    choices: const [
      "Il répète la mesure de nombreuses fois et analyse statistiquement la dispersion, en signalant les régressions",
      "Il désactive les autres programmes de l'ordinateur pendant la mesure",
      "Il compile le code en mode debug pour éviter les optimisations",
      "Il mesure le nombre d'instructions au lieu du temps",
    ],
    correctAnswer: "Il répète la mesure de nombreuses fois et analyse statistiquement la dispersion, en signalant les régressions",
    explanation: "Une mesure isolée subit le bruit : caches froids, autres processus, variations de fréquence du processeur.",
    detailedCorrection:
        "Une seule mesure peut varier énormément d'une exécution à l'autre. criterion exécute d'abord une phase de chauffe, puis de nombreux échantillons, et calcule un intervalle de confiance. Il compare aussi avec la mesure précédente enregistrée et indique si la différence est significative. Il travaille en mode optimisé (cargo bench), et mesure bien un temps.",
  ),

  // l-20-2-2 — Profiler
  Exercise(
    id: 'ex-l-20-2-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-20',
    lessonId: 'l-20-2-2',
    title: "Lire un flamegraph",
    prompt: "Dans un flamegraph, que représente la largeur d'un rectangle ?",
    choices: const [
      "La part du temps d'exécution passée dans cette fonction et dans celles qu'elle appelle",
      "Le nombre de lignes de code de la fonction",
      "L'ordre chronologique des appels",
      "La mémoire allouée par la fonction",
    ],
    correctAnswer: "La part du temps d'exécution passée dans cette fonction et dans celles qu'elle appelle",
    explanation: "Plus un rectangle est large, plus la fonction était présente dans les échantillons du profileur.",
    detailedCorrection:
        "Le profileur relève la pile d'appels des milliers de fois par seconde. Une fonction présente dans 40 % des relevés occupe 40 % de la largeur. L'axe horizontal n'est pas chronologique : les fonctions sont triées par ordre alphabétique. La hauteur montre la profondeur de la pile. On cherche les rectangles larges en haut des piles : c'est là que le processeur travaille vraiment.",
  ),
  Exercise(
    id: 'ex-l-20-2-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-20',
    lessonId: 'l-20-2-2',
    title: "Après l'optimisation",
    prompt: "Vrai ou faux ? Une fois la fonction la plus large du flamegraph optimisée, il est inutile de profiler à nouveau : le gain est forcément là.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "On re-profile pour vérifier le gain réel et repérer le nouveau point chaud.",
    detailedCorrection:
        "C'est faux. Une optimisation peut s'avérer sans effet, voire déplacer le coût ailleurs, par exemple vers plus d'allocations. Le nouveau profil confirme le gain et montre souvent qu'une autre fonction est devenue dominante. La méthode est une boucle : mesurer, optimiser le vrai point chaud, mesurer à nouveau, et s'arrêter quand le gain ne vaut plus l'effort.",
  ),

  // l-20-3-1 — builder, newtype, typestate
  Exercise(
    id: 'ex-l-20-3-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-20',
    lessonId: 'l-20-3-1',
    title: "Une méthode de builder chaînable",
    prompt: "Complétez la méthode port pour qu'on puisse écrire ServeurBuilder::new().port(8080).threads(4).construire().",
    codeSnippet: r'''impl ServeurBuilder {
    fn port(mut self, port: u16) -> Self {
        self.port = port;
        ___
    }
}''',
    correctAnswer: "self",
    explanation: "Chaque méthode du builder prend self par valeur et le renvoie modifié, ce qui permet d'enchaîner les appels.",
    detailedCorrection:
        "mut self prend possession du builder, la méthode modifie le champ, puis renvoie self pour l'appel suivant. Le builder évite un constructeur à de nombreux paramètres, dont l'ordre serait facile à confondre, et permet des valeurs par défaut pour les options non précisées. construire() consomme finalement le builder et produit le Serveur, en validant éventuellement les options.",
  ),
  Exercise(
    id: 'ex-l-20-3-1-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-20',
    lessonId: 'l-20-3-1',
    title: "Le coût d'un newtype",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use std::mem::size_of;

struct Metres(f64);
struct IdClient(u32);

fn main() {
    println!("{} {}", size_of::<f64>(), size_of::<Metres>());
    println!("{} {}", size_of::<u32>(), size_of::<IdClient>());
}''',
    correctAnswer: "8 8\n4 4",
    explanation: "Un newtype a exactement la taille de la valeur qu'il enveloppe : la sécurité de type ne coûte rien.",
    detailedCorrection:
        "Metres ne contient qu'un f64 : il occupe 8 octets, comme un f64. IdClient occupe 4 octets, comme un u32. Le compilateur n'ajoute aucun en-tête ni aucune indirection : le newtype disparaît entièrement à la compilation. On obtient pourtant un type distinct, qui empêche de passer un IdClient là où on attend un autre identifiant.",
  ),

  // l-20-3-2 — Code prêt pour la production
  Exercise(
    id: 'ex-l-20-3-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-20',
    lessonId: 'l-20-3-2',
    title: "clippy en intégration continue",
    prompt: "Pourquoi lancer cargo clippy -- -D warnings dans la CI plutôt que cargo clippy seul ?",
    choices: const [
      "Pour que tout avertissement fasse échouer la CI, ce qui empêche de fusionner du code qui en introduit",
      "Pour que clippy corrige automatiquement le code",
      "Pour masquer les avertissements dans les journaux de CI",
      "Pour lancer clippy uniquement sur les fichiers modifiés",
    ],
    correctAnswer: "Pour que tout avertissement fasse échouer la CI, ce qui empêche de fusionner du code qui en introduit",
    explanation: "-D warnings transforme les avertissements en erreurs.",
    detailedCorrection:
        "Sans cette option, clippy affiche ses avertissements mais se termine avec succès : la CI reste verte, et les avertissements s'accumulent jusqu'à ce que plus personne ne les lise. Avec -D warnings, chaque nouvel avertissement bloque la pull request : il faut le corriger, ou l'autoriser explicitement, localement et avec une justification. La correction automatique, c'est cargo clippy --fix.",
  ),
  Exercise(
    id: 'ex-l-20-3-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-20',
    lessonId: 'l-20-3-2',
    title: "Faire taire clippy",
    prompt: "Vrai ou faux ? Ajouter #![allow(clippy::all)] en tête de lib.rs est une bonne façon de rendre la CI verte quand clippy signale beaucoup d'avertissements.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Cela désactive aussi les avertissements futurs, y compris ceux qui signaleraient de vrais bugs.",
    detailedCorrection:
        "C'est faux. #![allow(clippy::all)] s'applique à tout le crate : clippy ne signalera plus rien, même un vrai problème introduit plus tard. On traite plutôt les avertissements un par un. Quand l'un d'eux est injustifié dans un cas précis, on l'autorise au plus près, par exemple #[allow(clippy::too_many_arguments)] sur une seule fonction, avec un commentaire qui explique pourquoi.",
  ),

  // l-20-4-1 — Dépassements d'entier et validation
  Exercise(
    id: 'ex-l-20-4-1-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-20',
    lessonId: 'l-20-4-1',
    title: "Une multiplication vérifiée",
    prompt: "quantite et prix_centimes viennent d'une requête externe. Complétez la ligne pour renvoyer None en cas de dépassement, quel que soit le mode de compilation.",
    codeSnippet: r'''fn montant_total(quantite: u32, prix_centimes: u32) -> Option<u32> {
    ___
}''',
    correctAnswer: "quantite.checked_mul(prix_centimes)",
    explanation: "checked_mul renvoie Some(résultat) ou None si le résultat ne tient pas dans un u32.",
    detailedCorrection:
        "Avec l'opérateur *, un dépassement panique en debug, mais en release il fait silencieusement un tour (wrap) : une commande énorme pourrait coûter presque rien. checked_mul rend le comportement explicite et identique dans les deux modes : Some(produit) si tout va bien, None sinon. L'appelant peut alors refuser la requête proprement au lieu de planter ou de facturer un montant faux.",
  ),
  Exercise(
    id: 'ex-l-20-4-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-20',
    lessonId: 'l-20-4-1',
    title: "Une addition saturante",
    prompt: "Que vaut 250u8.saturating_add(10) ?",
    choices: const [
      "255",
      "4",
      "260",
      "Le programme panique",
    ],
    correctAnswer: "255",
    explanation: "saturating_add s'arrête à la valeur maximale du type, 255 pour un u8.",
    detailedCorrection:
        "250 + 10 = 260 ne tient pas dans un u8 (0 à 255). saturating_add bloque le résultat à la borne : 255. wrapping_add ferait le tour et donnerait 260 − 256 = 4. checked_add renverrait None. 260 est impossible pour un u8. Les opérations saturantes conviennent bien aux compteurs ou aux jauges, qui doivent rester dans leurs limites.",
  ),

  // l-20-4-2 — Versioning sémantique et dépréciation
  Exercise(
    id: 'ex-l-20-4-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-20',
    lessonId: 'l-20-4-2',
    title: "Quelle version publier ?",
    prompt: "Votre bibliothèque est en 2.3.1. Vous ajoutez une nouvelle fonction publique, sans rien modifier ni retirer. Quelle est la version suivante ?",
    choices: const [
      "2.4.0",
      "2.3.2",
      "3.0.0",
      "2.3.1, car rien n'est cassé",
    ],
    correctAnswer: "2.4.0",
    explanation: "Un ajout rétrocompatible incrémente MINOR et remet PATCH à 0.",
    detailedCorrection:
        "PATCH (2.3.2) est réservé aux corrections de bugs sans nouvelle API. MAJOR (3.0.0) signale un changement cassant, comme une fonction retirée ou une signature modifiée. Un ajout qui ne casse rien donne 2.4.0. Republier 2.3.1 est impossible : une version publiée ne peut pas être remplacée.",
  ),
  Exercise(
    id: 'ex-l-20-4-2-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-20',
    lessonId: 'l-20-4-2',
    title: "Déprécier une fonction",
    prompt: "La fonction calculer est remplacée par calculer_total depuis la version 1.4.0. Complétez l'attribut pour avertir les utilisateurs sans casser leur code.",
    codeSnippet: r'''___
pub fn calculer(prix: f64) -> f64 {
    calculer_total(prix)
}''',
    correctAnswer: "#[deprecated(since = \"1.4.0\", note = \"utilisez calculer_total\")]",
    explanation: "#[deprecated] provoque un avertissement chez l'appelant, avec le message indiqué.",
    detailedCorrection:
        "Le code des utilisateurs compile toujours, mais affiche use of deprecated function `calculer`: utilisez calculer_total. Ils ont ainsi le temps de migrer pendant les versions 1.x. Garder l'ancienne fonction comme simple appel à la nouvelle évite de dupliquer la logique. Sa suppression définitive, changement cassant, attendra la prochaine version majeure, 2.0.0.",
  ),

  // l-20-4-3 — Choisir la bonne structure de données
  Exercise(
    id: 'ex-l-20-4-3-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-20',
    lessonId: 'l-20-4-3',
    title: "Des requêtes par plage",
    prompt: "Vous stockez des mesures indexées par horodatage et devez souvent récupérer toutes celles comprises entre deux instants. Quelle structure choisir ?",
    choices: const [
      "BTreeMap<u64, Mesure>, avec sa méthode range",
      "HashMap<u64, Mesure>",
      "Vec<Mesure> non trié",
      "HashSet<u64>",
    ],
    correctAnswer: "BTreeMap<u64, Mesure>, avec sa méthode range",
    explanation: "BTreeMap garde les clés triées : range(debut..fin) parcourt directement la bonne tranche.",
    detailedCorrection:
        "Une BTreeMap trouve le début de la plage en O(log n), puis parcourt seulement les éléments concernés. Une HashMap ne conserve aucun ordre : il faudrait examiner toutes les entrées. Un Vec non trié imposerait aussi un parcours complet. Un HashSet ne stocke que des clés, sans les mesures associées.",
  ),
  Exercise(
    id: 'ex-l-20-4-3-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-20',
    lessonId: 'l-20-4-3',
    title: "Une recherche cachée dans une boucle",
    prompt: "Cette fonction est correcte, mais devient très lente avec 100 000 commandes et 100 000 clients bannis. Trouvez la cause et proposez une correction.",
    codeSnippet: r'''fn commandes_valides(commandes: &[(u32, f64)], bannis: &[u32]) -> Vec<(u32, f64)> {
    commandes
        .iter()
        .filter(|(client, _)| !bannis.contains(client))
        .copied()
        .collect()
}''',
    correctAnswer: "bannis.contains parcourt toute la liste pour chaque commande : la complexité est O(n × m). Il faut construire une seule fois un HashSet<u32> à partir de bannis, puis tester set.contains(client) en O(1) en moyenne.",
    explanation: "Une recherche linéaire dans une boucle donne un motif quadratique ; un index pré-calculé le rend linéaire.",
    detailedCorrection:
        "Avec 100 000 commandes et 100 000 bannis, contains sur une slice peut faire jusqu'à 10 milliards de comparaisons. En écrivant let bannis: HashSet<u32> = bannis.iter().copied().collect(); avant la boucle, chaque test devient une recherche dans une table de hachage : environ 200 000 opérations au total. Ce changement de structure compte bien plus qu'une micro-optimisation de la boucle.",
  ),
];
