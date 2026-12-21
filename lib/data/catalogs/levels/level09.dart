import '../../../domain/models/lesson.dart';
import 'extra/level09_extra.dart';

final level09 = LearningLevel(
  id: 'niveau-9',
  index: 9,
  title: 'Génériques et traits',
  subtitle: 'Écrire du code réutilisable avec les génériques, et définir des comportements partagés avec les traits.',
  chapters: [
    Chapter(
      id: 'n9-c1',
      levelId: 'niveau-9',
      title: 'Les génériques',
      description: 'Fonctions et structures génériques, contraintes de type avec les trait bounds.',
      lessons: [
        Lesson(
          id: 'l-9-1-1',
          chapterId: 'n9-c1',
          title: 'Fonctions et structures génériques',
          objective: 'Comprendre comment écrire des fonctions et des structures génériques avec <T>.',
          estimatedMinutes: 7,
          introduction:
              "Les génériques permettent d'écrire du code qui fonctionne avec plusieurs types "
              "sans dupliquer la logique.",
          explanation: const [
            "Sans génériques, il faudrait écrire une fonction par type (plus_grand_i32, "
                "plus_grand_f64...). Les génériques permettent d'écrire cette logique une seule "
                "fois, avec un paramètre de type.",
            "La syntaxe place le paramètre de type entre chevrons après le nom : "
                "`fn plus_grand<T: PartialOrd + Copy>(liste: &[T]) -> T`. `T` représente ici "
                "n'importe quel type respectant les contraintes indiquées.",
            "Une structure peut elle aussi être générique : `struct Point<T> { x: T, y: T }`. "
                "Si les champs doivent pouvoir avoir des types différents, on utilise plusieurs "
                "paramètres : `struct Point<T, U>`.",
            "Le compilateur ne laisse aucune trace de généricité à l'exécution : il génère du "
                "code spécialisé pour chaque type concret réellement utilisé, un mécanisme appelé "
                "monomorphisation. Il n'y a donc aucun coût par rapport à du code écrit à la main "
                "pour chaque type.",
          ],
          analogy:
              "Les génériques sont comme un formulaire administratif vierge : « Nom : ____, "
              "Prénom : ____ ». Le même formulaire (la même fonction) peut être rempli avec "
              "n'importe quel type de contenu, tant que la structure du formulaire (les "
              "contraintes) est respectée.",
          codeExample: const CodeExample(
            caption: 'Structure et fonction génériques',
            code: 'struct Point<T> {\n'
                '    x: T,\n'
                '    y: T,\n'
                '}\n'
                '\n'
                'impl<T: std::fmt::Display> Point<T> {\n'
                '    fn afficher(&self) {\n'
                '        println!("({}, {})", self.x, self.y);\n'
                '    }\n'
                '}\n'
                '\n'
                'fn plus_grand<T: PartialOrd + Copy>(liste: &[T]) -> T {\n'
                '    let mut max = liste[0];\n'
                '    for &item in liste {\n'
                '        if item > max {\n'
                '            max = item;\n'
                '        }\n'
                '    }\n'
                '    max\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let entier = Point { x: 5, y: 10 };\n'
                '    let flottant = Point { x: 1.5, y: 2.5 };\n'
                '    entier.afficher();\n'
                '    flottant.afficher();\n'
                '\n'
                '    let nombres = vec![3, 7, 2, 9, 4];\n'
                '    println!("Le plus grand est {}", plus_grand(&nombres));\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "struct Point<T> : T est un paramètre de type générique, réutilisé pour x et y."),
              LineNote(line: 6, explanation: "impl<T: Display> Point<T> : la contrainte Display est nécessaire ici car afficher() utilise {}."),
              LineNote(line: 12, explanation: "fn plus_grand<T: PartialOrd + Copy> : exige que T sache se comparer (>) et se copier (extraction de liste[0])."),
              LineNote(line: 29, explanation: "L'appel plus_grand(&nombres) fait inférer automatiquement T = i32 à partir du contenu du vecteur."),
            ],
          ),
          keyPoints: const [
            "<T> déclare un paramètre de type générique, réutilisable dans toute la fonction ou la structure.",
            "Le compilateur génère du code spécialisé pour chaque type concret utilisé (monomorphisation) : aucun coût à l'exécution.",
            "Une struct peut avoir plusieurs paramètres génériques (<T, U>) si ses champs ont des types différents.",
          ],
          warnings: const [
            "Sans contrainte de trait (comme PartialOrd), le compilateur refuse d'utiliser des opérateurs comme > sur T : il ne sait pas si TOUS les types possibles le supportent.",
          ],
          commonMistakes: const [
            "Croire qu'un seul <T> dans `struct Point<T>` permet des champs de types différents (x: i32, y: f64) : ce n'est pas le cas, il faut `<T, U>`.",
            "Oublier `Copy` dans les contraintes quand on veut extraire une valeur par copie d'une slice (`liste[0]`).",
          ],
          devTip:
              "Si un jour vous voulez voir concrètement le code monomorphisé généré par le "
              "compilateur, essayez la crate externe `cargo-expand` : cela aide à comprendre qu'il "
              "n'y a aucune magie à l'exécution derrière les génériques.",
          exerciseId: 'ex-l-9-1-1',
          correction:
              "Le compilateur génère une version spécialisée de plus_grand pour chaque type "
              "concret réellement utilisé (ici i32), sans coût supplémentaire à l'exécution : "
              "c'est la monomorphisation.",
          summary:
              "Les génériques (<T>) évitent la duplication de code entre types, sans coût à "
              "l'exécution grâce à la monomorphisation.",
        ),
        Lesson(
          id: 'l-9-1-2',
          chapterId: 'n9-c1',
          title: 'Contraintes de type : trait bounds et where',
          objective: 'Savoir contraindre un type générique avec des trait bounds, y compris via la clause where.',
          estimatedMinutes: 8,
          introduction:
              "Un type générique brut ne permet presque aucune opération : les trait bounds "
              "précisent ce que T doit savoir faire.",
          explanation: const [
            "`T` tout seul ne garantit rien au compilateur : on ne peut ni l'afficher, ni le "
                "comparer, ni faire quoi que ce soit de spécifique. Un trait bound (`T: Trait`) "
                "autorise l'appel des méthodes de ce trait sur T.",
            "Plusieurs contraintes se combinent avec `+` : `T: Display + Clone` exige que T "
                "implémente à la fois Display et Clone.",
            "Quand les contraintes s'accumulent (plusieurs traits, plusieurs paramètres "
                "génériques), la clause `where` améliore nettement la lisibilité de la signature.",
            "Ces contraintes sont vérifiées entièrement à la compilation : un appel avec un type "
                "qui ne les respecte pas ne compile tout simplement pas, ce qui évite des bugs à "
                "l'exécution.",
          ],
          analogy:
              "C'est comme une offre d'emploi : « Poste ouvert à tout candidat (T) sachant parler "
              "anglais (un premier trait) et conduire (un second trait) ». On ne connaît pas "
              "encore le candidat exact, mais on sait précisément ce qu'il doit savoir faire.",
          codeExample: const CodeExample(
            caption: 'Trait bounds simples puis clause where',
            code: 'use std::fmt::Display;\n'
                '\n'
                'fn afficher_paire<T, U>(a: T, b: U)\n'
                'where\n'
                '    T: Display,\n'
                '    U: Display,\n'
                '{\n'
                '    println!("Paire : ({}, {})", a, b);\n'
                '}\n'
                '\n'
                'fn plus_grand_avec_message<T: PartialOrd + Display>(a: T, b: T) -> T {\n'
                '    if a >= b {\n'
                '        println!("{} est le plus grand", a);\n'
                '        a\n'
                '    } else {\n'
                '        println!("{} est le plus grand", b);\n'
                '        b\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    afficher_paire(42, "quarante-deux");\n'
                '    let resultat = plus_grand_avec_message(15, 8);\n'
                '    println!("Résultat : {}", resultat);\n'
                '}',
            lineNotes: [
              LineNote(line: 4, explanation: "Le mot-clé where introduit, sur les lignes suivantes, les contraintes sur T et U, plus lisible que `<T: Display, U: Display>` collé au nom de la fonction."),
              LineNote(line: 11, explanation: "T: PartialOrd + Display combine deux contraintes avec + : comparer (>=) et afficher (println!)."),
              LineNote(line: 22, explanation: "afficher_paire mélange deux types différents (i32 et &str) : tant que chacun implémente Display, c'est autorisé."),
            ],
          ),
          keyPoints: const [
            "Un trait bound (`T: Trait`) autorise le compilateur à appeler les méthodes de ce trait sur T.",
            "Plusieurs bounds se combinent avec `+` (`T: Display + Clone`).",
            "La clause `where` améliore la lisibilité dès que les contraintes s'accumulent ou portent sur plusieurs paramètres.",
          ],
          warnings: const [
            "Sans le bon trait bound, une opération pourtant « évidente » (comparaison, affichage) provoque une erreur de compilation, pas une erreur d'exécution.",
          ],
          commonMistakes: const [
            "Ajouter Clone alors que Copy suffirait, ou l'inverse, sans réfléchir au coût réel (Clone peut être coûteux, Copy est toujours une copie bit à bit bon marché).",
            "Oublier que `where` ne change pas le sens des contraintes, seulement leur emplacement syntaxique.",
          ],
          devTip:
              "Quand une signature générique devient difficile à lire avec plusieurs `+`, basculez "
              "systématiquement vers `where` : c'est souvent aussi un signal que la fonction "
              "gagnerait en clarté avec moins de paramètres génériques.",
          exerciseId: 'ex-l-9-1-2',
          correction:
              "afficher_paire(42, \"quarante-deux\") affiche « Paire : (42, quarante-deux) » car i32 "
              "et &str implémentent tous deux Display. plus_grand_avec_message(15, 8) compare "
              "avec >= (PartialOrd), affiche « 15 est le plus grand » puis retourne 15.",
          summary:
              "Les trait bounds (`T: Trait`) précisent ce qu'un type générique doit savoir faire ; "
              "la clause where les regroupe proprement quand elles se multiplient.",
        ),
      ],
    ),
    Chapter(
      id: 'n9-c2',
      levelId: 'niveau-9',
      title: 'Les traits et le polymorphisme',
      description: 'Définir des traits, les implémenter, et choisir entre dispatch statique et dynamique.',
      lessons: [
        Lesson(
          id: 'l-9-2-1',
          chapterId: 'n9-c2',
          title: 'Définir et implémenter un trait',
          objective: "Savoir définir un trait, l'implémenter pour plusieurs types, et utiliser des traits standards (Display, Debug, Default).",
          estimatedMinutes: 8,
          introduction:
              "Un trait définit un comportement partagé que plusieurs types peuvent implémenter, "
              "un peu comme une interface dans d'autres langages.",
          explanation: const [
            "Le mot-clé `trait` déclare des signatures de méthodes : `trait Decrire { fn "
                "decrire(&self) -> String; }`. Il ne dit rien sur COMMENT le faire, seulement QUE "
                "faire.",
            "`impl Decrire for Livre { ... }` fournit ensuite le corps concret pour un type "
                "précis. Un même trait peut être implémenté pour autant de types que nécessaire, "
                "chacun avec sa propre logique.",
            "Un trait peut fournir une méthode par défaut, avec un corps déjà écrit, que chaque "
                "type est libre de redéfinir ou de laisser tel quel.",
            "La bibliothèque standard fournit des traits très utilisés : Debug (affichage "
                "`{:?}`, pensé pour le développeur), Display (affichage `{}`, pensé pour "
                "l'utilisateur final), et Default (valeur par défaut via `::default()`). Debug et "
                "Default peuvent être générés automatiquement avec `#[derive(...)]`.",
          ],
          analogy:
              "Un trait est comme un contrat de prestation : quiconque le signe (implémente le "
              "trait) s'engage à savoir faire ceci. Peu importe le métier réel (le type concret), "
              "du moment que le contrat est respecté.",
          codeExample: const CodeExample(
            caption: 'Un trait avec méthode par défaut, et des traits standards dérivés',
            code: 'trait Decrire {\n'
                '    fn decrire(&self) -> String;\n'
                '\n'
                '    fn resume(&self) -> String {\n'
                '        format!("Résumé : {}", self.decrire())\n'
                '    }\n'
                '}\n'
                '\n'
                'struct Livre {\n'
                '    titre: String,\n'
                '    pages: u32,\n'
                '}\n'
                '\n'
                'impl Decrire for Livre {\n'
                '    fn decrire(&self) -> String {\n'
                '        format!("{} ({} pages)", self.titre, self.pages)\n'
                '    }\n'
                '}\n'
                '\n'
                '#[derive(Debug, Default)]\n'
                'struct Compteur {\n'
                '    valeur: u32,\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let livre = Livre { titre: String::from("Rust en pratique"), pages: 320 };\n'
                '    println!("{}", livre.decrire());\n'
                '    println!("{}", livre.resume());\n'
                '\n'
                '    let c = Compteur::default();\n'
                '    println!("{:?}", c);\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: "trait Decrire déclare une méthode obligatoire (decrire) sans corps."),
              LineNote(line: 4, explanation: "resume() a un corps par défaut qui réutilise self.decrire() : tout type implémentant Decrire l'obtient gratuitement."),
              LineNote(line: 14, explanation: "impl Decrire for Livre fournit le corps concret de decrire() pour ce type précis."),
              LineNote(line: 20, explanation: "#[derive(Debug, Default)] génère automatiquement les implémentations de ces deux traits pour Compteur."),
            ],
          ),
          keyPoints: const [
            "Un trait déclare des signatures de méthodes ; `impl Trait for Type` fournit le corps concret.",
            "Un trait peut fournir une méthode par défaut, réutilisable ou redéfinissable par chaque type.",
            "`#[derive(Debug, Default)]` génère automatiquement une implémentation standard pour ces traits.",
          ],
          warnings: const [
            "Un type qui implémente un trait doit fournir TOUTES les méthodes sans implémentation par défaut, sinon la compilation échoue.",
          ],
          commonMistakes: const [
            "Confondre Debug ({:?}, pensé pour le développeur) et Display ({}, pensé pour l'utilisateur final) : Display doit être implémenté manuellement, il n'existe pas de #[derive(Display)] standard.",
            "Oublier #[derive(Debug)] puis être surpris que {:?} ne compile pas sur sa propre struct.",
          ],
          devTip:
              "Dérivez Debug par réflexe sur presque toutes vos structs dès leur création : cela "
              "ne coûte rien et fait gagner un temps de débogage considérable avec "
              "`println!(\"{:?}\", ...)`.",
          exerciseId: 'ex-l-9-2-1',
          correction:
              "Le bloc `impl Decrire for Article` est vide alors que decrire() n'a pas de corps par "
              "défaut dans le trait : chaque type implémentant Decrire doit fournir sa propre "
              "version de decrire() (resume(), lui, a un corps par défaut et n'a pas besoin d'être "
              "redéfini).",
          summary:
              "Un trait décrit un comportement partagé ; impl Trait for Type fournit "
              "l'implémentation concrète, et derive automatise les traits standards les plus courants.",
        ),
        Lesson(
          id: 'l-9-2-2',
          chapterId: 'n9-c2',
          title: 'Polymorphisme : impl Trait, dyn Trait, From et Into',
          objective: 'Distinguer dispatch statique (impl Trait) et dynamique (dyn Trait), et utiliser From/Into pour les conversions.',
          estimatedMinutes: 9,
          introduction:
              "Rust offre deux façons de manipuler « un type qui implémente ce trait » : à la "
              "compilation (dispatch statique) ou à l'exécution (dispatch dynamique).",
          explanation: const [
            "`impl Trait` comme type de paramètre ou de retour correspond à un dispatch statique : "
                "le compilateur connaît le type concret exact à la compilation et génère du code "
                "spécialisé (monomorphisation), sans coût. Mais un seul type concret est possible "
                "par appel.",
            "`dyn Trait` (utilisé derrière une référence ou dans un `Box<dyn Trait>`) correspond à "
                "un dispatch dynamique : le type concret n'est connu qu'à l'exécution, via une "
                "table de méthodes. Cela permet de mélanger plusieurs types différents dans une "
                "même collection, au prix d'un léger coût d'indirection.",
            "`From<A> for B` définit une conversion standard d'un type A vers un type B. Dès "
                "qu'un `From` existe, Rust fournit automatiquement l'`Into` correspondant : "
                "`let b: B = a.into();`.",
            "Ce duo From/Into est le mécanisme de conversion idiomatique de Rust, utilisé "
                "notamment pour convertir des types d'erreur personnalisés ou des unités de "
                "mesure.",
          ],
          analogy:
              "impl Trait, c'est commander « le plat du jour » au restaurant : la cuisine sert UN "
              "plat précis, fixé à la commande. dyn Trait, c'est un buffet : on pioche des plats "
              "de types différents dans le même plateau (Vec<Box<dyn Trait>>), au prix d'un léger "
              "détour pour savoir quel plat on a réellement en main.",
          codeExample: const CodeExample(
            caption: 'dyn Trait pour une collection hétérogène, et From/Into pour convertir',
            code: 'trait Forme {\n'
                '    fn aire(&self) -> f64;\n'
                '}\n'
                '\n'
                'struct Cercle { rayon: f64 }\n'
                'struct Rectangle { largeur: f64, hauteur: f64 }\n'
                '\n'
                'impl Forme for Cercle {\n'
                '    fn aire(&self) -> f64 {\n'
                '        std::f64::consts::PI * self.rayon * self.rayon\n'
                '    }\n'
                '}\n'
                '\n'
                'impl Forme for Rectangle {\n'
                '    fn aire(&self) -> f64 {\n'
                '        self.largeur * self.hauteur\n'
                '    }\n'
                '}\n'
                '\n'
                'struct Celsius(f64);\n'
                'struct Fahrenheit(f64);\n'
                '\n'
                'impl From<Celsius> for Fahrenheit {\n'
                '    fn from(c: Celsius) -> Self {\n'
                '        Fahrenheit(c.0 * 9.0 / 5.0 + 32.0)\n'
                '    }\n'
                '}\n'
                '\n'
                'fn aire_totale(formes: &[Box<dyn Forme>]) -> f64 {\n'
                '    formes.iter().map(|f| f.aire()).sum()\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let formes: Vec<Box<dyn Forme>> = vec![\n'
                '        Box::new(Cercle { rayon: 2.0 }),\n'
                '        Box::new(Rectangle { largeur: 3.0, hauteur: 4.0 }),\n'
                '    ];\n'
                '    println!("Aire totale : {:.2}", aire_totale(&formes));\n'
                '\n'
                '    let temp: Fahrenheit = Celsius(100.0).into();\n'
                '    println!("100°C = {}°F", temp.0);\n'
                '}',
            lineNotes: [
              LineNote(line: 23, explanation: "impl From<Celsius> for Fahrenheit définit la conversion : Into<Fahrenheit> pour Celsius est ensuite fourni automatiquement."),
              LineNote(line: 29, explanation: "fn aire_totale(formes: &[Box<dyn Forme>]) accepte une collection hétérogène grâce au dispatch dynamique."),
              LineNote(line: 34, explanation: "Vec<Box<dyn Forme>> stocke un Cercle et un Rectangle côte à côte : leurs tailles réelles diffèrent, d'où l'indirection Box."),
              LineNote(line: 40, explanation: "Celsius(100.0).into() utilise l'Into généré automatiquement à partir du From écrit plus haut."),
            ],
          ),
          keyPoints: const [
            "impl Trait (dispatch statique) = un seul type concret par appel, résolu à la compilation, sans coût.",
            "dyn Trait (dispatch dynamique, souvent via Box<dyn Trait>) permet de mélanger plusieurs types dans une même collection.",
            "Implémenter From<A> for B donne automatiquement Into<B> pour A, grâce à une implémentation générique fournie par la bibliothèque standard.",
          ],
          warnings: const [
            "dyn Trait a un léger coût à l'exécution (appel via une table de méthodes virtuelles) et impose que le trait soit « object-safe » (par exemple, pas de méthode générique).",
          ],
          commonMistakes: const [
            "Essayer de stocker des types différents dans un Vec<T> sans Box<dyn Trait> : Rust exige une taille connue à la compilation, incompatible avec des types hétérogènes.",
            "Implémenter Into manuellement au lieu de From : c'est presque toujours From qu'il faut écrire, Into vient gratuitement.",
          ],
          devTip:
              "Par défaut, préférez impl Trait ou les génériques (dispatch statique) pour la "
              "performance ; ne passez à dyn Trait que lorsque vous avez réellement besoin "
              "d'hétérogénéité à l'exécution.",
          exerciseId: 'ex-l-9-2-2',
          correction:
              "Il faut écrire `Vec<Box<dyn Forme>>` : Box<dyn Forme> permet le dispatch dynamique, "
              "donc l'hétérogénéité dans la collection (un Vec<Carre> serait trop spécifique, et "
              "`Box<Forme>` sans `dyn` n'est plus une syntaxe valide depuis Rust 2018).",
          summary:
              "impl Trait fige un seul type à la compilation ; dyn Trait autorise plusieurs types "
              "à l'exécution ; From/Into fournissent le mécanisme standard de conversion entre types.",
        ),
      ],
    ),
    Chapter(
      id: 'n9-c3',
      levelId: 'niveau-9',
      title: 'Blocs impl et traits standards approfondis',
      description: "Méthodes et fonctions associées dans un bloc impl, puis Display, Debug et Default en détail.",
      lessons: [
        Lesson(
          id: 'l-9-3-1',
          chapterId: 'n9-c3',
          title: 'Le bloc impl : méthodes et fonctions associées',
          objective: "Comprendre la différence entre méthodes (avec self) et fonctions associées (sans self), et organiser le comportement d'un type avec impl.",
          estimatedMinutes: 7,
          introduction:
              "Un bloc impl regroupe le comportement propre à un type : ses méthodes et ses "
              "fonctions associées, indépendamment de tout trait.",
          explanation: const [
            "`impl MonType { ... }` est un bloc d'implémentation « inhérent » (pas lié à un "
                "trait) : il définit du comportement propre au type.",
            "Deux catégories de fonctions cohabitent dans un impl : les méthodes, qui prennent "
                "`&self`, `&mut self` ou `self` en premier paramètre et s'appellent avec la "
                "syntaxe `valeur.methode()` ; et les fonctions associées, qui n'ont pas de self "
                "et s'appellent avec `Type::fonction()`. Le constructeur conventionnel `new` est "
                "une fonction associée typique.",
            "On peut écrire plusieurs blocs `impl MonType { ... }` séparés pour le même type "
                "(par exemple pour organiser le code) : Rust les fusionne à la compilation comme "
                "s'il n'y en avait qu'un seul.",
            "Les méthodes peuvent aussi être définies dans des blocs `impl Trait for Type` : "
                "c'est la différence entre comportement inhérent (uniquement pour ce type précis) "
                "et comportement de trait (partagé, appelable via une contrainte générique).",
          ],
          analogy:
              "Un bloc impl, c'est la fiche technique attachée à un objet : les fonctions "
              "associées sont les instructions de fabrication (« comment en construire un »), "
              "les méthodes sont les actions qu'on peut faire une fois l'objet en main.",
          codeExample: const CodeExample(
            caption: 'Fonctions associées (constructeurs) et méthodes (&self, &mut self)',
            code: 'struct Rectangle {\n'
                '    largeur: f64,\n'
                '    hauteur: f64,\n'
                '}\n'
                '\n'
                'impl Rectangle {\n'
                '    fn new(largeur: f64, hauteur: f64) -> Self {\n'
                '        Rectangle { largeur, hauteur }\n'
                '    }\n'
                '\n'
                '    fn carre(cote: f64) -> Self {\n'
                '        Self::new(cote, cote)\n'
                '    }\n'
                '\n'
                '    fn aire(&self) -> f64 {\n'
                '        self.largeur * self.hauteur\n'
                '    }\n'
                '\n'
                '    fn agrandir(&mut self, facteur: f64) {\n'
                '        self.largeur *= facteur;\n'
                '        self.hauteur *= facteur;\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let mut rect = Rectangle::new(4.0, 3.0);\n'
                '    println!("Aire : {}", rect.aire());\n'
                '\n'
                '    rect.agrandir(2.0);\n'
                '    println!("Nouvelle aire : {}", rect.aire());\n'
                '\n'
                '    let carre = Rectangle::carre(5.0);\n'
                '    println!("Aire du carré : {}", carre.aire());\n'
                '}',
            lineNotes: [
              LineNote(line: 7, explanation: "fn new(...) -> Self est une fonction associée : constructeur conventionnel, appelé Rectangle::new(...) sans instance préalable."),
              LineNote(line: 11, explanation: "fn carre(...) est une autre fonction associée, qui réutilise Self::new pour ne pas dupliquer la logique de construction."),
              LineNote(line: 15, explanation: "fn aire(&self) est une méthode en lecture seule : elle emprunte l'instance, appelée avec rect.aire()."),
              LineNote(line: 19, explanation: "fn agrandir(&mut self, ...) exige un emprunt mutable : rect doit donc être déclaré mut pour pouvoir l'appeler."),
            ],
          ),
          keyPoints: const [
            "Une fonction associée (sans self) s'appelle Type::fonction() ; une méthode (avec self/&self/&mut self) s'appelle valeur.methode().",
            "Plusieurs blocs impl MonType peuvent coexister pour le même type ; Rust les fusionne à la compilation.",
            "Self (avec majuscule) désigne le type courant dans un impl ; self (minuscule) désigne l'instance courante dans une méthode.",
          ],
          warnings: const [
            "Appeler une méthode nécessitant &mut self sur une variable non déclarée mut ne compile pas, même si le type possède bien la méthode.",
          ],
          commonMistakes: const [
            "Écrire `fn new() -> Rectangle` au lieu de `fn new() -> Self` : les deux fonctionnent, mais Self reste correct même si le nom du type change plus tard.",
            "Oublier le & devant self dans une méthode de lecture (`fn aire(self)` au lieu de `fn aire(&self)`), ce qui consommerait (déplacerait) l'instance au lieu de l'emprunter.",
          ],
          devTip:
              "Nommez systématiquement vos constructeurs `new` par convention Rust, même si rien "
              "n'oblige ce nom précis : c'est l'endroit où les autres développeurs (et vous-même "
              "plus tard) chercheront en premier.",
          exerciseId: 'ex-l-9-3-1',
          correction:
              "Une fonction associée n'a pas de paramètre self : on ne peut donc jamais l'appeler "
              "via une instance (rect.new(...)), seulement via le type (Rectangle::new(...)).",
          summary:
              "Un bloc impl regroupe fonctions associées (Type::fonction(), sans self) et "
              "méthodes (valeur.methode(), avec self) : c'est le cœur du comportement propre à "
              "un type.",
        ),
        Lesson(
          id: 'l-9-3-2',
          chapterId: 'n9-c3',
          title: 'Display, Debug et Default en détail',
          objective: "Approfondir les trois traits standards Display, Debug et Default : quand les utiliser, comment les implémenter ou les dériver.",
          estimatedMinutes: 8,
          introduction:
              "Display, Debug et Default sont trois traits omniprésents dans l'écosystème Rust, "
              "chacun avec un rôle précis et complémentaire.",
          explanation: const [
            "Debug ({:?}) est pensé pour le développeur : on le dérive presque toujours avec "
                "#[derive(Debug)], et il sert au débogage, aux logs, et aux tests (assert_eq! "
                "l'utilise pour afficher un message clair en cas d'échec).",
            "Display ({}) est pensé pour l'utilisateur final : il n'existe pas de "
                "#[derive(Display)], car il n'y a pas de format « évident » par défaut. Il faut "
                "l'implémenter manuellement via `impl fmt::Display for MonType` avec une méthode "
                "`fmt` qui écrit dans un `Formatter` grâce à la macro `write!`.",
            "Default fournit une valeur « par défaut » raisonnable via `MonType::default()`. Il "
                "peut être dérivé si tous les champs implémentent eux-mêmes Default (valeurs "
                "« zéro » : 0, chaîne vide...), ou implémenté manuellement pour choisir une valeur "
                "par défaut plus pertinente métier.",
            "Ces trois traits se combinent bien dans la pratique : une struct de configuration "
                "typique dérive souvent Debug et Default, et implémente manuellement Display pour "
                "un affichage utilisateur soigné.",
          ],
          analogy:
              "Debug, c'est la fiche technique brute d'un produit, utile en atelier ; Display, "
              "c'est l'étiquette présentée en vitrine, soignée pour le client ; Default, c'est le "
              "réglage d'usine auquel on revient si on ne précise rien.",
          codeExample: const CodeExample(
            caption: 'Debug dérivé, Display et Default implémentés manuellement',
            code: 'use std::fmt;\n'
                '\n'
                '#[derive(Debug)]\n'
                'struct Temperature {\n'
                '    celsius: f64,\n'
                '}\n'
                '\n'
                'impl fmt::Display for Temperature {\n'
                '    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {\n'
                '        write!(f, "{:.1}°C", self.celsius)\n'
                '    }\n'
                '}\n'
                '\n'
                'impl Default for Temperature {\n'
                '    fn default() -> Self {\n'
                '        Temperature { celsius: 20.0 }\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let mesure = Temperature { celsius: 36.6 };\n'
                '    println!("Debug : {:?}", mesure);\n'
                '    println!("Display : {}", mesure);\n'
                '\n'
                '    let ambiante = Temperature::default();\n'
                '    println!("Température par défaut : {}", ambiante);\n'
                '}',
            lineNotes: [
              LineNote(line: 3, explanation: "#[derive(Debug)] génère automatiquement l'implémentation nécessaire pour afficher Temperature avec {:?}."),
              LineNote(line: 8, explanation: "impl fmt::Display : aucun derive possible ici, il faut écrire soi-même le format d'affichage destiné à l'utilisateur final."),
              LineNote(line: 15, explanation: "impl Default : la valeur par défaut choisie n'est pas 0.0 mais 20.0, une valeur métier explicite plutôt qu'une valeur « zéro »."),
              LineNote(line: 23, explanation: "println! avec {} appelle Display (« 36.6°C ») là où {:?} à la ligne précédente aurait affiché la structure brute."),
            ],
          ),
          keyPoints: const [
            "Debug ({:?}) est pensé pour le développeur et se dérive presque toujours avec #[derive(Debug)].",
            "Display ({}) est pensé pour l'utilisateur final et doit toujours être implémenté manuellement : il n'existe pas de #[derive(Display)].",
            "Default fournit une valeur par défaut via Type::default() ; il peut être dérivé (valeurs zéro) ou implémenté manuellement pour un choix métier précis.",
          ],
          warnings: const [
            "Oublier #[derive(Debug)] rend impossible tout usage de {:?}, y compris dans des macros de test comme assert_eq! qui en ont besoin pour afficher un message d'échec clair.",
          ],
          commonMistakes: const [
            "Essayer d'utiliser #[derive(Display)] : cette macro n'existe pas dans la bibliothèque standard, contrairement à #[derive(Debug)].",
            "Confondre #[derive(Default)] (valeurs « zéro » par champ) avec un impl Default manuel qui peut choisir des valeurs métier différentes, comme ici 20.0°C.",
          ],
          devTip:
              "Dérivez Default automatiquement dès que les valeurs zéro par défaut ont un sens "
              "métier ; sinon, n'hésitez pas à l'implémenter manuellement comme ici, c'est tout "
              "aussi idiomatique et souvent plus clair qu'une valeur zéro arbitraire.",
          exerciseId: 'ex-l-9-3-2',
          correction:
              "{} appelle Display, qui n'a jamais d'implémentation par défaut : il faut soit "
              "l'implémenter manuellement, soit se rabattre sur #[derive(Debug)] et afficher avec "
              "{:?} si un rendu de débogage suffit.",
          summary:
              "Debug se dérive pour le développeur, Display s'implémente à la main pour "
              "l'utilisateur, et Default fournit une valeur de repli, dérivable ou personnalisée.",
        ),
      ],
    ),
    chapterN9C4,
  ],
);
