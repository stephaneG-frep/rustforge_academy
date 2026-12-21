import '../../../../domain/models/lesson.dart';

/// Niveau 11 — chapitre complémentaire : adaptateurs utiles et closures renvoyées.
final chapterN11C4 = Chapter(
  id: 'n11-c4',
  levelId: 'niveau-11',
  title: 'Itérateurs et closures, suite',
  description: "Des adaptateurs souvent utiles (flat_map, take_while, peekable), puis des fonctions qui fabriquent et renvoient des closures.",
  lessons: [
    Lesson(
      id: 'l-11-4-1',
      chapterId: 'n11-c4',
      title: 'Aplatir, s\'arrêter, regarder devant : flat_map, take_while, peekable',
      objective: "Aplatir des itérateurs imbriqués avec flat_map et flatten, s'arrêter sur une condition avec take_while, et regarder l'élément suivant sans le consommer avec peekable.",
      estimatedMinutes: 9,
      introduction:
          "Au-delà de map et filter, quelques adaptateurs règlent des situations très courantes : des listes dans des listes, une suite qu'on lit jusqu'à une limite, un élément qu'on veut voir avant de le prendre.",
      explanation: const [
        "flat_map(f) applique f à chaque élément, où f renvoie elle-même un itérateur, puis enchaîne tous ces itérateurs en un seul. Les mots de plusieurs phrases s'obtiennent ainsi avec phrases.iter().flat_map(|p| p.split(' ')). flatten() fait la même chose sans transformation, sur un itérateur d'itérateurs, ou d'Option : les None sont simplement ignorés.",
        "take_while(condition) donne les éléments tant que la condition est vraie, et s'arrête définitivement au premier élément qui la rend fausse, même si des éléments suivants la vérifient. skip_while fait l'inverse : il saute le début tant que la condition est vraie, puis donne tout le reste. C'est très différent de filter, qui examine tous les éléments.",
        "peekable() transforme un itérateur pour qu'il propose peek() : une référence vers le prochain élément, sans le consommer. On s'en sert pour regrouper des éléments consécutifs, ou dans un analyseur qui doit savoir ce qui suit avant de décider. next_if(condition) consomme le prochain élément seulement s'il vérifie la condition.",
        "D'autres adaptateurs méritent d'être connus : step_by(n) prend un élément sur n, chunks(n) sur une slice découpe en paquets, scan garde un état d'un élément à l'autre, et dedup() sur un Vec supprime les doublons consécutifs.",
      ],
      analogy:
          "flat_map, c'est vider plusieurs cartons de livres sur une seule étagère. take_while, c'est lire un roman jusqu'au premier chapitre ennuyeux, puis le refermer pour de bon. peek, c'est soulever légèrement la carte du dessus de la pioche pour la regarder, sans la tirer.",
      codeExample: const CodeExample(
        caption: 'Aplatir, couper, regrouper',
        code: r'''fn main() {
    let phrases = ["le chat dort", "un chien court"];
    let mots: Vec<&str> = phrases.iter().flat_map(|p| p.split(' ')).collect();
    println!("{mots:?}");

    let mesures = [3, 5, 8, 2, 9];
    let debut: Vec<i32> = mesures.iter().copied().take_while(|&m| m < 8).collect();
    let suite: Vec<i32> = mesures.iter().copied().skip_while(|&m| m < 8).collect();
    println!("{debut:?} {suite:?}");

    let mut lettres = "aaabccdd".chars().peekable();
    let mut compresse = String::new();
    while let Some(c) = lettres.next() {
        let mut n = 1;
        while lettres.peek() == Some(&c) {
            lettres.next();
            n += 1;
        }
        compresse.push_str(&format!("{c}{n}"));
    }
    println!("{compresse}");
}''',
        lineNotes: [
          LineNote(line: 3, explanation: 'Chaque phrase donne un itérateur de mots ; flat_map les enchaîne.'),
          LineNote(line: 4, explanation: 'Affiche ["le", "chat", "dort", "un", "chien", "court"].'),
          LineNote(line: 7, explanation: 'S\'arrête définitivement à 8 : le 2 qui suit n\'est jamais examiné.'),
          LineNote(line: 9, explanation: 'Affiche [3, 5] [8, 2, 9].'),
          LineNote(line: 11, explanation: 'peekable ajoute la méthode peek à l\'itérateur.'),
          LineNote(line: 15, explanation: 'On regarde la lettre suivante sans la consommer ; on ne la prend que si elle est identique.'),
          LineNote(line: 21, explanation: 'Affiche a3b1c2d2.'),
        ],
      ),
      keyPoints: const [
        "flat_map transforme chaque élément en itérateur et les enchaîne ; flatten aplatit sans transformer.",
        "take_while s'arrête au premier élément qui ne vérifie plus la condition ; filter, lui, examine tout.",
        "peekable et peek permettent de voir l'élément suivant sans le consommer.",
      ],
      warnings: const [
        "peek() renvoie une Option de référence : on compare donc avec Some(&c), pas Some(c).",
      ],
      commonMistakes: const [
        "Utiliser take_while en pensant obtenir tous les éléments qui vérifient la condition : c'est le rôle de filter.",
        "Écrire map au lieu de flat_map, et obtenir un itérateur d'itérateurs, ou un Vec<Vec<…>>, au lieu d'une liste à plat.",
        "Appeler peek sur un itérateur qui n'a pas été rendu peekable : la méthode n'existe pas.",
      ],
      devTip:
          "La boucle de regroupement de l'exemple peut s'écrire plus court avec next_if_eq : while lettres.next_if_eq(&c).is_some() { n += 1; }. Clippy vous le suggérera d'ailleurs.",
      exerciseId: 'ex-l-11-4-1',
      correction:
          "flatten enchaîne les trois vecteurs : [1, 2, 3]. take_while s'arrête définitivement à 7, sans examiner le 1 final : [1, 4, 2]. filter examine tous les éléments et garde aussi ce 1 : [1, 4, 2, 1].",
      summary:
          "flat_map et flatten aplatissent des itérateurs imbriqués, take_while et skip_while coupent une suite sur une condition, et peekable permet de regarder l'élément suivant avant de le prendre.",
    ),
    Lesson(
      id: 'l-11-4-2',
      chapterId: 'n11-c4',
      title: 'Renvoyer une closure : impl Fn et Box<dyn Fn>',
      objective: "Écrire des fonctions qui fabriquent et renvoient des closures, avec impl Fn pour un seul type de closure, et Box<dyn Fn> quand plusieurs closures différentes sont possibles.",
      estimatedMinutes: 8,
      introduction:
          "Une fonction peut renvoyer une closure toute prête, configurée par ses paramètres. C'est une façon élégante de fabriquer des comportements à la demande.",
      explanation: const [
        "Chaque closure a son propre type, généré par le compilateur et impossible à écrire. Pour la renvoyer, on utilise donc impl Fn(i32) -> i32 : « un type qui implémente Fn(i32) -> i32 ». Comme pour impl Iterator, le type exact reste caché, et l'appel est aussi rapide qu'une fonction normale.",
        "La closure renvoyée utilise souvent un paramètre de la fonction, comme facteur. Sans move, elle l'emprunterait, alors que facteur disparaît à la fin de la fonction : le compilateur refuse avec E0373. move fait passer facteur dans la closure, qui le possède désormais.",
        "Si la closure modifie l'état qu'elle capture, comme un compteur, elle implémente FnMut : on renvoie impl FnMut() -> u32, et la variable qui la reçoit doit être déclarée mut pour l'appeler.",
        "impl Fn ne désigne qu'un seul type concret. Une fonction qui choisit entre plusieurs closures, dans un match par exemple, ne peut pas l'utiliser : deux closures, même identiques, ont des types différents. On renvoie alors Box<dyn Fn(i32, i32) -> i32> : chaque closure est placée sur le tas, et l'appel passe par une table de méthodes, comme pour tout dyn Trait.",
      ],
      analogy:
          "Une fonction qui renvoie une closure est une usine à tampons : vous lui donnez un texte, elle vous rend un tampon prêt à l'emploi qui l'imprime, autant de fois que vous voulez. move, c'est graver le texte dans le tampon, plutôt que de le lire sur une feuille qui sera jetée.",
      codeExample: const CodeExample(
        caption: 'Fabriquer des closures',
        code: r'''fn multiplicateur(facteur: i32) -> impl Fn(i32) -> i32 {
    move |x| x * facteur
}

fn compteur() -> impl FnMut() -> u32 {
    let mut n = 0;
    move || {
        n += 1;
        n
    }
}

fn operation(nom: &str) -> Box<dyn Fn(i32, i32) -> i32> {
    match nom {
        "plus" => Box::new(|a, b| a + b),
        "fois" => Box::new(|a, b| a * b),
        _ => Box::new(|a, _| a),
    }
}

fn main() {
    let triple = multiplicateur(3);
    println!("{}", triple(7));

    let mut suivant = compteur();
    suivant();
    println!("{}", suivant());

    let ops = [operation("plus"), operation("fois")];
    for op in &ops {
        println!("{}", op(4, 5));
    }
}''',
        lineNotes: [
          LineNote(line: 2, explanation: 'move : la closure possède sa copie de facteur.'),
          LineNote(line: 6, explanation: 'L\'état du compteur vit dans la closure renvoyée.'),
          LineNote(line: 13, explanation: 'Plusieurs closures différentes possibles : il faut Box<dyn Fn>.'),
          LineNote(line: 23, explanation: 'Affiche 21.'),
          LineNote(line: 25, explanation: 'mut est nécessaire pour appeler une closure FnMut.'),
          LineNote(line: 27, explanation: 'Deuxième appel : affiche 2.'),
          LineNote(line: 31, explanation: 'Affiche 9, puis 20.'),
        ],
      ),
      keyPoints: const [
        "Une fonction renvoie une closure avec impl Fn, impl FnMut ou impl FnOnce.",
        "move est presque toujours nécessaire : la closure doit posséder ce qu'elle capture.",
        "impl Fn désigne un seul type ; pour choisir entre plusieurs closures, on renvoie Box<dyn Fn>.",
      ],
      warnings: const [
        "Box<dyn Fn> coûte une allocation et un appel indirect. C'est négligeable dans la plupart des cas, mais préférez impl Fn quand une seule closure est possible.",
      ],
      commonMistakes: const [
        "Oublier move : erreur E0373, « closure may outlive the current function, but it borrows facteur ».",
        "Renvoyer impl Fn depuis un match qui contient plusieurs closures : erreur E0308, « no two closures, even if identical, have the same type ».",
        "Oublier mut sur la variable qui reçoit une closure FnMut.",
      ],
      devTip:
          "Une simple fonction fn sans capture peut aussi servir : fn plus(a: i32, b: i32) -> i32 se range dans une variable de type fn(i32, i32) -> i32, un pointeur de fonction, sans Box. C'est utile pour des tables d'opérations fixes.",
      exerciseId: 'ex-l-11-4-2',
      correction:
          "Sans move, la closure emprunte facteur, une variable locale qui disparaît à la fin de la fonction : la référence serait invalide. Ajouter move devant la closure la fait posséder facteur.",
      summary:
          "Une fonction peut fabriquer une closure et la renvoyer avec impl Fn ; move lui fait posséder ce qu'elle capture. Quand plusieurs closures sont possibles, on renvoie un Box<dyn Fn>.",
    ),
  ],
);
