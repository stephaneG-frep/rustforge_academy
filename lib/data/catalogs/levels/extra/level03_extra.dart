import '../../../../domain/models/lesson.dart';

/// Niveau 3 — chapitre complémentaire : while let et algorithmes de base.
final chapterN3C4 = Chapter(
  id: 'n3-c4',
  levelId: 'niveau-3',
  title: 'Boucles avancées et algorithmes',
  description: "Boucler tant qu'un motif correspond avec while let, puis écrire les algorithmes de base : somme, maximum, recherche et comptage.",
  lessons: [
    Lesson(
      id: 'l-3-4-1',
      chapterId: 'n3-c4',
      title: "while let : boucler tant qu'un motif correspond",
      objective: "Utiliser while let pour répéter un traitement tant qu'une valeur correspond à un motif, typiquement tant qu'on obtient Some.",
      estimatedMinutes: 7,
      introduction:
          "while let combine while et if let : la boucle continue tant que la valeur correspond au motif, et s'arrête dès qu'elle n'y correspond plus.",
      explanation: const [
        "if let Some(x) = valeur exécute un bloc une seule fois si valeur est un Some. while let Some(x) = expression fait la même chose en boucle : à chaque tour, l'expression est réévaluée ; tant qu'elle donne un Some, son contenu est placé dans x et le corps s'exécute. Au premier None, la boucle s'arrête.",
        "L'exemple le plus courant est la pile. vec![…] crée une liste modifiable (vous l'étudierez au niveau 7), et sa méthode pop() retire le dernier élément et le renvoie dans un Some, ou renvoie None si la liste est vide. while let Some(sommet) = pile.pop() traite donc les éléments un par un, du dernier au premier, jusqu'à vider la pile.",
        "while let fonctionne avec n'importe quel motif, pas seulement Some. On l'utilise dès qu'une opération répétée peut « ne plus rien avoir à donner » : retirer un élément, lire la ligne suivante, faire une soustraction qui ne doit pas passer sous zéro…",
        "On pourrait écrire la même chose avec loop et match : loop { match pile.pop() { Some(x) => { … } None => break } }. while let dit la même chose en une ligne, plus lisible. break et continue y fonctionnent comme dans les autres boucles.",
      ],
      analogy:
          "while let, c'est vider un lave-vaisselle : tant que vous trouvez une assiette (Some), vous la rangez ; dès que le panier est vide (None), vous vous arrêtez. Vous n'avez pas besoin de compter les assiettes à l'avance.",
      codeExample: const CodeExample(
        caption: 'Vider une pile, et soustraire tant que c\'est possible',
        code: r'''fn main() {
    let mut pile = vec!["a", "b", "c"];
    while let Some(sommet) = pile.pop() {
        println!("on traite {sommet}");
    }
    println!("pile vide : {}", pile.is_empty());

    let mut n: u32 = 20;
    while let Some(reste) = n.checked_sub(7) {
        n = reste;
    }
    println!("20 modulo 7 = {n}");
}''',
        lineNotes: [
          LineNote(line: 2, explanation: 'Une liste modifiable : il faut mut, car pop la modifie.'),
          LineNote(line: 3, explanation: 'Tant que pop renvoie Some, l\'élément retiré est placé dans sommet.'),
          LineNote(line: 4, explanation: 'Affiche c, puis b, puis a : pop retire depuis la fin.'),
          LineNote(line: 6, explanation: 'La boucle s\'est arrêtée parce que la pile est vide : affiche true.'),
          LineNote(line: 9, explanation: 'checked_sub renvoie None si le résultat passerait sous zéro : 20, 13, 6, puis None.'),
          LineNote(line: 12, explanation: 'Affiche « 20 modulo 7 = 6 ».'),
        ],
      ),
      keyPoints: const [
        "while let répète le corps tant que l'expression correspond au motif, et s'arrête dès qu'elle n'y correspond plus.",
        "L'expression est réévaluée à chaque tour : c'est elle qui doit faire avancer la boucle, comme pile.pop().",
        "while let Some(x) = pile.pop() vide une pile, du dernier élément au premier.",
      ],
      warnings: const [
        "Si l'expression ne fait pas avancer la boucle, elle tourne à l'infini : while let Some(x) = valeur, avec une valeur qui ne change jamais, ne s'arrête pas.",
      ],
      commonMistakes: const [
        "Croire que pop retire le premier élément : il retire le dernier.",
        "Oublier mut sur la liste : pop la modifie, le compilateur refuse donc de l'appeler.",
        "Écrire while Some(x) = pile.pop(), sans let : ce n'est pas une syntaxe valide.",
      ],
      devTip:
          "Pensez à while let chaque fois que vous écrivez un loop dont le seul rôle du match est de faire break sur None : le code sera plus court et l'intention plus claire.",
      exerciseId: 'ex-l-3-4-1',
      correction:
          "pop retire 4 (somme 4), puis 3 (somme 7), puis 2 : la condition x == 2 déclenche break avant l'ajout. Il reste 1 dans la pile, d'où « 7 1 ».",
      summary:
          "while let répète une boucle tant qu'une valeur correspond à un motif, typiquement tant qu'on obtient Some ; c'est la façon idiomatique de vider une pile.",
    ),
    Lesson(
      id: 'l-3-4-2',
      chapterId: 'n3-c4',
      title: 'Algorithmes classiques avec des boucles',
      objective: "Écrire avec des boucles les quatre algorithmes de base : calculer une somme, trouver un maximum, rechercher un élément et compter.",
      estimatedMinutes: 8,
      introduction:
          "Presque tous les programmes parcourent des données pour en tirer un résultat. Quatre schémas reviennent sans cesse ; une fois maîtrisés, vous les reconnaîtrez partout.",
      explanation: const [
        "La somme : on part d'un accumulateur à 0, et chaque tour de boucle y ajoute l'élément courant. Le comptage suit le même schéma, mais n'ajoute 1 que si l'élément vérifie une condition.",
        "Le maximum : on part du premier élément, pas de 0, puis on remplace le maximum provisoire chaque fois qu'un élément est plus grand. Partir de 0 donnerait un résultat faux si toutes les valeurs sont négatives.",
        "La recherche : on parcourt les éléments jusqu'à trouver celui qui convient, puis on s'arrête avec break, inutile de continuer. Le résultat se range dans une Option : None tant que rien n'est trouvé, Some(position) sinon.",
        "for note in notes parcourt les valeurs ; for i in 0..notes.len() parcourt les positions, utile quand on a besoin de l'indice. Au niveau 7 puis au niveau 11, vous verrez que Rust propose ces algorithmes tout faits : iter().sum(), iter().max(), iter().position(). Savoir les écrire soi-même aide à comprendre ce qu'ils font.",
      ],
      analogy:
          "Chercher le plus grand dans un tas de cartes, c'est garder la meilleure en main : vous prenez la première, puis vous ne l'échangez que contre une carte plus forte. À la fin, celle que vous tenez est la plus grande.",
      codeExample: const CodeExample(
        caption: 'Somme, maximum, recherche et comptage',
        code: r'''fn main() {
    let notes = [12, 17, 8, 15, 17];

    let mut somme = 0;
    for note in notes {
        somme += note;
    }

    let mut maximum = notes[0];
    for note in notes {
        if note > maximum {
            maximum = note;
        }
    }

    let mut position = None;
    for i in 0..notes.len() {
        if notes[i] < 10 {
            position = Some(i);
            break;
        }
    }

    let mut admis = 0;
    for note in notes {
        if note >= 10 {
            admis += 1;
        }
    }

    println!("somme {somme}, max {maximum}, admis {admis}");
    println!("première note sous 10 : {position:?}");
}''',
        lineNotes: [
          LineNote(line: 4, explanation: 'L\'accumulateur de la somme part de 0.'),
          LineNote(line: 9, explanation: 'Le maximum part du premier élément, jamais de 0.'),
          LineNote(line: 16, explanation: 'None tant qu\'on n\'a rien trouvé.'),
          LineNote(line: 19, explanation: 'Trouvé : on garde la position et on arrête la recherche avec break.'),
          LineNote(line: 26, explanation: 'Le comptage n\'ajoute 1 que si la condition est vraie.'),
          LineNote(line: 30, explanation: 'Affiche « somme 69, max 17, admis 4 ».'),
          LineNote(line: 31, explanation: 'Affiche « première note sous 10 : Some(2) » : la note 8 est à la position 2.'),
        ],
      ),
      keyPoints: const [
        "Somme et comptage : un accumulateur qui part de 0.",
        "Maximum ou minimum : partir du premier élément, puis le remplacer par un meilleur.",
        "Recherche : s'arrêter avec break dès que l'élément est trouvé, et ranger le résultat dans une Option.",
      ],
      warnings: const [
        "notes[0] provoque une panique si le tableau est vide : un maximum n'a pas de sens sans élément. Au niveau 7, iter().max() renverra None dans ce cas.",
      ],
      commonMistakes: const [
        "Initialiser le maximum à 0 : avec des températures toutes négatives, le résultat serait 0, une valeur absente du tableau.",
        "Oublier break dans une recherche : on garde alors la dernière correspondance au lieu de la première.",
        "Déclarer l'accumulateur à l'intérieur de la boucle : il repart de 0 à chaque tour.",
      ],
      devTip:
          "Quand une boucle se complique, nommez ce qu'elle calcule : une variable appelée maximum ou nb_admis rend la logique évidente. C'est aussi le signe qu'elle pourra devenir une fonction à part.",
      exerciseId: 'ex-l-3-4-2',
      correction:
          "On part d'un compteur à 0, et on lui ajoute 1 pour chaque note supérieure ou égale à 10 : 12, 15 et 10 conviennent, le compteur vaut 3.",
      summary:
          "Somme, maximum, recherche et comptage se résument à une boucle et une variable bien initialisée : 0 pour les accumulateurs, le premier élément pour un maximum, None pour une recherche.",
    ),
  ],
);
