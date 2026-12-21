import '../../../../domain/models/lesson.dart';

/// Niveau 1 — chapitre complémentaire : afficher et lire les messages.
final chapterN1C3 = Chapter(
  id: 'n1-c3',
  levelId: 'niveau-1',
  title: 'Afficher et comprendre le compilateur',
  description: "Mettre en forme l'affichage avec println!, puis apprendre à lire un message d'erreur du compilateur.",
  lessons: [
    Lesson(
      id: 'l-1-3-1',
      chapterId: 'n1-c3',
      title: 'Afficher avec println! et format!',
      objective: "Mettre en forme un affichage : insérer des valeurs, choisir le nombre de décimales, aligner du texte et afficher une valeur avec {:?}.",
      estimatedMinutes: 7,
      introduction:
          "println! affiche une ligne de texte dans le terminal. Ses accolades {} indiquent où insérer des valeurs, et ce qu'on écrit entre elles décide de leur présentation.",
      explanation: const [
        "println! est une macro, d'où le point d'exclamation. Son premier argument est une chaîne de format : chaque {} y est remplacé, dans l'ordre, par les arguments qui suivent. println!(\"{} a {} ans\", nom, age) affiche par exemple « Alice a 30 ans ».",
        "On peut aussi écrire le nom d'une variable directement entre les accolades : println!(\"{nom} a {age} ans\"). Cette écriture n'accepte qu'un nom de variable, pas une expression : {notes.len()} ne compile pas, il faut écrire {} et passer notes.len() en argument.",
        "Après deux-points, on précise la présentation. {:.2} affiche un nombre décimal avec 2 chiffres après la virgule, arrondi. {:>6} aligne à droite sur 6 caractères, {:<6} à gauche, et {:06} complète avec des zéros.",
        "{} utilise l'affichage « pour l'utilisateur » (le trait Display). Certains types, comme les tableaux, n'en ont pas : on les affiche avec {:?}, l'affichage « pour le développeur » (le trait Debug). {:#?} fait de même, sur plusieurs lignes.",
        "format! fonctionne exactement comme println!, mais renvoie le texte dans une String au lieu de l'afficher. print! affiche sans retour à la ligne, et eprintln! écrit sur la sortie d'erreur, réservée aux messages d'erreur.",
      ],
      analogy:
          "La chaîne de format est un formulaire à trous : chaque {} est une case vide, remplie dans l'ordre par les valeurs fournies. Ce qu'on écrit dans les accolades, c'est la consigne de remplissage : « deux décimales », « aligné à droite sur six cases »…",
      codeExample: const CodeExample(
        caption: 'Les principales options de formatage',
        code: r'''fn main() {
    let nom = "Alice";
    let age = 30;
    let prix = 3.14159;
    println!("{} a {} ans", nom, age);
    println!("{nom} a {age} ans");
    println!("Prix : {:.2} €", prix);
    println!("[{:>6}]", age);
    println!("[{:<6}]", age);
    println!("[{:06}]", age);
    let notes = [12, 15, 9];
    println!("{:?}", notes);
    let message = format!("{nom} a {} notes", notes.len());
    println!("{message}");
}''',
        lineNotes: [
          LineNote(line: 5, explanation: 'Les {} sont remplacés dans l\'ordre : « Alice a 30 ans ».'),
          LineNote(line: 6, explanation: 'Même résultat, en écrivant le nom des variables dans les accolades.'),
          LineNote(line: 7, explanation: '{:.2} arrondit à deux décimales : « Prix : 3.14 € ».'),
          LineNote(line: 8, explanation: 'Aligné à droite sur 6 caractères : « [    30] ».'),
          LineNote(line: 10, explanation: 'Complété par des zéros : « [000030] ».'),
          LineNote(line: 12, explanation: 'Un tableau n\'a pas d\'affichage Display : {:?} affiche « [12, 15, 9] ».'),
          LineNote(line: 13, explanation: 'format! construit une String au lieu d\'afficher ; notes.len() est une expression, donc passée en argument.'),
        ],
      ),
      keyPoints: const [
        "Chaque {} est remplacé, dans l'ordre, par un argument ; {nom} insère directement la variable nom.",
        "{:.2} fixe le nombre de décimales, {:>6} et {:<6} alignent, {:06} complète avec des zéros.",
        "{:?} affiche une valeur pour le développeur : c'est la seule façon d'afficher un tableau.",
        "format! renvoie une String au lieu d'afficher le texte.",
      ],
      warnings: const [
        "Le nombre de {} doit correspondre au nombre d'arguments : sinon le programme ne compile pas. C'est un avantage, l'erreur est détectée avant l'exécution.",
        "Entre les accolades, seul un nom de variable est accepté : {x + 1} ou {v.len()} ne compilent pas.",
      ],
      commonMistakes: const [
        "Écrire println!(\"{}\", notes) avec un tableau : il faut {:?}, sinon le compilateur signale que le type n'implémente pas Display.",
        "Oublier le point d'exclamation : println(\"…\") est compris comme un appel de fonction, qui n'existe pas.",
        "Utiliser {:.2} sur un entier dans l'espoir d'obtenir « 30.00 » : la précision ne s'applique qu'aux nombres décimaux.",
      ],
      devTip:
          "Pour déboguer, dbg!(valeur) est encore plus pratique que println! : il affiche le fichier, la ligne, l'expression et sa valeur, puis rend la valeur. Pensez à le retirer avant de livrer.",
      exerciseId: 'ex-l-1-3-1',
      correction:
          "{:>4} aligne 7 à droite sur 4 caractères, d'où « [   7] » avec trois espaces. {:.1} arrondit 3.14159 à une décimale : 3.1. Enfin {x}{x} insère deux fois la valeur de x, sans espace : 77.",
      summary:
          "println! remplace chaque {} par une valeur, et les options entre accolades règlent la présentation : décimales, alignement, zéros, ou affichage de débogage avec {:?}.",
    ),
    Lesson(
      id: 'l-1-3-2',
      chapterId: 'n1-c3',
      title: "Lire un message d'erreur du compilateur",
      objective: "Savoir lire un message d'erreur de rustc : son code, l'endroit indiqué, les explications et la suggestion de correction.",
      estimatedMinutes: 7,
      introduction:
          "Le compilateur Rust refuse souvent de compiler au début, et c'est normal. Ses messages sont parmi les plus clairs qui existent : ils indiquent l'erreur, l'endroit exact, et souvent la correction.",
      explanation: const [
        "Un message commence par sa gravité et son code : error[E0384] pour une erreur, warning pour un avertissement. Suit une phrase qui résume le problème, en anglais, comme « cannot assign twice to immutable variable ».",
        "La ligne qui commence par --> donne le fichier, la ligne et la colonne : src/main.rs:3:5 désigne la ligne 3, colonne 5. Le compilateur recopie ensuite les lignes concernées et souligne le code fautif : ^^^ marque le problème principal, --- un élément lié.",
        "Les lignes help: et note: sont les plus précieuses : elles proposent souvent la correction exacte. Dans l'exemple, help indique d'ajouter mut et montre même les caractères à insérer (+++).",
        "Une erreur empêche la compilation ; un warning non. Un warning signale du code suspect, par exemple une variable jamais utilisée : le programme fonctionne, mais il faut le lire, car il révèle souvent un vrai bug.",
        "Quand il y a plusieurs erreurs, corrigez d'abord la première : les suivantes en sont souvent la conséquence. Pour plus de détails sur un code d'erreur, la commande rustc --explain E0384 affiche une explication complète avec des exemples.",
      ],
      analogy:
          "Le compilateur est un correcteur qui rend votre copie annotée : il entoure la faute (^^^), indique la page et la ligne (-->), et écrit dans la marge comment corriger (help). Il suffit de lire ses annotations dans l'ordre.",
      codeExample: const CodeExample(
        caption: 'Un programme qui ne compile pas',
        code: r'''fn main() {
    let total = 10;
    total = total + 5;
    println!("{}", total);
}''',
        lineNotes: [
          LineNote(line: 2, explanation: 'total est déclarée sans mut : elle est immuable.'),
          LineNote(line: 3, explanation: 'On tente de la modifier : c\'est l\'erreur E0384, signalée à la ligne 3, colonne 5.'),
        ],
      ),
      diagram: r'''error[E0384]: cannot assign twice to immutable variable `total`
 --> src/main.rs:3:5
  |
2 |     let total = 10;
  |         ----- first assignment to `total`
3 |     total = total + 5;
  |     ^^^^^^^^^^^^^^^^^ cannot assign twice to immutable variable
  |
help: consider making this binding mutable
  |
2 |     let mut total = 10;
  |         +++''',
      keyPoints: const [
        "Le code de l'erreur (E0384) et la phrase de résumé disent quel est le problème.",
        "--> fichier:ligne:colonne dit où il se trouve ; ^^^ souligne le code fautif.",
        "help: propose souvent la correction exacte, avec les caractères à ajouter (+++).",
        "Corrigez la première erreur en premier, puis recompilez : les suivantes disparaissent souvent.",
      ],
      warnings: const [
        "La ligne indiquée est celle où le compilateur détecte le problème, pas toujours celle où il faut corriger : ici, la correction se fait à la ligne 2, pas à la ligne 3.",
      ],
      commonMistakes: const [
        "Ne lire que la première ligne du message, et rater la suggestion help: qui donnait la solution.",
        "Ignorer les warnings : une variable « jamais utilisée » trahit souvent une faute de frappe dans son nom.",
        "Corriger toutes les erreurs d'un coup au lieu de recompiler après la première.",
      ],
      devTip:
          "Utilisez cargo check pendant que vous écrivez : il vérifie le code sans produire d'exécutable, beaucoup plus vite que cargo build. Votre éditeur, avec rust-analyzer, affiche d'ailleurs les mêmes messages directement dans le code.",
      exerciseId: 'ex-l-1-3-2',
      correction:
          "E0425 signifie que le compilateur ne trouve aucune valeur portant ce nom. La variable s'appelle compteur, mais elle est utilisée sous le nom compteure : une faute de frappe. La suggestion help: propose d'ailleurs le bon nom.",
      summary:
          "Un message d'erreur se lit dans l'ordre : le code et le résumé, l'emplacement (-->), le code souligné (^^^), puis la suggestion help:. Corrigez la première erreur et recompilez.",
    ),
  ],
);
