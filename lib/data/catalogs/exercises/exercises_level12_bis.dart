import '../../../domain/models/exercise.dart';

/// Exercices d'entraînement supplémentaires du niveau 12 (2 par leçon).
final exercisesLevel12Bis = <Exercise>[
  // l-12-1-1 — Box<T>
  Exercise(
    id: 'ex-l-12-1-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-12',
    lessonId: 'l-12-1-1',
    title: "Un type récursif de taille infinie",
    prompt: "Ce code ne compile pas. Trouvez l'erreur et corrigez-la.",
    codeSnippet: r'''enum Liste {
    Element(i32, Liste),
    Vide,
}''',
    correctAnswer: "Le type Liste se contient lui-même : sa taille serait infinie (error[E0072]: recursive type `Liste` has infinite size). Il faut une indirection : Element(i32, Box<Liste>).",
    explanation: "Box<Liste> a une taille fixe (un pointeur), quelle que soit la longueur de la liste.",
    detailedCorrection:
        "Pour réserver de la place sur la pile, le compilateur doit connaître la taille de chaque type. Une Liste contenant directement une Liste contiendrait une Liste, et ainsi de suite : la taille ne peut pas être calculée. Box<Liste> stocke l'élément suivant sur le tas et ne garde qu'un pointeur dans la variante : la taille d'une Liste devient i32 + un pointeur. On construit alors Liste::Element(1, Box::new(Liste::Vide)).",
  ),
  Exercise(
    id: 'ex-l-12-1-1-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-12',
    lessonId: 'l-12-1-1',
    title: "Quand utiliser Box ?",
    prompt: "Dans laquelle de ces situations Box<T> est-il le bon outil ?",
    choices: const [
      "Stocker des valeurs de types différents implémentant un même trait, dans un Vec<Box<dyn Forme>>",
      "Partager une même valeur entre plusieurs propriétaires",
      "Modifier une valeur à travers une référence immuable",
      "Accélérer l'accès à un petit entier",
    ],
    correctAnswer: "Stocker des valeurs de types différents implémentant un même trait, dans un Vec<Box<dyn Forme>>",
    explanation: "Box sert aux types de taille inconnue à la compilation : objets de trait, types récursifs, très grosses valeurs à déplacer.",
    detailedCorrection:
        "Un Vec exige des éléments de même taille : Box<dyn Forme> en a une (un pointeur large), quel que soit le type concret. Box a un seul propriétaire : pour partager, il faut Rc ou Arc. Pour modifier à travers une référence immuable, c'est RefCell ou Cell. Et mettre un petit entier sur le tas le ralentit plutôt : il faut une allocation, puis un déréférencement à chaque accès.",
  ),

  // l-12-1-2 — Deref et Drop
  Exercise(
    id: 'ex-l-12-1-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-12',
    lessonId: 'l-12-1-2',
    title: "L'ordre des Drop",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''struct Bruyant(&'static str);

impl Drop for Bruyant {
    fn drop(&mut self) {
        println!("libère {}", self.0);
    }
}

fn main() {
    let _a = Bruyant("a");
    let b = Bruyant("b");
    let _c = Bruyant("c");
    drop(b);
    println!("fin de main");
}''',
    correctAnswer: "libère b\nfin de main\nlibère c\nlibère a",
    explanation: "drop(b) libère b tout de suite ; à la fin de main, les variables restantes sont libérées dans l'ordre inverse de leur déclaration.",
    detailedCorrection:
        "std::mem::drop prend b par valeur : b est déplacé dans drop, et son destructeur s'exécute aussitôt (« libère b »). Ensuite s'affiche « fin de main ». À la sortie de la portée, Rust libère les variables encore vivantes dans l'ordre inverse de leur création : _c d'abord, puis _a. Attention, un nom _ seul (let _ = Bruyant(\"x\")) libérerait la valeur immédiatement, alors que _a la garde bien jusqu'à la fin.",
  ),
  Exercise(
    id: 'ex-l-12-1-2-c',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-12',
    lessonId: 'l-12-1-2',
    title: "Appeler drop soi-même",
    prompt: "Ce code ne compile pas. Trouvez l'erreur.",
    codeSnippet: r'''struct Connexion;

impl Drop for Connexion {
    fn drop(&mut self) {
        println!("connexion fermée");
    }
}

fn main() {
    let c = Connexion;
    c.drop();
    println!("suite");
}''',
    correctAnswer: "On ne peut pas appeler la méthode Drop::drop directement (error[E0040]: explicit use of destructor method). Il faut écrire drop(c), c'est-à-dire std::mem::drop.",
    explanation: "Rust appellerait sinon le destructeur deux fois : une fois à la main, une fois en fin de portée.",
    detailedCorrection:
        "La méthode drop du trait Drop est réservée au compilateur, qui l'appelle automatiquement en fin de portée. L'autoriser à la main provoquerait une double libération. La fonction std::mem::drop(c), elle, prend c par valeur : c est déplacé et ne sera plus libéré en fin de main. Le programme affiche alors « connexion fermée » puis « suite ».",
  ),

  // l-12-2-1 — Rc et Arc
  Exercise(
    id: 'ex-l-12-2-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-12',
    lessonId: 'l-12-2-1',
    title: "Que copie Rc::clone ?",
    prompt: "Avec let a = Rc::new(vec![0u8; 1_000_000]);, que fait let b = Rc::clone(&a); ?",
    choices: const [
      "Il incrémente un compteur et crée un nouveau pointeur vers les mêmes données",
      "Il copie le million d'octets dans une nouvelle allocation",
      "Il déplace les données de a vers b, a devient inutilisable",
      "Il crée une référence &Vec<u8> vers les données de a",
    ],
    correctAnswer: "Il incrémente un compteur et crée un nouveau pointeur vers les mêmes données",
    explanation: "Rc::clone est peu coûteux : seul le compteur de références change, les données ne sont pas copiées.",
    detailedCorrection:
        "a et b pointent vers la même allocation, et Rc::strong_count(&a) vaut maintenant 2. Les données ne seront libérées que lorsque le dernier Rc sera détruit. On préfère écrire Rc::clone(&a) plutôt que a.clone() justement pour montrer au lecteur que ce clone-là est bon marché, contrairement à un clone profond.",
  ),
  Exercise(
    id: 'ex-l-12-2-1-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-12',
    lessonId: 'l-12-2-1',
    title: "Modifier à travers un Rc",
    prompt: "Vrai ou faux ? Avec let r = Rc::new(String::from(\"a\"));, on peut écrire r.push_str(\"b\"); pour modifier la chaîne partagée.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "Rc ne donne qu'un accès en lecture : plusieurs propriétaires ne peuvent pas modifier la donnée librement.",
    detailedCorrection:
        "C'est faux. Rc<T> implémente Deref, mais pas DerefMut : r.push_str(...) ne compile pas (cannot borrow data in an `Rc` as mutable). Si plusieurs propriétaires pouvaient modifier la donnée, les règles d'emprunt seraient contournées. Pour une donnée partagée et modifiable, on combine Rc avec RefCell : Rc<RefCell<String>>, puis r.borrow_mut().push_str(\"b\").",
  ),

  // l-12-2-2 — RefCell
  Exercise(
    id: 'ex-l-12-2-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-12',
    lessonId: 'l-12-2-2',
    title: "Une liste partagée et modifiable",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use std::cell::RefCell;
use std::rc::Rc;

fn main() {
    let journal = Rc::new(RefCell::new(Vec::new()));
    let module_a = Rc::clone(&journal);
    let module_b = Rc::clone(&journal);
    module_a.borrow_mut().push("a démarre");
    module_b.borrow_mut().push("b démarre");
    println!("{:?} ({})", journal.borrow(), Rc::strong_count(&journal));
}''',
    correctAnswer: "[\"a démarre\", \"b démarre\"] (3)",
    explanation: "Les trois Rc pointent vers le même RefCell : chaque push est visible par tous, et le compteur vaut 3.",
    detailedCorrection:
        "journal, module_a et module_b partagent un seul Vec, enveloppé dans un RefCell. Chaque borrow_mut() est un emprunt mutable temporaire, relâché à la fin de l'instruction : les deux push s'enchaînent sans conflit. journal.borrow() montre donc les deux entrées ; {:?} affiche les &str entre guillemets. Rc::strong_count vaut 3, un par Rc vivant.",
  ),
  Exercise(
    id: 'ex-l-12-2-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-12',
    lessonId: 'l-12-2-2',
    title: "Deux emprunts mutables d'un RefCell",
    prompt: "Vrai ou faux ? Garder deux borrow_mut() actifs en même temps sur le même RefCell compile, mais fait paniquer le programme à l'exécution.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Vrai',
    explanation: "RefCell vérifie les règles d'emprunt à l'exécution, et non à la compilation.",
    detailedCorrection:
        "C'est vrai. Le compilateur voit seulement deux appels de méthode sur une référence immuable : rien à refuser. À l'exécution, RefCell compte les emprunts actifs ; le second borrow_mut() trouve un emprunt mutable en cours et panique (already borrowed: BorrowMutError). Pour éviter la panique, on limite la durée des emprunts, ou on utilise try_borrow_mut(), qui renvoie un Result.",
  ),

  // l-12-3-1 — Arc entre threads
  Exercise(
    id: 'ex-l-12-3-1-b',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-12',
    lessonId: 'l-12-3-1',
    title: "Rc cannot be sent between threads safely",
    prompt: "Le compilateur affiche error[E0277]: `Rc<Vec<i32>>` cannot be sent between threads safely. Expliquez pourquoi, et comment corriger.",
    codeSnippet: r'''use std::rc::Rc;
use std::thread;

fn main() {
    let donnees = Rc::new(vec![1, 2, 3]);
    let copie = Rc::clone(&donnees);
    let h = thread::spawn(move || println!("{:?}", copie));
    h.join().unwrap();
}''',
    correctAnswer: "Le compteur de Rc n'est pas atomique : deux threads qui le modifient en même temps pourraient le corrompre. Rc n'implémente donc pas Send. Il faut utiliser Arc (std::sync::Arc) et Arc::clone.",
    explanation: "Arc fait la même chose que Rc, avec un compteur atomique, sûr entre threads.",
    detailedCorrection:
        "thread::spawn exige que la closure et tout ce qu'elle capture implémentent Send. Rc met à jour son compteur sans synchronisation : si copie était libérée dans le thread pendant que main clone donnees, le compteur pourrait devenir faux, et la mémoire être libérée trop tôt. Le compilateur l'interdit. Arc utilise des opérations atomiques, un peu plus coûteuses : en remplaçant Rc par Arc, le code compile et affiche [1, 2, 3].",
  ),
  Exercise(
    id: 'ex-l-12-3-1-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-12',
    lessonId: 'l-12-3-1',
    title: "Compter les Arc",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use std::sync::Arc;
use std::thread;

fn main() {
    let config = Arc::new(String::from("prod"));
    let mut handles = Vec::new();
    for _ in 0..3 {
        let c = Arc::clone(&config);
        handles.push(thread::spawn(move || c.len()));
    }
    let total: usize = handles.into_iter().map(|h| h.join().unwrap()).sum();
    println!("total : {}", total);
    println!("après : {}", Arc::strong_count(&config));
}''',
    correctAnswer: "total : 12\naprès : 1",
    explanation: "Chaque thread lit 4 caractères (4 × 3 = 12) ; une fois les threads terminés, leurs clones sont détruits, et il ne reste que config.",
    detailedCorrection:
        "Avant les join, le nombre de clones encore vivants dépend de l'avancement des threads : on ne peut pas le prédire. Chaque thread renvoie c.len(), soit 4 pour « prod », et la somme vaut 12. Un thread terminé a détruit sa closure, donc son Arc : après tous les join, seul config reste, et strong_count vaut 1.",
  ),

  // l-12-3-2 — Cell
  Exercise(
    id: 'ex-l-12-3-2-b',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-12',
    lessonId: 'l-12-3-2',
    title: "Un compteur dans une Cell",
    prompt: "Quelle est la sortie exacte de ce programme ?",
    codeSnippet: r'''use std::cell::Cell;

struct Page {
    vues: Cell<u32>,
}

impl Page {
    fn afficher(&self) {
        self.vues.set(self.vues.get() + 1);
    }
}

fn main() {
    let p = Page { vues: Cell::new(0) };
    p.afficher();
    p.afficher();
    p.afficher();
    println!("{}", p.vues.get());
}''',
    correctAnswer: "3",
    explanation: "Cell permet de modifier vues à travers &self : chaque appel lit la valeur, puis en écrit une nouvelle.",
    detailedCorrection:
        "afficher ne prend que &self, et p n'est même pas déclaré mut. Pourtant le compteur change : c'est la mutabilité intérieure. Cell ne prête jamais de référence vers son contenu ; elle copie la valeur avec get() et la remplace avec set(). Aucune règle d'emprunt ne peut donc être violée, et aucune vérification n'est nécessaire à l'exécution. Après trois appels, vues vaut 3.",
  ),
  Exercise(
    id: 'ex-l-12-3-2-c',
    type: ExerciseType.qcm,
    levelId: 'niveau-12',
    lessonId: 'l-12-3-2',
    title: "Cell<String> et get()",
    prompt: "Avec let nom = Cell::new(String::from(\"Ada\"));, l'appel nom.get() ne compile pas. Pourquoi ?",
    choices: const [
      "get() copie la valeur, ce qui exige T: Copy ; String n'est pas Copy",
      "Une Cell ne peut contenir que des entiers",
      "Il faut d'abord appeler nom.borrow()",
      "nom doit être déclarée let mut",
    ],
    correctAnswer: "get() copie la valeur, ce qui exige T: Copy ; String n'est pas Copy",
    explanation: "Pour un type non Copy, on utilise replace() ou take() sur la Cell, ou un RefCell.",
    detailedCorrection:
        "Cell::get renvoie une copie du contenu : elle n'existe que pour T: Copy. Une Cell<String> reste possible, mais on y accède autrement : nom.replace(String::from(\"Bob\")) renvoie l'ancienne valeur, et nom.take() la récupère en laissant une chaîne vide. Pour lire une String sans la retirer, RefCell<String> et son borrow() sont plus pratiques. Cell n'a pas de borrow(), et n'a pas besoin de mut.",
  ),
];
