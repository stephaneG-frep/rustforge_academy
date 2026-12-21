import '../../../../domain/models/lesson.dart';

/// Niveau 2 — chapitre complémentaire : saisie clavier et lisibilité.
final chapterN2C4 = Chapter(
  id: 'n2-c4',
  levelId: 'niveau-2',
  title: 'Interagir et écrire du code lisible',
  description: "Lire ce que tape l'utilisateur, le convertir en nombre, et rendre son code lisible grâce aux commentaires et aux conventions de nommage.",
  lessons: [
    Lesson(
      id: 'l-2-4-1',
      chapterId: 'n2-c4',
      title: 'Lire une saisie au clavier avec stdin et parse',
      objective: "Lire une ligne tapée par l'utilisateur, la nettoyer avec trim, puis la convertir en nombre avec parse.",
      estimatedMinutes: 8,
      introduction:
          "Un programme devient interactif dès qu'il lit ce que tape l'utilisateur. En Rust, on lit une ligne entière sous forme de texte, puis on la convertit dans le type voulu.",
      explanation: const [
        "On crée d'abord une String vide et mutable, qui recevra le texte : let mut saisie = String::new();. Elle doit être mutable, car la lecture va la modifier.",
        "std::io::stdin().read_line(&mut saisie) attend que l'utilisateur tape une ligne et appuie sur Entrée, puis ajoute cette ligne à la fin de saisie. La lecture peut échouer (rarement) : .expect(\"message\") arrête alors le programme avec ce message.",
        "Le texte lu contient le retour à la ligne final : si l'utilisateur tape 42, saisie vaut \"42\\n\". La méthode trim() renvoie le texte sans les espaces ni retours à la ligne au début et à la fin. Il faut toujours l'appeler avant de convertir.",
        "parse() convertit un texte en nombre. Comme il peut produire beaucoup de types, il faut indiquer lequel, en annotant la variable : let age: u32 = saisie.trim().parse().expect(\"nombre attendu\");. Si le texte n'est pas un nombre valide, expect arrête le programme.",
        "Arrêter le programme sur une saisie invalide est brutal. Au niveau 3, vous verrez comment redemander la valeur avec match, et au niveau 8 comment parse signale son échec avec Result.",
      ],
      analogy:
          "read_line, c'est recevoir une lettre : vous obtenez tout le contenu, y compris la marge et le pli (le retour à la ligne). trim découpe la marge, et parse lit le chiffre écrit dessus pour en faire un vrai nombre, avec lequel on peut calculer.",
      codeExample: const CodeExample(
        caption: 'Demander un âge et calculer avec',
        code: r'''use std::io;

fn main() {
    println!("Quel âge avez-vous ?");
    let mut saisie = String::new();
    io::stdin()
        .read_line(&mut saisie)
        .expect("lecture impossible");
    let age: u32 = saisie
        .trim()
        .parse()
        .expect("veuillez entrer un nombre entier");
    println!("Dans 10 ans, vous aurez {} ans.", age + 10);
}''',
        lineNotes: [
          LineNote(line: 1, explanation: 'Importe le module io, pour écrire io::stdin() au lieu de std::io::stdin().'),
          LineNote(line: 5, explanation: 'Une String vide et mutable, qui recevra la ligne tapée.'),
          LineNote(line: 7, explanation: '&mut saisie prête la String à read_line, qui y ajoute la ligne lue.'),
          LineNote(line: 9, explanation: 'L\'annotation : u32 indique à parse dans quel type convertir.'),
          LineNote(line: 10, explanation: 'trim retire le retour à la ligne : sans lui, "30\\n" n\'est pas un nombre.'),
          LineNote(line: 13, explanation: 'age est un vrai nombre : on peut calculer avec.'),
        ],
      ),
      keyPoints: const [
        "read_line lit une ligne entière, retour à la ligne compris, et l'ajoute à une String mutable.",
        "trim() retire les espaces et le retour à la ligne avant la conversion.",
        "parse() a besoin de connaître le type cible : on l'indique par une annotation, comme let n: i32.",
      ],
      warnings: const [
        "read_line ajoute le texte à la String, il ne la remplace pas. Si vous lisez plusieurs fois dans la même String, appelez saisie.clear() avant chaque lecture.",
      ],
      commonMistakes: const [
        "Oublier trim() : parse échoue sur \"42\\n\", et le programme s'arrête alors que l'utilisateur a bien tapé un nombre.",
        "Oublier l'annotation de type : le compilateur ne sait pas en quoi convertir et signale « type annotations needed ».",
        "Déclarer la String sans mut : read_line ne peut pas la modifier.",
      ],
      devTip:
          "Pour tester rapidement un programme qui lit au clavier, vous pouvez lui envoyer la saisie depuis le terminal : echo 30 | cargo run. Le programme lit alors 30 comme si vous l'aviez tapé.",
      exerciseId: 'ex-l-2-4-1',
      correction:
          "Il manque trim() avant parse() : le texte lu vaut \"25\\n\", et le retour à la ligne empêche la conversion. Il faut écrire saisie.trim().parse().",
      summary:
          "Lire une saisie se fait en trois temps : read_line dans une String mutable, trim pour la nettoyer, puis parse avec une annotation de type pour la convertir.",
    ),
    Lesson(
      id: 'l-2-4-2',
      chapterId: 'n2-c4',
      title: 'Commentaires et conventions de nommage',
      objective: "Écrire des commentaires utiles et nommer variables, fonctions, constantes et types selon les conventions de Rust.",
      estimatedMinutes: 6,
      introduction:
          "Un programme est lu bien plus souvent qu'il n'est écrit. Des noms clairs et quelques commentaires bien placés le rendent compréhensible, par les autres comme par vous-même dans six mois.",
      explanation: const [
        "Un commentaire // va jusqu'à la fin de la ligne ; /* … */ peut couvrir plusieurs lignes, mais on lui préfère presque toujours plusieurs //. Le compilateur ignore entièrement les commentaires.",
        "Un commentaire /// placé juste avant une fonction ou un type est un commentaire de documentation. Il est repris par cargo doc pour générer la documentation, et s'affiche dans l'éditeur au survol. //! documente le fichier ou le module qui le contient.",
        "Rust impose des conventions de nommage, et le compilateur affiche un warning si on ne les respecte pas. Les variables et les fonctions s'écrivent en snake_case (prix_total), les constantes en SCREAMING_SNAKE_CASE (TAUX_TVA), et les types en UpperCamelCase (CompteBancaire).",
        "Un bon commentaire explique pourquoi, pas ce que fait le code : « // on ajoute 1 car les jours commencent à 1 » est utile, « // ajoute 1 à x » ne l'est pas. Si un commentaire doit expliquer ce que fait un bout de code, c'est souvent que les noms peuvent être améliorés.",
      ],
      analogy:
          "Les noms sont les panneaux d'une ville : bien choisis, on se repère sans carte. Les commentaires sont les notes du guide, qui expliquent pourquoi la rue fait un détour, pas qu'elle tourne à gauche.",
      codeExample: const CodeExample(
        caption: 'Noms et commentaires idiomatiques',
        code: r'''//! Petit convertisseur de températures.

const ECART_FAHRENHEIT: f64 = 32.0;

/// Convertit une température de degrés Celsius en degrés Fahrenheit.
fn celsius_vers_fahrenheit(celsius: f64) -> f64 {
    celsius * 9.0 / 5.0 + ECART_FAHRENHEIT
}

fn main() {
    let temperature_du_jour = 20.0; // mesurée à midi, en °C
    let resultat = celsius_vers_fahrenheit(temperature_du_jour);
    println!("{resultat} °F");
}''',
        lineNotes: [
          LineNote(line: 1, explanation: '//! documente le fichier tout entier.'),
          LineNote(line: 3, explanation: 'Une constante : SCREAMING_SNAKE_CASE et type obligatoire.'),
          LineNote(line: 5, explanation: '/// documente la fonction qui suit ; cargo doc le reprendra.'),
          LineNote(line: 6, explanation: 'Fonctions et paramètres en snake_case.'),
          LineNote(line: 11, explanation: 'Le commentaire de fin de ligne précise ce que le nom ne dit pas : l\'heure et l\'unité.'),
          LineNote(line: 13, explanation: 'Affiche « 68 °F ».'),
        ],
      ),
      keyPoints: const [
        "// pour un commentaire, /// pour documenter l'élément qui suit, //! pour documenter le fichier.",
        "snake_case pour les variables et fonctions, SCREAMING_SNAKE_CASE pour les constantes, UpperCamelCase pour les types.",
        "Un bon commentaire explique pourquoi ; un bon nom dit ce que c'est.",
      ],
      warnings: const [
        "Un commentaire qui n'est plus à jour est pire que pas de commentaire : quand vous modifiez du code, relisez les commentaires qui l'entourent.",
      ],
      commonMistakes: const [
        "Nommer une variable nombreDeJoueurs, à la manière de Java : le compilateur signale « should have a snake case name ».",
        "Choisir des noms d'une lettre (x, t, n) pour des valeurs importantes, puis devoir les expliquer en commentaire.",
        "Commenter chaque ligne pour répéter ce que dit déjà le code.",
      ],
      devTip:
          "Lancez cargo fmt régulièrement : il met en forme tout le projet selon le style officiel (indentation, espaces, retours à la ligne). Plus besoin de débattre du style, et le code de tous les projets Rust se ressemble.",
      exerciseId: 'ex-l-2-4-2',
      correction:
          "Une constante s'écrit en SCREAMING_SNAKE_CASE : MAX_JOUEURS. maxJoueurs est du camelCase, max_joueurs convient à une variable, et MaxJoueurs est réservé aux types.",
      summary:
          "Des noms qui suivent les conventions (snake_case, SCREAMING_SNAKE_CASE, UpperCamelCase) et des commentaires qui expliquent le pourquoi rendent le code lisible ; /// produit la documentation.",
    ),
  ],
);
