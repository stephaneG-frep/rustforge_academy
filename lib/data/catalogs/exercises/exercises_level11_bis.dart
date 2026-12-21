import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 11 (2 par leçon).
final exercisesLevel11Bis = <Exercise>[
  // l-11-1-1 — Écrire et capturer avec une closure
  Exercise(
    id: 'ex-l-11-1-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-11',
    lessonId: 'l-11-1-1',
    title: "Des closures qui capturent",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let facteur = 3;
    let multiplier = |x: i32| x * facteur;
    let mut total = 0;
    let mut ajouter = |n: i32| total += n;
    ajouter(multiplier(2));
    ajouter(multiplier(5));
    println!("{}", total);
}''',
    correctAnswer: "21",
    explanation: "multiplier lit facteur (3), ajouter modifie total : 3 × 2 + 3 × 5 = 21.",
    detailedCorrection:
        "multiplier capture facteur par référence immuable, car elle ne fait que le lire. ajouter capture total par référence mutable, car elle le modifie : c'est pourquoi ajouter doit être déclarée let mut. Les deux appels ajoutent 6 puis 15. Après le dernier appel à ajouter, l'emprunt mutable de total se termine, et le println! peut le lire : 21.",
  ),
  Exercise(
    id: 'ex-l-11-1-1-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-11',
    lessonId: 'l-11-1-1',
    title: "Une closure envoyée dans un thread",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''use std::thread;

fn main() {
    let message = String::from("bonjour");
    let handle = thread::spawn(|| {
        println!("{}", message);
    });
    handle.join().unwrap();
}''',
    correctAnswer: "La closure emprunte message, mais le thread pourrait lui survivre (error[E0373]: closure may outlive the current function). Il faut écrire thread::spawn(move || { ... }).",
    explanation: "move fait passer message dans la closure par valeur : le thread en devient propriétaire.",
    detailedCorrection:
        "Par défaut, la closure capture message par référence, car elle ne fait que le lire. Or thread::spawn exige une closure 'static : le compilateur ne peut pas garantir que main vivra plus longtemps que le thread, et refuse (E0373), en suggérant lui-même move. Avec move ||, la String est déplacée dans la closure : le thread la possède, et aucune référence ne risque de devenir invalide.",
  ),

  // l-11-1-2 — Fn, FnMut, FnOnce
  Exercise(
    id: 'ex-l-11-1-2-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-11',
    lessonId: 'l-11-1-2',
    title: "Appeler une FnMut",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''fn appeler_deux_fois<F: FnMut()>(f: F) {
    f();
    f();
}

fn main() {
    let mut compteur = 0;
    appeler_deux_fois(|| compteur += 1);
    println!("{}", compteur);
}''',
    correctAnswer: "Appeler une FnMut la modifie : le paramètre doit être déclaré mutable, fn appeler_deux_fois<F: FnMut()>(mut f: F).",
    explanation: "Une closure FnMut modifie son état capturé à chaque appel : elle doit donc être appelée via une liaison mut.",
    detailedCorrection:
        "La closure || compteur += 1 modifie compteur : elle implémente FnMut, et l'appeler nécessite un emprunt mutable de f. Le compilateur refuse (E0596, cannot borrow `f` as mutable, as it is not declared as mutable). Avec mut f: F, les deux appels fonctionnent, et le programme affiche 2. Mettre Fn à la place ne marcherait pas, car cette closure modifie son environnement.",
  ),
  Exercise(
    id: 'ex-l-11-1-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-11',
    lessonId: 'l-11-1-2',
    title: "Quelle closure implémente Fn ?",
    prompt: "Laquelle de ces closures implémente Fn (et donc aussi FnMut et FnOnce) ?",
    choices: const [
      "|x: i32| x + 1",
      "|| v.push(1)",
      "move || drop(s)",
      "|| { compteur += 1; }",
    ],
    correctAnswer: "|x: i32| x + 1",
    explanation: "Seule la première ne modifie ni ne consomme rien de son environnement.",
    detailedCorrection:
        "|x: i32| x + 1 ne capture rien : elle peut être appelée autant de fois qu'on veut, en parallèle même, elle implémente Fn. || v.push(1) et || { compteur += 1; } modifient une variable capturée : elles sont FnMut, pas Fn. move || drop(s) consomme s au premier appel : elle n'est que FnOnce, car un second appel n'aurait plus rien à détruire.",
  ),

  // l-11-2-1 — map, filter, collect
  Exercise(
    id: 'ex-l-11-2-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-11',
    lessonId: 'l-11-2-1',
    title: "Des itérateurs paresseux",
    prompt: "Dans quel ordre les lignes s'affichent-elles ? Donnez la sortie exacte.",
    codeSnippet: r'''fn main() {
    let v = vec![1, 2, 3];
    let iter = v.iter().map(|x| {
        println!("traitement de {}", x);
        x * 2
    });
    println!("avant collect");
    let doubles: Vec<i32> = iter.collect();
    println!("{:?}", doubles);
}''',
    correctAnswer: "avant collect\ntraitement de 1\ntraitement de 2\ntraitement de 3\n[2, 4, 6]",
    explanation: "map ne fait rien tant que collect ne consomme pas l'itérateur : « avant collect » s'affiche en premier.",
    detailedCorrection:
        "La ligne let iter = v.iter().map(...) ne fait que construire un itérateur : la closure n'est pas encore appelée. « avant collect » s'affiche donc d'abord. C'est collect() qui tire les éléments un par un : la closure s'exécute alors pour 1, 2 et 3, puis le Vec [2, 4, 6] est affiché. Cette paresse permet d'enchaîner les adaptateurs sans créer de collections intermédiaires.",
  ),
  Exercise(
    id: 'ex-l-11-2-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-11',
    lessonId: 'l-11-2-1',
    title: "iter ou into_iter ?",
    prompt: "Avec let noms = vec![String::from(\"Ada\")];, quelle boucle laisse noms utilisable après elle ?",
    choices: const [
      "for n in noms.iter() { ... }",
      "for n in noms.into_iter() { ... }",
      "for n in noms { ... }",
      "Aucune : toute boucle for consomme le Vec",
    ],
    correctAnswer: "for n in noms.iter() { ... }",
    explanation: "iter() parcourt des références ; into_iter() (explicite ou implicite) consomme le Vec.",
    detailedCorrection:
        "noms.iter() produit des &String : le Vec est seulement emprunté et reste utilisable. noms.into_iter() produit des String par valeur et consomme le Vec. for n in noms appelle implicitement into_iter() : même effet. Retenez : iter() pour lire, iter_mut() pour modifier sur place, into_iter() pour prendre la propriété des éléments.",
  ),

  // l-11-2-2 — fold, enumerate, zip
  Exercise(
    id: 'ex-l-11-2-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-11',
    lessonId: 'l-11-2-2',
    title: "zip puis fold",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let prix = [2.5, 4.0, 1.5];
    let quantites = [2, 1, 4];
    let total = prix
        .iter()
        .zip(quantites.iter())
        .fold(0.0, |acc, (p, q)| acc + p * (*q as f64));
    println!("{}", total);
}''',
    correctAnswer: "15",
    explanation: "zip associe chaque prix à sa quantité ; fold additionne 2.5 × 2 + 4 × 1 + 1.5 × 4 = 15.",
    detailedCorrection:
        "zip forme les paires (2.5, 2), (4.0, 1) et (1.5, 4). fold part de 0.0 et ajoute à l'accumulateur le produit de chaque paire : 5 + 4 + 6 = 15. La quantité est convertie en f64 avec as, puisque Rust ne mélange pas entiers et flottants. Un f64 sans partie décimale s'affiche « 15 » avec {}.",
  ),
  Exercise(
    id: 'ex-l-11-2-2-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-11',
    lessonId: 'l-11-2-2',
    title: "Accumuler avec fold",
    prompt: "Complétez les arguments de fold pour calculer la somme des longueurs des mots. Le programme doit afficher 13.",
    codeSnippet: r'''fn main() {
    let mots = ["rust", "est", "rapide"];
    let longueur_totale = mots.iter().fold(___);
    println!("{}", longueur_totale);
}''',
    correctAnswer: "mots.iter().fold(0, |acc, m| acc + m.len())",
    explanation: "fold prend une valeur initiale (0) et une closure qui combine l'accumulateur avec chaque élément.",
    detailedCorrection:
        "fold(0, |acc, m| acc + m.len()) part de 0 et ajoute la longueur de chaque mot : 4 + 3 + 6 = 13. Le type de l'accumulateur (usize) est déduit de m.len(). Pour une simple somme, mots.iter().map(|m| m.len()).sum::<usize>() serait équivalent ; fold devient indispensable quand l'accumulation est plus riche (construire une String, garder un minimum et un maximum…).",
  ),

  // l-11-3-1 — Implémenter le trait Iterator
  Exercise(
    id: 'ex-l-11-3-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-11',
    lessonId: 'l-11-3-1',
    title: "Un itérateur incomplet",
    prompt: "Ce code ne compile pas. Que manque-t-il ?",
    codeSnippet: r'''struct Compte {
    n: u32,
}

impl Iterator for Compte {
    fn next(&mut self) -> Option<Self::Item> {
        if self.n < 3 {
            self.n += 1;
            Some(self.n)
        } else {
            None
        }
    }
}''',
    correctAnswer: "Le type associé Item n'est pas déclaré (error[E0046]: not all trait items implemented, missing: `Item`). Il faut ajouter type Item = u32; dans le bloc impl.",
    explanation: "Iterator exige deux éléments : le type associé Item et la méthode next.",
    detailedCorrection:
        "next renvoie Option<Self::Item>, mais Item n'est défini nulle part : le compilateur ne sait pas quel type l'itérateur produit et signale E0046. On ajoute type Item = u32; en tête du bloc impl. Une fois corrigé, Compte { n: 0 } produit 1, 2, 3 puis None, et toutes les méthodes du trait (map, sum, collect…) deviennent disponibles.",
  ),
  Exercise(
    id: 'ex-l-11-3-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-11',
    lessonId: 'l-11-3-1',
    title: "Faut-il réécrire map et filter ?",
    prompt: "Vrai ou faux ? Après avoir implémenté next() pour son propre itérateur, il faut aussi écrire soi-même map et filter pour pouvoir les utiliser dessus.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "map, filter, sum, collect… sont des méthodes par défaut du trait Iterator, construites sur next().",
    detailedCorrection:
        "C'est faux. Le trait Iterator n'a qu'une méthode obligatoire, next ; des dizaines d'autres ont une implémentation par défaut qui s'appuie sur elle. Dès que next existe, on peut écrire Compte { n: 0 }.map(|x| x * 10).filter(|x| *x > 10).collect::<Vec<_>>() sans rien ajouter. C'est l'un des grands avantages des traits avec méthodes par défaut.",
  ),

  // l-11-3-2 — take, skip, rev, chain
  Exercise(
    id: 'ex-l-11-3-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-11',
    lessonId: 'l-11-3-2',
    title: "chain, rev et take",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let a = vec![1, 2, 3];
    let b = vec![10, 20];
    let tout: Vec<i32> = a.iter().chain(b.iter()).rev().take(3).copied().collect();
    println!("{:?}", tout);
}''',
    correctAnswer: "[20, 10, 3]",
    explanation: "chain donne 1, 2, 3, 10, 20 ; rev l'inverse ; take(3) garde les trois premiers : 20, 10, 3.",
    detailedCorrection:
        "a.iter().chain(b.iter()) parcourt a puis b : 1, 2, 3, 10, 20. rev() inverse ce parcours (possible car les deux itérateurs savent aussi avancer depuis la fin) : 20, 10, 3, 2, 1. take(3) ne garde que les trois premiers éléments, et copied() transforme les &i32 en i32 pour construire un Vec<i32>. Résultat : [20, 10, 3].",
  ),
  Exercise(
    id: 'ex-l-11-3-2-c',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-11',
    lessonId: 'l-11-3-2',
    title: "Paginer une liste",
    prompt: "articles est un Vec<String>. Écrivez une expression qui renvoie la page numéro page (en partant de 0) sous forme de Vec<&String>, avec taille éléments par page.",
    correctAnswer: "articles.iter().skip(page * taille).take(taille).collect::<Vec<&String>>()",
    explanation: "skip saute les pages précédentes, take garde une page ; l'ordre skip puis take est essentiel.",
    detailedCorrection:
        "Pour la page n, il faut ignorer les n × taille premiers éléments (skip), puis en garder taille (take). Inverser l'ordre (take puis skip) donnerait un tout autre résultat : on garderait d'abord le début de la liste avant d'en sauter une partie. Si la page demandée dépasse la fin, le résultat est simplement un Vec vide, sans panique, contrairement à un découpage &articles[debut..fin].",
  ),
];
