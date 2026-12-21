import '../../../domain/models/lesson.dart';
import 'extra/level07_extra.dart';

final level07 = LearningLevel(
  id: 'niveau-7',
  index: 7,
  title: 'Collections',
  subtitle: 'Manipuler Vec<T>, String et HashMap : parcours, recherche, tri et transformations.',
  chapters: [
    Chapter(
      id: 'n7-c1',
      levelId: 'niveau-7',
      title: 'Vec<T> et String',
      description: 'Les deux collections les plus utilisées au quotidien : tableau dynamique et texte.',
      lessons: [
        Lesson(
          id: 'l-7-1-1',
          chapterId: 'n7-c1',
          title: 'Vec<T> : créer, modifier et parcourir',
          objective: 'Créer un Vec<T>, y ajouter/retirer des éléments, et le parcourir.',
          estimatedMinutes: 8,
          introduction:
              'Vec<T> est la collection la plus utilisée en Rust : un tableau dynamique qui peut '
              'grandir ou rétrécir à l\'exécution.',
          explanation: const [
            'On crée un Vec vide avec `Vec::new()` (souvent en précisant le type, ex. '
                '`Vec::<i32>::new()`, ou en le laissant inférer plus tard) ou rempli directement '
                'avec la macro `vec![1, 2, 3]`.',
            'push ajoute un élément à la fin, pop retire et retourne le dernier élément (sous '
                'forme d\'Option, puisqu\'un Vec vide n\'a rien à retirer). L\'indexation `v[i]` '
                'accède à un élément, mais panique si l\'index est hors limites ; `v.get(i)` '
                'retourne un Option<&T> plus sûr.',
            'Le parcours se fait typiquement avec une boucle for : `for x in &v { ... }` emprunte '
                'chaque élément sans en prendre possession, alors que `for x in v { ... }` consomme '
                'le Vec.',
            'Un Vec<T> stocke ses éléments de façon contiguë en mémoire (comme un tableau) mais '
                'avec une taille (capacity) qui peut être réallouée automatiquement quand on ajoute '
                'des éléments au-delà de sa capacité actuelle.',
          ],
          analogy:
              'Un Vec<T> est comme un classeur à feuillets mobiles : on peut ajouter des feuilles '
              'à la fin, en retirer, et si le classeur est plein, il « achète » automatiquement un '
              'classeur plus grand et y recopie tout.',
          codeExample: const CodeExample(
            caption: 'Créer, modifier et parcourir un Vec<T>',
            code: 'fn main() {\n'
                '    let mut notes = vec![12, 15, 9];\n'
                '    notes.push(18);\n'
                '\n'
                '    let derniere = notes.pop();\n'
                '    println!("Dernière note retirée : {:?}", derniere);\n'
                '\n'
                '    for note in &notes {\n'
                '        println!("Note : {note}");\n'
                '    }\n'
                '\n'
                '    println!("Nombre de notes restantes : {}", notes.len());\n'
                '}',
            lineNotes: [
              LineNote(line: 2, explanation: 'vec![...] crée un Vec<i32> rempli directement, avec inférence du type.'),
              LineNote(line: 3, explanation: 'push ajoute un élément à la fin du Vec.'),
              LineNote(line: 5, explanation: 'pop retire et retourne le dernier élément sous forme d\'Option<i32> (None si le Vec est vide).'),
              LineNote(line: 8, explanation: 'Parcours par référence (&notes) : chaque élément est emprunté, le Vec reste utilisable après la boucle.'),
            ],
          ),
          keyPoints: const [
            'vec![...] crée un Vec rempli ; Vec::new() crée un Vec vide.',
            'push ajoute en fin, pop retire la fin et retourne Option<T>.',
            'Parcourir avec for x in &v emprunte les éléments ; for x in v consomme le Vec.',
          ],
          warnings: const [
            'v[i] panique si i dépasse les limites du Vec : préférez v.get(i) quand l\'index n\'est pas garanti valide.',
          ],
          commonMistakes: const [
            'Essayer de modifier un Vec (push, pop) sans l\'avoir déclaré mut.',
            'Parcourir un Vec avec for x in v puis essayer de le réutiliser après la boucle : le '
                'Vec a été consommé (déplacé) par la boucle.',
          ],
          devTip:
              'Utilisez v.get(i) plutôt que v[i] dès que l\'index vient d\'une entrée utilisateur '
              'ou d\'un calcul : cela évite un panic! en production, au prix d\'un Option à gérer.',
          exerciseId: 'ex-l-7-1-1',
          correction:
              'notes est déclaré avec let, donc immuable par défaut ; push modifie le Vec, ce qui '
              'exige let mut notes = vec![...] pour autoriser explicitement les modifications.',
          summary:
              'Vec<T> est un tableau dynamique : vec![...] pour le créer rempli, push/pop pour le '
              'modifier, for ... in &v pour le parcourir sans le consommer.',
        ),
        Lesson(
          id: 'l-7-1-2',
          chapterId: 'n7-c1',
          title: 'String : manipulation et concaténation',
          objective: 'Manipuler des String : construction, concaténation, parcours et extraction de sous-chaînes.',
          estimatedMinutes: 8,
          introduction:
              'String est le type de chaîne de caractères possédée et modifiable de Rust, à '
              'distinguer de &str, une référence vers du texte.',
          explanation: const [
            'String::new() crée une chaîne vide, String::from("texte") en crée une à partir d\'un '
                'littéral &str. La méthode `.to_string()` fait la même conversion depuis un &str.',
            'push_str ajoute une chaîne à la fin, push ajoute un seul caractère. L\'opérateur `+` '
                'concatène une String et un &str (ex. `s1 + &s2`), mais consomme s1 ; format!'
                '("{}{}", s1, s2) est souvent préféré car il ne consomme rien et reste lisible avec '
                'plusieurs morceaux.',
            'Une String est en réalité un Vec<u8> encodé en UTF-8, ce qui empêche l\'indexation '
                'directe par position (`s[0]` ne compile pas) : un caractère peut occuper plusieurs '
                'octets. On parcourt le texte caractère par caractère avec `.chars()`, ou octet par '
                'octet avec `.bytes()`.',
            '&str est une « vue » empruntée sur du texte (souvent un littéral ou un extrait d\'une '
                'String), tandis que String possède ses données et peut être modifiée. La plupart '
                'des fonctions qui lisent du texte acceptent &str, ce qui permet de leur passer '
                'aussi bien un littéral qu\'une String (via &s ou s.as_str()).',
          ],
          analogy:
              'String est comme un cahier vous appartenant, sur lequel vous pouvez écrire et '
              'effacer ; &str est comme une page photocopiée qu\'on vous prête pour la lire, sans '
              'droit de la modifier ni de la garder.',
          codeExample: const CodeExample(
            caption: 'Construire et manipuler une String',
            code: 'fn main() {\n'
                '    let mut message = String::from("Bonjour");\n'
                '    message.push_str(", RustForge");\n'
                '    message.push(\'!\');\n'
                '\n'
                '    let mots: Vec<&str> = message.split_whitespace().collect();\n'
                '    println!("Nombre de mots : {}", mots.len());\n'
                '\n'
                '    for c in message.chars().take(3) {\n'
                '        println!("Caractère : {c}");\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 2, explanation: 'String::from convertit un littéral &str en String possédée et modifiable.'),
              LineNote(line: 3, explanation: 'push_str ajoute une chaîne entière à la fin.'),
              LineNote(line: 4, explanation: 'push ajoute un seul caractère (type char, entre guillemets simples).'),
              LineNote(line: 6, explanation: 'split_whitespace + collect découpe le texte en mots (&str) dans un Vec.'),
            ],
          ),
          keyPoints: const [
            'String possède et peut modifier son contenu ; &str est une vue empruntée en lecture seule.',
            'push_str ajoute une chaîne, push ajoute un seul caractère (char).',
            'Une String est encodée en UTF-8 : on ne peut pas l\'indexer par position, on la parcourt avec .chars().',
          ],
          warnings: const [
            'message[0] ne compile pas : contrairement à d\'autres langages, l\'indexation directe '
                'd\'une String est interdite à cause de l\'encodage UTF-8 à taille variable.',
          ],
          commonMistakes: const [
            'Utiliser + en chaîne pour concaténer plusieurs String (s1 + s2 + s3) : seule la '
                'première peut consommer une String possédée, les suivantes doivent être des &str ; '
                'format! est plus sûr pour plusieurs morceaux.',
            'Confondre String::from("x") et "x" (littéral &str) et s\'étonner qu\'une fonction '
                'attendant String refuse un &str sans conversion explicite.',
          ],
          devTip:
              'Quand une fonction n\'a besoin que de lire du texte, prenez un paramètre &str '
              'plutôt que String : cela accepte à la fois les littéraux et les String existantes, '
              'sans forcer de copie inutile.',
          exerciseId: 'ex-l-7-1-2',
          correction:
              'La construction se fait étape par étape : String::from crée la base, push_str '
              'ajoute une chaîne, push ajoute un seul char, et println! affiche le résultat final.',
          summary:
              'String est un texte possédé et modifiable (UTF-8) ; &str en est une vue empruntée. '
              'push_str/push modifient, .chars() permet le parcours caractère par caractère.',
        ),
      ],
    ),
    Chapter(
      id: 'n7-c2',
      levelId: 'niveau-7',
      title: 'HashMap et transformations de collections',
      description: 'Associer des clés à des valeurs, et transformer des collections avec les itérateurs.',
      lessons: [
        Lesson(
          id: 'l-7-2-1',
          chapterId: 'n7-c2',
          title: 'HashMap<K, V> : insérer, lire et mettre à jour',
          objective: 'Utiliser une HashMap pour associer des clés à des valeurs, y compris avec l\'API entry.',
          estimatedMinutes: 8,
          introduction:
              'HashMap<K, V> associe des clés uniques à des valeurs, pour des recherches très '
              'rapides par clé plutôt que par position.',
          explanation: const [
            'On importe HashMap avec `use std::collections::HashMap;` (contrairement à Vec et '
                'String, disponibles sans import). `HashMap::new()` crée une map vide, `insert(cle, '
                'valeur)` ajoute ou remplace une entrée.',
            '`get(&cle)` retourne un `Option<&V>` : Some(&valeur) si la clé existe, None sinon — '
                'encore une fois, pas de valeur nulle implicite, l\'absence est explicite dans le type.',
            'L\'API `entry` permet de gérer élégamment le cas « insérer seulement si absent » : '
                '`carte.entry(cle).or_insert(valeur_par_defaut)` retourne une référence mutable '
                'vers la valeur, en l\'initialisant si besoin — très utile pour des compteurs.',
            'On parcourt une HashMap avec `for (cle, valeur) in &carte { ... }`, mais sans '
                'garantie d\'ordre : contrairement à un Vec, l\'ordre de parcours d\'une HashMap '
                'n\'est pas défini.',
          ],
          analogy:
              'Une HashMap est comme un casier à clés dans un hôtel : on ne cherche pas la chambre '
              '12 en parcourant tous les casiers un par un, on va directement au casier étiqueté '
              '« 12 » — l\'accès par clé est quasi instantané, quelle que soit la taille de l\'hôtel.',
          codeExample: const CodeExample(
            caption: 'Compter des occurrences avec HashMap et entry',
            code: 'use std::collections::HashMap;\n'
                '\n'
                'fn main() {\n'
                '    let mots = vec!["chat", "chien", "chat", "oiseau", "chat"];\n'
                '    let mut compteur: HashMap<&str, i32> = HashMap::new();\n'
                '\n'
                '    for mot in &mots {\n'
                '        let compte = compteur.entry(mot).or_insert(0);\n'
                '        *compte += 1;\n'
                '    }\n'
                '\n'
                '    for (mot, nombre) in &compteur {\n'
                '        println!("{mot} : {nombre}");\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: 'Import explicite : HashMap n\'est pas disponible sans use, contrairement à Vec.'),
              LineNote(line: 8, explanation: 'entry(mot).or_insert(0) : récupère l\'entrée existante ou l\'insère à 0 si absente, et retourne une référence mutable.'),
              LineNote(line: 9, explanation: '*compte déréférence pour modifier la valeur pointée, ici incrémenter le compteur.'),
              LineNote(line: 12, explanation: 'Parcours de la HashMap : l\'ordre des paires (mot, nombre) n\'est pas garanti.'),
            ],
          ),
          keyPoints: const [
            'HashMap<K, V> nécessite use std::collections::HashMap; contrairement à Vec et String.',
            'get(&cle) retourne Option<&V> : jamais de valeur nulle implicite en cas d\'absence.',
            'entry(cle).or_insert(defaut) est l\'idiome standard pour « insérer si absent, puis modifier ».',
          ],
          warnings: const [
            'L\'ordre de parcours d\'une HashMap n\'est pas garanti et peut varier d\'une exécution '
                'à l\'autre : ne vous y fiez jamais pour un traitement qui dépend de l\'ordre.',
          ],
          commonMistakes: const [
            'Utiliser carte[&cle] et s\'étonner d\'un panic quand la clé n\'existe pas : préférer get, ou entry pour insérer un défaut.',
            'Oublier le déréférencement (*compte) en modifiant la valeur retournée par or_insert : compte est une &mut i32, pas un i32.',
          ],
          devTip:
              'Pour un compteur d\'occurrences ou un regroupement (grouper des éléments par clé), '
              'pensez réflexe à entry(...).or_insert(...) : c\'est le motif le plus idiomatique et '
              'le plus concis en Rust.',
          exerciseId: 'ex-l-7-2-1',
          correction:
              'entry(cle).or_insert(0) retourne une référence mutable (&mut i32) vers la valeur, '
              'existante ou tout juste insérée à 0, pour permettre de la modifier sur place.',
          summary:
              'HashMap<K, V> associe des clés à des valeurs avec un accès rapide ; '
              'entry().or_insert() gère élégamment l\'insertion conditionnelle et la mise à jour.',
        ),
        Lesson(
          id: 'l-7-2-2',
          chapterId: 'n7-c2',
          title: 'Transformer des collections : map, filter, collect, sort',
          objective: 'Enchaîner des adaptateurs d\'itérateurs (map, filter, collect) et trier une collection.',
          estimatedMinutes: 9,
          introduction:
              'Les itérateurs permettent de transformer des collections de façon déclarative, en '
              'enchaînant de petites opérations plutôt qu\'en écrivant des boucles manuelles.',
          explanation: const [
            '.iter() produit un itérateur d\'éléments empruntés à partir d\'un Vec (ou autre '
                'collection). `.map(|x| ...)` applique une transformation à chaque élément et '
                'produit un nouvel itérateur, sans modifier la collection d\'origine.',
            '.filter(|x| ...) ne garde que les éléments qui satisfont une condition (un prédicat '
                'retournant bool). map et filter sont paresseux : rien ne se passe tant qu\'on ne '
                '« consomme » pas l\'itérateur.',
            '.collect() consomme l\'itérateur et construit une nouvelle collection concrète '
                '(souvent un Vec<T>, mais aussi une String, une HashMap...) — c\'est généralement à '
                'cette étape que le type de retour doit être précisé (annotation ou turbofish '
                '`::<Vec<_>>()`).',
            'sort() trie un Vec sur place par ordre croissant (le type doit implémenter Ord) ; '
                'sort_by et sort_by_key permettent un tri personnalisé, par exemple par une clé '
                'dérivée de chaque élément.',
          ],
          analogy:
              'Une chaîne d\'itérateurs est comme une chaîne de production : chaque poste (map, '
              'filter) transforme ou trie les pièces qui passent devant lui, mais rien n\'est '
              'réellement produit tant qu\'on n\'a pas actionné le tapis roulant jusqu\'au bout (collect).',
          codeExample: const CodeExample(
            caption: 'Filtrer, transformer, collecter et trier',
            code: 'fn main() {\n'
                '    let notes = vec![12, 7, 18, 9, 15, 3];\n'
                '\n'
                '    let mut admis: Vec<i32> = notes\n'
                '        .iter()\n'
                '        .filter(|&&n| n >= 10)\n'
                '        .map(|&n| n + 1)\n'
                '        .collect();\n'
                '\n'
                '    admis.sort();\n'
                '\n'
                '    println!("{:?}", admis);\n'
                '}',
            lineNotes: [
              LineNote(line: 5, explanation: '.iter() produit un itérateur d\'éléments empruntés (&i32) à partir du Vec.'),
              LineNote(line: 6, explanation: 'filter ne garde que les éléments satisfaisant la condition ; |&&n| déréférence deux fois le type produit par iter().'),
              LineNote(line: 7, explanation: 'map transforme chaque élément conservé, ici en lui ajoutant 1.'),
              LineNote(line: 8, explanation: 'collect consomme l\'itérateur et construit un nouveau Vec<i32> concret.'),
            ],
          ),
          keyPoints: const [
            'map transforme chaque élément, filter n\'en garde qu\'une partie ; les deux sont paresseux tant que collect n\'est pas appelé.',
            'collect() construit une collection concrète et nécessite souvent une annotation de type.',
            'sort() trie sur place par ordre croissant ; sort_by_key permet un tri selon une clé personnalisée.',
          ],
          warnings: const [
            'Une chaîne d\'adaptateurs (map, filter...) sans collect (ou for, sum, etc. pour la '
                'consommer) ne produit aucun effet : le compilateur émet même un avertissement '
                'd\'itérateur inutilisé.',
          ],
          commonMistakes: const [
            'Oublier l\'annotation de type attendue par collect() (ex. : Vec<i32>) alors que '
                'plusieurs collections sont possibles, ce qui provoque une erreur « type '
                'annotations needed ».',
            'Confondre sort() (tri direct, nécessite Ord) avec sort_by_key(|x| ...) (tri selon '
                'une clé dérivée) quand le tri « naturel » n\'est pas celui voulu.',
          ],
          devTip:
              'Enchaînez filter puis map (dans cet ordre) quand c\'est possible : filtrer d\'abord '
              'réduit le nombre d\'éléments à transformer ensuite, ce qui est légèrement plus '
              'efficace et souvent plus lisible.',
          exerciseId: 'ex-l-7-2-2',
          correction:
              'collect() est générique sur le type de collection produite : sans annotation ni '
              'contexte suffisant, le compilateur ne peut pas deviner s\'il doit produire un '
              'Vec<&i32>, un HashSet<&i32>, etc.',
          summary:
              'iter/map/filter/collect permettent de transformer une collection de façon '
              'déclarative ; sort/sort_by_key trient une collection sur place.',
        ),
      ],
    ),
    Chapter(
      id: 'n7-c3',
      levelId: 'niveau-7',
      title: 'Recherche, tri et parcours avancés',
      description: 'Approfondir la recherche, le tri personnalisé, le parcours multi-collections et la manipulation en place.',
      lessons: [
        Lesson(
          id: 'l-7-3-1',
          chapterId: 'n7-c3',
          title: 'Rechercher dans une collection',
          objective: 'Utiliser contains, find, position sur un Vec, et contains_key sur une HashMap pour rechercher un élément.',
          estimatedMinutes: 7,
          introduction:
              'Rust propose plusieurs méthodes dédiées à la recherche, adaptées selon qu\'on veut '
              'juste savoir si un élément existe, le récupérer, ou connaître sa position.',
          explanation: const [
            '`.contains(&valeur)` sur un Vec (ou une slice) retourne un bool : vrai si la valeur '
                'existe au moins une fois, sans indiquer où. Il nécessite que le type implémente PartialEq.',
            '`.iter().find(|x| condition)` retourne un Option<&T> : la première référence vers un '
                'élément satisfaisant la condition, ou None si aucun ne correspond. C\'est plus '
                'flexible que contains car la condition peut être arbitraire, pas seulement une égalité.',
            '`.iter().position(|x| condition)` fonctionne comme find mais retourne l\'index '
                '(Option<usize>) plutôt que l\'élément lui-même — utile quand on doit ensuite '
                'modifier ou retirer l\'élément trouvé à cet endroit précis.',
            'Sur une HashMap, `.contains_key(&cle)` teste la présence d\'une clé sans emprunter sa '
                'valeur, ce qui est plus léger que get(&cle).is_some() quand on n\'a pas besoin de '
                'la valeur elle-même.',
          ],
          analogy:
              'contains est comme demander « ce nom figure-t-il sur la liste ? » (oui/non) ; find '
              'est comme demander « donne-moi la fiche de la première personne qui correspond à ce '
              'critère » ; position est comme demander « à quelle place dans la file se trouve '
              'cette personne ? ».',
          codeExample: const CodeExample(
            caption: 'Recherche dans un Vec et dans une HashMap',
            code: 'use std::collections::HashMap;\n'
                '\n'
                'fn main() {\n'
                '    let notes = vec![12, 7, 18, 9];\n'
                '\n'
                '    println!("Contient 18 ? {}", notes.contains(&18));\n'
                '\n'
                '    let premiere_admise = notes.iter().find(|&&n| n >= 10);\n'
                '    println!("Première note admise : {:?}", premiere_admise);\n'
                '\n'
                '    let position = notes.iter().position(|&n| n == 9);\n'
                '    println!("Position de 9 : {:?}", position);\n'
                '\n'
                '    let mut capitales = HashMap::new();\n'
                '    capitales.insert("France", "Paris");\n'
                '    println!("Connaît la France ? {}", capitales.contains_key("France"));\n'
                '}',
            lineNotes: [
              LineNote(line: 6, explanation: 'contains(&18) teste juste la présence, avec une comparaison d\'égalité.'),
              LineNote(line: 8, explanation: 'find retourne Option<&i32> : la première référence satisfaisant la condition, ou None.'),
              LineNote(line: 11, explanation: 'position retourne Option<usize> : l\'index du premier élément satisfaisant la condition.'),
              LineNote(line: 16, explanation: 'contains_key teste la présence d\'une clé sans avoir besoin de récupérer sa valeur.'),
            ],
          ),
          keyPoints: const [
            'contains teste la présence d\'une valeur (égalité) ; find retourne le premier élément satisfaisant une condition arbitraire.',
            'position retourne l\'index (Option<usize>) plutôt que la valeur elle-même.',
            'contains_key teste la présence d\'une clé de HashMap sans emprunter sa valeur.',
          ],
          warnings: const [
            'contains, find et position parcourent la collection linéairement (coût proportionnel '
                'à sa taille) : pour des recherches très fréquentes par clé, une HashMap reste bien '
                'plus rapide qu\'un Vec.',
          ],
          commonMistakes: const [
            'Utiliser contains sur un Vec de types complexes en attendant une égalité approximative '
                '(ex. comparer des f64) : les comparaisons d\'égalité flottante peuvent surprendre à '
                'cause des imprécisions.',
            'Appeler .get(&cle).is_some() pour juste tester la présence d\'une clé, plus verbeux et '
                'parfois moins clair que contains_key.',
          ],
          devTip:
              'Préférez find dès que la condition de recherche est plus riche qu\'une simple '
              'égalité (ex. « le premier élément pair », « le premier élément supérieur à... ») : '
              'contains ne teste que l\'égalité stricte.',
          exerciseId: 'ex-l-7-3-1',
          correction:
              'find évalue une condition arbitraire et retourne Option<&T> pour le premier élément '
              'satisfaisant cette condition, contrairement à contains (égalité stricte), position '
              '(retourne l\'index) ou contains_key (réservé aux HashMap).',
          summary:
              'contains teste une présence, find retourne le premier élément correspondant, '
              'position son index, et contains_key teste une clé de HashMap — chacun adapté à un '
              'besoin de recherche différent.',
        ),
        Lesson(
          id: 'l-7-3-2',
          chapterId: 'n7-c3',
          title: 'Trier une collection en profondeur',
          objective: 'Trier un Vec avec sort, sort_by, sort_by_key et sort_unstable, et retirer les doublons consécutifs avec dedup.',
          estimatedMinutes: 8,
          introduction:
              'Au-delà du tri croissant simple, Rust permet de trier selon un ordre personnalisé, '
              'en ordre décroissant, ou de retirer les doublons d\'une collection déjà triée.',
          explanation: const [
            '`.sort()` trie un Vec sur place par ordre croissant naturel (le type doit implémenter '
                'Ord). `.sort_unstable()` fait la même chose mais plus rapidement en moyenne, au '
                'prix de ne pas garantir l\'ordre relatif des éléments égaux entre eux (« stabilité '
                '») — un détail rarement gênant en pratique.',
            '`.sort_by(|a, b| ...)` permet un tri totalement personnalisé via une fonction de '
                'comparaison retournant un std::cmp::Ordering (Less, Equal, Greater). C\'est la '
                'méthode la plus flexible, notamment pour trier par ordre décroissant avec '
                '`b.cmp(a)` au lieu de `a.cmp(b)`.',
            '`.sort_by_key(|x| ...)` est souvent plus lisible : on fournit juste la clé de tri à '
                'extraire de chaque élément (ex. trier des personnes par âge), et Rust se charge de '
                'la comparaison.',
            '`.dedup()` retire les éléments consécutifs identiques d\'un Vec — elle ne fonctionne '
                'correctement que sur une collection déjà triée, car elle ne compare que les '
                'voisins immédiats, pas l\'ensemble de la collection.',
          ],
          analogy:
              'sort_by_key est comme trier un tas de dossiers en ne regardant qu\'une seule '
              'information sur chacun (la date de naissance, par exemple) ; sort_by est comme '
              'donner des instructions précises et arbitraires à la personne qui trie, pour des cas '
              'où un simple critère ne suffit pas.',
          codeExample: const CodeExample(
            caption: 'Tris personnalisés et suppression des doublons',
            code: 'fn main() {\n'
                '    let mut notes = vec![12, 7, 18, 9, 7];\n'
                '\n'
                '    notes.sort();\n'
                '    notes.dedup();\n'
                '    println!("Triées et dédupliquées : {:?}", notes);\n'
                '\n'
                '    let mut decroissant = notes.clone();\n'
                '    decroissant.sort_by(|a, b| b.cmp(a));\n'
                '    println!("Ordre décroissant : {:?}", decroissant);\n'
                '\n'
                '    let mut mots = vec!["kiwi", "pomme", "abricot"];\n'
                '    mots.sort_by_key(|m| m.len());\n'
                '    println!("Triés par longueur : {:?}", mots);\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: 'sort() trie par ordre croissant naturel, condition préalable pour que dedup fonctionne correctement.'),
              LineNote(line: 5, explanation: 'dedup() retire les doublons consécutifs ; sans tri préalable, seuls les doublons déjà voisins seraient retirés.'),
              LineNote(line: 9, explanation: 'sort_by avec b.cmp(a) (au lieu de a.cmp(b)) inverse l\'ordre de comparaison, donnant un tri décroissant.'),
              LineNote(line: 13, explanation: 'sort_by_key trie selon une clé dérivée de chaque élément, ici la longueur de la chaîne.'),
            ],
          ),
          keyPoints: const [
            'sort/sort_unstable trient par ordre croissant naturel ; sort_unstable est plus rapide '
                'mais ne garantit pas la stabilité relative des éléments égaux.',
            'sort_by(|a, b| ...) permet un tri totalement personnalisé via un Ordering ; inverser a '
                'et b inverse l\'ordre du tri.',
            'dedup() ne retire que les doublons consécutifs : elle doit être précédée d\'un tri '
                'pour supprimer tous les doublons d\'une collection.',
          ],
          warnings: const [
            'Appeler dedup() sur une collection non triée ne retire que les doublons déjà côte à '
                'côte, laissant passer des doublons plus éloignés dans la collection.',
          ],
          commonMistakes: const [
            'Oublier .clone() avant de trier une copie séparément quand l\'ordre original doit être '
                'conservé par ailleurs : sort/sort_by/sort_unstable trient toujours sur place '
                '(in-place), sans jamais retourner de nouvelle collection.',
            'Utiliser sort_by(|a, b| a.cmp(b).reverse()) alors que b.cmp(a) fait exactement la même '
                'chose, plus directement.',
          ],
          devTip:
              'Pour un tri décroissant lisible, préférez `.sort_by(|a, b| b.cmp(a))` à une double '
              'négation ou un .reverse() après coup : c\'est l\'idiome le plus reconnu par les '
              'développeurs Rust.',
          exerciseId: 'ex-l-7-3-2',
          correction:
              'sort() trie [4,1,3,1,2] en [1,1,2,3,4], dedup() retire le doublon consécutif en '
              '[1,2,3,4], puis sort_by(b.cmp(a)) inverse en [4,3,2,1].',
          summary:
              'sort/sort_unstable trient par ordre naturel, sort_by/sort_by_key permettent un tri '
              'personnalisé, et dedup retire les doublons consécutifs d\'une collection déjà triée.',
        ),
        Lesson(
          id: 'l-7-3-3',
          chapterId: 'n7-c3',
          title: 'Parcours avancés : enumerate, zip, windows',
          objective: 'Enrichir le parcours d\'une collection avec enumerate (index), zip (parcours parallèle), et windows/chunks (groupes d\'éléments).',
          estimatedMinutes: 8,
          introduction:
              'Au-delà d\'une simple boucle for, les itérateurs offrent des outils puissants pour '
              'parcourir une collection avec son index, en parallèle d\'une autre, ou par groupes d\'éléments.',
          explanation: const [
            '`.iter().enumerate()` transforme un itérateur d\'éléments en itérateur de couples '
                '(index, élément) : `for (i, valeur) in v.iter().enumerate() { ... }` donne accès à '
                'la fois à la position et à la valeur, sans gérer manuellement un compteur.',
            '`.iter().zip(autre.iter())` combine deux itérateurs en un seul, produisant des paires '
                '(élément_du_premier, élément_du_second), en s\'arrêtant dès que l\'un des deux '
                'itérateurs est épuisé — utile pour parcourir deux Vec de même longueur en parallèle.',
            '`.windows(n)` (sur une slice) produit des fenêtres glissantes qui se chevauchent, de n '
                'éléments consécutifs chacune. `.chunks(n)` produit au contraire des groupes '
                'disjoints de n éléments (le dernier groupe pouvant être plus petit).',
            'Ces adaptateurs se combinent naturellement avec map, filter et collect, permettant des '
                'traitements élaborés (calculer une moyenne glissante avec windows, apparier deux '
                'listes avec zip...) sans boucles manuelles indexées, souvent source d\'erreurs (off-by-one).',
          ],
          analogy:
              'enumerate est comme numéroter chaque personne dans une file d\'attente au fur et à '
              'mesure ; zip est comme faire défiler deux files côte à côte et associer la première '
              'personne de chaque file, puis la deuxième, etc. ; windows est comme regarder par une '
              'fenêtre qui glisse le long d\'un mur, toujours en voyant un peu de ce qui a déjà été vu.',
          codeExample: const CodeExample(
            caption: 'enumerate, zip et windows',
            code: 'fn main() {\n'
                '    let notes = vec![12, 7, 18];\n'
                '\n'
                '    for (i, n) in notes.iter().enumerate() {\n'
                '        println!("Élève {} : {}", i + 1, n);\n'
                '    }\n'
                '\n'
                '    let noms = vec!["Alice", "Bob", "Chloé"];\n'
                '    for (nom, note) in noms.iter().zip(notes.iter()) {\n'
                '        println!("{} a obtenu {}", nom, note);\n'
                '    }\n'
                '\n'
                '    let temperatures = vec![15, 17, 16, 20, 22];\n'
                '    for fenetre in temperatures.windows(2) {\n'
                '        println!("Variation : {} -> {}", fenetre[0], fenetre[1]);\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: 'enumerate() produit des couples (index, élément) ; i commence à 0, d\'où le +1 pour un affichage à partir de 1.'),
              LineNote(line: 9, explanation: 'zip combine deux itérateurs en couples (nom, note), en s\'arrêtant au plus court des deux.'),
              LineNote(line: 14, explanation: 'windows(2) produit des fenêtres glissantes de 2 éléments consécutifs qui se chevauchent.'),
              LineNote(line: 15, explanation: 'fenetre est une slice de 2 éléments : fenetre[0] et fenetre[1] accèdent à ses deux valeurs.'),
            ],
          ),
          keyPoints: const [
            'enumerate() associe chaque élément à son index sans compteur manuel.',
            'zip combine deux itérateurs en paires, en s\'arrêtant dès que le plus court des deux est épuisé.',
            'windows(n) produit des fenêtres glissantes chevauchantes, chunks(n) des groupes disjoints.',
          ],
          warnings: const [
            'zip s\'arrête silencieusement dès que le plus court des deux itérateurs est épuisé : '
                'si les deux collections n\'ont pas la même longueur, les éléments en trop de la '
                'plus longue sont simplement ignorés, sans erreur.',
          ],
          commonMistakes: const [
            'Utiliser une boucle indexée manuelle (for i in 0..v.len()) là où enumerate() ferait '
                'exactement la même chose de façon plus sûre et plus lisible, sans risque d\'erreur d\'index.',
            'Confondre windows (fenêtres chevauchantes) et chunks (groupes disjoints) : windows(2) '
                'sur [1,2,3] donne [1,2] puis [2,3], alors que chunks(2) donnerait [1,2] puis [3].',
          ],
          devTip:
              'Dès que vous voyez un for i in 0..v.len() { v[i]... } dans du code Rust, '
              'demandez-vous si enumerate(), zip() ou windows() ne feraient pas exactement la même '
              'chose de façon plus sûre et plus idiomatique.',
          exerciseId: 'ex-l-7-3-3',
          correction:
              'zip ne panique jamais en cas de longueurs différentes : il s\'arrête silencieusement '
              'dès que le plus court des deux itérateurs est épuisé.',
          summary:
              'enumerate ajoute l\'index au parcours, zip combine deux itérateurs en parallèle, et '
              'windows/chunks regroupent les éléments par fenêtres glissantes ou par blocs disjoints.',
        ),
        Lesson(
          id: 'l-7-3-4',
          chapterId: 'n7-c3',
          title: 'Manipulation avancée : insérer, retirer, filtrer en place',
          objective: 'Insérer et retirer des éléments à une position précise d\'un Vec, filtrer en place avec retain, et nettoyer une String avec trim/replace/split.',
          estimatedMinutes: 8,
          introduction:
              'Au-delà de push/pop en fin de Vec, Rust permet d\'insérer ou retirer un élément '
              'n\'importe où, de filtrer une collection en place, et de nettoyer ou découper du texte.',
          explanation: const [
            '`.insert(index, valeur)` insère un élément à une position précise d\'un Vec, en '
                'décalant tous les éléments suivants ; `.remove(index)` retire et retourne '
                'l\'élément à cette position, en décalant les suivants vers la gauche. Ces deux '
                'opérations coûtent proportionnellement au nombre d\'éléments décalés.',
            '`.retain(|x| condition)` conserve uniquement les éléments satisfaisant la condition et '
                'retire les autres, directement en place — c\'est l\'équivalent « en place » d\'un '
                'filter suivi d\'un collect, sans créer de nouvelle collection.',
            'Côté String, `.trim()` retire les espaces (et autres blancs) en début et fin de chaîne '
                'sans les modifier ailleurs ; `.replace(motif, remplacement)` remplace toutes les '
                'occurrences d\'un motif ; `.split(separateur)` découpe le texte en un itérateur de '
                'sous-chaînes selon un séparateur donné.',
            'Ces méthodes sont extrêmement fréquentes pour nettoyer une entrée utilisateur avant de '
                'la traiter (trim les espaces superflus, split sur une virgule pour une liste, '
                'replace pour uniformiser un format).',
          ],
          analogy:
              'insert/remove sont comme insérer ou retirer une carte à une position précise dans un '
              'jeu déjà en main, en décalant les autres cartes ; retain est comme trier rapidement '
              'un tas de documents en ne gardant que ceux répondant à un critère, en jetant les '
              'autres directement ; trim est comme retirer les marges blanches d\'une photocopie '
              'sans toucher au contenu.',
          codeExample: const CodeExample(
            caption: 'insert, remove, retain et nettoyage de String',
            code: 'fn main() {\n'
                '    let mut notes = vec![12, 7, 18, 9];\n'
                '    notes.insert(1, 20);\n'
                '    println!("Après insertion : {:?}", notes);\n'
                '\n'
                '    let retiree = notes.remove(0);\n'
                '    println!("Retirée : {}, reste : {:?}", retiree, notes);\n'
                '\n'
                '    notes.retain(|&n| n >= 10);\n'
                '    println!("Après filtrage : {:?}", notes);\n'
                '\n'
                '    let saisie = "  Alice, Bob , Chloé  ";\n'
                '    let noms: Vec<&str> = saisie.trim().split(\',\').map(|s| s.trim()).collect();\n'
                '    println!("{:?}", noms);\n'
                '}',
            lineNotes: [
              LineNote(line: 3, explanation: 'insert(1, 20) place 20 à l\'index 1, décalant les éléments suivants vers la droite.'),
              LineNote(line: 6, explanation: 'remove(0) retire et retourne l\'élément d\'index 0, décalant les suivants vers la gauche.'),
              LineNote(line: 9, explanation: 'retain garde uniquement les éléments satisfaisant la condition, en place, sans créer de nouveau Vec explicitement.'),
              LineNote(line: 13, explanation: 'trim retire les espaces en bord de chaîne, split(\',\') découpe sur la virgule, map(|s| s.trim()) nettoie chaque morceau.'),
            ],
          ),
          keyPoints: const [
            'insert(i, v) et remove(i) ajoutent/retirent un élément à une position précise d\'un Vec, en décalant les autres.',
            'retain(|x| condition) filtre un Vec en place, sans passer par iter/filter/collect.',
            'trim, replace et split nettoient et découpent une String pour un traitement ultérieur.',
          ],
          warnings: const [
            'insert et remove décalent tous les éléments suivants : les utiliser en boucle sur un '
                'grand Vec, surtout en début de collection, peut devenir coûteux.',
          ],
          commonMistakes: const [
            'Oublier .trim() sur chaque sous-chaîne après un split(\',\') : les espaces autour du '
                'séparateur restent sinon inclus dans chaque morceau.',
            'Utiliser notes.remove(i) sans vérifier que i est un index valide : comme '
                'l\'indexation directe, remove panique si l\'index dépasse les limites.',
          ],
          devTip:
              'Pour nettoyer une entrée utilisateur découpée par un séparateur, enchaînez '
              'systématiquement .trim().split(sep).map(|s| s.trim()) : c\'est le motif le plus '
              'fiable pour ignorer les espaces superflus autour de chaque morceau.',
          exerciseId: 'ex-l-7-3-4',
          correction:
              'saisie.split(\',\').map(|s| s.trim()).collect() découpe sur la virgule puis retire '
              'les espaces superflus de chaque morceau avant de les rassembler dans un Vec<&str>.',
          summary:
              'insert/remove manipulent un Vec à une position précise, retain le filtre en place, '
              'et trim/replace/split nettoient et découpent une String.',
        ),
      ],
    ),
    chapterN7C4,
  ],
);
