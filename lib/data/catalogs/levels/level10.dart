import '../../../domain/models/lesson.dart';
import 'extra/level10_extra.dart';

/// Niveau 10 — Lifetimes.
///
/// Deuxième chapitre le plus redouté après l'ownership : on prend le temps
/// d'expliquer POURQUOI les lifetimes existent avant de montrer leur syntaxe.
final level10 = LearningLevel(
  id: 'niveau-10',
  index: 10,
  title: 'Lifetimes',
  subtitle: 'Garantir que les références restent toujours valides, sans coût à l\'exécution.',
  chapters: [
    Chapter(
      id: 'n10-c1',
      levelId: 'niveau-10',
      title: 'Pourquoi les lifetimes existent',
      description: 'Le problème des dangling references, et le principe des annotations.',
      lessons: [
        Lesson(
          id: 'l-10-1-1',
          chapterId: 'n10-c1',
          title: 'Le problème que résolvent les lifetimes',
          objective: 'Comprendre pourquoi Rust a besoin d\'annoter la durée de vie des références.',
          estimatedMinutes: 10,
          introduction:
              'Un « lifetime » (durée de vie) décrit la portion de code pendant laquelle une '
              'référence reste valide. Rust les vérifie pour empêcher les références pendantes.',
          explanation: const [
            'Une « dangling reference » est une référence qui pointe vers une donnée déjà libérée. '
                'En C/C++, c\'est une des sources de bugs et de failles de sécurité les plus fréquentes. '
                'En Rust, le compilateur refuse tout simplement de compiler un tel code.',
            'Pour vérifier cela, le compilateur a besoin de savoir, pour chaque référence, jusqu\'à '
                'quand elle doit rester valide, et si la donnée qu\'elle référence vit bien au moins '
                'aussi longtemps. C\'est ce que représente un « lifetime ».',
            'Dans l\'immense majorité des cas (variables locales simples), le compilateur déduit '
                'les lifetimes tout seul : vous ne les voyez jamais. Les annotations explicites '
                '(comme `\'a`) ne deviennent nécessaires que dans des cas ambigus, typiquement '
                'quand une fonction retourne une référence dérivée de plusieurs entrées.',
            'Il est essentiel de comprendre : les lifetimes ne changent RIEN à l\'exécution du '
                'programme. Ce sont des annotations purement analysées à la compilation, sans '
                'aucun coût en performance — contrairement à un garbage collector.',
          ],
          analogy:
              'Un lifetime, c\'est comme une date de péremption écrite sur une étiquette de prêt de '
              'bibliothèque : « ce livre doit être rendu avant le 12 mars ». Le bibliothécaire '
              '(le compilateur) refuse de vous laisser sortir avec un livre déjà retourné.',
          codeExample: const CodeExample(
            caption: 'Ce code, autorisé en C, est refusé par Rust : c\'est voulu',
            code: 'fn creer_dangling() -> &String { // ne compile pas\n'
                '    let local = String::from("temporaire");\n'
                '    &local\n'
                '} // local est détruit ici : la référence retournée pointerait dans le vide',
            lineNotes: [
              LineNote(line: 2, explanation: 'local est créé DANS la fonction : il n\'existe que le temps de son exécution.'),
              LineNote(line: 3, explanation: 'On tente de retourner une référence vers local...'),
              LineNote(line: 4, explanation: '...mais local est détruit ici : la référence serait invalide. Rust refuse de compiler.'),
            ],
          ),
          diagram:
              'creer_dangling() {\n'
              '   local créé  ──┐\n'
              '   &local retourné│  ← référence vers local\n'
              '}  local détruit ─┘  ← la référence pointerait dans le vide : REFUSÉ',
          keyPoints: const [
            'Un lifetime décrit la durée de validité d\'une référence, vérifiée à la compilation.',
            'Les lifetimes empêchent totalement les dangling references, sans coût à l\'exécution.',
            'La plupart du temps, le compilateur déduit les lifetimes automatiquement (elision).',
          ],
          warnings: const [
            'Les lifetimes ne sont PAS une fonctionnalité que vous « activez » : elles existent '
                'toujours, implicitement. Les annotations \'a ne font que les rendre visibles quand '
                'le compilateur ne peut pas les déduire seul.',
          ],
          commonMistakes: const [
            'Penser que les lifetimes ralentissent le programme : ce sont des vérifications '
                'purement statiques, supprimées après compilation.',
          ],
          devTip:
              'Si vous galérez avec les lifetimes, revenez toujours à cette question simple : '
              '« la donnée référencée vit-elle assez longtemps pour que cette référence soit valide '
              'partout où elle est utilisée ? »',
          exerciseId: 'ex-l-10-1-1',
          correction:
              'La fonction tente de retourner une référence vers une variable locale détruite à la '
              'fin de la fonction : ce serait une dangling reference, donc Rust refuse de compiler.',
          summary: 'Les lifetimes garantissent qu\'aucune référence ne peut jamais pointer vers une donnée déjà détruite.',
        ),
        Lesson(
          id: 'l-10-1-2',
          chapterId: 'n10-c1',
          title: 'Annotations de lifetime et elision',
          objective: 'Lire et écrire une annotation de lifetime simple comme \'a.',
          estimatedMinutes: 11,
          introduction:
              'Quand le compilateur ne peut pas déduire seul les lifetimes (souvent : plusieurs '
              'références en entrée d\'une fonction), on les annote explicitement avec `\'a`.',
          explanation: const [
            'La syntaxe `\'a` (une apostrophe suivie d\'un nom court, en minuscules) introduit un '
                'paramètre de lifetime générique, exactement comme `T` introduit un type générique. '
                '`\'a` ne représente pas UNE durée précise : il exprime une RELATION entre plusieurs '
                'durées de vie.',
            'Exemple : `fn plus_long<\'a>(x: &\'a str, y: &\'a str) -> &\'a str` dit : « le résultat '
                'vivra au maximum aussi longtemps que la plus courte des deux entrées x et y ». '
                'Le compilateur choisira, à chaque appel, la valeur concrète de \'a la plus restrictive.',
            'Les « règles d\'elision » (lifetime elision) permettent d\'omettre l\'annotation dans '
                'les cas les plus courants : une fonction avec une seule référence en entrée reçoit '
                'automatiquement une référence en sortie de même durée de vie ; une méthode qui '
                'prend &self applique automatiquement le lifetime de self au résultat.',
            'Retenez : plus une fonction a de références en paramètre ET retourne une référence, '
                'plus il est probable que vous deviez annoter explicitement — c\'est le compilateur '
                'lui-même qui vous le demandera avec un message clair.',
          ],
          analogy:
              '\'a est comme le nom d\'un contrat : « x et y ainsi que le résultat sont couverts par '
              'le même contrat de durée ». On ne fixe pas la durée exacte à l\'écriture du contrat, '
              'seulement la relation entre les parties.',
          codeExample: const CodeExample(
            caption: 'Une fonction dont la sortie dépend de la durée de vie des deux entrées',
            code: 'fn plus_long<\'a>(x: &\'a str, y: &\'a str) -> &\'a str {\n'
                '    if x.len() > y.len() { x } else { y }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let a = String::from("cuivre");\n'
                '    let b = String::from("fer");\n'
                '    let resultat = plus_long(&a, &b);\n'
                '    println!("Le plus long : {}", resultat);\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "<'a> déclare le paramètre de lifetime, utilisé sur x, y et le retour."),
              LineNote(line: 2, explanation: 'Le retour est soit x, soit y : le compilateur ne sait pas lequel à la compilation.'),
              LineNote(line: 8, explanation: "'a est instancié ici avec la durée de vie commune de a et b."),
            ],
          ),
          diagram:
              "fn plus_long<'a>(x: &'a str, y: &'a str) -> &'a str\n"
              '                  └──────┬──────┘         └──┬──┘\n'
              '           doivent vivre au moins       vivra au maximum\n'
              '           aussi longtemps que \'a       aussi longtemps que \'a',
          keyPoints: const [
            '\'a exprime une relation entre durées de vie, pas une durée fixe.',
            'Les règles d\'elision dispensent d\'annoter dans les cas simples (une seule référence en entrée).',
            'Le compilateur choisit, à chaque appel, la valeur concrète la plus restrictive pour \'a.',
          ],
          warnings: const [
            'Ajouter des annotations de lifetime ne CHANGE PAS la durée de vie réelle des variables : '
                'cela ne fait que décrire au compilateur des contraintes déjà existantes dans votre code.',
          ],
          commonMistakes: const [
            'Croire qu\'il faut annoter partout par précaution : dans la grande majorité du code '
                'quotidien, l\'elision suffit et aucune annotation n\'est nécessaire.',
          ],
          devTip:
              'N\'ajoutez une annotation de lifetime que lorsque le compilateur vous le demande '
              'explicitement — n\'essayez jamais de les deviner à l\'avance « au cas où ».',
          exerciseId: 'ex-l-10-1-2',
          correction:
              "<'a> relie les lifetimes de x, y et du retour : le résultat ne peut pas vivre plus "
              'longtemps que la plus courte des deux entrées, ce qui garantit sa validité.',
          summary: "L'annotation 'a décrit une relation entre les durées de vie des références d'une fonction.",
        ),
      ],
    ),
    Chapter(
      id: 'n10-c2',
      levelId: 'niveau-10',
      title: 'Lifetimes dans les structs et méthodes',
      description: 'Structs contenant des références, plusieurs lifetimes, méthodes.',
      lessons: [
        Lesson(
          id: 'l-10-2-1',
          chapterId: 'n10-c2',
          title: 'Une struct qui contient une référence',
          objective: 'Annoter une struct dont un champ est une référence.',
          estimatedMinutes: 9,
          introduction:
              'Dès qu\'une struct contient une référence plutôt qu\'une donnée possédée, elle doit '
              'déclarer un paramètre de lifetime.',
          explanation: const [
            'Une struct comme `struct Extrait { texte: &str }` ne compile pas telle quelle : Rust '
                'exige de savoir combien de temps la référence `texte` reste valide par rapport à '
                'l\'instance de la struct elle-même.',
            'La solution : `struct Extrait<\'a> { texte: &\'a str }`. Cela signifie : « aucune '
                'instance de Extrait ne peut vivre plus longtemps que la donnée référencée par texte ».',
            'Le compilateur vérifiera alors, à chaque création d\'un Extrait, que la donnée source '
                'vit bien assez longtemps pour couvrir toute la durée d\'utilisation de l\'instance.',
          ],
          analogy:
              'Un Extrait<\'a> est comme un post-it collé sur une page précise d\'un livre : le '
              'post-it (la struct) ne peut pas survivre au livre (la donnée référencée) sur lequel il est collé.',
          codeExample: const CodeExample(
            caption: 'Une struct qui référence une portion de texte',
            code: 'struct Extrait<\'a> {\n'
                '    texte: &\'a str,\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let roman = String::from("Il était une fois une forge de cuivre.");\n'
                '    let premiere_phrase = roman.split(\'.\').next().unwrap();\n'
                '    let extrait = Extrait { texte: premiere_phrase };\n'
                '    println!("{}", extrait.texte);\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "<'a> déclare le paramètre de lifetime de la struct."),
              LineNote(line: 2, explanation: "texte est une référence liée à 'a, pas une String possédée."),
              LineNote(line: 8, explanation: 'extrait ne peut pas survivre à roman, dont il dépend.'),
            ],
          ),
          keyPoints: const [
            'Une struct contenant une référence doit déclarer un paramètre de lifetime.',
            "L'instance de la struct ne peut jamais survivre à la donnée qu'elle référence.",
            'Cela évite de copier des données uniquement pour les stocker temporairement dans une struct.',
          ],
          warnings: const [
            'Si vous galérez souvent avec les lifetimes dans une struct, envisagez de stocker une '
                'donnée possédée (String) plutôt qu\'une référence (&str) — plus simple, au prix d\'une copie.',
          ],
          commonMistakes: const [
            'Oublier <\'a> sur le nom de la struct alors qu\'un champ est une référence : erreur de compilation immédiate et claire.',
          ],
          devTip:
              'Pour les structs de configuration ou de long terme, préférez des champs possédés '
              '(String, Vec) ; réservez les champs référencés aux structs à courte durée de vie.',
          exerciseId: 'ex-l-10-2-1',
          correction:
              "<'a> sur Extrait garantit que toute instance de la struct ne survit pas à la String "
              'source de la référence texte, évitant toute dangling reference.',
          summary: 'Une struct avec un champ référence doit annoter un lifetime, qui borne sa propre durée de vie.',
        ),
        Lesson(
          id: 'l-10-2-2',
          chapterId: 'n10-c2',
          title: "'static et les erreurs fréquentes",
          objective: 'Comprendre le lifetime spécial \'static et diagnostiquer les erreurs de lifetime courantes.',
          estimatedMinutes: 10,
          introduction:
              "`'static` est un lifetime spécial qui signifie « valide pendant toute la durée du "
              'programme ».',
          explanation: const [
            'Les littéraux de chaîne comme `"bonjour"` ont automatiquement le type `&\'static str` : '
                'ils sont intégrés directement dans le binaire compilé et existent donc du début '
                'à la fin de l\'exécution du programme.',
            "`'static` est parfois utilisé comme contrainte de trait bound (`T: 'static`) pour "
                'garantir qu\'un type générique ne contient aucune référence à durée de vie limitée '
                '— utile notamment pour les threads et certains callbacks.',
            'Erreur fréquente n°1 : « lifetime may not live long enough », quand une fonction '
                'retourne une référence qui pourrait, selon le chemin d\'exécution, référencer une '
                'donnée trop courte. Solution : clarifier les annotations ou retourner une donnée possédée.',
            'Erreur fréquente n°2 : « cannot move out of borrowed content », quand on essaie de '
                'déplacer une valeur à travers une référence. Solution : emprunter au lieu de '
                'déplacer, ou cloner si le déplacement est vraiment nécessaire.',
          ],
          analogy:
              "'static, c'est le marbre gravé à l'entrée d'un bâtiment historique : il est là depuis "
              'la construction et y restera jusqu\'à la démolition — toute la durée de vie du bâtiment (le programme).',
          codeExample: const CodeExample(
            caption: 'Un littéral de chaîne est automatiquement \'static',
            code: 'fn message_bienvenue() -> &\'static str {\n'
                '    "Bienvenue dans la forge !" // stocké dans le binaire, valide tout le programme\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    println!("{}", message_bienvenue());\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "Le type de retour &'static str est valide car..."),
              LineNote(line: 2, explanation: '...le littéral est intégré au binaire, donc vit aussi longtemps que le programme.'),
            ],
          ),
          keyPoints: const [
            "'static = valide pendant toute la durée d'exécution du programme.",
            'Tous les littéraux de chaîne "..." sont automatiquement &\'static str.',
            "T: 'static garantit qu'un type générique ne référence rien à durée de vie limitée.",
          ],
          warnings: const [
            "N'utilisez pas 'static comme solution de facilité pour faire taire le compilateur : "
                'cela cache souvent un vrai problème de conception plutôt que de le résoudre.',
          ],
          commonMistakes: const [
            "Ajouter 'static partout où le compilateur se plaint, sans comprendre la cause réelle.",
            'Confondre "cette référence doit vivre longtemps" avec "cette référence doit être \'static" — ce sont rarement la même chose.',
          ],
          devTip:
              "Face à une erreur de lifetime, commencez toujours par dessiner (même mentalement) qui "
              'crée quoi, et jusqu\'où chaque variable survit — 90% des cas se résolvent ainsi sans même regarder la syntaxe.',
          exerciseId: 'ex-l-10-2-2',
          correction:
              "Le littéral \"Bienvenue dans la forge !\" est intégré au binaire compilé : sa durée de "
              "vie est 'static, ce qui correspond exactement au type de retour annoncé.",
          summary: "'static signifie « valide pour toute la durée du programme » — à ne pas utiliser par réflexe.",
        ),
        Lesson(
          id: 'l-10-2-3',
          chapterId: 'n10-c2',
          title: 'Plusieurs références, plusieurs lifetimes',
          objective: "Savoir quand utiliser plusieurs paramètres de lifetime distincts (<'a, 'b>) plutôt qu'un seul.",
          estimatedMinutes: 10,
          introduction:
              "Toutes les références d'une fonction n'ont pas forcément besoin de partager le même "
              "lifetime : on peut en déclarer plusieurs, indépendants, quand leurs durées de vie réelles "
              "n'ont pas de lien entre elles.",
          explanation: const [
            "Dans la leçon sur plus_long, x et y partageaient le même paramètre 'a car le résultat "
                "pouvait être l'un OU l'autre : leur durée de vie devait donc être liée. Ce n'est pas "
                "toujours le cas : si une fonction retourne une référence dérivée d'UN SEUL des "
                "paramètres, les autres paramètres peuvent avoir un lifetime totalement indépendant.",
            "Exemple : `fn premier<'a, 'b>(x: &'a str, y: &'b str) -> &'a str` déclare deux lifetimes "
                "distincts. Le retour est explicitement lié à 'a (donc à x) ; y peut avoir n'importe quelle "
                "durée de vie, plus courte ou plus longue que x, sans que cela ne pose de problème.",
            "Utiliser un seul 'a partout par réflexe, même quand ce n'est pas nécessaire, sur-contraint "
                "inutilement la fonction : cela obligerait l'appelant à garantir que TOUTES les données "
                "vivent aussi longtemps que la plus contrainte d'entre elles, même celles qui n'apparaissent "
                "pas dans le résultat.",
            "Règle pratique : ne reliez deux paramètres avec le même lifetime que si le compilateur "
                "l'exige réellement (parce que le résultat pourrait dépendre des deux). Sinon, préférez "
                "des lifetimes séparés, plus permissifs pour l'appelant.",
          ],
          analogy:
              "C'est comme deux contrats de location indépendants pour deux appartements différents : "
              "le fait que l'un se termine avant l'autre n'a aucune importance, sauf si un même "
              "engagement (le résultat retourné) dépend spécifiquement de l'un des deux.",
          codeExample: const CodeExample(
            caption: 'Deux lifetimes indépendants : y peut vivre moins longtemps que x',
            code: "fn premier<'a, 'b>(x: &'a str, y: &'b str) -> &'a str {\n"
                '    println!("y (ignoré dans le résultat) : {}", y);\n'
                '    x\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let x = String::from("cuivre");\n'
                '    let resultat;\n'
                '    {\n'
                '        let y = String::from("temporaire");\n'
                '        resultat = premier(&x, &y); // y peut être plus court que x\n'
                '    } // y est détruit ici, mais resultat ne dépend que de x\n'
                '    println!("{}", resultat);\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "<'a, 'b> : deux lifetimes déclarés séparément."),
              LineNote(line: 1, explanation: "Le retour n'est lié qu'à 'a (donc à x), pas à 'b."),
              LineNote(line: 11, explanation: "y peut avoir une durée de vie plus courte que x sans provoquer d'erreur."),
            ],
          ),
          diagram:
              "fn premier<'a, 'b>(x: &'a str, y: &'b str) -> &'a str\n"
              "                    └───┬───┘  └───┬───┘      └─┬─┘\n"
              "              doit vivre 'a   doit vivre 'b   lié à 'a uniquement\n"
              "              (indépendant de 'b)",
          keyPoints: const [
            "Plusieurs paramètres de lifetime (<'a, 'b>) sont possibles quand leurs durées de vie sont réellement indépendantes.",
            "Ne reliez deux références au même lifetime que si le résultat peut dépendre des deux.",
            "Un lifetime unique partout, par réflexe, sur-contraint inutilement l'appelant.",
          ],
          warnings: const [
            "Le compilateur ne devine pas votre intention : si vous utilisez 'a partout par erreur, "
                "il appliquera la contrainte la plus stricte même si elle n'est pas nécessaire.",
          ],
          commonMistakes: const [
            "Donner le même nom de lifetime à deux paramètres par habitude, sans se demander si le résultat dépend vraiment des deux.",
          ],
          devTip:
              "Demandez-vous, pour chaque référence en paramètre : « apparaît-elle, directement ou "
              "indirectement, dans le type de retour ? » Si non, elle peut souvent recevoir son propre lifetime.",
          exerciseId: 'ex-l-10-2-3',
          correction:
              "Le retour est annoté &'a str : il ne dépend que de x. y, annoté &'b str, peut donc avoir "
              "une durée de vie plus courte que x sans provoquer d'erreur de compilation.",
          summary: "Des lifetimes séparés (<'a, 'b>) évitent de sur-contraindre une fonction quand les durées de vie des paramètres sont réellement indépendantes.",
        ),
      ],
    ),
    chapterN10C3,
  ],
);
