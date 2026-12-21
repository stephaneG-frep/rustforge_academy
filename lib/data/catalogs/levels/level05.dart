import '../../../domain/models/lesson.dart';
import 'extra/level05_extra.dart';

/// Niveau 5 — Ownership.
///
/// Le chapitre le plus important de toute la formation : c'est ce qui
/// distingue vraiment Rust des autres langages. On y va lentement, avec
/// des schémas textuels et beaucoup de répétition volontaire des concepts.
final level05 = LearningLevel(
  id: 'niveau-5',
  index: 5,
  title: 'Ownership',
  subtitle:
      'Le cœur de Rust : comprendre qui possède une valeur, et ce que cela implique.',
  chapters: [
    Chapter(
      id: 'n5-c1',
      levelId: 'niveau-5',
      title: 'Le principe de l\'ownership',
      description: 'Propriétaire d\'une valeur, stack, heap, move, clone, Copy.',
      lessons: [
        Lesson(
          id: 'l-5-1-1',
          chapterId: 'n5-c1',
          title: 'Qui possède la valeur ? (ownership)',
          objective: 'Comprendre la règle centrale de l\'ownership en Rust.',
          estimatedMinutes: 10,
          introduction:
              'En Rust, chaque valeur a un unique « propriétaire » (owner). Quand le '
              'propriétaire sort du scope, la valeur est automatiquement libérée.',
          explanation: const [
            'Trois règles gouvernent tout le système d\'ownership : (1) chaque valeur a un '
                'seul propriétaire à la fois, (2) il ne peut y avoir qu\'un seul propriétaire '
                'à un instant donné, (3) quand le propriétaire sort du scope (fin de bloc `{ }`), '
                'la valeur est automatiquement détruite (drop).',
            'Cela remplace à la fois le garbage collector (qui scanne la mémoire périodiquement) '
                'et la gestion manuelle du C (malloc/free) : ici, c\'est le compilateur qui insère '
                'automatiquement le nettoyage au bon endroit, à la compilation, sans coût à l\'exécution.',
            'La distinction stack/heap est essentielle : les types de taille fixe et connue à la '
                'compilation (entiers, booléens, tuples de types simples) vivent sur la pile (stack), '
                'rapide et automatiquement nettoyée. Les types de taille variable (String, Vec) '
                'stockent leurs données sur le tas (heap), et c\'est précisément ce heap que '
                'l\'ownership gère pour vous.',
          ],
          analogy:
              'Pensez à une valise (la donnée sur le heap) et à son étiquette nominative (la variable). '
              'Une seule personne peut être responsable de la valise à la fois. Quand cette personne '
              'quitte la pièce (fin de scope), la valise est rangée (mémoire libérée) automatiquement.',
          codeExample: const CodeExample(
            caption: 'La valeur est libérée à la fin du scope',
            code: 'fn main() {\n'
                '    {\n'
                '        let message = String::from("forge");\n'
                '        println!("{}", message);\n'
                '    } // <- message sort du scope ici : la mémoire est libérée\n'
                '\n'
                '    // println!("{}", message); // erreur : message n\'existe plus ici\n'
                '}',
            lineNotes: [
              LineNote(line: 3, explanation: 'message devient propriétaire de la String allouée sur le heap.'),
              LineNote(line: 5, explanation: 'Fin du bloc : Rust appelle automatiquement drop() sur message.'),
              LineNote(line: 7, explanation: 'Cette ligne, si décommentée, ne compilerait pas : message n\'existe plus.'),
            ],
          ),
          diagram:
              'Scope { }\n'
              '  ┌─────────────────────────┐\n'
              '  │ let message = String::…  │  → message est propriétaire\n'
              '  │ ... utilisation ...      │\n'
              '  └─────────────────────────┘\n'
              '  } ← fin du scope → drop(message) automatique',
          keyPoints: const [
            'Une valeur a un seul propriétaire à la fois.',
            'À la fin du scope, le propriétaire est « droppé » et la mémoire libérée automatiquement.',
            'Stack = taille fixe et connue à la compilation ; heap = taille variable, géré par l\'ownership.',
          ],
          warnings: const [
            'L\'ownership ne concerne pas que les erreurs mémoire : il structure toute la façon '
                'de concevoir des fonctions et des structures de données en Rust.',
          ],
          commonMistakes: const [
            'Essayer d\'utiliser une variable après la fin de son scope, en pensant qu\'elle existe encore.',
          ],
          devTip:
              'Quand vous lisez du Rust, demandez-vous systématiquement « qui est propriétaire de '
              'cette valeur, en ce moment précis ? ». C\'est LA question réflexe à développer.',
          exerciseId: 'ex-l-5-1-1',
          correction:
              'À la fin du bloc interne, `message` sort du scope : Rust libère automatiquement '
              'la mémoire. Toute utilisation après ce point est un propriétaire qui n\'existe plus.',
          summary: 'Chaque valeur a un propriétaire unique, libéré automatiquement en fin de scope.',
        ),
        Lesson(
          id: 'l-5-1-2',
          chapterId: 'n5-c1',
          title: 'Move, Clone et Copy',
          objective: 'Distinguer déplacement (move), copie profonde (clone) et copie automatique (Copy).',
          estimatedMinutes: 10,
          introduction:
              'Quand on affecte une variable à une autre, Rust ne duplique pas silencieusement '
              'la donnée : soit il la « déplace », soit il la copie, selon le type.',
          explanation: const [
            'Pour les types stockés sur le heap comme String, l\'affectation `let b = a;` '
                'DÉPLACE la propriété de a vers b. Après cette ligne, a n\'est plus valide : '
                'on dit qu\'il a été « moved ». Ce n\'est pas un bug, c\'est voulu : cela évite '
                'que deux variables pointent vers la même mémoire heap et la libèrent deux fois.',
            'Pour dupliquer réellement les données du heap (et garder les deux variables valides), '
                'il faut appeler explicitement `.clone()` — une copie profonde, coûteuse mais explicite.',
            'Pour les types simples qui vivent entièrement sur la stack (i32, f64, bool, char, '
                'tuples de tels types), Rust implémente automatiquement le trait `Copy` : '
                'l\'affectation copie la valeur, et les DEUX variables restent valides. '
                'Il n\'y a jamais de « move » pour ces types.',
          ],
          analogy:
              'Move = donner sa seule clé de voiture à quelqu\'un d\'autre : vous ne pouvez plus '
              'conduire la voiture vous-même. Clone = faire refaire une clé identique chez le '
              'serrurier : les deux exemplaires fonctionnent indépendamment. Copy = un post-it : '
              'le recopier ne coûte rien et n\'empêche personne d\'avoir le sien.',
          codeExample: const CodeExample(
            caption: 'Move vs Clone vs Copy',
            code: 'fn main() {\n'
                '    let a = String::from("cuivre");\n'
                '    let b = a; // move : a n\'est plus valide\n'
                '    // println!("{}", a); // erreur !\n'
                '    println!("{}", b);\n'
                '\n'
                '    let c = String::from("acier");\n'
                '    let d = c.clone(); // copie profonde : c reste valide\n'
                '    println!("{} et {}", c, d);\n'
                '\n'
                '    let x = 5;\n'
                '    let y = x; // Copy : x reste valide (i32 implémente Copy)\n'
                '    println!("{} et {}", x, y);\n'
                '}',
            lineNotes: [
              LineNote(line: 3, explanation: 'La propriété de la String passe de a à b : a devient invalide.'),
              LineNote(line: 8, explanation: '.clone() duplique réellement les données du heap.'),
              LineNote(line: 12, explanation: 'i32 implémente Copy : x et y sont deux valeurs indépendantes.'),
            ],
          ),
          diagram:
              'MOVE :  a → [String "cuivre"] ← b   (après: a invalide, b propriétaire)\n'
              'CLONE : c → [String "acier"]         d → [String "acier" (copie)]\n'
              'COPY :  x → 5                        y → 5  (deux valeurs stack indépendantes)',
          keyPoints: const [
            'String, Vec, et types heap : affectation = move (l\'ancienne variable devient invalide).',
            '.clone() fait une copie profonde explicite et coûteuse, mais garde les deux variables valides.',
            'Types Copy (i32, f64, bool, char...) : affectation = copie automatique, aucune des deux ne devient invalide.',
          ],
          warnings: const [
            'clone() a un coût réel (allocation + copie) : ne l\'utilisez pas par réflexe pour '
                'faire taire le compilateur sans comprendre pourquoi il se plaint.',
          ],
          commonMistakes: const [
            'Utiliser une variable de type String après un move, en oubliant qu\'elle a été déplacée.',
            'Penser qu\'un type Copy peut aussi être déplacé : non, il est toujours copié.',
          ],
          devTip:
              'Si le compilateur vous parle de « value used after move », la première question à vous '
              'poser est : ai-je vraiment besoin des deux variables, ou puis-je réorganiser le code '
              'pour n\'utiliser que la nouvelle ?',
          exerciseId: 'ex-l-5-1-2',
          correction:
              'a est de type String (heap) : `let b = a;` déplace la propriété. a devient invalide, '
              'seul b est utilisable ensuite — c\'est pourquoi la ligne commentée provoquerait une erreur.',
          summary: 'Heap = move par défaut (ou clone() explicite) ; stack/Copy = copie automatique et gratuite.',
        ),
      ],
    ),
    Chapter(
      id: 'n5-c2',
      levelId: 'niveau-5',
      title: 'Le borrowing (emprunt)',
      description: 'Références, références mutables, règles du borrow checker, dangling references.',
      lessons: [
        Lesson(
          id: 'l-5-2-1',
          chapterId: 'n5-c2',
          title: 'Emprunter sans posséder : les références',
          objective: 'Utiliser des références (&) pour accéder à une valeur sans en prendre la propriété.',
          estimatedMinutes: 11,
          introduction:
              'Plutôt que de déplacer la propriété d\'une valeur à chaque fonction, on peut '
              '« l\'emprunter » temporairement avec une référence : `&valeur`.',
          explanation: const [
            'Passer une valeur par valeur à une fonction en déplace la propriété : la fonction '
                'appelante ne peut alors plus l\'utiliser après l\'appel. C\'est souvent gênant.',
            'La solution : passer une référence, avec `&`. La fonction « emprunte » la valeur '
                'pour la durée de l\'appel, sans en devenir propriétaire. Le propriétaire d\'origine '
                'reste valide après l\'appel.',
            'Il existe deux types de références : les références immutables `&T` (on peut en avoir '
                'autant qu\'on veut simultanément, en lecture seule) et les références mutables '
                '`&mut T` (une seule à la fois, elle permet de modifier la valeur empruntée).',
            'On appelle ce mécanisme le « borrowing » (emprunt) : la fonction emprunte la donnée, '
                'l\'utilise, puis la « rend » automatiquement à la fin de son scope.',
          ],
          analogy:
              'Prêter un livre à un ami pour qu\'il le consulte (référence immutable) : plusieurs amis '
              'peuvent consulter en même temps tant que personne n\'écrit dedans. Lui prêter le livre '
              'pour qu\'il y écrive des annotations (référence mutable) : un seul ami à la fois, '
              'personne d\'autre ne doit le consulter pendant ce temps.',
          codeExample: const CodeExample(
            caption: 'Emprunter une String sans en prendre la propriété',
            code: 'fn longueur(texte: &String) -> usize {\n'
                '    texte.len()\n'
                '} // texte (la référence) sort du scope, mais pas la donnée empruntée\n'
                '\n'
                'fn main() {\n'
                '    let mot = String::from("forge");\n'
                '    let n = longueur(&mot); // on emprunte mot, on n\'en prend pas la propriété\n'
                '    println!("{} fait {} caractères", mot, n); // mot est toujours valide ici !\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: '&String : la fonction reçoit une référence, pas la valeur.'),
              LineNote(line: 7, explanation: '&mot crée une référence : mot reste la propriété de main.'),
              LineNote(line: 8, explanation: 'mot est toujours utilisable ici, contrairement à un move.'),
            ],
          ),
          diagram:
              'main : mot → [String "forge"]\n'
              '            ↑ &mot (référence empruntée, pas de transfert de propriété)\n'
              'longueur(texte: &String) — utilise, ne possède pas',
          keyPoints: const [
            '&T = référence immutable, autant que voulu simultanément.',
            '&mut T = référence mutable, une seule à la fois.',
            'Emprunter une valeur ne transfère jamais sa propriété.',
          ],
          warnings: const [
            'On ne peut pas avoir une référence mutable en même temps qu\'une (ou plusieurs) '
                'référence(s) immutable(s) sur la même donnée : le compilateur bloque ce cas.',
          ],
          commonMistakes: const [
            'Oublier le `&` à l\'appel de la fonction et déplacer la valeur par erreur.',
            'Essayer de modifier une valeur reçue par référence immutable (&T).',
          ],
          devTip: 'Par défaut, préférez toujours emprunter (&) plutôt que déplacer, sauf si la fonction a réellement besoin de devenir propriétaire.',
          exerciseId: 'ex-l-5-2-1',
          correction:
              '&mot crée un emprunt : la fonction longueur utilise temporairement la donnée sans '
              'en devenir propriétaire, donc mot reste valide et utilisable après l\'appel.',
          summary: 'Les références (&, &mut) permettent d\'utiliser une valeur sans en prendre la propriété.',
        ),
        Lesson(
          id: 'l-5-2-2',
          chapterId: 'n5-c2',
          title: 'Les règles du borrow checker',
          objective: 'Connaître et appliquer les règles qui garantissent l\'absence de data race à la compilation.',
          estimatedMinutes: 10,
          introduction:
              'Le borrow checker applique une règle simple mais stricte : soit plusieurs lectures, '
              'soit une seule écriture, jamais les deux en même temps sur la même donnée.',
          explanation: const [
            'Règle 1 : à tout instant, vous pouvez avoir SOIT un nombre illimité de références '
                'immutables (&T), SOIT une seule référence mutable (&mut T), jamais les deux à la fois.',
            'Règle 2 : une référence ne doit jamais survivre plus longtemps que la donnée qu\'elle '
                'référence (pas de « dangling reference », référence pendante vers une mémoire libérée).',
            'Ces deux règles, vérifiées entièrement à la compilation et sans coût à l\'exécution, '
                'éliminent par construction les data races (accès concurrents non synchronisés) et '
                'les accès à une mémoire déjà libérée — deux catégories de bugs très fréquentes et '
                'très difficiles à détecter en C/C++.',
            'Le compilateur Rust est volontairement conservateur : il refuse parfois du code qui '
                'serait en réalité sûr, plutôt que de prendre le moindre risque.',
          ],
          analogy:
              'C\'est la règle d\'une salle de lecture de bibliothèque : soit tout le monde lit '
              'en même temps (plusieurs &T), soit une seule personne réorganise les étagères '
              'et personne d\'autre n\'entre pendant ce temps (&mut T).',
          codeExample: const CodeExample(
            caption: 'Une référence mutable ne peut pas coexister avec une immutable',
            code: 'fn main() {\n'
                '    let mut score = String::from("10");\n'
                '\n'
                '    let lecture1 = &score;\n'
                '    let lecture2 = &score; // OK : plusieurs références immutables\n'
                '    println!("{} et {}", lecture1, lecture2);\n'
                '    // lecture1 et lecture2 ne sont plus utilisées après cette ligne\n'
                '\n'
                '    let ecriture = &mut score; // OK maintenant : les emprunts immutables sont finis\n'
                '    ecriture.push_str("0");\n'
                '    println!("{}", ecriture);\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: 'Première référence immutable.'),
              LineNote(line: 5, explanation: 'Deuxième référence immutable : autorisé, aucune écriture en jeu.'),
              LineNote(line: 9, explanation: 'La référence mutable n\'est autorisée que parce que les emprunts précédents sont terminés.'),
            ],
          ),
          diagram:
              'Temps →\n'
              '[ &score  &score ]  (plusieurs lectures OK)\n'
              '                  [ &mut score ]  (une seule écriture, après la fin des lectures)',
          keyPoints: const [
            'Plusieurs &T en même temps : autorisé.',
            'Un seul &mut T à la fois, et jamais en même temps qu\'un &T : autorisé.',
            'Aucune référence ne peut survivre à la donnée qu\'elle référence.',
          ],
          warnings: const [
            'Depuis les « Non-Lexical Lifetimes », le compilateur considère qu\'un emprunt se '
                'termine à sa dernière utilisation, pas forcément à la fin du bloc : cela rend '
                'le code ci-dessus valide alors qu\'il aurait pu sembler ambigu au premier abord.',
          ],
          commonMistakes: const [
            'Créer une référence mutable alors qu\'une référence immutable de la même donnée est '
                'encore utilisée plus loin dans le code : le compilateur le refusera.',
          ],
          devTip:
              'Quand le borrow checker vous bloque, ne cherchez pas à le contourner avec `unsafe` : '
              'cherchez plutôt à restructurer le code pour réduire la durée de vie des emprunts.',
          exerciseId: 'ex-l-5-2-2',
          correction:
              'Deux références immutables simultanées sont autorisées (lecture seule). La référence '
              'mutable n\'est créée qu\'après leur dernière utilisation, donc aucun conflit.',
          summary: 'Plusieurs lectures OU une seule écriture, jamais les deux en même temps : c\'est la règle d\'or du borrowing.',
        ),
        Lesson(
          id: 'l-5-2-3',
          chapterId: 'n5-c2',
          title: 'Les dangling references : le piège que Rust élimine',
          objective: 'Comprendre précisément ce qu\'est une dangling reference et comment Rust l\'empêche à la compilation.',
          estimatedMinutes: 9,
          introduction:
              'Une « dangling reference » (référence pendante) est une référence qui pointe vers une '
              'mémoire déjà libérée. En C/C++, ce bug classique cause plantages et failles de sécurité ; '
              'en Rust, il est tout simplement impossible de le compiler.',
          explanation: const [
            'Le scénario type : une fonction retourne une référence vers une variable locale. Cette '
                'variable est détruite à la fin de la fonction (fin de son scope), mais la référence '
                'retournée continuerait, dans un langage sans protection, à pointer vers cet emplacement '
                'mémoire désormais invalide — l\'utiliser produirait un comportement indéfini.',
            'Rust empêche ce scénario grâce au système de lifetimes (approfondi au niveau 10) : le '
                'compilateur vérifie, pour CHAQUE référence, que la donnée pointée vit au moins aussi '
                'longtemps que la référence elle-même. Si ce n\'est pas garanti, la compilation échoue '
                'avec un message explicite plutôt que de laisser le bug se produire silencieusement à l\'exécution.',
            'C\'est une différence fondamentale avec le C : là où un pointeur pendant compile '
                'parfaitement et ne plante (peut-être) qu\'à l\'exécution, dans des conditions parfois '
                'difficiles à reproduire, Rust refuse le programme AVANT même qu\'il puisse tourner.',
          ],
          analogy:
              'Retourner une référence vers une variable locale, c\'est comme donner à quelqu\'un '
              'l\'adresse d\'une chambre d\'hôtel réservée seulement pour la nuit, en lui disant d\'y '
              'aller la semaine suivante : la chambre aura été réattribuée entre-temps.',
          codeExample: const CodeExample(
            caption: 'Le compilateur refuse de créer une dangling reference',
            code: 'fn cree_dangling() -> &String {\n'
                '    let local = String::from("cuivre");\n'
                '    &local\n'
                '} // local est détruit ici : la référence retournée serait invalide',
            lineNotes: [
              LineNote(line: 2, explanation: 'local est une variable locale à la fonction.'),
              LineNote(line: 3, explanation: 'On tente de retourner une référence vers local...'),
              LineNote(line: 4, explanation: '...mais local n\'existe plus ici : Rust refuse ce code à la compilation.'),
            ],
          ),
          diagram:
              'cree_dangling() {\n'
              '   local créé   ──┐\n'
              '   &local retourné│  ← référence vers local\n'
              '}  local détruit ─┘  ← la référence pointerait dans le vide : REFUSÉ',
          keyPoints: const [
            'Une dangling reference pointe vers une mémoire déjà libérée.',
            'Rust vérifie à la compilation que toute donnée référencée vit assez longtemps.',
            'Contrairement au C, ce bug ne peut tout simplement pas être compilé en Rust.',
          ],
          warnings: const [
            'La solution n\'est jamais de forcer le compilateur (via unsafe) : il faut soit retourner '
                'une valeur possédée (String plutôt que &str), soit restructurer pour que la donnée vive '
                'assez longtemps.',
          ],
          commonMistakes: const [
            'Vouloir retourner une référence vers une variable créée à l\'intérieur de la fonction elle-même.',
          ],
          devTip:
              'Si le compilateur refuse une référence en retour de fonction, demandez-vous toujours : '
              '« cette donnée existe-t-elle encore une fois que ma fonction est terminée ? »',
          exerciseId: 'ex-l-5-2-3',
          correction:
              'local est détruit à la fin de cree_dangling : retourner &local créerait une référence '
              'vers une mémoire déjà libérée, donc Rust refuse de compiler ce code.',
          summary: 'Une dangling reference pointe vers une mémoire libérée ; Rust rend ce bug impossible à compiler.',
        ),
      ],
    ),
    Chapter(
      id: 'n5-c3',
      levelId: 'niveau-5',
      title: 'Les slices',
      description: 'String slices et slices de tableaux : des références vers une portion de données.',
      lessons: [
        Lesson(
          id: 'l-5-3-1',
          chapterId: 'n5-c3',
          title: 'Les string slices (&str)',
          objective: 'Comprendre &str comme référence vers une portion de String.',
          estimatedMinutes: 9,
          introduction:
              'Une slice est une référence vers une PORTION contiguë d\'une collection, sans '
              'en prendre la propriété — `&str` en est l\'exemple le plus courant.',
          explanation: const [
            'Une `String` possède ses données sur le heap. Un `&str` (string slice) est une '
                'référence vers tout ou partie de ces données : il ne possède rien, il pointe.',
            'La syntaxe `&texte[0..5]` extrait une slice des 5 premiers octets de `texte`. '
                'Les indices doivent tomber sur des frontières de caractères UTF-8 valides.',
            'Les littéraux de chaîne comme `"bonjour"` sont eux-mêmes de type `&str` : ils '
                'pointent directement vers des données incluses dans le binaire compilé.',
            'Grâce aux règles de borrowing, le compilateur garantit qu\'une slice ne peut jamais '
                'survivre à la donnée qu\'elle référence — plus aucune dangling reference possible.',
          ],
          analogy:
              'Une String est tout le livre ; un &str est un marque-page qui indique « du chapitre 2 '
              'à la page 40 » sans posséder le livre ni en faire une copie.',
          codeExample: const CodeExample(
            caption: 'Extraire le premier mot d\'une String avec une slice',
            code: 'fn premier_mot(texte: &String) -> &str {\n'
                '    match texte.find(\' \') {\n'
                '        Some(index) => &texte[0..index],\n'
                '        None => &texte[..],\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let phrase = String::from("forge de cuivre");\n'
                '    let mot = premier_mot(&phrase);\n'
                '    println!("Premier mot : {}", mot);\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: 'Le type de retour &str est une référence, pas une donnée possédée.'),
              LineNote(line: 3, explanation: '&texte[0..index] : slice depuis le début jusqu\'à l\'espace trouvé.'),
              LineNote(line: 10, explanation: 'mot emprunte une portion de phrase : aucune copie n\'est faite.'),
            ],
          ),
          keyPoints: const [
            '&str est une référence vers tout ou partie des octets d\'une chaîne.',
            'Les littéraux de chaîne "..." sont déjà de type &str.',
            'Une slice ne peut jamais survivre à la donnée qu\'elle référence.',
          ],
          warnings: const [
            'Découper une String au milieu d\'un caractère UTF-8 multi-octets provoque une panique '
                'à l\'exécution : les indices de slice doivent tomber sur des frontières de caractères.',
          ],
          commonMistakes: const [
            'Confondre String (possède ses données) et &str (référence empruntée).',
            'Préférer &String en paramètre de fonction plutôt que &str, qui est plus général '
                '(un &String se convertit automatiquement en &str).',
          ],
          devTip:
              'En paramètre de fonction, préférez toujours `&str` à `&String` : cela accepte les '
              'deux types en entrée et rend vos fonctions plus flexibles.',
          exerciseId: 'ex-l-5-3-1',
          correction:
              'premier_mot retourne une slice &str qui référence une portion de la String passée '
              'en paramètre, sans copier ni prendre possession des données.',
          summary: '&str est une référence légère vers une portion de texte, sans copie ni possession.',
        ),
        Lesson(
          id: 'l-5-3-2',
          chapterId: 'n5-c3',
          title: 'Les slices de tableaux',
          objective: 'Généraliser le concept de slice aux tableaux et Vec.',
          estimatedMinutes: 8,
          introduction:
              'Le même principe de slice s\'applique aux tableaux : `&[T]` référence une portion '
              'contiguë d\'un tableau ou d\'un Vec<T>, sans copie.',
          explanation: const [
            'Une slice de tableau `&[T]` fonctionne exactement comme &str, mais pour des '
                'collections d\'éléments quelconques plutôt que du texte.',
            'C\'est un type extrêmement courant en paramètre de fonction : accepter `&[i32]` '
                'plutôt que `&Vec<i32>` permet à la fonction de recevoir aussi bien un Vec qu\'un '
                'tableau fixe `[i32; N]`, sans conversion.',
            'Une slice porte en elle un pointeur vers les données et une longueur : c\'est ce '
                'qu\'on appelle un « type non dimensionné à la compilation, mais de forme connue » '
                '(fat pointer), toujours manipulé derrière une référence.',
          ],
          analogy:
              'Comme &str pour une String, &[T] est un aperçu sur une partie d\'une étagère '
              'd\'engrenages (le Vec) sans avoir à en déplacer un seul.',
          codeExample: const CodeExample(
            caption: 'Additionner les éléments d\'une slice, quelle que soit la collection d\'origine',
            code: 'fn somme(valeurs: &[i32]) -> i32 {\n'
                '    let mut total = 0;\n'
                '    for v in valeurs {\n'
                '        total += v;\n'
                '    }\n'
                '    total\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let vec = vec![1, 2, 3, 4, 5];\n'
                '    let tableau = [10, 20, 30];\n'
                '    println!("{}", somme(&vec));       // fonctionne avec un Vec\n'
                '    println!("{}", somme(&tableau));    // fonctionne aussi avec un tableau fixe\n'
                '    println!("{}", somme(&vec[1..3]));  // et avec une sous-portion\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: '&[i32] accepte n\'importe quelle collection contiguë de i32.'),
              LineNote(line: 13, explanation: '&vec[1..3] : slice des éléments d\'index 1 et 2 uniquement.'),
            ],
          ),
          keyPoints: const [
            '&[T] référence une portion contiguë de tableau ou de Vec<T>.',
            'Préférer &[T] à &Vec<T> en paramètre rend les fonctions plus génériques.',
            'Une slice = pointeur + longueur, toujours manipulée via une référence.',
          ],
          warnings: const [
            'Un index de slice hors bornes (`&vec[10..20]` sur un Vec de 5 éléments) provoque '
                'une panique à l\'exécution, pas une erreur de compilation.',
          ],
          commonMistakes: const [
            'Écrire des fonctions qui prennent &Vec<T> en paramètre au lieu de &[T] par habitude.',
          ],
          devTip: 'Réflexe à prendre : « ai-je vraiment besoin d\'un Vec, ou une slice suffit-elle ? » — la slice est presque toujours préférable en entrée de fonction.',
          exerciseId: 'ex-l-5-3-2',
          correction:
              'somme accepte &[i32], ce qui fonctionne aussi bien pour un Vec entier, un tableau '
              'fixe, ou une sous-portion obtenue par slicing (&vec[1..3]).',
          summary: '&[T] généralise le principe de slice à toute collection contiguë, pour des fonctions plus flexibles.',
        ),
      ],
    ),
    chapterN5C4,
  ],
);
