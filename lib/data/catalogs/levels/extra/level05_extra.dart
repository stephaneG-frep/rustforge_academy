import '../../../../domain/models/lesson.dart';

/// Niveau 5 — chapitre complémentaire : l'ownership à travers les fonctions.
final chapterN5C4 = Chapter(
  id: 'n5-c4',
  levelId: 'niveau-5',
  title: 'Ownership et fonctions',
  description: "Ce que deviennent les valeurs passées à une fonction ou renvoyées par elle, et comment choisir le type de ses paramètres : String, &str ou &mut String.",
  lessons: [
    Lesson(
      id: 'l-5-4-1',
      chapterId: 'n5-c4',
      title: 'Donner et rendre la propriété avec les fonctions',
      objective: "Prévoir ce que devient une valeur passée à une fonction ou renvoyée par elle : déplacée, copiée ou rendue.",
      estimatedMinutes: 8,
      introduction:
          "Passer une valeur à une fonction obéit exactement aux mêmes règles qu'une affectation : une String est déplacée dans la fonction, un entier est copié. Une fonction peut aussi rendre la propriété en renvoyant la valeur.",
      explanation: const [
        "Appeler prendre(a), c'est comme écrire let texte = a; : si a est une String, sa propriété passe au paramètre texte. À la fin de la fonction, texte sort de portée et la String est libérée. Après l'appel, a n'est plus utilisable : le compilateur signale E0382, « borrow of moved value ».",
        "Les types Copy, comme les entiers, les flottants, les booléens et les caractères, sont copiés : la fonction reçoit sa propre copie, et la variable d'origine reste utilisable après l'appel.",
        "Une fonction peut transférer la propriété à l'appelant en renvoyant une valeur : fn creer() -> String crée une String et la donne à la variable qui reçoit le résultat. Elle n'est pas libérée à la fin de creer, puisqu'elle a changé de propriétaire.",
        "On peut donc prendre une valeur et la rendre, éventuellement modifiée : fn prendre_et_rendre(mut texte: String) -> String. Ce va-et-vient fonctionne, mais devient vite lourd. C'est précisément pour l'éviter qu'existent les références : une fonction qui n'a besoin que de lire ou de modifier une valeur l'emprunte au lieu de la posséder.",
      ],
      analogy:
          "Passer une String à une fonction, c'est donner un livre : vous ne l'avez plus. La fonction peut vous le rendre (le renvoyer), le garder ou le jeter. Passer un entier, c'est donner une photocopie : vous gardez l'original. Une référence, c'est prêter le livre : il vous revient forcément.",
      codeExample: const CodeExample(
        caption: 'Déplacer, créer, rendre et copier',
        code: r'''fn prendre(texte: String) {
    println!("je possède : {texte}");
}

fn creer() -> String {
    String::from("neuf")
}

fn prendre_et_rendre(mut texte: String) -> String {
    texte.push('!');
    texte
}

fn afficher_nombre(x: i32) {
    println!("{x}");
}

fn main() {
    let a = String::from("bonjour");
    prendre(a);
    // println!("{a}"); // erreur E0382 : a a été déplacée

    let b = creer();
    let c = prendre_et_rendre(b);
    println!("{c}");

    let n = 5;
    afficher_nombre(n);
    println!("n est toujours là : {n}");
}''',
        lineNotes: [
          LineNote(line: 2, explanation: 'texte est libérée à la fin de la fonction.'),
          LineNote(line: 6, explanation: 'La String créée est renvoyée : sa propriété passe à l\'appelant.'),
          LineNote(line: 9, explanation: 'mut sur le paramètre : la fonction possède texte et peut donc le modifier.'),
          LineNote(line: 11, explanation: 'Renvoyer texte rend la propriété à l\'appelant.'),
          LineNote(line: 20, explanation: 'a est déplacée dans prendre : elle n\'est plus utilisable ensuite.'),
          LineNote(line: 24, explanation: 'b est déplacée dans la fonction, et la valeur revient dans c : affiche « neuf! ».'),
          LineNote(line: 28, explanation: 'i32 est Copy : la fonction reçoit une copie, n reste utilisable.'),
        ],
      ),
      diagram: r'''let a = String::from("bonjour");   a ──► "bonjour"
prendre(a);                        texte ──► "bonjour"   (a est invalide)
fin de prendre                     "bonjour" est libérée

let b = creer();                   b ──► "neuf"
let c = prendre_et_rendre(b);      texte ──► "neuf!" ──► rendue à c
                                   (b est invalide, c possède "neuf!")''',
      keyPoints: const [
        "Passer une valeur en paramètre suit les mêmes règles qu'une affectation : déplacement ou copie.",
        "Après f(s) avec une String s, s n'est plus utilisable ; après f(n) avec un i32 n, n l'est toujours.",
        "Renvoyer une valeur transfère sa propriété à l'appelant.",
        "Pour éviter de donner puis récupérer une valeur, on la prête avec une référence.",
      ],
      warnings: const [
        "Le compilateur indique où la valeur a été déplacée (value moved here) : si c'est dans un appel de fonction, demandez-vous si cette fonction a vraiment besoin de posséder la valeur, ou si une référence suffirait.",
      ],
      commonMistakes: const [
        "Ajouter .clone() à chaque appel pour faire taire le compilateur, au lieu de passer une référence.",
        "Oublier de récupérer la valeur renvoyée : prendre_et_rendre(b); sans let perd la String, qui est libérée aussitôt.",
        "Penser que mut sur le paramètre modifie la variable de l'appelant : la fonction modifie sa propre valeur, que l'appelant ne récupère que si elle est renvoyée.",
      ],
      devTip:
          "En pratique, une fonction prend un paramètre par valeur (String) surtout quand elle doit le stocker, par exemple dans une structure, ou le transformer et le renvoyer. Dans les autres cas, une référence est presque toujours le bon choix.",
      exerciseId: 'ex-l-5-4-1',
      correction:
          "s est déplacée dans afficher au premier appel : la String appartient alors au paramètre, et elle est libérée à la fin de la fonction. Le second appel utilise donc une valeur déplacée. Il faut que afficher prenne une référence, &String ou mieux &str, et l'appeler avec afficher(&s).",
      summary:
          "Une fonction reçoit ses paramètres comme une affectation : les valeurs non Copy sont déplacées dans la fonction, et un retour rend la propriété à l'appelant. Pour simplement utiliser une valeur, on l'emprunte.",
    ),
    Lesson(
      id: 'l-5-4-2',
      chapterId: 'n5-c4',
      title: '&str, &mut String ou String : choisir ses paramètres',
      objective: "Choisir le type d'un paramètre texte selon ce que fait la fonction : lire, modifier ou garder la valeur.",
      estimatedMinutes: 7,
      introduction:
          "Une fonction qui travaille sur du texte peut recevoir un &str, un &mut String ou une String. Le bon choix dépend d'une seule question : que fait la fonction de ce texte ?",
      explanation: const [
        "Si la fonction se contente de lire le texte, elle prend un &str. C'est le choix le plus souple : il accepte un littéral comme \"bonjour\", une tranche comme &texte[0..3], et une String, en écrivant &texte.",
        "Ce dernier cas fonctionne grâce à la coercition de déréférencement : quand une fonction attend un &str et qu'on lui passe un &String, Rust convertit automatiquement. Un paramètre &String, lui, refuserait les littéraux et les tranches : il n'y a donc aucune raison de le préférer.",
        "Si la fonction doit modifier le texte de l'appelant, par exemple y ajouter des caractères, elle prend un &mut String : l'appelant garde la propriété et voit les modifications. Un &mut str ne suffit pas, car il ne permet pas d'agrandir le texte.",
        "Si la fonction doit garder le texte au-delà de son exécution, par exemple pour le ranger dans une structure, elle prend une String. L'appelant donne alors sa valeur, ou une copie s'il en a encore besoin.",
      ],
      analogy:
          "Lire un document, c'est le consulter (&str) ; l'annoter pour son auteur, c'est l'emprunter avec un stylo (&mut String) ; l'archiver dans son propre classeur, c'est le récupérer pour de bon (String).",
      codeExample: const CodeExample(
        caption: 'Un paramètre &str accepte tous les textes',
        code: r'''fn compter_voyelles(texte: &str) -> usize {
    let mut total = 0;
    for c in texte.chars() {
        if "aeiouy".contains(c) {
            total += 1;
        }
    }
    total
}

fn ajouter_signature(texte: &mut String) {
    texte.push_str(" -- Ferris");
}

fn main() {
    let mut message = String::from("ownership");
    let litteral = "emprunt";
    println!("{}", compter_voyelles(&message));
    println!("{}", compter_voyelles(litteral));
    println!("{}", compter_voyelles(&message[0..3]));
    ajouter_signature(&mut message);
    println!("{message}");
}''',
        lineNotes: [
          LineNote(line: 1, explanation: 'La fonction ne fait que lire : &str est le type le plus souple.'),
          LineNote(line: 11, explanation: 'La fonction modifie le texte de l\'appelant : &mut String.'),
          LineNote(line: 18, explanation: '&message est un &String, converti automatiquement en &str : affiche 3 (o, e, i).'),
          LineNote(line: 19, explanation: 'Un littéral est déjà un &str : affiche 2 (e, u).'),
          LineNote(line: 20, explanation: 'Une tranche aussi : « own » contient une voyelle, affiche 1.'),
          LineNote(line: 22, explanation: 'message a été modifiée par la fonction : « ownership -- Ferris ».'),
        ],
      ),
      keyPoints: const [
        "La fonction lit le texte : &str. Elle le modifie : &mut String. Elle le garde : String.",
        "Un &String se convertit automatiquement en &str : un paramètre &str accepte donc String, littéraux et tranches.",
        "Préférez toujours &str à &String en paramètre.",
      ],
      warnings: const [
        "Pour appeler une fonction qui prend une String avec un littéral, il faut créer une String : f(\"Alice\".to_string()) ou f(String::from(\"Alice\")). Si cette conversion revient partout, c'est peut-être que la fonction devrait prendre un &str.",
      ],
      commonMistakes: const [
        "Déclarer un paramètre &String, puis ne pas pouvoir appeler la fonction avec un littéral.",
        "Prendre une String alors que la fonction ne fait que lire : l'appelant perd sa valeur ou doit la cloner.",
        "Oublier mut à l'un des deux endroits : la variable doit être déclarée let mut, et l'appel écrit &mut message.",
      ],
      devTip:
          "Clippy, l'outil d'analyse de Rust (cargo clippy), signale les paramètres &String avec le conseil « writing &String instead of &str involves a new object where a slice will do ». Lancez-le régulièrement : il enseigne beaucoup d'habitudes idiomatiques.",
      exerciseId: 'ex-l-5-4-2',
      correction:
          "La fonction ne fait qu'afficher le texte : elle doit l'emprunter en lecture, avec un &str. C'est le type qui accepte à la fois les String, les littéraux et les tranches.",
      summary:
          "Le type d'un paramètre texte dit ce que la fonction en fait : &str pour lire, &mut String pour modifier, String pour garder. Grâce à la conversion automatique, &str convient aussi aux String.",
    ),
  ],
);
