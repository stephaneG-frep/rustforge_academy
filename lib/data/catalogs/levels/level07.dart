import '../../../domain/models/lesson.dart';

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
  ],
);
