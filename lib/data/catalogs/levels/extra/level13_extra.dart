import '../../../../domain/models/lesson.dart';

/// Niveau 13 — chapitre complémentaire : interblocages et parallélisme de données.
final chapterN13C4 = Chapter(
  id: 'n13-c4',
  levelId: 'niveau-13',
  title: 'Concurrence en pratique',
  description: "Reconnaître et éviter les interblocages, puis paralléliser simplement un calcul sur une collection avec la crate rayon.",
  lessons: [
    Lesson(
      id: 'l-13-4-1',
      chapterId: 'n13-c4',
      title: 'Interblocages : les reconnaître et les éviter',
      objective: "Comprendre comment se produit un interblocage (deadlock) avec des Mutex, et appliquer les règles qui l'évitent.",
      estimatedMinutes: 9,
      introduction:
          "Rust empêche les accès concurrents non protégés, mais pas les interblocages : deux threads qui s'attendent mutuellement, indéfiniment. Le programme ne plante pas, il se fige. Quelques règles simples suffisent à les éviter.",
      explanation: const [
        "Le cas classique : le thread 1 verrouille A puis attend B, pendant que le thread 2 a verrouillé B et attend A. Aucun des deux ne relâchera son verrou, puisque chacun attend l'autre. Le programme reste bloqué pour toujours, sans message d'erreur.",
        "Première règle : toujours verrouiller plusieurs Mutex dans le même ordre global, par exemple par identifiant croissant. Si tous les threads prennent A avant B, l'attente circulaire devient impossible. C'est ce que fait la fonction virer de l'exemple, quel que soit le sens du virement.",
        "Deuxième piège : reverrouiller un Mutex que le même thread tient déjà. Le MutexGuard vit jusqu'à la fin de son bloc ; appeler lock() une seconde fois avant cela bloque le thread (ou panique, selon la plateforme). Relâchez le verrou plus tôt avec drop(guard) ou en limitant sa portée par un bloc { }.",
        "Troisième règle : ne gardez pas un verrou pendant une opération longue ou bloquante, comme attendre un message sur un channel, faire un join ou une entrée-sortie. Copiez ce dont vous avez besoin, relâchez le verrou, puis faites l'opération.",
        "Enfin, moins de verrous signifie moins de risques : regrouper des données liées dans un seul Mutex, ou communiquer par channels plutôt que partager l'état, élimine souvent le problème. try_lock, qui renvoie une erreur au lieu d'attendre, permet aussi de détecter un conflit et de réessayer.",
      ],
      analogy:
          "Deux voitures arrivent face à face dans une rue à voie unique, chacune ayant engagé la moitié du passage : aucune ne peut avancer, et aucune ne veut reculer. La règle de priorité, « celui qui vient de gauche passe en premier », c'est l'ordre global de verrouillage.",
      codeExample: const CodeExample(
        caption: 'Des virements croisés sans interblocage',
        code: r'''use std::sync::{Arc, Mutex};
use std::thread;

struct Compte {
    id: u32,
    solde: Mutex<i64>,
}

fn virer(de: &Compte, vers: &Compte, montant: i64) {
    let (premier, second) = if de.id < vers.id { (de, vers) } else { (vers, de) };
    let mut a = premier.solde.lock().unwrap();
    let mut b = second.solde.lock().unwrap();
    if de.id < vers.id {
        *a -= montant;
        *b += montant;
    } else {
        *b -= montant;
        *a += montant;
    }
}

fn main() {
    let c1 = Arc::new(Compte { id: 1, solde: Mutex::new(100) });
    let c2 = Arc::new(Compte { id: 2, solde: Mutex::new(100) });

    let (a, b) = (Arc::clone(&c1), Arc::clone(&c2));
    let t1 = thread::spawn(move || for _ in 0..1000 { virer(&a, &b, 1) });
    let (a, b) = (Arc::clone(&c1), Arc::clone(&c2));
    let t2 = thread::spawn(move || for _ in 0..1000 { virer(&b, &a, 1) });

    t1.join().unwrap();
    t2.join().unwrap();
    println!("{} {}", c1.solde.lock().unwrap(), c2.solde.lock().unwrap());
}''',
        lineNotes: [
          LineNote(line: 10, explanation: 'On ordonne les deux comptes par identifiant, quel que soit le sens du virement.'),
          LineNote(line: 11, explanation: 'Le verrou du plus petit identifiant est toujours pris en premier.'),
          LineNote(line: 13, explanation: 'On retrouve ensuite quel verrou correspond au débit et lequel au crédit.'),
          LineNote(line: 27, explanation: 'Le thread 1 vire de c1 vers c2…'),
          LineNote(line: 29, explanation: '… pendant que le thread 2 vire de c2 vers c1 : sans ordre global, ils pourraient se bloquer.'),
          LineNote(line: 33, explanation: 'Affiche 100 100 : les 1000 virements dans chaque sens s\'annulent.'),
        ],
      ),
      diagram: r'''Interblocage avec deux verrous pris dans des ordres différents :

  thread 1                      thread 2
  lock(A)  ✓                    lock(B)  ✓
  lock(B)  … attend thread 2    lock(A)  … attend thread 1
           (bloqué pour toujours)        (bloqué pour toujours)

Avec un ordre global (toujours A puis B), le thread 2 attend A
sans avoir pris B : le thread 1 termine, puis le thread 2 passe.''',
      keyPoints: const [
        "Un interblocage survient quand des threads s'attendent mutuellement ; Rust ne l'empêche pas à la compilation.",
        "Verrouillez toujours plusieurs Mutex dans le même ordre global.",
        "Ne reverrouillez jamais un Mutex que le même thread tient déjà : relâchez le guard avec drop ou un bloc.",
        "Ne gardez pas de verrou pendant une attente : channel, join, entrée-sortie.",
      ],
      warnings: const [
        "Un interblocage peut ne se produire qu'une fois sur mille exécutions, selon le hasard de l'ordonnancement : un programme qui « marche sur ma machine » peut quand même en contenir un.",
      ],
      commonMistakes: const [
        "Garder un MutexGuard dans une variable jusqu'à la fin de la fonction, puis rappeler lock() sur le même Mutex, directement ou via une autre fonction.",
        "Verrouiller deux Mutex dans un ordre qui dépend des paramètres, comme virer(de, vers), sans les ordonner.",
        "Écrire if let Some(x) = m.lock().unwrap().get(0) { … m.lock() … } : le guard temporaire de la condition vit pendant tout le bloc.",
      ],
      devTip:
          "Quand un programme concurrent se fige, lancez-le dans un débogueur (gdb ou lldb) et affichez la pile de chaque thread : deux threads arrêtés dans lock() désignent immédiatement les verrous en cause.",
      exerciseId: 'ex-l-13-4-1',
      correction:
          "v est un MutexGuard qui garde le verrou jusqu'à la fin de main. Le second m.lock() demande ce même verrou depuis le même thread : il attend indéfiniment (ou panique). Il faut utiliser le guard existant, déclaré let mut v, et écrire v.push(2).",
      summary:
          "Un interblocage, ce sont des threads qui s'attendent mutuellement. On l'évite en verrouillant toujours dans le même ordre, en ne reverrouillant jamais un Mutex déjà tenu, et en relâchant les verrous avant toute attente.",
    ),
    Lesson(
      id: 'l-13-4-2',
      chapterId: 'n13-c4',
      title: 'Paralléliser un calcul avec rayon',
      objective: "Utiliser la crate rayon pour répartir un calcul sur une collection entre tous les cœurs du processeur, en changeant iter() en par_iter().",
      estimatedMinutes: 8,
      introduction:
          "Créer des threads à la main, découper les données et rassembler les résultats est fastidieux. Pour un calcul sur une collection, la crate rayon fait tout cela en changeant un seul mot : iter() devient par_iter().",
      explanation: const [
        "On ajoute rayon = \"1\" dans Cargo.toml, puis use rayon::prelude::*;. Les collections gagnent alors par_iter(), into_par_iter() et par_iter_mut(), les équivalents parallèles de iter(), into_iter() et iter_mut(). Les adaptateurs habituels sont disponibles : map, filter, sum, count, collect, for_each…",
        "rayon gère un groupe de threads, un par cœur, et répartit le travail par vol de tâches (work stealing) : un thread qui a fini sa part prend du travail à un thread encore occupé. Le découpage s'adapte tout seul, même si certains éléments sont plus longs à traiter que d'autres.",
        "Les garanties de Rust restent valables : les closures passées à rayon doivent être Send et Sync, et ne peuvent pas modifier une variable capturée. Pour combiner des résultats, on utilise sum, reduce ou collect plutôt qu'un accumulateur partagé. collect conserve l'ordre d'origine des éléments.",
        "rayon propose aussi par_sort sur les slices, et rayon::join(a, b), qui exécute deux closures en parallèle : la base des algorithmes « diviser pour régner ».",
        "Paralléliser a un coût de coordination : sur une petite collection ou un calcul très léger, la version séquentielle peut être plus rapide. Mesurez avant de généraliser, par exemple avec criterion, vu au niveau 20.",
      ],
      analogy:
          "Trier une montagne de courrier seul prend une journée. rayon, c'est un chef d'équipe qui distribue des piles à chaque employé, et qui redonne une partie des piles restantes à ceux qui ont terminé avant les autres.",
      codeExample: const CodeExample(
        caption: 'Compter les nombres premiers sur tous les cœurs',
        code: r'''use rayon::prelude::*;

fn est_premier(n: u64) -> bool {
    n >= 2 && (2..).take_while(|d| d * d <= n).all(|d| n % d != 0)
}

fn main() {
    let nombres: Vec<u64> = (1..=200_000).collect();

    let combien = nombres.par_iter().filter(|&&n| est_premier(n)).count();
    println!("{combien} nombres premiers");

    let somme: u64 = nombres.par_iter().sum();
    println!("somme : {somme}");

    let mut fruits = vec!["poire", "abricot", "kiwi", "banane"];
    fruits.par_sort();
    println!("{fruits:?}");
}''',
        lineNotes: [
          LineNote(line: 1, explanation: 'Le prélude de rayon ajoute par_iter et les autres méthodes parallèles.'),
          LineNote(line: 10, explanation: 'Le seul changement par rapport à la version séquentielle : par_iter au lieu de iter.'),
          LineNote(line: 11, explanation: 'Affiche « 17984 nombres premiers ».'),
          LineNote(line: 13, explanation: 'Une réduction parallèle : chaque thread fait une somme partielle, puis elles sont additionnées.'),
          LineNote(line: 14, explanation: 'Affiche « somme : 20000100000 ».'),
          LineNote(line: 18, explanation: 'Affiche ["abricot", "banane", "kiwi", "poire"].'),
        ],
      ),
      keyPoints: const [
        "use rayon::prelude::*; puis par_iter() à la place de iter() : le calcul est réparti sur tous les cœurs.",
        "Combinez les résultats avec sum, reduce, count ou collect, jamais avec une variable partagée modifiée.",
        "collect conserve l'ordre d'origine des éléments.",
        "Sur un petit volume ou un calcul léger, la version séquentielle peut être plus rapide : mesurez.",
      ],
      warnings: const [
        "L'ordre d'exécution de for_each n'est pas garanti : des println! dans un par_iter().for_each s'afficheront dans un ordre différent à chaque exécution.",
      ],
      commonMistakes: const [
        "Essayer d'écrire total += n dans la closure : le compilateur refuse de modifier une variable capturée dans une closure Fn. Il faut sum() ou un type atomique.",
        "Oublier use rayon::prelude::*; : la méthode par_iter « n'existe pas ».",
        "Paralléliser une boucle qui fait des entrées-sorties bloquantes : rayon est fait pour le calcul ; pour attendre le réseau, l'asynchrone (niveau 14) est plus adapté.",
      ],
      devTip:
          "Écrivez d'abord la version séquentielle avec des itérateurs, vérifiez qu'elle est correcte, puis remplacez iter par par_iter. Si le résultat change, c'est qu'une opération dépendait de l'ordre : rayon le révèle.",
      exerciseId: 'ex-l-13-4-2',
      correction:
          "Il suffit d'importer le prélude de rayon et de remplacer iter() par par_iter() : notes.par_iter().map(|n| n * 2).sum::<u32>(). Le reste de la chaîne ne change pas.",
      summary:
          "rayon parallélise un calcul sur une collection en remplaçant iter par par_iter. Il répartit le travail par vol de tâches, conserve les garanties de Rust, et combine les résultats avec sum, reduce ou collect.",
    ),
  ],
);
