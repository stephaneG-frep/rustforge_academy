import '../../../../domain/models/lesson.dart';

/// Niveau 12 — chapitre complémentaire : initialisation paresseuse et synthèse.
final chapterN12C4 = Chapter(
  id: 'n12-c4',
  levelId: 'niveau-12',
  title: 'Initialiser et choisir',
  description: "Créer une valeur globale à sa première utilisation avec OnceLock et LazyLock, puis faire la synthèse des smart pointers pour choisir le bon.",
  lessons: [
    Lesson(
      id: 'l-12-4-1',
      chapterId: 'n12-c4',
      title: 'Initialisation paresseuse : OnceLock et LazyLock',
      objective: "Créer des valeurs globales calculées une seule fois, à leur première utilisation, avec LazyLock et OnceLock.",
      estimatedMinutes: 8,
      introduction:
          "Une variable static doit être initialisée par une expression constante, calculable à la compilation. Pour une table, une configuration ou une expression régulière construites à l'exécution, Rust fournit l'initialisation paresseuse.",
      explanation: const [
        "static TABLE: HashMap<…> = HashMap::new(); ne compile pas : HashMap::new n'est pas une fonction const, et l'erreur E0015 le signale. Il faut retarder la construction jusqu'à la première utilisation.",
        "LazyLock<T> (std::sync, depuis Rust 1.80) contient une closure d'initialisation. Au premier accès, la closure est exécutée et la valeur stockée ; les accès suivants renvoient directement la valeur. Grâce à Deref, on utilise CAPITALES[\"Japon\"] comme si c'était le HashMap lui-même.",
        "OnceLock<T> est une case qu'on remplit une seule fois, quand on veut. get() renvoie None tant qu'elle est vide ; get_or_init(closure) la remplit si nécessaire et renvoie la valeur ; set(valeur) échoue si elle est déjà remplie. On l'utilise quand la valeur dépend d'un élément connu seulement à l'exécution, comme un argument de ligne de commande.",
        "Ces deux types sont sûrs entre threads : si plusieurs threads accèdent en même temps à une valeur pas encore initialisée, un seul exécute l'initialisation, et les autres attendent. Leurs équivalents pour un seul thread, LazyCell et OnceCell, se trouvent dans std::cell.",
        "Avant leur arrivée dans la bibliothèque standard, on utilisait les crates lazy_static et once_cell : vous les croiserez encore souvent dans du code existant.",
      ],
      analogy:
          "LazyLock, c'est la machine à café du bureau qu'on n'allume qu'à l'arrivée du premier collègue : les suivants trouvent le café déjà prêt. OnceLock, c'est un tableau d'affichage où l'on n'a le droit d'écrire qu'une seule fois : le premier message reste, les suivants sont refusés.",
      codeExample: const CodeExample(
        caption: 'Une table construite à la première utilisation',
        code: r'''use std::collections::HashMap;
use std::sync::{LazyLock, OnceLock};

static CAPITALES: LazyLock<HashMap<&str, &str>> = LazyLock::new(|| {
    println!("(construction de la table)");
    HashMap::from([("France", "Paris"), ("Japon", "Tokyo")])
});

static CONFIG: OnceLock<String> = OnceLock::new();

fn config() -> &'static str {
    CONFIG.get_or_init(|| {
        println!("(lecture de la configuration)");
        String::from("mode=rapide")
    })
}

fn main() {
    println!("démarrage");
    println!("{}", CAPITALES["Japon"]);
    println!("{}", CAPITALES["France"]);
    println!("{}", config());
    println!("{}", config());
}''',
        lineNotes: [
          LineNote(line: 4, explanation: 'La closure n\'est exécutée qu\'au premier accès.'),
          LineNote(line: 9, explanation: 'Une case vide, qui sera remplie une seule fois.'),
          LineNote(line: 12, explanation: 'Remplit la case au premier appel, puis renvoie toujours la même valeur.'),
          LineNote(line: 19, explanation: '« démarrage » s\'affiche en premier : rien n\'a encore été construit.'),
          LineNote(line: 20, explanation: 'Premier accès : la table est construite, puis Tokyo s\'affiche.'),
          LineNote(line: 21, explanation: 'La table existe déjà : Paris s\'affiche directement.'),
          LineNote(line: 23, explanation: 'La configuration n\'est lue qu\'une fois : seul « mode=rapide » s\'affiche ici.'),
        ],
      ),
      keyPoints: const [
        "Une static doit avoir une valeur constante ; LazyLock et OnceLock lèvent cette limite.",
        "LazyLock exécute sa closure au premier accès, puis garde la valeur.",
        "OnceLock se remplit une seule fois, avec get_or_init ou set, au moment choisi.",
        "Les deux sont sûrs entre threads ; LazyCell et OnceCell sont leurs versions mono-thread.",
      ],
      warnings: const [
        "Si la closure d'un LazyLock panique, la valeur est « empoisonnée » : tous les accès suivants paniqueront aussi. Évitez les initialisations qui peuvent échouer, ou gérez l'erreur dans la closure.",
      ],
      commonMistakes: const [
        "Abuser des variables globales : une valeur passée en paramètre reste plus simple à tester. Réservez-les aux données réellement uniques et immuables.",
        "Croire que OnceLock::set remplace la valeur : il échoue, avec Err, si la case est déjà remplie.",
        "Utiliser OnceCell dans une static : il n'est pas Sync, le compilateur le refuse. Il faut OnceLock.",
      ],
      devTip:
          "Les expressions régulières de la crate regex sont un cas d'usage typique : leur compilation est coûteuse, on la fait une seule fois avec static RE: LazyLock<Regex> = LazyLock::new(|| Regex::new(…).unwrap());.",
      exerciseId: 'ex-l-12-4-1',
      correction:
          "La case est vide au départ : get() renvoie None. Le premier get_or_init la remplit avec « Ada » ; le second la trouve remplie et renvoie aussi « Ada », sans exécuter sa closure. set échoue enfin, car la case est déjà remplie : is_ok() vaut false.",
      summary:
          "LazyLock construit une valeur globale à son premier accès, OnceLock la laisse remplir une seule fois au moment voulu. Tous deux sont sûrs entre threads et remplacent les crates lazy_static et once_cell.",
    ),
    Lesson(
      id: 'l-12-4-2',
      chapterId: 'n12-c4',
      title: 'Choisir le bon smart pointer',
      objective: "Choisir entre Box, Rc, Arc, Cell, RefCell et Mutex à partir de deux questions : qui possède la valeur, et qui peut la modifier ?",
      estimatedMinutes: 8,
      introduction:
          "Box, Rc, Arc, Cell, RefCell, Mutex… Ces types se combinent, et il est facile de s'y perdre. Deux questions suffisent pourtant à choisir : combien de propriétaires, et faut-il modifier la valeur à travers un partage ?",
      explanation: const [
        "Un seul propriétaire : Box<T>. On l'utilise pour les types récursifs (arbres, listes), pour une très grosse valeur qu'on ne veut pas copier sur la pile, ou pour un objet trait (Box<dyn Trait>). Box ne change rien aux règles d'emprunt : &mut sur la Box permet de modifier.",
        "Plusieurs propriétaires dans un seul thread : Rc<T>. Plusieurs propriétaires répartis entre threads : Arc<T>, un peu plus coûteux car son compteur est atomique. Rc et Arc ne donnent qu'un accès en lecture à la valeur partagée.",
        "Pour modifier une valeur partagée, il faut la mutabilité interne. Dans un seul thread : Cell<T> pour les petits types Copy, qu'on remplace en bloc avec get et set ; RefCell<T> pour les autres, avec borrow et borrow_mut vérifiés à l'exécution. Entre threads : Mutex<T>, ou RwLock<T> si les lectures dominent, ou un type atomique pour un simple compteur.",
        "Les combinaisons courantes en découlent : Rc<RefCell<T>> pour une donnée partagée et modifiable dans un thread, Arc<Mutex<T>> pour la même chose entre threads. Le compilateur empêche de se tromper : Rc et RefCell ne sont pas Send ou Sync, et ne peuvent donc pas passer dans un autre thread.",
        "Si une référence ordinaire (&T ou &mut T) suffit, elle reste le meilleur choix : aucun coût, et des garanties vérifiées à la compilation. Les smart pointers répondent à des besoins que les références ne couvrent pas.",
      ],
      analogy:
          "Box, c'est votre voiture personnelle. Rc, c'est une voiture partagée entre colocataires, qu'on peut tous regarder mais pas modifier ; avec RefCell, il y a un carnet pour réserver le droit de la modifier. Arc avec un Mutex, c'est une voiture de flotte d'entreprise avec une boîte à clés : plusieurs services y ont droit, mais une seule personne la conduit à la fois.",
      codeExample: const CodeExample(
        caption: 'Chaque smart pointer dans son rôle',
        code: r'''use std::cell::{Cell, RefCell};
use std::rc::Rc;
use std::sync::{Arc, Mutex};
use std::thread;

enum Arbre {
    Feuille(i32),
    Noeud(Box<Arbre>, Box<Arbre>),
}

fn somme(a: &Arbre) -> i32 {
    match a {
        Arbre::Feuille(v) => *v,
        Arbre::Noeud(g, d) => somme(g) + somme(d),
    }
}

fn main() {
    let arbre = Arbre::Noeud(Box::new(Arbre::Feuille(1)), Box::new(Arbre::Feuille(2)));
    println!("somme : {}", somme(&arbre));

    let journal = Rc::new(RefCell::new(Vec::new()));
    let copie = Rc::clone(&journal);
    copie.borrow_mut().push("connexion");
    println!("{:?} ({} propriétaires)", journal.borrow(), Rc::strong_count(&journal));

    let appels = Cell::new(0);
    appels.set(appels.get() + 1);
    println!("appels : {}", appels.get());

    let total = Arc::new(Mutex::new(0));
    let t = {
        let total = Arc::clone(&total);
        thread::spawn(move || *total.lock().unwrap() += 5)
    };
    t.join().unwrap();
    println!("total : {}", total.lock().unwrap());
}''',
        lineNotes: [
          LineNote(line: 8, explanation: 'Box : un type récursif, un seul propriétaire.'),
          LineNote(line: 20, explanation: 'Affiche « somme : 3 ».'),
          LineNote(line: 22, explanation: 'Rc<RefCell<…>> : partagé et modifiable, dans un seul thread.'),
          LineNote(line: 25, explanation: 'Affiche ["connexion"] (2 propriétaires).'),
          LineNote(line: 27, explanation: 'Cell : un petit compteur Copy, remplacé en bloc.'),
          LineNote(line: 31, explanation: 'Arc<Mutex<…>> : partagé et modifiable entre threads.'),
          LineNote(line: 37, explanation: 'Affiche « total : 5 ».'),
        ],
      ),
      diagram: r'''                     un seul thread        plusieurs threads
                     ------------------    ------------------
1 propriétaire       Box<T>                Box<T>
N propriétaires      Rc<T>                 Arc<T>

modifier un partage
  petit type Copy    Cell<T>               AtomicU32, AtomicBool...
  autre type         RefCell<T>            Mutex<T> / RwLock<T>

combinaison type     Rc<RefCell<T>>        Arc<Mutex<T>>''',
      keyPoints: const [
        "Un propriétaire : Box. Plusieurs : Rc dans un thread, Arc entre threads.",
        "Modifier une valeur partagée : Cell ou RefCell dans un thread, Mutex, RwLock ou un atomique entre threads.",
        "Rc<RefCell<T>> et Arc<Mutex<T>> sont les deux combinaisons courantes.",
        "Si une simple référence suffit, c'est elle qu'il faut utiliser.",
      ],
      warnings: const [
        "RefCell déplace la vérification des emprunts à l'exécution : un double borrow_mut provoque une panique, pas une erreur de compilation. Gardez ses emprunts les plus courts possible.",
      ],
      commonMistakes: const [
        "Utiliser Arc<Mutex<T>> partout « pour être tranquille », même dans un programme à un seul thread : c'est plus lent et plus verbeux que nécessaire.",
        "Mettre un Rc dans un thread::spawn : le compilateur refuse, car Rc n'est pas Send. Il faut Arc.",
        "Créer des cycles de Rc, par exemple un parent et un enfant qui se référencent mutuellement : la mémoire n'est jamais libérée. L'un des deux liens doit être un Weak.",
      ],
      devTip:
          "Avant d'ajouter un Rc<RefCell<T>>, demandez-vous si une structure avec un propriétaire unique et des index (un Vec de nœuds, et des usize pour les liens) ne suffirait pas. C'est souvent plus simple, et sans risque de panique à l'exécution.",
      exerciseId: 'ex-l-12-4-2',
      correction:
          "Plusieurs threads partagent le cache : il faut un Arc. Chacun doit pouvoir le modifier : il faut un Mutex. D'où Arc<Mutex<HashMap<String, String>>>.",
      summary:
          "Le choix d'un smart pointer découle de deux questions : combien de propriétaires (Box, Rc, Arc), et faut-il modifier à travers le partage (Cell, RefCell, Mutex, RwLock, atomiques) ? Une référence simple reste préférable quand elle suffit.",
    ),
  ],
);
