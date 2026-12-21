import '../../../domain/models/lesson.dart';
import 'extra/level11_extra.dart';

final level11 = LearningLevel(
  id: 'niveau-11',
  index: 11,
  title: 'Closures et itérateurs',
  subtitle: "Capturer l'environnement avec des closures, et transformer des collections avec des chaînes d'itérateurs.",
  chapters: [
    Chapter(
      id: 'n11-c1',
      levelId: 'niveau-11',
      title: 'Les closures',
      description: "Écrire des closures, comprendre la capture d'environnement et les traits Fn / FnMut / FnOnce.",
      lessons: [
        Lesson(
          id: 'l-11-1-1',
          chapterId: 'n11-c1',
          title: 'Écrire et capturer avec une closure',
          objective: "Savoir écrire une closure et comprendre comment elle capture son environnement.",
          estimatedMinutes: 7,
          introduction:
              "Une closure est une fonction anonyme qui peut capturer des variables de son "
              "environnement, contrairement à une fonction classique.",
          explanation: const [
            "La syntaxe d'une closure ressemble à `|x| x * 2` (paramètres entre barres verticales, "
                "puis expression ou bloc). Contrairement à une fonction libre (`fn`), Rust infère "
                "généralement les types des paramètres et du retour à partir du premier usage.",
            "Une closure capture automatiquement les variables extérieures dont elle a besoin : "
                "par référence immuable si elle ne fait que les lire, par référence mutable si "
                "elle les modifie, ou par valeur si elle en prend possession.",
            "Le mot-clé `move` force la capture par valeur (transfert d'ownership), même quand "
                "une capture par référence suffirait. C'est indispensable dès que la closure doit "
                "survivre à la portée de la variable capturée, par exemple pour être envoyée à un "
                "autre thread.",
            "Une closure peut être stockée dans une variable, passée en argument à une fonction, "
                "ou retournée par une fonction — elle se comporte comme une valeur presque comme "
                "une autre.",
          ],
          analogy:
              "Une closure est comme un post-it collé sur une variable : elle « se souvient » du "
              "contexte dans lequel elle a été écrite, même utilisée ailleurs, alors qu'une "
              "fonction classique n'a accès qu'à ce qu'on lui donne explicitement en paramètre.",
          codeExample: const CodeExample(
            caption: 'Trois façons de capturer : par référence, par référence mutable, par valeur',
            code: 'fn main() {\n'
                '    let facteur = 3;\n'
                '    let multiplier = |x: i32| x * facteur;\n'
                '    println!("5 * facteur = {}", multiplier(5));\n'
                '\n'
                '    let mut compteur = 0;\n'
                '    let mut incrementer = || {\n'
                '        compteur += 1;\n'
                '        println!("compteur = {}", compteur);\n'
                '    };\n'
                '    incrementer();\n'
                '    incrementer();\n'
                '\n'
                '    let nom = String::from("RustForge");\n'
                '    let saluer = move || println!("Bonjour, {} !", nom);\n'
                '    saluer();\n'
                '}',
            lineNotes: [
              LineNote(line: 3, explanation: "multiplier capture facteur par référence immuable : elle se contente de le lire."),
              LineNote(line: 7, explanation: "incrementer capture compteur par référence mutable ; comme elle mute son environnement, la closure elle-même doit être déclarée mut."),
              LineNote(line: 15, explanation: "move force la capture de nom par valeur : saluer devient propriétaire de la String, utile si la closure doit vivre plus longtemps que la portée actuelle."),
            ],
          ),
          keyPoints: const [
            "Une closure capture automatiquement les variables dont elle a besoin (par référence, par référence mutable, ou par valeur selon l'usage).",
            "Le mot-clé move force la capture par valeur (transfert d'ownership), indispensable pour passer une closure à un autre thread.",
            "Rust infère les types des paramètres et du retour d'une closure à partir de son premier usage.",
          ],
          warnings: const [
            "Une closure qui mute une variable capturée (`compteur += 1`) doit elle-même être déclarée `mut`.",
          ],
          commonMistakes: const [
            "Oublier `move` quand la closure doit survivre à la portée de la variable capturée, par exemple envoyée dans un thread avec std::thread::spawn.",
            "Croire qu'une closure a toujours un type figé comme une fonction : chaque closure a en réalité un type anonyme unique généré par le compilateur.",
          ],
          devTip:
              "Si le compilateur réclame `move` avec un message sur la durée de vie d'une "
              "variable capturée, faites-lui confiance immédiatement plutôt que de chercher des "
              "contournements : c'est presque toujours la bonne solution.",
          exerciseId: 'ex-l-11-1-1',
          correction:
              "Une fonction fn n'a accès qu'à ses paramètres explicites : elle ne peut pas lire "
              "une variable locale de la fonction qui l'entoure. Seule une closure capture "
              "automatiquement son environnement.",
          summary:
              "Une closure capture son environnement (par référence, référence mutable, ou par "
              "valeur avec move) ; une fonction fn, elle, n'a jamais accès qu'à ses paramètres.",
        ),
        Lesson(
          id: 'l-11-1-2',
          chapterId: 'n11-c1',
          title: 'Fn, FnMut, FnOnce : les traits des closures',
          objective: "Comprendre les trois traits de closures et savoir lequel utiliser en paramètre de fonction.",
          estimatedMinutes: 8,
          introduction:
              "Chaque closure implémente automatiquement un ou plusieurs des traits Fn, FnMut et "
              "FnOnce, selon la façon dont elle utilise son environnement.",
          explanation: const [
            "FnOnce : appelable au moins une fois, et peut consommer (déplacer) les valeurs "
                "capturées. Toute closure implémente au minimum FnOnce.",
            "FnMut : appelable plusieurs fois, et peut muter son environnement capturé sans le "
                "consommer.",
            "Fn : appelable plusieurs fois, sans jamais muter ni consommer l'environnement "
                "capturé (lecture seule, ou aucune capture du tout).",
            "Ces traits forment une hiérarchie : toute closure Fn est aussi FnMut, et toute "
                "closure FnMut est aussi FnOnce. Le trait à choisir pour un paramètre de fonction "
                "dépend de ce que VOTRE fonction doit faire avec la closure, pas de la closure "
                "elle-même : appelez-la plusieurs fois sans la modifier → Fn ; plusieurs fois en "
                "la modifiant → FnMut ; une seule fois en la consommant → FnOnce.",
          ],
          analogy:
              "FnOnce, c'est un ticket à usage unique : on ne peut l'utiliser qu'une fois, il est "
              "ensuite « consommé ». FnMut, c'est un abonnement rechargeable, modifiable à chaque "
              "utilisation. Fn, c'est une carte de bibliothèque : on la présente autant de fois "
              "que l'on veut, elle ne change jamais.",
          codeExample: const CodeExample(
            caption: 'Trois fonctions génériques, chacune avec le trait de closure adapté',
            code: 'fn appliquer_fn<F: Fn(i32) -> i32>(f: F, valeur: i32) -> i32 {\n'
                '    f(valeur)\n'
                '}\n'
                '\n'
                'fn appliquer_fn_mut<F: FnMut()>(mut f: F, fois: u32) {\n'
                '    for _ in 0..fois {\n'
                '        f();\n'
                '    }\n'
                '}\n'
                '\n'
                'fn appliquer_fn_once<F: FnOnce() -> String>(f: F) -> String {\n'
                '    f()\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let double = |x: i32| x * 2;\n'
                '    println!("{}", appliquer_fn(double, 21));\n'
                '\n'
                '    let mut total = 0;\n'
                '    let mut ajouter = |v: i32| total += v;\n'
                '    appliquer_fn_mut(|| ajouter(5), 3);\n'
                '    println!("total = {}", total);\n'
                '\n'
                '    let message = String::from("données consommées");\n'
                '    let consommer = move || message;\n'
                '    println!("{}", appliquer_fn_once(consommer));\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "Fn(i32) -> i32 : la closure ne fait que lire ses captures, elle peut être appelée autant de fois que voulu."),
              LineNote(line: 5, explanation: "FnMut() exige `mut f: F` : la fonction doit pouvoir appeler f plusieurs fois en la laissant muter son environnement."),
              LineNote(line: 11, explanation: "FnOnce() -> String : consommer() déplace message hors de son environnement, donc n'est appelable qu'une seule fois."),
              LineNote(line: 21, explanation: "ajouter est elle-même FnMut (elle mute total) ; la closure || ajouter(5) l'emprunte mutablement à chaque appel."),
            ],
          ),
          keyPoints: const [
            "Toute closure implémente au moins FnOnce ; certaines implémentent aussi FnMut, et les plus restreintes implémentent aussi Fn (Fn : FnMut : FnOnce).",
            "Fn = lecture seule, appelable plusieurs fois ; FnMut = peut muter l'environnement, appelable plusieurs fois ; FnOnce = peut consommer l'environnement, appelable une seule fois.",
            "Le trait bound à choisir sur un paramètre de fonction dépend de la façon dont VOTRE fonction utilise la closure, pas de la closure elle-même.",
          ],
          warnings: const [
            "Une closure qui consomme (move) une valeur capturée n'implémente que FnOnce : elle ne peut pas être passée à une fonction attendant Fn ou FnMut.",
          ],
          commonMistakes: const [
            "Mettre systématiquement FnMut « par sécurité » alors que Fn suffit : cela restreint inutilement les closures acceptables par l'appelant.",
            "Oublier `mut f: F` dans la signature d'une fonction qui appelle une closure FnMut plusieurs fois.",
          ],
          devTip:
              "En cas de doute sur le trait à choisir, commencez par Fn (le plus restrictif pour "
              "l'appelant, mais le plus permissif pour votre fonction), et ne relâchez vers FnMut "
              "ou FnOnce que si le compilateur vous y oblige réellement.",
          exerciseId: 'ex-l-11-1-2',
          correction:
              "Consommer une valeur capturée par move (comme message dans consommer) rend la "
              "closure appelable une seule fois : seul le trait bound FnOnce l'accepte.",
          summary:
              "Fn, FnMut et FnOnce décrivent ce qu'une closure a le droit de faire avec son "
              "environnement capturé : lire seulement, muter, ou consommer.",
        ),
      ],
    ),
    Chapter(
      id: 'n11-c2',
      levelId: 'niveau-11',
      title: 'Les itérateurs et leurs adaptateurs',
      description: "Le trait Iterator, les adaptateurs map/filter/collect, et les combinaisons avancées fold/enumerate/zip.",
      lessons: [
        Lesson(
          id: 'l-11-2-1',
          chapterId: 'n11-c2',
          title: "L'Iterator et les adaptateurs map, filter, collect",
          objective: "Savoir transformer une collection avec map, filter et collect via le trait Iterator.",
          estimatedMinutes: 8,
          introduction:
              "Le trait Iterator est au cœur de la manipulation de collections en Rust, via une "
              "chaîne d'adaptateurs paresseux.",
          explanation: const [
            "`.iter()` produit des références immuables sur les éléments d'une collection ; "
                "`.into_iter()` en prend possession et produit des valeurs possédées ; "
                "`.iter_mut()` produit des références mutables.",
            "`map` transforme chaque élément en le faisant passer par une closure. Comme tous les "
                "adaptateurs, il est paresseux : rien ne s'exécute tant que l'itérateur n'est pas "
                "consommé.",
            "`filter` conserve uniquement les éléments pour lesquels une closure prédicat renvoie "
                "true. Cette closure reçoit une référence vers chaque élément.",
            "`collect()` consomme l'itérateur pour construire une collection finale (Vec, String, "
                "HashMap...). Comme collect() est générique, Rust a souvent besoin d'une "
                "annotation de type pour savoir quoi construire.",
          ],
          analogy:
              "Une chaîne d'itérateurs, c'est une chaîne de production en usine : chaque poste "
              "(map, filter) transforme ou trie les pièces qui passent, mais rien ne bouge tant "
              "qu'on n'a pas allumé la machine, c'est-à-dire appelé une méthode consommatrice "
              "comme collect ou sum.",
          codeExample: const CodeExample(
            caption: 'Filtrer, transformer, puis collecter',
            code: 'fn main() {\n'
                '    let nombres = vec![1, 2, 3, 4, 5, 6, 7, 8];\n'
                '\n'
                '    let carres_pairs: Vec<i32> = nombres\n'
                '        .iter()\n'
                '        .filter(|&&n| n % 2 == 0)\n'
                '        .map(|&n| n * n)\n'
                '        .collect();\n'
                '\n'
                '    println!("{:?}", carres_pairs);\n'
                '\n'
                '    let noms = vec!["alice", "bob", "carla"];\n'
                '    let majuscules: Vec<String> = noms\n'
                '        .iter()\n'
                '        .map(|s| s.to_uppercase())\n'
                '        .collect();\n'
                '\n'
                '    println!("{:?}", majuscules);\n'
                '}',
            lineNotes: [
              LineNote(line: 5, explanation: ".iter() produit des références &i32 sur les éléments de nombres, sans en prendre possession."),
              LineNote(line: 6, explanation: "filter reçoit &&n (référence vers l'élément produit par iter()) et attend un bool : on ne garde que les nombres pairs."),
              LineNote(line: 7, explanation: "map déréférence n pour calculer son carré ; l'adaptateur ne fait rien tant que collect() n'est pas appelé."),
              LineNote(line: 8, explanation: "collect() infère qu'il doit produire un Vec<i32> grâce à l'annotation de type sur carres_pairs."),
            ],
          ),
          keyPoints: const [
            "Les adaptateurs (map, filter, ...) sont paresseux : rien ne s'exécute avant un appel à une méthode consommatrice (collect, sum, for...).",
            "filter reçoit une référence vers chaque élément (d'où le &&n fréquent après un .iter()) et attend un bool.",
            "collect() est générique : Rust a besoin d'une annotation de type (ou d'un turbofish ::<Vec<i32>>) pour savoir quelle collection produire.",
          ],
          warnings: const [
            "Une chaîne d'itérateurs sans méthode consommatrice à la fin ne fait strictement rien, et le compilateur avertit d'un itérateur inutilisé.",
          ],
          commonMistakes: const [
            "Oublier l'annotation de type nécessaire à collect(), ce qui provoque une erreur « type annotations needed ».",
            "Confondre .iter() (références) et .into_iter() (valeurs possédées) et se retrouver avec des erreurs de type inattendues dans une closure.",
          ],
          devTip:
              "Utilisez `cargo clippy` : il détecte souvent des chaînes map/filter/collect "
              "simplifiables, par exemple en filter_map à la place d'un filter suivi d'un map.",
          exerciseId: 'ex-l-11-2-1',
          correction:
              "collect() est générique : sans annotation de type sur la variable (ou sans "
              "turbofish .collect::<Vec<i32>>()), le compilateur ne sait pas quelle collection "
              "construire à partir de la chaîne map/filter, d'où l'erreur « type annotations "
              "needed ».",
          summary:
              "map transforme, filter sélectionne, collect matérialise le résultat final — trois "
              "briques paresseuses combinables à volonté.",
        ),
        Lesson(
          id: 'l-11-2-2',
          chapterId: 'n11-c2',
          title: 'fold, enumerate, zip et les chaînes avancées',
          objective: "Combiner plusieurs adaptateurs d'itérateurs (fold, enumerate, zip) pour résoudre des problèmes réels.",
          estimatedMinutes: 9,
          introduction:
              "Au-delà de map et filter, Rust propose des adaptateurs puissants pour accumuler, "
              "indexer et combiner des itérateurs.",
          explanation: const [
            "`fold(valeur_initiale, |acc, item| ...)` accumule un résultat au fil des éléments : "
                "c'est la brique de base derrière des méthodes comme sum() ou count().",
            "`enumerate()` associe chaque élément à son index (0-indexé), sous forme de tuples "
                "`(index, element)`.",
            "`zip()` combine deux itérateurs élément par élément en tuples, et s'arrête dès que le "
                "plus court des deux est épuisé.",
            "Ces adaptateurs se chaînent naturellement les uns aux autres pour résoudre des "
                "problèmes concrets, comme calculer une moyenne ou construire un rapport indexé.",
          ],
          analogy:
              "fold est comme une caisse enregistreuse qui accumule un total au fur et à mesure "
              "du scan des articles ; enumerate, c'est numéroter chaque article sur un ticket de "
              "caisse ; zip, c'est agrafer deux listes ensemble ligne par ligne, comme un ticket "
              "et ses codes-barres.",
          codeExample: const CodeExample(
            caption: 'fold pour une moyenne, enumerate pour numéroter, zip pour combiner',
            code: 'fn main() {\n'
                '    let notes = vec![12, 15, 8, 17, 10];\n'
                '\n'
                '    let somme = notes.iter().fold(0, |acc, &n| acc + n);\n'
                '    let moyenne = somme as f64 / notes.len() as f64;\n'
                '    println!("Moyenne : {:.2}", moyenne);\n'
                '\n'
                '    for (index, note) in notes.iter().enumerate() {\n'
                '        println!("Élève {} : note {}", index + 1, note);\n'
                '    }\n'
                '\n'
                '    let noms = vec!["Alice", "Bob", "Carla", "Dan", "Eve"];\n'
                '    let bulletins: Vec<(&str, i32)> =\n'
                '        noms.iter().copied().zip(notes.iter().copied()).collect();\n'
                '    println!("{:?}", bulletins);\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: "fold(0, |acc, &n| acc + n) part de 0 et additionne chaque note pour obtenir la somme totale."),
              LineNote(line: 8, explanation: "enumerate() produit des tuples (index, &note), index étant 0-indexé ; index + 1 recrée un affichage 1-indexé."),
              LineNote(line: 14, explanation: "zip combine noms et notes en paires (nom, note) ; s'il y avait plus de notes que de noms, l'excédent serait ignoré."),
            ],
          ),
          keyPoints: const [
            "fold(valeur_initiale, closure) accumule un résultat sur tout l'itérateur ; c'est la brique de base derrière sum(), count(), etc.",
            "enumerate() associe chaque élément à son index (0-indexé) sous forme de tuple (index, élément).",
            "zip() combine deux itérateurs en tuples, en s'arrêtant dès que le plus court des deux est épuisé.",
          ],
          warnings: const [
            "zip() ne signale aucune erreur si les deux itérateurs ont des longueurs différentes : il tronque silencieusement au plus court, ce qui peut cacher un bug de données désynchronisées.",
          ],
          commonMistakes: const [
            "Réinventer fold à la main avec une boucle for et une variable mutable, alors qu'une chaîne d'itérateurs est souvent plus lisible et tout aussi rapide (le compilateur optimise très bien ces chaînes).",
            "Oublier que enumerate() est 0-indexé et afficher des index décalés d'une unité par rapport à l'attendu humain.",
          ],
          devTip:
              "Avant d'écrire une boucle for avec un accumulateur mutable, demandez-vous si fold, "
              "sum, ou une combinaison d'adaptateurs ne dirait pas la même chose plus clairement.",
          exerciseId: 'ex-l-11-2-2',
          correction:
              "L'ordre logique est : déclarer notes, puis parcourir notes.iter().enumerate() qui "
              "produit des tuples (index, note) 0-indexés, afficher index + 1 pour numéroter à "
              "partir de 1, et refermer la boucle puis la fonction.",
          summary:
              "fold accumule, enumerate indexe, zip combine deux itérateurs — trois outils qui se "
              "chaînent pour remplacer des boucles manuelles verbeuses.",
        ),
      ],
    ),
    Chapter(
      id: 'n11-c3',
      levelId: 'niveau-11',
      title: "Construire et enchaîner ses propres itérateurs",
      description: "Implémenter le trait Iterator pour un type maison, puis enrichir les chaînes avec take, skip, rev et chain.",
      lessons: [
        Lesson(
          id: 'l-11-3-1',
          chapterId: 'n11-c3',
          title: 'Implémenter le trait Iterator : next() et Item',
          objective: "Savoir implémenter le trait Iterator pour un type maison, en définissant l'associated type Item et la méthode next().",
          estimatedMinutes: 8,
          introduction:
              "Au-delà d'utiliser des itérateurs existants, on peut faire d'un type maison un "
              "itérateur à part entière en implémentant le trait Iterator.",
          explanation: const [
            "Le trait Iterator ne demande qu'une seule méthode obligatoire : "
                "`fn next(&mut self) -> Option<Self::Item>`, ainsi qu'un type associé `type "
                "Item`. Tant qu'il reste des éléments, next() retourne Some(valeur) ; à la fin, "
                "il retourne None.",
            "`type Item` déclare le type des éléments produits par l'itérateur ; ce peut être "
                "n'importe quel type, pas seulement un type numérique.",
            "Une fois next() implémenté, toutes les méthodes par défaut du trait Iterator (map, "
                "filter, fold, collect, enumerate, zip...) deviennent automatiquement disponibles "
                "sur le type, gratuitement — c'est la puissance de ce trait construit sur une "
                "seule méthode minimale.",
            "C'est ce mécanisme qui rend .iter() sur un Vec, une HashMap ou une String tous "
                "compatibles avec la même famille d'adaptateurs, malgré des structures de données "
                "très différentes en interne.",
          ],
          analogy:
              "Implémenter Iterator, c'est enseigner à un objet une seule phrase magique : "
              "« donne-moi l'élément suivant, ou dis-moi que c'est fini ». Une fois cette phrase "
              "apprise, l'objet a accès gratuitement à tout le vocabulaire (map, filter, fold...) "
              "que connaît déjà quiconque parle « Iterator ».",
          codeExample: const CodeExample(
            caption: 'Un compteur maison qui devient un vrai Iterator',
            code: 'struct Compteur {\n'
                '    valeur: u32,\n'
                '    limite: u32,\n'
                '}\n'
                '\n'
                'impl Compteur {\n'
                '    fn jusqua(limite: u32) -> Self {\n'
                '        Compteur { valeur: 0, limite }\n'
                '    }\n'
                '}\n'
                '\n'
                'impl Iterator for Compteur {\n'
                '    type Item = u32;\n'
                '\n'
                '    fn next(&mut self) -> Option<u32> {\n'
                '        if self.valeur < self.limite {\n'
                '            self.valeur += 1;\n'
                '            Some(self.valeur)\n'
                '        } else {\n'
                '            None\n'
                '        }\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let compteur = Compteur::jusqua(5);\n'
                '    let carres: Vec<u32> = compteur.map(|n| n * n).collect();\n'
                '    println!("{:?}", carres);\n'
                '}',
            lineNotes: [
              LineNote(line: 12, explanation: "impl Iterator for Compteur ouvre le bloc qui va rendre Compteur compatible avec tout l'écosystème des itérateurs."),
              LineNote(line: 13, explanation: "type Item = u32 déclare le type des éléments produits par cet itérateur."),
              LineNote(line: 15, explanation: "fn next(&mut self) est l'unique méthode obligatoire : elle fait progresser l'état interne et retourne Some ou None."),
              LineNote(line: 27, explanation: "compteur.map(...).collect() fonctionne sans rien écrire de plus : ces méthodes sont héritées gratuitement dès que next() existe."),
            ],
          ),
          keyPoints: const [
            "Le trait Iterator ne demande qu'une méthode obligatoire, next(&mut self) -> Option<Self::Item>, et un type associé Item.",
            "Une fois next() implémenté, toutes les méthodes par défaut du trait (map, filter, fold, collect...) deviennent utilisables gratuitement.",
            "next() retourne Some(valeur) tant qu'il reste des éléments, puis None pour signaler la fin.",
          ],
          warnings: const [
            "Oublier de faire progresser l'état interne (ici self.valeur += 1) dans next() crée une boucle infinie si l'itérateur est ensuite consommé par collect() ou une boucle for.",
          ],
          commonMistakes: const [
            "Oublier de déclarer type Item avant next() : le compilateur refuse la compilation tant que le type associé n'est pas précisé.",
            "Croire qu'il faut réimplémenter map, filter, etc. soi-même : ce sont des méthodes par défaut du trait Iterator, héritées automatiquement dès que next() existe.",
          ],
          devTip:
              "Si vous itérez sur une structure de données maison, préférez toujours implémenter "
              "Iterator plutôt que d'exposer une méthode ad hoc comme elements() retournant un "
              "Vec : cela rend votre type compatible avec tout l'écosystème d'adaptateurs de la "
              "bibliothèque standard.",
          exerciseId: 'ex-l-11-3-1',
          correction:
              "Compteur::jusqua(4) produit successivement Some(1), Some(2), Some(3), Some(4) via "
              "next(), puis None ; sum() additionne ces valeurs pour obtenir 1+2+3+4 = 10.",
          summary:
              "Implémenter Iterator ne demande qu'une méthode next() et un type Item ; tout le "
              "reste (map, filter, fold, collect...) est hérité gratuitement.",
        ),
        Lesson(
          id: 'l-11-3-2',
          chapterId: 'n11-c3',
          title: 'Chaîner plusieurs adaptateurs : take, skip, rev, chain',
          objective: "Savoir combiner d'autres adaptateurs d'itérateurs (take, skip, rev, chain) pour construire des chaînes de traitement expressives.",
          estimatedMinutes: 8,
          introduction:
              "Au-delà de map, filter et fold, Rust propose d'autres adaptateurs pour limiter, "
              "inverser ou enchaîner des itérateurs, combinables à volonté.",
          explanation: const [
            "`take(n)` ne garde que les n premiers éléments ; `skip(n)` ignore les n premiers et "
                "garde le reste. Combinés, ils permettent une « pagination » simple d'un "
                "itérateur.",
            "`rev()` inverse l'ordre de parcours d'un itérateur, à condition qu'il soit « "
                "double-ended » (trait DoubleEndedIterator), ce qui est le cas de la plupart des "
                "itérateurs sur des collections comme Vec.",
            "`chain()` met bout à bout deux itérateurs produisant le même type d'élément, comme "
                "s'ils n'en formaient qu'un seul.",
            "Ces adaptateurs restent paresseux comme map ou filter : toute la puissance de Rust "
                "vient de la possibilité de les enchaîner librement avant un seul appel "
                "consommateur final (collect, for, sum...), sans jamais créer de collection "
                "intermédiaire.",
          ],
          analogy:
              "take/skip, c'est découper un jeu de cartes en piles ; rev, c'est retourner le "
              "paquet ; chain, c'est coller deux paquets bout à bout. On peut faire tout ça avant "
              "même de distribuer une seule carte, c'est-à-dire avant d'appeler collect.",
          codeExample: const CodeExample(
            caption: 'skip/take pour extraire, rev pour inverser, chain pour combiner',
            code: 'fn main() {\n'
                '    let nombres = vec![1, 2, 3, 4, 5, 6, 7, 8];\n'
                '\n'
                '    let extrait: Vec<i32> = nombres.iter().skip(2).take(3).copied().collect();\n'
                '    println!("{:?}", extrait);\n'
                '\n'
                '    let inverse: Vec<i32> = nombres.iter().rev().copied().collect();\n'
                '    println!("{:?}", inverse);\n'
                '\n'
                '    let petits = vec![1, 2, 3];\n'
                '    let grands = vec![100, 200];\n'
                '    let combine: Vec<i32> = petits.iter().chain(grands.iter()).copied().collect();\n'
                '    println!("{:?}", combine);\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: "skip(2) ignore les deux premiers éléments (1, 2), puis take(3) garde les trois suivants (3, 4, 5)."),
              LineNote(line: 7, explanation: "rev() inverse simplement l'ordre de parcours de nombres, du dernier élément au premier."),
              LineNote(line: 12, explanation: "chain() met bout à bout petits et grands, comme s'ils formaient un seul itérateur continu."),
            ],
          ),
          keyPoints: const [
            "take(n) garde les n premiers éléments, skip(n) les ignore ; combinés, ils permettent une pagination simple.",
            "rev() inverse l'ordre de parcours (nécessite un itérateur double-ended, ce qui est le cas des collections classiques comme Vec).",
            "chain() met bout à bout deux itérateurs produisant le même type d'élément, comme un seul itérateur continu.",
          ],
          warnings: const [
            "rev() ne fonctionne pas sur n'importe quel itérateur : il exige DoubleEndedIterator, ce qui exclut par exemple certains itérateurs construits sur des sources sans fin connue à l'avance.",
          ],
          commonMistakes: const [
            "Appeler skip(n) après take(n) en pensant obtenir le même résultat que take(n) après skip(n) : l'ordre change complètement le résultat.",
            "Utiliser chain() sur deux itérateurs produisant des types d'éléments différents : cela ne compile pas, les deux doivent partager le même Item.",
          ],
          devTip:
              "Avant d'écrire une boucle avec des indices manuels pour extraire une sous-partie "
              "ou inverser une collection, vérifiez d'abord si skip/take/rev ne font pas "
              "exactement ce qu'il faut, en une seule ligne lisible.",
          exerciseId: 'ex-l-11-3-2',
          correction:
              "skip(1) retire le premier élément (1) de [1, 2, 3, 4, 5], puis take(2) garde les "
              "deux éléments suivants parmi ce qui reste : le résultat est [2, 3].",
          summary:
              "take, skip, rev et chain enrichissent les chaînes d'itérateurs pour limiter, "
              "inverser ou combiner des séquences, toujours de façon paresseuse.",
        ),
      ],
    ),
    chapterN11C4,
  ],
);
