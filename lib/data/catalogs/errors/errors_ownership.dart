import '../../../domain/models/rust_error_entry.dart';

/// Erreurs d'ownership, d'emprunt et de lifetimes.
final errorsOwnership = <RustErrorEntry>[
  RustErrorEntry(
    id: 'err-borrow-of-moved-value',
    code: 'E0382',
    title: 'Valeur utilisée après un déplacement',
    category: 'Ownership et emprunts',
    originalMessage: 'error[E0382]: borrow of moved value: `s`',
    pedagogicalTranslation:
        "Vous utilisez s, mais sa valeur a déjà été déplacée (move) ailleurs plus haut : vers une autre variable, ou dans une fonction qui l'a prise par valeur. s n'est plus utilisable.",
    cause:
        "Un type qui n'est pas Copy, comme String ou Vec, n'a qu'un seul propriétaire. let t = s; ou consomme(s) transfèrent la propriété : la variable d'origine devient invalide. Le compilateur indique la ligne du déplacement (« value moved here ») et celle de l'utilisation (« value borrowed here after move »). Les variantes « use of moved value » et « value used here after move » désignent la même erreur.",
    wrongExample: r'''fn afficher(texte: String) {
    println!("{texte}");
}

fn main() {
    let s = String::from("forge");
    afficher(s);
    println!("{}", s); // erreur : s a été déplacée dans afficher
}''',
    fix:
        "Si la fonction n'a besoin que de lire, faites-la emprunter (paramètre &str, appel afficher(&s)). Si deux valeurs indépendantes sont vraiment nécessaires, clonez avec s.clone().",
    correctExample: r'''fn afficher(texte: &str) {
    println!("{texte}");
}

fn main() {
    let s = String::from("forge");
    afficher(&s); // emprunt : s reste propriétaire
    println!("{}", s);
}''',
    visualExplanation: 's ──move──► texte   (s devient invalide)\n'
        'println!(s)  ← utilise s après le move : refusé\n\n'
        'avec &s :  s ◄──emprunt── texte   (s reste valide)',
  ),
  RustErrorEntry(
    id: 'err-cannot-borrow-mutable',
    code: 'E0502',
    title: 'Emprunt mutable pendant un emprunt partagé',
    category: 'Ownership et emprunts',
    originalMessage: 'error[E0502]: cannot borrow `v` as mutable because it is also borrowed as immutable',
    pedagogicalTranslation:
        "Vous modifiez v (emprunt mutable) alors qu'une référence en lecture vers v est encore utilisée plus loin.",
    cause:
        "Le borrow checker interdit qu'une référence mutable coexiste avec une référence partagée vers la même donnée. Cas typique : garder une référence vers un élément d'un Vec, puis faire un push, qui peut déplacer tous les éléments en mémoire et rendre la référence invalide.",
    wrongExample: r'''let mut v = vec![1, 2, 3];
let premier = &v[0];
v.push(4); // erreur : v est emprunté par premier
println!("{premier}");''',
    fix:
        "Terminez d'utiliser la référence partagée avant de modifier, ou copiez la valeur dont vous avez besoin (let premier = v[0]; pour un type Copy).",
    correctExample: r'''let mut v = vec![1, 2, 3];
let premier = v[0]; // copie de la valeur, pas de référence
v.push(4);
println!("{premier}");''',
    visualExplanation: 'premier = &v[0] ─────────────► println!(premier)\n'
        '          v.push(4)  ← &mut v pendant que &v est vivant : conflit',
  ),
  RustErrorEntry(
    id: 'err-double-emprunt-mutable',
    code: 'E0499',
    title: 'Deux emprunts mutables en même temps',
    category: 'Ownership et emprunts',
    originalMessage: 'error[E0499]: cannot borrow `v` as mutable more than once at a time',
    pedagogicalTranslation:
        "Vous créez une deuxième référence mutable vers v alors que la première est encore utilisée.",
    cause:
        "Une seule référence mutable à la fois : c'est ce qui garantit l'absence d'accès concurrents. Ce cas survient souvent avec deux éléments du même tableau, ou en gardant le résultat d'une méthode &mut self pendant un second appel.",
    wrongExample: r'''let mut v = vec![1, 2, 3];
let a = &mut v[0];
let b = &mut v[2]; // erreur : v est déjà emprunté par a
*a += *b;''',
    fix:
        "Limitez la durée du premier emprunt, ou utilisez une méthode qui sépare proprement la donnée : split_at_mut, ou swap pour un échange.",
    correctExample: r'''let mut v = vec![1, 2, 3];
let (debut, fin) = v.split_at_mut(2);
let a = &mut debut[0];
let b = &mut fin[0];
*a += *b; // v vaut [4, 2, 3]''',
    visualExplanation: 'a = &mut v ──────────► *a += …\n'
        '     b = &mut v  ← second &mut pendant que a est vivant : refusé\n\n'
        'split_at_mut :  [ debut | fin ]  deux parties disjointes, deux &mut permis',
  ),
  RustErrorEntry(
    id: 'err-emprunt-mutable-variable-immuable',
    code: 'E0596',
    title: 'Modifier une variable déclarée sans mut',
    category: 'Ownership et emprunts',
    originalMessage: 'error[E0596]: cannot borrow `v` as mutable, as it is not declared as mutable',
    pedagogicalTranslation:
        "Vous appelez une méthode qui modifie v (push, insert, une méthode &mut self…), mais v a été déclarée sans mut.",
    cause:
        "En Rust, les variables sont immuables par défaut. Une méthode qui prend &mut self a besoin d'un emprunt mutable, impossible sur une variable non mutable. Le message help: propose d'ailleurs d'ajouter mut.",
    wrongExample: r'''let v = Vec::new();
v.push(1); // erreur : v n'est pas mutable''',
    fix: "Déclarez la variable avec let mut.",
    correctExample: r'''let mut v = Vec::new();
v.push(1);''',
    visualExplanation: 'let v        →  v : lecture seule\n'
        'v.push(1)    →  demande &mut v  ← impossible\n'
        'let mut v    →  v : lecture et écriture',
  ),
  RustErrorEntry(
    id: 'err-assigner-deux-fois',
    code: 'E0384',
    title: 'Réassigner une variable immuable',
    category: 'Ownership et emprunts',
    originalMessage: 'error[E0384]: cannot assign twice to immutable variable `total`',
    pedagogicalTranslation:
        "Vous donnez une nouvelle valeur à total, mais total a été déclarée sans mut : sa valeur ne peut pas changer.",
    cause:
        "Une variable déclarée avec let seul est immuable. Une boucle qui accumule (total += x) ou un compteur doivent être déclarés mutables. Le compilateur signale la première affectation (« first assignment ») et la seconde.",
    wrongExample: r'''let total = 0;
for x in [1, 2, 3] {
    total += x; // erreur : total est immuable
}''',
    fix:
        "Ajoutez mut à la déclaration. Si vous vouliez une nouvelle variable du même nom, utilisez le shadowing : let total = total + 1;.",
    correctExample: r'''let mut total = 0;
for x in [1, 2, 3] {
    total += x;
}
println!("{total}"); // 6''',
    visualExplanation: 'let total = 0      ← valeur figée\n'
        'total += x         ← tentative de modification : refusé\n'
        'let mut total = 0  ← valeur modifiable',
  ),
  RustErrorEntry(
    id: 'err-cannot-move-out-of-borrowed-content',
    code: 'E0507',
    title: 'Déplacer une valeur à travers une référence',
    category: 'Ownership et emprunts',
    originalMessage: 'error[E0507]: cannot move out of `b.contenu` which is behind a shared reference',
    pedagogicalTranslation:
        "Vous essayez de prendre la propriété d'une donnée que vous ne faites qu'emprunter. Une référence permet de lire, pas d'emporter.",
    cause:
        "Accéder à un champ via &self ou une autre référence, puis le renvoyer ou l'affecter par valeur, le retirerait à son vrai propriétaire. C'est interdit. Les anciennes versions du compilateur affichaient « cannot move out of borrowed content ».",
    wrongExample: r'''struct Boite {
    contenu: String,
}

fn contenu(b: &Boite) -> String {
    b.contenu // erreur : on ne peut pas déplacer hors d'une référence
}''',
    fix:
        "Renvoyez une référence (&str) si une lecture suffit, clonez si une copie est nécessaire, ou prenez b par valeur si la fonction doit vraiment en devenir propriétaire.",
    correctExample: r'''fn contenu(b: &Boite) -> &str {
    &b.contenu // un emprunt, sans copie
}

fn contenu_copie(b: &Boite) -> String {
    b.contenu.clone()
}''',
    visualExplanation: 'b: &Boite ──► b.contenu  (appartient à *b, pas à la fonction)\n'
        'renvoyer b.contenu  ← le prendrait au propriétaire : refusé',
  ),
  RustErrorEntry(
    id: 'err-deplacer-valeur-empruntee',
    code: 'E0505',
    title: 'Déplacer une valeur encore empruntée',
    category: 'Ownership et emprunts',
    originalMessage: 'error[E0505]: cannot move out of `s` because it is borrowed',
    pedagogicalTranslation:
        "Vous déplacez s (vers une variable ou une fonction) alors qu'une référence vers s est encore utilisée ensuite.",
    cause:
        "Une référence doit toujours pointer vers une valeur valide. Si s est déplacée pendant qu'une référence existe encore, cette référence désignerait une valeur qui n'est plus à cet endroit.",
    wrongExample: r'''let s = String::from("rouille");
let r = &s;
let t = s; // erreur : s est encore empruntée par r
println!("{r}");''',
    fix:
        "Utilisez la référence avant le déplacement, ou n'empruntez qu'après. Si les deux sont nécessaires en même temps, clonez.",
    correctExample: r'''let s = String::from("rouille");
let r = &s;
println!("{r}"); // dernière utilisation de r
let t = s;       // le déplacement est maintenant possible
println!("{t}");''',
    visualExplanation: 'r = &s ─────────────────► println!(r)\n'
        '        let t = s  ← déplace s pendant que r est vivant : refusé',
  ),
  RustErrorEntry(
    id: 'err-lifetime-manquante',
    code: 'E0106',
    title: 'Lifetime manquante dans une signature',
    category: 'Lifetimes',
    originalMessage: 'error[E0106]: missing lifetime specifier',
    pedagogicalTranslation:
        "La fonction renvoie une référence, mais le compilateur ne peut pas deviner de quel paramètre elle provient : il faut le lui dire.",
    cause:
        "Les règles d'élision ne s'appliquent que lorsqu'il y a un seul paramètre référence, ou un &self. Avec deux paramètres références et une référence en retour, le lien entre l'entrée et la sortie est ambigu. Le même message apparaît pour un champ référence dans une struct sans lifetime.",
    wrongExample: r'''fn plus_long(x: &str, y: &str) -> &str {
    if x.len() > y.len() { x } else { y }
}''',
    fix:
        "Déclarez une lifetime et reliez-la aux paramètres et au retour : <'a>. Pour une struct : struct Extrait<'a> { texte: &'a str }.",
    correctExample: r'''fn plus_long<'a>(x: &'a str, y: &'a str) -> &'a str {
    if x.len() > y.len() { x } else { y }
}''',
    visualExplanation: "x: &str ─┐\n"
        "y: &str ─┼─► retour: &str   de qui vient-il ?\n\n"
        "x: &'a ─┐\n"
        "y: &'a ─┴─► retour: &'a     valide tant que x et y le sont",
  ),
  RustErrorEntry(
    id: 'err-ne-vit-pas-assez-longtemps',
    code: 'E0597',
    title: 'Valeur détruite alors qu\'elle est empruntée',
    category: 'Lifetimes',
    originalMessage: 'error[E0597]: `x` does not live long enough',
    pedagogicalTranslation:
        "Une référence vers x est encore utilisée après la fin du bloc où x existe. x serait détruite alors que quelqu'un la regarde encore.",
    cause:
        "Chaque variable est détruite à la fin de son bloc. Si une référence vers elle est rangée dans une variable qui vit plus longtemps, cette référence deviendrait invalide (dangling). Le compilateur montre où x est détruite (« dropped here while still borrowed »).",
    wrongExample: r'''let r;
{
    let x = 5;
    r = &x; // erreur : x ne vit pas assez longtemps
}
println!("{r}");''',
    fix:
        "Faites vivre la valeur aussi longtemps que la référence (déclarez-la dans le bloc extérieur), ou stockez la valeur elle-même au lieu d'une référence.",
    correctExample: r'''let x = 5;
let r = &x; // x vit jusqu'à la fin de la fonction
println!("{r}");''',
    visualExplanation: 'r ───────────────────────────► println!(r)\n'
        '   { x ──── fin du bloc }\n'
        '            ↑ x détruite ici, r pointerait dans le vide',
  ),
  RustErrorEntry(
    id: 'err-lifetime-may-not-live-long-enough',
    code: 'lifetime',
    title: 'Référence renvoyée avec une lifetime trop courte',
    category: 'Lifetimes',
    originalMessage: 'error: lifetime may not live long enough',
    pedagogicalTranslation:
        "La signature promet de renvoyer une référence valide pendant 'a, mais le code renvoie dans certains cas une référence qui n'est garantie que pendant 'b.",
    cause:
        "Les annotations de lifetime sont un contrat. Ici, y n'est valide que pendant 'b, qui peut être plus court que 'a : le renvoyer comme un &'a str violerait le contrat. Le compilateur précise « function was supposed to return data with lifetime 'a but it is returning data with lifetime 'b ».",
    wrongExample: r'''fn plus_long<'a, 'b>(x: &'a str, y: &'b str) -> &'a str {
    if x.len() > y.len() { x } else { y } // y n'est valide que 'b
}''',
    fix:
        "Utilisez la même lifetime pour toutes les références qui peuvent être renvoyées, ou ne renvoyez que des références issues du bon paramètre.",
    correctExample: r'''fn plus_long<'a>(x: &'a str, y: &'a str) -> &'a str {
    if x.len() > y.len() { x } else { y }
}''',
    visualExplanation: "promis :  retour valide pendant 'a\n"
        "renvoyé : y, valide seulement pendant 'b\n"
        "'a  ═══════════════\n"
        "'b  ═══════   ← plus court : la promesse ne tient pas",
  ),
  RustErrorEntry(
    id: 'err-reference-vers-locale',
    code: 'E0515',
    title: 'Renvoyer une référence vers une variable locale',
    category: 'Lifetimes',
    originalMessage: 'error[E0515]: cannot return reference to local variable `texte`',
    pedagogicalTranslation:
        "La fonction renvoie une référence vers une variable créée à l'intérieur d'elle-même. Cette variable est détruite à la fin de la fonction : la référence pointerait dans le vide.",
    cause:
        "Une variable locale n'existe que pendant l'exécution de la fonction. Aucune annotation de lifetime ne peut prolonger sa vie. Une variante du message est « returns a value referencing data owned by the current function ».",
    wrongExample: r'''fn creer_salutation(nom: &str) -> &str {
    let texte = format!("Bonjour {nom}");
    &texte // erreur : texte est détruite à la fin de la fonction
}''',
    fix:
        "Renvoyez la valeur possédée elle-même (String au lieu de &str) : sa propriété passe à l'appelant.",
    correctExample: r'''fn creer_salutation(nom: &str) -> String {
    format!("Bonjour {nom}")
}''',
    visualExplanation: 'fn creer_salutation {\n'
        '    texte ◄── &texte\n'
        '}  ← texte détruite ici : la référence renvoyée serait invalide\n\n'
        'renvoyer texte (String) : la valeur entière passe à l\'appelant',
  ),
  RustErrorEntry(
    id: 'err-closure-survit',
    code: 'E0373',
    title: 'Closure qui emprunte au lieu de posséder',
    category: 'Lifetimes',
    originalMessage: 'error[E0373]: closure may outlive the current function, but it borrows `nom`, which is owned by the current function',
    pedagogicalTranslation:
        "La closure emprunte nom, mais elle peut s'exécuter après la fin de la fonction (dans un thread, ou parce qu'elle est renvoyée). nom n'existerait plus.",
    cause:
        "Par défaut, une closure capture ses variables par référence quand c'est suffisant. thread::spawn et les closures renvoyées exigent des données qui vivent assez longtemps ('static). Le message help: propose d'ajouter move.",
    wrongExample: r'''use std::thread;

let nom = String::from("Ferris");
let t = thread::spawn(|| {
    println!("Bonjour {nom}"); // erreur : la closure emprunte nom
});
t.join().unwrap();''',
    fix:
        "Ajoutez move devant la closure : elle devient propriétaire de ce qu'elle capture. Clonez avant si vous avez encore besoin de la valeur ensuite.",
    correctExample: r'''use std::thread;

let nom = String::from("Ferris");
let t = thread::spawn(move || {
    println!("Bonjour {nom}"); // la closure possède nom
});
t.join().unwrap();''',
    visualExplanation: 'fonction : nom ◄── &nom ── closure (thread)\n'
        '           ↑ peut disparaître avant la fin du thread\n\n'
        'move : nom ──move──► closure   (la closure possède nom)',
  ),
];
