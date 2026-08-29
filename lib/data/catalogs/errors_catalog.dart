import '../../domain/models/rust_error_entry.dart';

/// Bibliothèque « Explique-moi cette erreur » : les messages du compilateur
/// Rust les plus fréquents pour un débutant, traduits pédagogiquement.
final errorsCatalog = <RustErrorEntry>[
  RustErrorEntry(
    id: 'err-borrow-of-moved-value',
    originalMessage: 'error[E0382]: borrow of moved value: `s`',
    pedagogicalTranslation:
        'Vous essayez d\'utiliser `s`, mais sa valeur a déjà été déplacée (move) vers une autre variable plus haut dans le code.',
    cause:
        'Un type non-Copy (comme String ou Vec) a été affecté à une autre variable, ou passé par valeur à une fonction. Cela a transféré sa propriété : la variable d\'origine n\'est plus valide.',
    wrongExample: 'let s = String::from("forge");\n'
        'let t = s;\n'
        'println!("{}", s); // erreur : s a été déplacé vers t',
    fix: 'Empruntez avec &s au lieu de déplacer, ou clonez explicitement avec s.clone() si vous avez vraiment besoin de deux valeurs indépendantes.',
    correctExample: 'let s = String::from("forge");\n'
        'let t = &s; // emprunt, pas de move\n'
        'println!("{} {}", s, t);',
    visualExplanation:
        's ──move──> t   (s devient invalide)\n'
        'println!("{}", s)  ← utilise s après le move : refusé',
  ),
  RustErrorEntry(
    id: 'err-cannot-borrow-mutable',
    originalMessage: 'error[E0502]: cannot borrow `x` as mutable because it is also borrowed as immutable',
    pedagogicalTranslation:
        'Vous essayez de créer une référence mutable (&mut) sur `x` alors qu\'une référence immutable (&) de `x` est encore utilisée quelque part après.',
    cause:
        'Le borrow checker interdit qu\'une référence mutable coexiste avec une référence immutable de la même donnée : cela pourrait provoquer des incohérences (la référence immutable pourrait « voir » une modification en cours).',
    wrongExample: 'let mut x = 5;\n'
        'let r1 = &x;\n'
        'let r2 = &mut x;\n'
        'println!("{} {}", r1, r2); // r1 encore utilisé après la création de r2',
    fix: 'Terminez d\'utiliser les références immutables avant de créer une référence mutable, ou séparez les deux blocs de code.',
    correctExample: 'let mut x = 5;\n'
        '{\n'
        '    let r1 = &x;\n'
        '    println!("{}", r1);\n'
        '}\n'
        'let r2 = &mut x;\n'
        '*r2 += 1;',
    visualExplanation:
        '[ &x ]────────►dernière utilisation\n'
        '            [ &mut x ]  ← créé alors que &x est encore vivant : conflit',
  ),
  RustErrorEntry(
    id: 'err-mismatched-types',
    originalMessage: 'error[E0308]: mismatched types, expected `i32`, found `&str`',
    pedagogicalTranslation:
        'Vous avez fourni une valeur d\'un type différent de celui attendu à cet endroit précis du code.',
    cause:
        'Rust est statiquement typé et ne fait aucune conversion implicite entre types (contrairement à JavaScript par exemple). Un i32 et un &str sont deux types totalement différents.',
    wrongExample: 'fn double(n: i32) -> i32 {\n'
        '    n * 2\n'
        '}\n'
        'let resultat = double("5"); // erreur : "5" est &str, pas i32',
    fix: 'Convertissez explicitement la valeur vers le type attendu, par exemple avec .parse() pour passer d\'une chaîne à un nombre.',
    correctExample: 'let resultat = double("5".parse::<i32>().unwrap());',
    visualExplanation: 'attendu : i32\nfourni  : &str\n           ↑ types incompatibles, aucune conversion implicite',
  ),
  RustErrorEntry(
    id: 'err-use-of-moved-value',
    originalMessage: 'error[E0382]: use of moved value: `v`',
    pedagogicalTranslation: 'Vous utilisez `v` après qu\'il a été consommé (déplacé) par un appel de fonction ou une affectation.',
    cause:
        'Une fonction qui prend un paramètre par valeur (sans &) en devient propriétaire : après l\'appel, la variable d\'origine ne peut plus être utilisée.',
    wrongExample: 'fn consomme(v: Vec<i32>) {\n'
        '    println!("{:?}", v);\n'
        '}\n'
        'let liste = vec![1, 2, 3];\n'
        'consomme(liste);\n'
        'println!("{:?}", liste); // erreur : liste a été déplacé dans consomme',
    fix: 'Passez une référence (&liste) si la fonction n\'a pas besoin de devenir propriétaire de la donnée.',
    correctExample: 'fn affiche(v: &Vec<i32>) {\n'
        '    println!("{:?}", v);\n'
        '}\n'
        'let liste = vec![1, 2, 3];\n'
        'affiche(&liste);\n'
        'println!("{:?}", liste); // liste toujours valide',
    visualExplanation: 'liste ──move──► consomme(v)\nprintln!(liste)  ← liste n\'existe plus : refusé',
  ),
  RustErrorEntry(
    id: 'err-value-borrowed-after-move',
    originalMessage: 'error[E0382]: value borrowed here after move',
    pedagogicalTranslation:
        'Vous essayez de créer une référence (&) vers une valeur qui a déjà été déplacée plus tôt.',
    cause:
        'Le compilateur indique précisément la ligne où la valeur a été déplacée (« value moved here ») et la ligne où vous tentez ensuite de l\'emprunter alors qu\'elle n\'existe plus sous ce nom.',
    wrongExample: 'let a = String::from("acier");\n'
        'let b = a;\n'
        'let r = &a; // erreur : a a déjà été déplacé vers b',
    fix: 'Empruntez avant de déplacer (&a puis let b = a plus tard), ou clonez si les deux variables doivent exister indépendamment.',
    correctExample: 'let a = String::from("acier");\n'
        'let b = a.clone();\n'
        'let r = &a; // a existe toujours, car on a cloné plutôt que déplacé\n'
        'println!("{} {} {}", a, b, r);',
    visualExplanation: 'a ──move──► b\n&a  ← tentative d\'emprunt d\'une valeur déjà déplacée : refusé',
  ),
  RustErrorEntry(
    id: 'err-expected-x-found-y',
    originalMessage: 'error[E0308]: expected `Option<i32>`, found `i32`',
    pedagogicalTranslation:
        'La fonction ou variable attend une valeur enveloppée dans Option (Some(...) ou None), mais vous avez fourni la valeur nue, sans l\'enveloppe.',
    cause:
        'Option<T> et T sont deux types distincts. Il faut explicitement envelopper une valeur avec Some(...) pour obtenir un Option<T>.',
    wrongExample: 'fn cherche() -> Option<i32> {\n'
        '    42 // erreur : on retourne i32, pas Option<i32>\n'
        '}',
    fix: 'Enveloppez la valeur retournée avec Some(...), ou retournez None si vous n\'avez pas de valeur.',
    correctExample: 'fn cherche() -> Option<i32> {\n'
        '    Some(42)\n'
        '}',
    visualExplanation: 'attendu : Option<i32> = Some(42) ou None\nfourni  : 42  ← manque l\'enveloppe Some(...)',
  ),
  RustErrorEntry(
    id: 'err-lifetime-may-not-live-long-enough',
    originalMessage: 'error: lifetime may not live long enough',
    pedagogicalTranslation:
        'Le compilateur ne peut pas garantir que la référence que vous retournez (ou stockez) restera valide aussi longtemps que nécessaire.',
    cause:
        'Souvent, une fonction retourne une référence dérivée d\'un paramètre, mais l\'annotation de lifetime ne relie pas correctement l\'entrée et la sortie, ou une des données référencées a une durée de vie trop courte.',
    wrongExample: 'fn plus_long(x: &str, y: &str) -> &str { // lifetimes ambigus\n'
        '    if x.len() > y.len() { x } else { y }\n'
        '}',
    fix: 'Annotez explicitement un lifetime commun aux paramètres et au retour avec <\'a>.',
    correctExample: "fn plus_long<'a>(x: &'a str, y: &'a str) -> &'a str {\n"
        '    if x.len() > y.len() { x } else { y }\n'
        '}',
    visualExplanation: "x: &'a, y: &'a  →  retour: &'a\n(sans annotation, le compilateur ne sait pas relier ces durées de vie)",
  ),
  RustErrorEntry(
    id: 'err-cannot-move-out-of-borrowed-content',
    originalMessage: 'error[E0507]: cannot move out of borrowed content',
    pedagogicalTranslation:
        'Vous essayez de prendre la propriété d\'une valeur à travers une référence, ce qui n\'est pas autorisé : une référence ne possède pas la donnée.',
    cause:
        'Accéder à un champ ou une valeur via &self ou une référence quelconque, puis tenter de le déplacer (par exemple en l\'assignant à une nouvelle variable sans clone), retire la donnée de son propriétaire réel — ce qui est interdit tant que la référence existe.',
    wrongExample: 'struct Boite { contenu: String }\n'
        'fn vide(b: &Boite) -> String {\n'
        '    b.contenu // erreur : on ne peut pas déplacer hors d\'une référence\n'
        '}',
    fix: 'Clonez la donnée (b.contenu.clone()) si une copie suffit, ou changez la signature pour prendre b par valeur si la fonction doit réellement en devenir propriétaire.',
    correctExample: 'fn vide(b: &Boite) -> String {\n'
        '    b.contenu.clone()\n'
        '}',
    visualExplanation: 'b: &Boite ──► b.contenu  ← appartient à *b, pas à la fonction : déplacement refusé sans clone()',
  ),
];
