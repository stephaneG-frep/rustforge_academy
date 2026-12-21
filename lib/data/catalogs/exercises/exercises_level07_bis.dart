import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 7 (2 par leçon).
final exercisesLevel07Bis = <Exercise>[
  // l-7-1-1 — Vec<T> : créer, modifier et parcourir
  Exercise(
    id: 'ex-l-7-1-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-7',
    lessonId: 'l-7-1-1',
    title: "push et pop",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let mut v = Vec::new();
    v.push(1);
    v.push(2);
    v.push(3);
    let dernier = v.pop();
    println!("{:?} {:?} {}", dernier, v, v.len());
}''',
    correctAnswer: "Some(3) [1, 2] 2",
    explanation: "pop retire le dernier élément et le renvoie dans un Option ; il reste [1, 2].",
    detailedCorrection:
        "Après les trois push, v vaut [1, 2, 3]. pop retire le dernier élément et le renvoie enveloppé dans Some, car un Vec vide renverrait None : dernier vaut Some(3). Il reste [1, 2], de longueur 2. Affiché avec {:?}, un Option apparaît sous la forme Some(3) et un Vec sous la forme [1, 2].",
  ),
  Exercise(
    id: 'ex-l-7-1-1-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-7',
    lessonId: 'l-7-1-1',
    title: "Un Vec consommé par la boucle",
    prompt: "Le compilateur affiche error[E0382]: borrow of moved value: `noms`. Pourquoi, et comment corriger ?",
    codeSnippet: r'''fn main() {
    let noms = vec![String::from("Ada"), String::from("Linus")];
    for nom in noms {
        println!("{}", nom);
    }
    println!("{}", noms.len());
}''',
    correctAnswer: "for nom in noms consomme le Vec (il est déplacé dans la boucle) : il n'existe plus après. Il faut l'emprunter avec for nom in &noms.",
    explanation: "for x in v prend la propriété du Vec ; for x in &v se contente de l'emprunter.",
    detailedCorrection:
        "La boucle for appelle into_iter() sur ce qu'on lui donne. Avec noms (par valeur), le Vec est déplacé dans la boucle, qui récupère chaque String : à la fin, il n'existe plus, et noms.len() est refusé (E0382). Avec &noms, la boucle parcourt des références (&String) et noms reste utilisable : le programme affiche Ada, Linus, puis 2. On réserve for x in v aux cas où l'on veut vraiment consommer les éléments.",
  ),

  // l-7-1-2 — String : manipulation et concaténation
  Exercise(
    id: 'ex-l-7-1-2-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-7',
    lessonId: 'l-7-1-2',
    title: "Indexer une String",
    prompt: "Ce code ne compile pas. Pourquoi, et comment obtenir le premier caractère ?",
    codeSnippet: r'''fn main() {
    let mot = String::from("été");
    let premiere = mot[0];
    println!("{}", premiere);
}''',
    correctAnswer: "On ne peut pas indexer une String par position (the type `str` cannot be indexed by `{integer}`), car elle est encodée en UTF-8. Il faut écrire mot.chars().next(), qui renvoie Some('é').",
    explanation: "En UTF-8, un caractère peut occuper plusieurs octets : un index entier n'a donc pas de sens sûr.",
    detailedCorrection:
        "Une String stocke des octets UTF-8 : « é » en occupe deux. mot[0] désignerait le premier octet, qui n'est pas un caractère complet ; Rust préfère refuser plutôt que de renvoyer un résultat trompeur. Pour travailler par caractère, on passe par .chars() : mot.chars().next() renvoie Some('é'), et mot.chars().nth(i) le i-ème caractère. Les slices par octets (&mot[0..2]) existent, mais paniquent si l'on coupe au milieu d'un caractère.",
  ),
  Exercise(
    id: 'ex-l-7-1-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-7',
    lessonId: 'l-7-1-2',
    title: "Concaténer avec + et format!",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let a = String::from("Rust");
    let b = String::from("Forge");
    let c = a + "-" + &b;
    let d = format!("{}!{}", c, b.len());
    println!("{}", d);
}''',
    correctAnswer: "Rust-Forge!5",
    explanation: "a + \"-\" + &b donne « Rust-Forge » ; format! ajoute « ! » et la longueur de b, 5.",
    detailedCorrection:
        "L'opérateur + consomme la String de gauche (a, qui n'est plus utilisable ensuite) et y ajoute des &str : \"-\" puis &b. c vaut donc « Rust-Forge ». b, seulement emprunté, reste valide : b.len() vaut 5. format! assemble le tout sans rien consommer : « Rust-Forge!5 ». Pour plus de deux morceaux, format! est souvent plus lisible que +.",
  ),

  // l-7-2-1 — HashMap<K, V>
  Exercise(
    id: 'ex-l-7-2-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-7',
    lessonId: 'l-7-2-1',
    title: "Compter des mots",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use std::collections::HashMap;

fn main() {
    let texte = "le chat et le chien et le rat";
    let mut compte: HashMap<&str, u32> = HashMap::new();
    for mot in texte.split_whitespace() {
        *compte.entry(mot).or_insert(0) += 1;
    }
    println!("{:?}", compte.get("le"));
    println!("{:?}", compte.get("et"));
    println!("{:?}", compte.get("loup"));
}''',
    correctAnswer: "Some(3)\nSome(2)\nNone",
    explanation: "« le » apparaît 3 fois, « et » 2 fois ; « loup » est absent, donc get renvoie None.",
    detailedCorrection:
        "Pour chaque mot, entry(mot).or_insert(0) renvoie une référence mutable vers le compteur (créé à 0 s'il n'existait pas), puis *... += 1 l'incrémente. get renvoie un Option<&u32> : Some(3) pour « le », Some(2) pour « et », et None pour « loup », qui n'a jamais été inséré. Aucun panic possible, contrairement à compte[\"loup\"].",
  ),
  Exercise(
    id: 'ex-l-7-2-1-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-7',
    lessonId: 'l-7-2-1',
    title: "Modifier la valeur renvoyée par or_insert",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''use std::collections::HashMap;

fn main() {
    let mut stock: HashMap<String, i32> = HashMap::new();
    let quantite = stock.entry(String::from("pommes")).or_insert(0);
    quantite += 5;
    println!("{:?}", stock);
}''',
    correctAnswer: "quantite est une &mut i32, pas un i32 : il faut la déréférencer, *quantite += 5;",
    explanation: "or_insert renvoie une référence mutable vers la valeur ; on modifie la valeur pointée avec *.",
    detailedCorrection:
        "Le compilateur refuse += sur une &mut i32 (E0368, binary assignment operation `+=` cannot be applied to type `&mut i32`). La référence pointe vers la valeur rangée dans la HashMap : *quantite += 5; modifie directement cette valeur. Le programme affiche alors {\"pommes\": 5}. C'est l'idiome standard pour « insérer si absent, puis modifier ».",
  ),

  // l-7-2-2 — map, filter, collect, sort
  Exercise(
    id: 'ex-l-7-2-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-7',
    lessonId: 'l-7-2-2',
    title: "Filtrer puis transformer",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let nombres = vec![1, 2, 3, 4, 5, 6];
    let resultat: Vec<i32> = nombres
        .iter()
        .filter(|&&n| n % 2 == 0)
        .map(|&n| n * 10)
        .collect();
    println!("{:?}", resultat);
}''',
    correctAnswer: "[20, 40, 60]",
    explanation: "filter garde les pairs (2, 4, 6), map les multiplie par 10, collect construit le Vec.",
    detailedCorrection:
        "iter() parcourt des &i32. filter ne conserve que les nombres pairs : 2, 4 et 6 (le motif |&&n| retire les deux niveaux de référence, car filter reçoit une référence vers l'élément). map multiplie chacun par 10. Rien n'est calculé tant que collect n'est pas appelé : c'est lui qui consomme la chaîne et construit le Vec<i32> annoncé dans l'annotation de type. Résultat : [20, 40, 60].",
  ),
  Exercise(
    id: 'ex-l-7-2-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-7',
    lessonId: 'l-7-2-2',
    title: "Trier par longueur",
    prompt: "Comment trier sur place un Vec<String> nommé mots, du mot le plus court au plus long ?",
    choices: const [
      "mots.sort_by_key(|m| m.len());",
      "mots.sort();",
      "mots.len().sort();",
      "let tries = mots.sort_by_key(|m| m.len());",
    ],
    correctAnswer: "mots.sort_by_key(|m| m.len());",
    explanation: "sort_by_key trie selon une clé calculée pour chaque élément, ici sa longueur.",
    detailedCorrection:
        "sort_by_key(|m| m.len()) trie le Vec sur place en comparant la longueur de chaque mot. sort() trierait par ordre alphabétique, pas par longueur. mots.len() est un nombre, qu'on ne peut pas trier. Enfin, les méthodes de tri modifient le Vec et renvoient () : let tries = mots.sort_by_key(...) compilerait, mais tries vaudrait () et non un Vec trié.",
  ),

  // l-7-3-1 — Rechercher dans une collection
  Exercise(
    id: 'ex-l-7-3-1-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-7',
    lessonId: 'l-7-3-1',
    title: "contains, position et find",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let v = vec![3, 8, 12, 5, 8];
    println!("{}", v.contains(&5));
    println!("{:?}", v.iter().position(|&x| x == 8));
    println!("{:?}", v.iter().find(|&&x| x > 10));
    println!("{:?}", v.iter().position(|&x| x == 99));
}''',
    correctAnswer: "true\nSome(1)\nSome(12)\nNone",
    explanation: "5 est présent ; le premier 8 est à l'indice 1 ; le premier élément supérieur à 10 est 12 ; 99 est absent.",
    detailedCorrection:
        "contains(&5) teste la présence par égalité : true. position renvoie l'indice du premier élément qui satisfait la condition : le premier 8 est à l'indice 1 (le second, à l'indice 4, est ignoré). find renvoie le premier élément lui-même : Some(12). Quand rien ne correspond, position et find renvoient None, sans jamais paniquer.",
  ),
  Exercise(
    id: 'ex-l-7-3-1-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-7',
    lessonId: 'l-7-3-1',
    title: "Tester la présence d'une clé",
    prompt: "Complétez le trou avec la méthode qui teste directement la présence d'une clé dans la HashMap.",
    codeSnippet: r'''use std::collections::HashMap;

fn main() {
    let mut capitales = HashMap::new();
    capitales.insert("France", "Paris");
    capitales.insert("Japon", "Tokyo");
    if capitales.___(&"Italie") {
        println!("connue");
    } else {
        println!("inconnue");
    }
}''',
    correctAnswer: "contains_key : if capitales.contains_key(&\"Italie\")",
    explanation: "contains_key renvoie un bool sans récupérer la valeur associée.",
    detailedCorrection:
        "contains_key(&cle) répond directement à la question « cette clé existe-t-elle ? » : ici false, et le programme affiche « inconnue ». capitales.get(&\"Italie\").is_some() donnerait le même résultat, mais en passant par la valeur, ce qui est plus long et moins explicite. Les clés étant des &str, on passe une référence vers la clé cherchée.",
  ),

  // l-7-3-2 — Trier une collection en profondeur
  Exercise(
    id: 'ex-l-7-3-2-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-7',
    lessonId: 'l-7-3-2',
    title: "Supprimer tous les doublons",
    prompt: "Un Vec<i32> non trié contient des doublons dispersés, par exemple [3, 1, 3, 2, 1]. Comment supprimer TOUS les doublons ?",
    choices: const [
      "Trier avec sort(), puis appeler dedup()",
      "Appeler dedup() seul",
      "Appeler sort() seul",
      "Appeler dedup(), puis sort()",
    ],
    correctAnswer: "Trier avec sort(), puis appeler dedup()",
    explanation: "dedup ne retire que les doublons consécutifs : il faut d'abord les rapprocher en triant.",
    detailedCorrection:
        "dedup() supprime un élément seulement s'il est égal à celui qui le précède. Sur [3, 1, 3, 2, 1], aucun doublon n'est consécutif : dedup() seul ne change rien. Après sort(), le Vec devient [1, 1, 2, 3, 3], et dedup() donne [1, 2, 3]. Faire dedup() avant sort() ne marche pas pour la même raison. Si l'ordre d'origine doit être conservé, on utilisera plutôt un HashSet pour mémoriser les valeurs déjà vues.",
  ),
  Exercise(
    id: 'ex-l-7-3-2-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-7',
    lessonId: 'l-7-3-2',
    title: "Trier par ordre décroissant",
    prompt: "Complétez la closure pour trier les scores du plus grand au plus petit. Le programme doit afficher [99, 42, 15, 7].",
    codeSnippet: r'''fn main() {
    let mut scores = vec![42, 7, 99, 15];
    scores.sort_by(|a, b| ___);
    println!("{:?}", scores);
}''',
    correctAnswer: "scores.sort_by(|a, b| b.cmp(a));",
    explanation: "Comparer b à a (au lieu de a à b) inverse l'ordre du tri.",
    detailedCorrection:
        "sort_by attend une closure qui renvoie un Ordering. a.cmp(b) donne l'ordre croissant ; inverser les deux, b.cmp(a), donne l'ordre décroissant. a.cmp(b).reverse() fonctionnerait aussi, mais b.cmp(a) est plus direct. Pour des flottants, qui n'implémentent pas Ord, on écrirait b.partial_cmp(a).unwrap() ou b.total_cmp(a).",
  ),

  // l-7-3-3 — enumerate, zip, windows
  Exercise(
    id: 'ex-l-7-3-3-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-7',
    lessonId: 'l-7-3-3',
    title: "windows ou chunks ?",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let v = [1, 2, 3, 4, 5];
    let fenetres: Vec<i32> = v.windows(2).map(|w| w[0] + w[1]).collect();
    let paquets: Vec<usize> = v.chunks(2).map(|c| c.len()).collect();
    println!("{:?}", fenetres);
    println!("{:?}", paquets);
}''',
    correctAnswer: "[3, 5, 7, 9]\n[2, 2, 1]",
    explanation: "windows(2) produit des paires qui se chevauchent ; chunks(2) découpe en groupes disjoints, le dernier pouvant être plus court.",
    detailedCorrection:
        "windows(2) glisse d'un élément à chaque fois : [1, 2], [2, 3], [3, 4], [4, 5], dont les sommes sont 3, 5, 7 et 9. chunks(2) découpe sans chevauchement : [1, 2], [3, 4], puis [5], le reste. Leurs longueurs sont donc 2, 2 et 1. windows sert typiquement à comparer des éléments voisins, chunks à traiter des données par lots.",
  ),
  Exercise(
    id: 'ex-l-7-3-3-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-7',
    lessonId: 'l-7-3-3',
    title: "Numéroter sans compteur",
    prompt: "Complétez le trou pour obtenir l'index de chaque élément, sans compteur manuel. Le programme doit afficher « 1. Ada », « 2. Grace », « 3. Linus ».",
    codeSnippet: r'''fn main() {
    let podium = ["Ada", "Grace", "Linus"];
    for (rang, nom) in podium.iter().___() {
        println!("{}. {}", rang + 1, nom);
    }
}''',
    correctAnswer: "enumerate : for (rang, nom) in podium.iter().enumerate()",
    explanation: "enumerate associe chaque élément à son index, en partant de 0.",
    detailedCorrection:
        "enumerate() transforme un itérateur d'éléments en itérateur de paires (index, élément), l'index commençant à 0 : d'où le rang + 1 pour afficher une numérotation à partir de 1. C'est plus sûr qu'une boucle for i in 0..podium.len() suivie de podium[i] : aucun risque d'erreur d'indice, et l'intention est plus lisible.",
  ),

  // l-7-3-4 — Insérer, retirer, filtrer en place
  Exercise(
    id: 'ex-l-7-3-4-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-7',
    lessonId: 'l-7-3-4',
    title: "insert, remove et retain",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''fn main() {
    let mut v = vec![10, 20, 30];
    v.insert(1, 15);
    let retire = v.remove(0);
    v.retain(|&x| x != 30);
    println!("{} {:?}", retire, v);
}''',
    correctAnswer: "10 [15, 20]",
    explanation: "insert(1, 15) donne [10, 15, 20, 30] ; remove(0) retire 10 ; retain supprime 30.",
    detailedCorrection:
        "insert(1, 15) place 15 à l'indice 1 en décalant la suite : [10, 15, 20, 30]. remove(0) retire et renvoie le premier élément, 10, en décalant le reste : [15, 20, 30]. retain(|&x| x != 30) ne garde que les éléments différents de 30 : [15, 20]. Le programme affiche « 10 [15, 20] ».",
  ),
  Exercise(
    id: 'ex-l-7-3-4-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-7',
    lessonId: 'l-7-3-4',
    title: "Un remove qui plante",
    prompt: "Ce code compile, mais il plante à l'exécution. Pourquoi, et comment l'éviter ?",
    codeSnippet: r'''fn main() {
    let mut taches = vec!["courses", "sport"];
    let index = 2;
    let fini = taches.remove(index);
    println!("Terminé : {}", fini);
}''',
    correctAnswer: "Le Vec n'a que les indices 0 et 1 : remove(2) panique (removal index (is 2) should be < len (is 2)). Il faut vérifier index < taches.len() avant d'appeler remove.",
    explanation: "Comme l'indexation directe, remove panique si l'indice dépasse les limites du Vec.",
    detailedCorrection:
        "Un Vec de 2 éléments a les indices 0 et 1. remove(2) ne peut rien retirer et provoque une panique à l'exécution, avec un message qui donne l'indice et la longueur. Pour un indice qui vient de l'extérieur (saisie utilisateur par exemple), on vérifie d'abord : if index < taches.len() { taches.remove(index); } else { ... }, afin de traiter le cas invalide proprement.",
  ),
];
