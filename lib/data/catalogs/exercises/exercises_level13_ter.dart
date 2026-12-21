import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 13 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel13Ter = <Exercise>[
  // l-13-4-1 — Interblocages
  Exercise(
    id: 'ex-l-13-4-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-13',
    lessonId: 'l-13-4-1',
    title: 'Un programme qui se fige',
    prompt: "Ce programme n'affiche rien et ne se termine jamais. Quelle est l'erreur ?",
    codeSnippet: r'''use std::sync::Mutex;

fn main() {
    let m = Mutex::new(vec![1]);
    let v = m.lock().unwrap();
    if v.len() < 5 {
        m.lock().unwrap().push(2);
    }
    println!("{:?}", v);
}''',
    correctAnswer: "v est un MutexGuard qui garde le verrou jusqu'à la fin de main ; le second m.lock() attend ce même verrou depuis le même thread, ce qui bloque indéfiniment. Il faut déclarer let mut v et écrire v.push(2), sans reverrouiller.",
    explanation: "Un thread qui reverrouille un Mutex qu'il tient déjà s'attend lui-même : c'est un interblocage.",
    detailedCorrection:
        "lock() renvoie un MutexGuard, et le verrou n'est relâché qu'à la destruction de ce guard, ici à la fin de main. Le second appel à lock(), dans le if, attend que le verrou soit libéré… par le thread même qui attend. La documentation précise que ce cas peut bloquer ou paniquer, mais jamais réussir. La correction est d'utiliser le guard existant : let mut v = m.lock().unwrap(); puis v.push(2);. Le programme affiche alors [1, 2].",
  ),
  Exercise(
    id: 'ex-l-13-4-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-13',
    lessonId: 'l-13-4-1',
    title: 'Deux verrous à prendre',
    prompt: "Plusieurs threads doivent parfois verrouiller à la fois le Mutex des stocks et celui des commandes. Quelle règle évite l'interblocage ?",
    choices: const [
      'Toujours verrouiller les deux Mutex dans le même ordre, dans tout le programme',
      'Verrouiller d\'abord celui dont on a le plus besoin',
      'Ajouter un thread::sleep entre les deux lock()',
      'Utiliser unwrap() plutôt que expect() sur les lock()',
    ],
    correctAnswer: 'Toujours verrouiller les deux Mutex dans le même ordre, dans tout le programme',
    explanation: "Un ordre global de verrouillage rend l'attente circulaire impossible.",
    detailedCorrection:
        "L'interblocage naît quand un thread tient A et attend B pendant qu'un autre tient B et attend A. Si tout le programme prend toujours les stocks avant les commandes, le second thread attend les stocks sans avoir pris les commandes : le premier peut terminer. Un ordre qui dépend du contexte recrée le problème, et une pause ne fait que le rendre plus rare, donc plus difficile à détecter. unwrap ou expect ne changent rien à l'attente.",
  ),
  Exercise(
    id: 'ex-l-13-4-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-13',
    lessonId: 'l-13-4-1',
    title: 'Le compilateur et les interblocages',
    prompt: "Vrai ou faux ? Le compilateur Rust détecte les interblocages et refuse de compiler un programme qui pourrait en contenir.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Rust garantit l'absence d'accès concurrents non protégés (data races), pas l'absence d'interblocages.",
    detailedCorrection:
        "C'est faux. Le système de types de Rust empêche deux threads d'accéder à une même donnée sans synchronisation, ce qu'on appelle une data race. Mais un interblocage est un problème de logique : chaque accès est correctement protégé, et les threads s'attendent simplement les uns les autres. C'est au développeur de les éviter, avec un ordre de verrouillage cohérent et des sections critiques courtes.",
  ),

  // l-13-4-2 — Paralléliser un calcul avec rayon
  Exercise(
    id: 'ex-l-13-4-2',
    type: ExerciseType.completerCode,
    levelId: 'niveau-13',
    lessonId: 'l-13-4-2',
    title: 'Passer en parallèle',
    prompt: "Complétez le code pour que le calcul soit réparti sur tous les cœurs du processeur grâce à rayon.",
    codeSnippet: r'''use rayon::prelude::*;

fn main() {
    let notes: Vec<u32> = (1..=1000).collect();
    let total: u32 = notes.___().map(|n| n * 2).sum();
    println!("{total}");
}''',
    correctAnswer: "par_iter",
    explanation: "par_iter est l'équivalent parallèle de iter ; le reste de la chaîne ne change pas.",
    detailedCorrection:
        "Le prélude de rayon ajoute par_iter() aux collections. map et sum fonctionnent comme sur un itérateur séquentiel, mais le travail est découpé entre les threads de rayon et les sommes partielles sont combinées à la fin. Le résultat est le même qu'en séquentiel : 2 × (1 + … + 1000) = 1001000. Pour un calcul aussi léger, la version parallèle n'est d'ailleurs probablement pas plus rapide.",
  ),
  Exercise(
    id: 'ex-l-13-4-2-b',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-13',
    lessonId: 'l-13-4-2',
    title: 'Un accumulateur partagé',
    prompt: "Le compilateur affiche error[E0594]: cannot assign to `total`, as it is a captured variable in a `Fn` closure. Pourquoi, et comment calculer la somme ?",
    codeSnippet: r'''use rayon::prelude::*;

fn main() {
    let nombres = vec![1, 2, 3, 4];
    let mut total = 0;
    nombres.par_iter().for_each(|n| total += n);
    println!("{total}");
}''',
    correctAnswer: "La closure est exécutée en même temps par plusieurs threads, donc rayon exige une closure Fn, qui ne peut pas modifier ce qu'elle capture ; sinon tous les threads écriraient total en même temps. Il faut laisser rayon combiner les résultats : let total: i32 = nombres.par_iter().sum();",
    explanation: "Plusieurs threads modifiant la même variable, c'est une data race : Rust l'interdit. sum combine les résultats sans partage.",
    detailedCorrection:
        "for_each de rayon demande une closure Fn + Sync + Send, puisqu'elle peut être appelée en parallèle. Une closure Fn n'a qu'un accès en lecture à ses captures : total += n est refusé. C'est exactement la data race que Rust empêche. sum() calcule une somme partielle par thread puis les additionne, sans aucun partage. Un AtomicI32 avec fetch_add fonctionnerait aussi, mais serait plus lent et moins lisible.",
  ),
  Exercise(
    id: 'ex-l-13-4-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-13',
    lessonId: 'l-13-4-2',
    title: 'L\'ordre après collect',
    prompt: "Vrai ou faux ? v.par_iter().map(|x| x * 2).collect::<Vec<_>>() renvoie les éléments dans le même ordre que v, comme la version séquentielle.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "Les éléments sont traités dans le désordre, mais collect les range à leur position d'origine.",
    detailedCorrection:
        "C'est vrai : rayon traite les éléments en parallèle, dans un ordre imprévisible, mais un itérateur indexé comme celui d'un Vec garde la trace des positions, et collect reconstruit le Vec dans l'ordre. C'est for_each qui n'offre aucune garantie d'ordre : ses effets, comme des affichages, se produisent dans le désordre.",
  ),
];
