import '../../../domain/models/lesson.dart';
import 'extra/level12_extra.dart';

final level12 = LearningLevel(
  id: 'niveau-12',
  index: 12,
  title: 'Smart pointers',
  subtitle: "Aller au-delà des références classiques avec Box, Rc, Arc, RefCell et Cell.",
  chapters: [
    Chapter(
      id: 'n12-c1',
      levelId: 'niveau-12',
      title: 'Box<T> et le tas',
      description: "Allouer sur le tas avec Box<T>, et comprendre les traits Deref et Drop qui rendent les smart pointers transparents.",
      lessons: [
        Lesson(
          id: 'l-12-1-1',
          chapterId: 'n12-c1',
          title: 'Box<T> : allouer sur le tas',
          objective: "Comprendre pourquoi et comment utiliser Box<T> pour placer une valeur sur le tas.",
          estimatedMinutes: 7,
          introduction:
              "Box<T> est le plus simple des smart pointers Rust : il place une valeur sur le tas "
              "(heap) tout en gardant un propriétaire unique.",
          explanation: const [
            "Par défaut, les valeurs Rust vivent sur la pile, ce qui exige de connaître leur "
                "taille à la compilation. Box<T> permet de placer une valeur sur le tas, tout en "
                "gardant sur la pile un pointeur de taille fixe vers elle.",
            "Cas d'usage typique : les types récursifs, comme une liste chaînée maison. Sans "
                "indirection, le compilateur ne peut pas calculer une taille finie (un type qui "
                "se contient lui-même serait infiniment grand).",
            "Box<T> implémente le trait Deref : on peut l'utiliser presque comme un T "
                "directement, avec un déréférencement transparent via `*`.",
            "Quand le Box sort de portée, le trait Drop libère automatiquement la mémoire du tas "
                "qu'il possédait — pas de free() manuel, comme en C.",
          ],
          analogy:
              "Box<T>, c'est un casier de consigne : au lieu de porter l'objet sur soi (la pile), "
              "on le dépose dans un casier (le tas) et on garde juste la clé (le pointeur) dans sa "
              "poche. La clé a toujours la même taille, peu importe ce qu'il y a dans le casier.",
          codeExample: const CodeExample(
            caption: 'Box<T> pour une valeur simple, et pour un type récursif',
            code: 'enum Liste {\n'
                '    Cellule(i32, Box<Liste>),\n'
                '    Vide,\n'
                '}\n'
                '\n'
                'use Liste::{Cellule, Vide};\n'
                '\n'
                'fn somme(liste: &Liste) -> i32 {\n'
                '    match liste {\n'
                '        Cellule(valeur, suite) => valeur + somme(suite),\n'
                '        Vide => 0,\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let entier_sur_le_tas = Box::new(42);\n'
                '    println!("Valeur : {}", *entier_sur_le_tas);\n'
                '\n'
                '    let liste = Cellule(1, Box::new(Cellule(2, Box::new(Cellule(3, Box::new(Vide))))));\n'
                '    println!("Somme : {}", somme(&liste));\n'
                '}',
            lineNotes: [
              LineNote(line: 2, explanation: "Cellule(i32, Box<Liste>) : le Box introduit l'indirection nécessaire, sinon Liste aurait une taille infinie."),
              LineNote(line: 16, explanation: "Box::new(42) alloue un i32 sur le tas ; entier_sur_le_tas est un pointeur de taille fixe vers cette valeur."),
              LineNote(line: 17, explanation: "*entier_sur_le_tas déréférence le Box pour accéder à la valeur i32 qu'il contient."),
              LineNote(line: 19, explanation: "Les Box s'emboîtent pour former une chaîne : chaque Cellule possède la suite de la liste sur le tas."),
            ],
          ),
          keyPoints: const [
            'Box<T> place une valeur sur le tas et garde un pointeur de taille fixe sur la pile.',
            "Indispensable pour les types récursifs (comme une liste chaînée) : sans indirection, leur taille serait infinie aux yeux du compilateur.",
            'Box<T> implémente Deref et Drop : on l\'utilise comme T (déréférencement avec *), et la mémoire est libérée automatiquement en fin de portée.',
          ],
          warnings: const [
            'Box<T> ne permet qu\'un seul propriétaire à la fois, comme toute valeur Rust normale : pour plusieurs propriétaires, il faut Rc<T> (voir le chapitre suivant).',
          ],
          commonMistakes: const [
            'Utiliser Box<T> « par réflexe » pour toute structure un peu grosse, alors qu\'il n\'apporte un bénéfice réel que pour les types récursifs, les trait objects (Box<dyn Trait>), ou les gros objets rarement déplacés.',
            'Définir un type récursif sans indirection (`enum Liste { Cellule(i32, Liste), Vide }`) : cela ne compile pas, Rust a besoin d\'une taille connue à la compilation.',
          ],
          devTip:
              "Ne sortez Box<T> que lorsque le compilateur signale une taille infinie ou inconnue, "
              "ou que vous avez explicitement besoin d'un trait object : dans l'immense majorité "
              "des cas, les valeurs sur la pile suffisent et sont plus rapides.",
          exerciseId: 'ex-l-12-1-1',
          correction:
              "Le type Arbre est récursif sans indirection : le compilateur ne peut pas calculer "
              "sa taille. Il faut envelopper les branches dans Box<Arbre> pour obtenir une taille "
              "fixe (un i32 plus deux pointeurs), grâce à l'indirection sur le tas.",
          summary:
              "Box<T> déplace une valeur sur le tas derrière un pointeur de taille fixe, ce qui "
              "est indispensable pour les types récursifs et les trait objects.",
        ),
        Lesson(
          id: 'l-12-1-2',
          chapterId: 'n12-c1',
          title: 'Deref et Drop : le fonctionnement des smart pointers',
          objective: "Comprendre les traits Deref et Drop qui rendent les smart pointers transparents et sûrs.",
          estimatedMinutes: 8,
          introduction:
              "Deref et Drop sont les deux traits qui font qu'un smart pointer « se comporte » "
              "comme la valeur qu'il possède, tout en libérant proprement ses ressources.",
          explanation: const [
            "Deref permet à `*mon_box` de renvoyer une référence vers la valeur contenue. C'est "
                "aussi ce qui permet la « déréférence coercition » : un &Box<String> peut se "
                "convertir automatiquement en &str, via plusieurs déréférencements enchaînés.",
            "Implémenter Deref pour un smart pointer maison demande de définir `type Target` "
                "ainsi que `fn deref(&self) -> &Self::Target`.",
            "Drop permet d'exécuter du code personnalisé au moment où une valeur sort de portée "
                "(`fn drop(&mut self)`). C'est le mécanisme RAII de Rust : une libération "
                "déterministe, sans garbage collector.",
            "On ne peut jamais appeler `.drop()` explicitement sur une valeur (cela entrerait en "
                "conflit avec le drop automatique, provoquant un double nettoyage). Pour forcer "
                "une libération anticipée, on utilise la fonction libre `std::mem::drop(valeur)`.",
          ],
          analogy:
              "Deref, c'est une procuration : présenter le Box équivaut à présenter directement la "
              "valeur qu'il contient. Drop, c'est la clause de fin de bail d'un appartement : "
              "quand on part (fin de portée), l'état des lieux se déclenche automatiquement, sans "
              "qu'on ait à y penser.",
          codeExample: const CodeExample(
            caption: 'Un smart pointer maison avec Deref, et une ressource avec Drop',
            code: 'use std::ops::Deref;\n'
                '\n'
                'struct MonBox<T>(T);\n'
                '\n'
                'impl<T> Deref for MonBox<T> {\n'
                '    type Target = T;\n'
                '\n'
                '    fn deref(&self) -> &T {\n'
                '        &self.0\n'
                '    }\n'
                '}\n'
                '\n'
                'struct Ressource {\n'
                '    nom: String,\n'
                '}\n'
                '\n'
                'impl Drop for Ressource {\n'
                '    fn drop(&mut self) {\n'
                '        println!("Libération de la ressource : {}", self.nom);\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let b = MonBox(String::from("RustForge"));\n'
                '    println!("Longueur via Deref : {}", b.len());\n'
                '\n'
                '    let r1 = Ressource { nom: String::from("fichier1") };\n'
                '    let r2 = Ressource { nom: String::from("fichier2") };\n'
                '    println!("Ressources créées");\n'
                '    drop(r1);\n'
                '    println!("r1 a été libérée explicitement, r2 le sera en fin de main");\n'
                '}',
            lineNotes: [
              LineNote(line: 5, explanation: "impl Deref for MonBox<T> avec type Target = T : indique que déréférencer MonBox<T> donne un &T."),
              LineNote(line: 25, explanation: "b.len() fonctionne sans appel explicite à deref() : Rust insère automatiquement les déréférencements nécessaires (deref coercion)."),
              LineNote(line: 17, explanation: "impl Drop for Ressource : fn drop(&mut self) s'exécute automatiquement quand une Ressource sort de portée."),
              LineNote(line: 30, explanation: "drop(r1) appelle la fonction libre std::mem::drop, qui force le nettoyage de r1 avant la fin naturelle de main."),
            ],
          ),
          keyPoints: const [
            "Deref permet à *valeur (et implicitement à b.methode()) d'accéder transparemment au contenu d'un smart pointer.",
            "Drop exécute du code personnalisé de nettoyage quand une valeur sort de portée — libération déterministe, sans garbage collector.",
            'Pour forcer un drop anticipé, on appelle la fonction libre std::mem::drop(valeur), jamais valeur.drop() directement.',
          ],
          warnings: const [
            'Rust interdit d\'appeler manuellement la méthode .drop() du trait Drop : c\'est une erreur de compilation, précisément pour éviter un double nettoyage.',
          ],
          commonMistakes: const [
            'Croire que Drop se comporte comme un destructeur C++ appelable à volonté : en Rust, il n\'est déclenché que par la fin de portée, ou par un drop() explicite via la fonction libre.',
            "Implémenter Deref pour simuler de l'héritage entre types non apparentés : Deref est prévu pour les smart pointers, pas comme raccourci de conception générale.",
          ],
          devTip:
              "Utilisez Drop avec parcimonie, et seulement pour des ressources réelles (fichiers, "
              "connexions réseau, verrous) : la plupart des types n'ont besoin d'aucune logique "
              "de nettoyage personnalisée.",
          exerciseId: 'ex-l-12-1-2',
          correction:
              "Le compilateur bloque volontairement l'appel direct à .drop() ; pour un nettoyage "
              "anticipé, il faut utiliser la fonction libre std::mem::drop(valeur), qui prend "
              "possession de la valeur et déclenche son Drop immédiatement.",
          summary:
              "Deref rend un smart pointer transparent à l'usage ; Drop garantit un nettoyage "
              "déterministe en fin de portée, jamais appelable manuellement en direct.",
        ),
      ],
    ),
    Chapter(
      id: 'n12-c2',
      levelId: 'niveau-12',
      title: 'Rc, RefCell et la mutabilité interne',
      description: 'Partager la propriété d\'une valeur avec Rc/Arc, et la muter malgré tout grâce à RefCell/Cell.',
      lessons: [
        Lesson(
          id: 'l-12-2-1',
          chapterId: 'n12-c2',
          title: 'Rc<T> et Arc<T> : la propriété partagée',
          objective: 'Savoir utiliser Rc<T> (et Arc<T>) pour partager la propriété d\'une valeur entre plusieurs parties du programme.',
          estimatedMinutes: 8,
          introduction:
              "Rc<T> (« reference counted ») permet à plusieurs parties du code de posséder "
              "conjointement la même valeur sur le tas.",
          explanation: const [
            "Rust n'autorise normalement qu'un seul propriétaire par valeur. Rc<T> lève cette "
                "contrainte en comptant les références actives : la valeur n'est libérée que "
                "quand ce compteur retombe à zéro.",
            "`Rc::clone(&valeur)` incrémente le compteur (coût constant, aucune copie des "
                "données). On préfère l'écrire ainsi plutôt que `valeur.clone()`, pour signaler "
                "clairement dans le code qu'il s'agit d'un partage de propriété, pas d'une "
                "duplication de données. `Rc::strong_count(&valeur)` donne le nombre actuel de "
                "propriétaires.",
            "Rc<T> n'est pas thread-safe (son compteur n'est pas atomique) : pour partager une "
                "valeur entre threads, il faut Arc<T> (« atomic reference counted »), à "
                "l'interface identique mais légèrement plus coûteux.",
            "Rc<T> ne donne qu'un accès immuable partagé (via Deref). Pour muter la valeur "
                "partagée, on le combine généralement avec RefCell<T> (leçon suivante).",
          ],
          analogy:
              "Rc<T>, c'est un document partagé en co-écriture avec un compteur de personnes "
              "connectées affiché en haut de l'écran : tant qu'au moins une personne a le "
              "document ouvert, il reste disponible ; dès que le compteur retombe à zéro, il est "
              "archivé.",
          codeExample: const CodeExample(
            caption: 'Rc<T> et son compteur de références',
            code: 'use std::rc::Rc;\n'
                '\n'
                'struct Config {\n'
                '    nom: String,\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let config = Rc::new(Config { nom: String::from("prod") });\n'
                '    println!("Compteur initial : {}", Rc::strong_count(&config));\n'
                '\n'
                '    let config2 = Rc::clone(&config);\n'
                '    let config3 = Rc::clone(&config);\n'
                '    println!("Compteur après deux clones : {}", Rc::strong_count(&config));\n'
                '\n'
                '    println!("config2 utilise : {}", config2.nom);\n'
                '\n'
                '    drop(config3);\n'
                '    println!("Compteur après un drop : {}", Rc::strong_count(&config));\n'
                '}',
            lineNotes: [
              LineNote(line: 8, explanation: "Rc::new(Config { ... }) place Config sur le tas avec un compteur de références qui démarre à 1."),
              LineNote(line: 11, explanation: "Rc::clone(&config) incrémente le compteur : il ne copie jamais la Config elle-même, seulement le pointeur."),
              LineNote(line: 13, explanation: "Après deux clones, strong_count vaut 3 (config, config2, config3 pointent vers la même Config)."),
              LineNote(line: 17, explanation: "drop(config3) décrémente le compteur à 2 ; la Config ne serait libérée que si le compteur atteignait 0."),
            ],
          ),
          keyPoints: const [
            'Rc<T> permet plusieurs propriétaires immuables d\'une même valeur sur le tas, via un compteur de références.',
            'Rc::clone(&valeur) incrémente juste le compteur (coût constant) : il ne copie jamais les données pointées.',
            'Rc<T> n\'est pas thread-safe ; utilisez Arc<T> (interface identique) dès que la valeur doit être partagée entre threads.',
          ],
          warnings: const [
            'Rc<T> peut créer des cycles de références (A pointe vers B qui pointe vers A) qui ne seront jamais libérés : Rust propose Weak<T> pour casser ces cycles quand c\'est nécessaire.',
          ],
          commonMistakes: const [
            "Utiliser Rc<T> dans du code multi-thread en pensant qu'il est interchangeable avec Arc<T> : le compilateur refusera, car Rc n'implémente pas Send/Sync.",
            'Appeler .clone() sans réfléchir en pensant dupliquer les données : sur un Rc<T>, cela clone seulement le pointeur et incrémente le compteur.',
          ],
          devTip:
              "Écrivez systématiquement Rc::clone(&x) plutôt que x.clone() : le comportement à "
              "l'exécution est identique, mais la lecture du code rend immédiatement visible qu'il "
              "s'agit d'un partage de propriété, pas d'une copie de données.",
          exerciseId: 'ex-l-12-2-1',
          correction:
              "Le compteur commence à 1 (a seul), passe à 2 après le clone dans b, à 3 pendant que "
              "c existe dans le bloc interne, puis retombe à 2 dès que c sort de portée à la fin "
              "du bloc.",
          summary:
              "Rc<T> permet plusieurs propriétaires immuables via un compteur de références ; "
              "Arc<T> offre la même chose de façon thread-safe.",
        ),
        Lesson(
          id: 'l-12-2-2',
          chapterId: 'n12-c2',
          title: 'RefCell<T> et Cell<T> : la mutabilité interne',
          objective: 'Comprendre le pattern de mutabilité interne (interior mutability) avec RefCell<T> et Cell<T>, souvent combiné à Rc<T>.',
          estimatedMinutes: 9,
          introduction:
              "RefCell<T> permet de muter une valeur même à travers une référence immuable, en "
              "déplaçant la vérification des règles d'emprunt de la compilation vers l'exécution.",
          explanation: const [
            "Normalement, le borrow checker interdit à la compilation d'avoir à la fois une "
                "référence mutable et une référence immuable actives en même temps. RefCell<T> "
                "contourne cette limite en vérifiant les règles à l'exécution, via `.borrow()` "
                "(emprunt immuable) et `.borrow_mut()` (emprunt mutable), qui paniquent si les "
                "règles sont violées, au lieu de refuser la compilation.",
            "Le pattern classique est `Rc<RefCell<T>>` : plusieurs propriétaires (Rc) qui peuvent "
                "chacun muter la valeur partagée (RefCell). C'est très courant pour des "
                "structures de graphe ou un état partagé simple en code mono-thread.",
            "Cell<T> est une variante plus légère, réservée aux types Copy : `get()`/`set()` "
                "fonctionnent sans emprunt du tout, donc sans risque de panique, mais aussi sans "
                "accès par référence.",
            "Ce mécanisme a un coût : la vérification passe de la compilation (gratuite) à "
                "l'exécution (un compteur vérifié à chaque emprunt), et une violation des règles "
                "provoque une panique au lieu d'une erreur détectée tôt par le compilateur.",
          ],
          analogy:
              "RefCell<T>, c'est un vigile posté devant une salle de réunion : au lieu d'interdire "
              "l'accès dès la conception du bâtiment (compilation), il vérifie à chaque entrée "
              "(exécution) qui est déjà dans la salle, et bloque (panique) si les règles seraient "
              "violées, par exemple quelqu'un qui écrit pendant que d'autres lisent.",
          codeExample: const CodeExample(
            caption: 'Le duo Rc<RefCell<T>> pour un état partagé et mutable',
            code: 'use std::cell::RefCell;\n'
                'use std::rc::Rc;\n'
                '\n'
                'struct CompteurPartage {\n'
                '    valeur: RefCell<i32>,\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let compteur = Rc::new(CompteurPartage { valeur: RefCell::new(0) });\n'
                '\n'
                '    let compteur_a = Rc::clone(&compteur);\n'
                '    let compteur_b = Rc::clone(&compteur);\n'
                '\n'
                '    *compteur_a.valeur.borrow_mut() += 10;\n'
                '    *compteur_b.valeur.borrow_mut() += 5;\n'
                '\n'
                '    println!("Valeur finale : {}", compteur.valeur.borrow());\n'
                '    println!("Nombre de propriétaires : {}", Rc::strong_count(&compteur));\n'
                '}',
            lineNotes: [
              LineNote(line: 9, explanation: "Rc<CompteurPartage> partage la propriété ; le RefCell interne autorise la mutation malgré des emprunts immuables du Rc."),
              LineNote(line: 14, explanation: "borrow_mut() obtient un emprunt mutable temporaire pour incrémenter la valeur ; il est relâché aussitôt l'instruction terminée."),
              LineNote(line: 17, explanation: "borrow() obtient un emprunt immuable pour lire et afficher la valeur finale."),
            ],
          ),
          keyPoints: const [
            "RefCell<T> déplace la vérification des règles d'emprunt (une seule référence mutable OU plusieurs immuables) de la compilation vers l'exécution.",
            '.borrow() et .borrow_mut() paniquent si les règles sont violées à l\'exécution, au lieu d\'un refus de compilation.',
            'Le duo Rc<RefCell<T>> est le pattern standard pour une valeur partagée ET mutable entre plusieurs propriétaires en code mono-thread.',
          ],
          warnings: const [
            'Garder un .borrow_mut() actif (stocké dans une variable) pendant qu\'on tente un second .borrow() ou .borrow_mut() provoque une panique à l\'exécution (« already borrowed »), un bug qui échappe totalement à la compilation.',
          ],
          commonMistakes: const [
            "Croire que RefCell<T> contourne les règles d'ownership de Rust : il ne fait que déplacer leur vérification à l'exécution, les règles elles-mêmes restent identiques.",
            'Utiliser RefCell<T> partout par facilité pour éviter de réfléchir aux emprunts, alors qu\'un design avec des références classiques bien pensées est presque toujours préférable en sûreté et en performance.',
          ],
          devTip:
              "Gardez la portée d'un .borrow_mut() la plus courte possible, idéalement une seule "
              "expression comme `*x.borrow_mut() += 1` : c'est la meilleure façon d'éviter les "
              "panics « already borrowed » en production.",
          exerciseId: 'ex-l-12-2-2',
          correction:
              "emprunt_mutable (un borrow_mut) reste actif au moment où l'on tente valeur.borrow() "
              ": RefCell interdit un emprunt immuable pendant qu'un emprunt mutable est actif. Il "
              "faut limiter la portée du borrow_mut, par exemple dans un bloc, pour qu'il soit "
              "relâché avant le borrow() suivant.",
          summary:
              "RefCell<T> autorise la mutation à travers une référence immuable en vérifiant les "
              "règles d'emprunt à l'exécution ; combiné à Rc<T>, il permet un état partagé et "
              "mutable en Rust sûr.",
        ),
      ],
    ),
    Chapter(
      id: 'n12-c3',
      levelId: 'niveau-12',
      title: 'Arc<T> et Cell<T> : les compléments indispensables',
      description: "Partager en toute sécurité entre threads avec Arc<T>, et la forme la plus légère de mutabilité interne avec Cell<T>.",
      lessons: [
        Lesson(
          id: 'l-12-3-1',
          chapterId: 'n12-c3',
          title: 'Arc<T> : partager en toute sécurité entre threads',
          objective: "Savoir utiliser Arc<T> pour partager une valeur en lecture entre plusieurs threads, et comprendre pourquoi Rc<T> ne convient pas.",
          estimatedMinutes: 8,
          introduction:
              "Arc<T> (« atomically reference counted ») est l'équivalent thread-safe de Rc<T>, "
              "indispensable dès qu'une valeur doit être partagée entre plusieurs threads.",
          explanation: const [
            "Rc<T> utilise un compteur de références non atomique : deux threads qui "
                "l'incrémenteraient ou le décrémenteraient en même temps pourraient le "
                "corrompre. Le compilateur interdit d'ailleurs d'envoyer un Rc<T> à un autre "
                "thread, car Rc<T> n'implémente pas le trait marqueur Send.",
            "Arc<T> résout ce problème avec un compteur atomique (des opérations garanties "
                "indivisibles même en cas d'accès concurrent), au prix d'un léger surcoût par "
                "rapport à Rc<T>.",
            "L'API d'Arc<T> est quasiment identique à celle de Rc<T> : Arc::new, Arc::clone, "
                "Arc::strong_count. On migre de l'un à l'autre presque sans changer le reste du "
                "code.",
            "Arc<T> seul ne permet toujours qu'un accès immuable partagé. Pour muter une valeur "
                "partagée entre threads, on le combine généralement avec un Mutex<T> (vu dans un "
                "niveau ultérieur dédié à la concurrence), formant Arc<Mutex<T>>.",
          ],
          analogy:
              "Rc<T>, c'est un compteur de visiteurs tenu à la main par une seule personne à "
              "l'accueil : rapide, mais source d'erreur si plusieurs personnes essaient de le "
              "modifier en même temps. Arc<T>, c'est le même compteur, mais mécanique et "
              "verrouillé à chaque incrément : un peu plus lent, mais fiable même avec plusieurs "
              "mains dessus à la fois.",
          codeExample: const CodeExample(
            caption: 'Partager un Vec en lecture entre plusieurs threads avec Arc<T>',
            code: 'use std::sync::Arc;\n'
                'use std::thread;\n'
                '\n'
                'fn main() {\n'
                '    let donnees = Arc::new(vec![1, 2, 3, 4, 5]);\n'
                '    let mut poignees = vec![];\n'
                '\n'
                '    for id in 0..3 {\n'
                '        let donnees_partagees = Arc::clone(&donnees);\n'
                '        let poignee = thread::spawn(move || {\n'
                '            let somme: i32 = donnees_partagees.iter().sum();\n'
                '            println!("Thread {} : somme = {}", id, somme);\n'
                '        });\n'
                '        poignees.push(poignee);\n'
                '    }\n'
                '\n'
                '    for poignee in poignees {\n'
                '        poignee.join().unwrap();\n'
                '    }\n'
                '\n'
                '    println!("Compteur final : {}", Arc::strong_count(&donnees));\n'
                '}',
            lineNotes: [
              LineNote(line: 5, explanation: "Arc::new place le Vec sur le tas avec un compteur de références atomique, thread-safe."),
              LineNote(line: 9, explanation: "Arc::clone(&donnees) crée un nouveau propriétaire pour chaque thread, sans jamais copier le Vec lui-même."),
              LineNote(line: 10, explanation: "move fait passer donnees_partagees (et id) sous la propriété de la closure envoyée au nouveau thread."),
              LineNote(line: 21, explanation: "Après que tous les threads ont terminé (join) et rendu leur clone, le compteur retombe à 1 (seul donnees reste)."),
            ],
          ),
          keyPoints: const [
            "Rc<T> n'est pas thread-safe (compteur non atomique, et Rc n'implémente pas Send) ; Arc<T> est son équivalent utilisable entre threads.",
            "L'API d'Arc<T> est quasiment identique à celle de Rc<T> : Arc::new, Arc::clone, Arc::strong_count.",
            "Arc<T> seul reste en lecture partagée uniquement ; pour muter une valeur partagée entre threads, on le combine avec Mutex<T> (Arc<Mutex<T>>).",
          ],
          warnings: const [
            "Arc<T> a un coût réel (opérations atomiques) par rapport à Rc<T> : ne l'utilisez que si la valeur doit vraiment traverser une frontière de threads.",
          ],
          commonMistakes: const [
            "Utiliser Rc<T> dans du code avec thread::spawn en espérant que ça compile : le compilateur refuse, Rc<T> n'étant pas Send.",
            "Oublier move devant la closure passée à thread::spawn : sans lui, la closure tenterait d'emprunter des variables locales dont la durée de vie n'est pas garantie au-delà de la fonction courante.",
          ],
          devTip:
              "Par défaut, préférez toujours Rc<T> en mono-thread (plus rapide) ; ne passez à "
              "Arc<T> que lorsque le compilateur vous y oblige réellement, en tentant de "
              "partager une valeur avec thread::spawn.",
          exerciseId: 'ex-l-12-3-1',
          correction:
              "Rc<T> n'implémente pas Send à cause de son compteur non atomique, donc "
              "thread::spawn refuse de déplacer un Rc<T> dans sa closure. Il faut remplacer Rc "
              "par Arc (std::sync::Arc), dont le compteur atomique est thread-safe.",
          summary:
              "Arc<T> est l'équivalent thread-safe de Rc<T>, grâce à un compteur de références "
              "atomique, indispensable pour partager une valeur en lecture entre plusieurs "
              "threads.",
        ),
        Lesson(
          id: 'l-12-3-2',
          chapterId: 'n12-c3',
          title: 'Cell<T> : mutabilité interne sans emprunt',
          objective: 'Comprendre Cell<T>, la variante la plus légère de mutabilité interne, réservée aux types Copy.',
          estimatedMinutes: 7,
          introduction:
              "Cell<T> est la forme la plus simple de mutabilité interne : elle permet de "
              "remplacer une valeur Copy sans jamais créer de référence vers son contenu.",
          explanation: const [
            "Contrairement à RefCell<T>, Cell<T> ne fournit jamais de référence (&T ou &mut T) "
                "vers sa valeur interne : on la lit et on l'écrit uniquement par copie, via "
                "`get()` (retourne une copie de la valeur) et `set(nouvelle_valeur)` (remplace "
                "la valeur).",
            "Comme il n'y a jamais de référence en circulation, il n'y a rien à vérifier à "
                "l'exécution : Cell<T> ne peut jamais paniquer, contrairement à RefCell<T> (pas "
                "de risque de « already borrowed »).",
            "Cette simplicité a un prix : dans son usage le plus courant (get/set), T doit "
                "implémenter Copy. Pour un type complexe qu'on veut lire par référence, RefCell<T> "
                "reste nécessaire.",
            "Cell<T> est idéal pour de petits compteurs ou drapeaux internes à une structure par "
                "ailleurs immuable de l'extérieur, un pattern qu'on retrouve par exemple dans du "
                "code de cache simple.",
          ],
          analogy:
              "Cell<T>, c'est un compteur de tickets à affichage à cristaux liquides : on ne peut "
              "jamais mettre la main dedans (pas de référence vers l'intérieur), on peut "
              "seulement lire le nombre affiché (get) ou le remplacer entièrement par un nouveau "
              "nombre (set).",
          codeExample: const CodeExample(
            caption: 'Un compteur interne mutable via Cell<T>, malgré &self',
            code: 'use std::cell::Cell;\n'
                '\n'
                'struct Compteur {\n'
                '    valeur: Cell<i32>,\n'
                '}\n'
                '\n'
                'impl Compteur {\n'
                '    fn new() -> Self {\n'
                '        Compteur { valeur: Cell::new(0) }\n'
                '    }\n'
                '\n'
                '    fn incrementer(&self) {\n'
                '        let actuel = self.valeur.get();\n'
                '        self.valeur.set(actuel + 1);\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let compteur = Compteur::new();\n'
                '    compteur.incrementer();\n'
                '    compteur.incrementer();\n'
                '    compteur.incrementer();\n'
                '\n'
                '    println!("Valeur : {}", compteur.valeur.get());\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: "valeur est un Cell<i32> : le champ peut être modifié même à travers une référence immuable vers Compteur."),
              LineNote(line: 12, explanation: "fn incrementer(&self) prend seulement une référence immuable, et pourtant mute bel et bien le compteur interne."),
              LineNote(line: 13, explanation: "get() retourne une copie de la valeur actuelle, sans jamais créer de référence vers l'intérieur du Cell."),
              LineNote(line: 14, explanation: "set() remplace entièrement la valeur stockée par une nouvelle valeur."),
            ],
          ),
          keyPoints: const [
            "Cell<T> ne fournit jamais de référence vers son contenu : on le lit avec get() (copie) et on l'écrit avec set() (remplacement).",
            "N'ayant aucune référence en circulation, Cell<T> ne peut jamais paniquer, contrairement à RefCell<T>.",
            "Cell<T> exige que T implémente Copy dans son usage le plus simple avec get/set ; pour des types plus complexes lus par référence, RefCell<T> reste nécessaire.",
          ],
          warnings: const [
            "fn incrementer(&self) mute pourtant self.valeur : c'est la mutabilité interne en action, ce qui peut surprendre à la lecture si l'on ne connaît pas Cell<T>.",
          ],
          commonMistakes: const [
            "Essayer d'appeler .get() sur un Cell<T> où T n'implémente pas Copy : cette méthode précise n'est disponible que pour les types Copy (des alternatives comme take() ou replace() existent pour les autres types).",
            "Utiliser Cell<T> alors qu'on a réellement besoin d'emprunter une référence vers l'intérieur (par exemple pour appeler une méthode sur le contenu sans le copier) : RefCell<T> est alors le bon outil.",
          ],
          devTip:
              "Pour un simple compteur, drapeau booléen ou petit champ numérique interne à une "
              "structure, préférez Cell<T> à RefCell<T> : plus simple, plus rapide, et sans aucun "
              "risque de panique à l'exécution.",
          exerciseId: 'ex-l-12-3-2',
          correction:
              "Cell<T> ne distribue jamais de référence vers son contenu (seulement des copies "
              "via get() et des remplacements via set()) : il n'y a donc rien à vérifier à "
              "l'exécution, et aucune panique « already borrowed » n'est possible, contrairement "
              "à RefCell<T>.",
          summary:
              "Cell<T> offre de la mutabilité interne sans jamais distribuer de référence, via "
              "get()/set(), pour des types Copy simples et sans risque de panique.",
        ),
      ],
    ),
    chapterN12C4,
  ],
);
