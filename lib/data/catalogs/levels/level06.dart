import '../../../domain/models/lesson.dart';

final level06 = LearningLevel(
  id: 'niveau-6',
  index: 6,
  title: 'Structures et enums',
  subtitle: 'Modéliser ses propres types avec struct et enum, et les manipuler avec le pattern matching.',
  chapters: [
    Chapter(
      id: 'n6-c1',
      levelId: 'niveau-6',
      title: 'Les structures (struct)',
      description: 'Regrouper des données liées, ajouter des méthodes et des fonctions associées.',
      lessons: [
        Lesson(
          id: 'l-6-1-1',
          chapterId: 'n6-c1',
          title: 'Les structures et les tuple structs',
          objective: 'Définir une struct classique et une tuple struct, et créer des instances.',
          estimatedMinutes: 7,
          introduction:
              'Une struct permet de regrouper plusieurs données liées sous un seul type '
              'personnalisé, nommé.',
          explanation: const [
            'La forme la plus courante est la struct à champs nommés : `struct Utilisateur { '
                'nom: String, age: u32 }`. Chaque champ a un nom et un type, comme les colonnes '
                'd\'une fiche.',
            'On crée une instance en listant les valeurs de chaque champ : `Utilisateur { nom: '
                'String::from("Alice"), age: 30 }`. On accède ensuite aux champs avec la '
                'notation pointée : `utilisateur.age`.',
            'Rust propose aussi les tuple structs : des structs dont les champs n\'ont pas de nom, '
                'seulement une position, comme `struct Point(f64, f64);`. On y accède par index : '
                '`point.0`, `point.1`. Elles sont utiles quand les noms de champs n\'apportent rien.',
            'Enfin, les unit structs comme `struct Marqueur;` n\'ont aucune donnée : elles servent '
                'surtout à représenter un concept ou à implémenter un trait sans stocker d\'état.',
          ],
          analogy:
              'Une struct à champs nommés est comme une fiche de renseignements avec des cases '
              'étiquetées (Nom : ..., Âge : ...) ; une tuple struct est comme une boîte avec des '
              'compartiments numérotés, sans étiquette.',
          codeExample: const CodeExample(
            caption: 'Struct classique et tuple struct',
            code: 'struct Utilisateur {\n'
                '    nom: String,\n'
                '    age: u32,\n'
                '}\n'
                '\n'
                'struct Point(f64, f64);\n'
                '\n'
                'fn main() {\n'
                '    let alice = Utilisateur {\n'
                '        nom: String::from("Alice"),\n'
                '        age: 30,\n'
                '    };\n'
                '    let origine = Point(0.0, 0.0);\n'
                '\n'
                '    println!("{} a {} ans", alice.nom, alice.age);\n'
                '    println!("Point : ({}, {})", origine.0, origine.1);\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: 'Déclare une struct à champs nommés : nom et age.'),
              LineNote(line: 6, explanation: 'Tuple struct : deux champs positionnels sans nom, de type f64.'),
              LineNote(line: 9, explanation: 'Instanciation par accolades : chaque champ nommé reçoit sa valeur.'),
              LineNote(line: 13, explanation: 'Instanciation d\'une tuple struct par parenthèses, comme un appel de fonction.'),
              LineNote(line: 15, explanation: 'Accès aux champs nommés avec la notation pointée .nom, .age.'),
            ],
          ),
          keyPoints: const [
            'Une struct à champs nommés regroupe des données sous des noms explicites.',
            'Une tuple struct regroupe des données sans nommer les champs, accessibles par index (.0, .1...).',
            'On instancie une struct en listant toutes ses valeurs ; Rust n\'a pas de champs « par défaut » implicites.',
          ],
          warnings: const [
            'Tous les champs doivent être fournis à la création (sauf usage explicite de '
                'Default::default() ou de la syntaxe de mise à jour ..autre).',
          ],
          commonMistakes: const [
            'Oublier que les champs d\'une struct sont privés par défaut hors du module : ils ne '
                'sont visibles dans un autre module que si la struct et ses champs sont marqués pub.',
            'Confondre tuple struct et tuple simple : `struct Point(f64, f64);` crée un nouveau '
                'type, différent d\'un tuple (f64, f64) même si la forme se ressemble.',
          ],
          devTip:
              'Préférez les champs nommés dès que la struct a plus de deux champs : le code reste '
              'lisible même des mois plus tard, contrairement à des .0, .1, .2 qui perdent leur sens.',
          exerciseId: 'ex-l-6-1-1',
          correction:
              'La bonne réponse distingue l\'accès par nom (.nom, .age) d\'une struct classique de '
              'l\'accès par position (.0, .1) d\'une tuple struct : les deux créent des types '
              'distincts, différents d\'un simple tuple anonyme.',
          summary:
              'Une struct à champs nommés regroupe des données étiquetées ; une tuple struct les '
              'regroupe par position, sans nom.',
        ),
        Lesson(
          id: 'l-6-1-2',
          chapterId: 'n6-c1',
          title: 'Méthodes, impl et fonctions associées',
          objective: 'Ajouter des méthodes à une struct via un bloc impl, et distinguer méthodes et fonctions associées.',
          estimatedMinutes: 8,
          introduction:
              'Le bloc `impl` permet d\'attacher des comportements (fonctions) à une struct, '
              'transformant de simples données en un vrai type avec des capacités.',
          explanation: const [
            'Une méthode est une fonction définie dans un bloc `impl NomDeLaStruct { ... }` qui '
                'prend `&self` (ou `&mut self`, ou `self`) comme premier paramètre, représentant '
                'l\'instance sur laquelle elle est appelée.',
            '`&self` emprunte l\'instance en lecture seule, `&mut self` l\'emprunte en écriture '
                '(pour la modifier), et `self` (sans référence) en prend possession — ce dernier '
                'cas est plus rare et consomme l\'instance.',
            'Une fonction associée est définie dans le même bloc `impl` mais ne prend pas `self` : '
                'elle est appelée avec `NomDeLaStruct::fonction(...)`. Le cas le plus fréquent est '
                'une fonction `new` qui construit et retourne une instance, jouant le rôle de '
                'constructeur (par convention, pas par obligation du langage).',
            'On peut avoir plusieurs blocs `impl` pour la même struct, et un bloc `impl` peut '
                'contenir autant de méthodes et de fonctions associées que nécessaire.',
          ],
          analogy:
              'La struct est le plan d\'un appareil ; le bloc impl est la notice qui décrit ce que '
              'l\'appareil sait faire (ses méthodes) et comment le fabriquer neuf (ses fonctions '
              'associées, comme new).',
          codeExample: const CodeExample(
            caption: 'Méthodes et fonction associée pour un Rectangle',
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
                '    let mut r = Rectangle::new(3.0, 4.0);\n'
                '    println!("Aire : {}", r.aire());\n'
                '    r.agrandir(2.0);\n'
                '    println!("Nouvelle aire : {}", r.aire());\n'
                '}',
            lineNotes: [
              LineNote(line: 7, explanation: 'Fonction associée (pas de self) : constructeur par convention, appelé via Rectangle::new(...).'),
              LineNote(line: 11, explanation: 'Méthode avec &self : emprunte l\'instance en lecture seule pour calculer l\'aire.'),
              LineNote(line: 15, explanation: 'Méthode avec &mut self : emprunte l\'instance en écriture pour la modifier.'),
              LineNote(line: 22, explanation: 'Appel d\'une fonction associée avec :: sur le type, pas sur une instance.'),
            ],
          ),
          keyPoints: const [
            'Un bloc impl attache des méthodes et fonctions associées à une struct.',
            '&self lit l\'instance, &mut self la modifie, self (sans référence) la consomme.',
            'Une fonction associée (sans self) s\'appelle avec :: (ex. Rectangle::new(...)) ; une méthode s\'appelle avec . sur une instance.',
          ],
          warnings: const [
            'Pour appeler une méthode &mut self, l\'instance doit elle-même être déclarée mut.',
          ],
          commonMistakes: const [
            'Oublier &mut self dans la signature alors que la méthode modifie un champ : le '
                'compilateur refuse la modification.',
            'Appeler une fonction associée comme une méthode (r.new(...)) au lieu de '
                'Rectangle::new(...) : new n\'a pas de self, donc pas de point d\'appel sur une instance.',
          ],
          devTip:
              'Nommez systématiquement votre constructeur new quand c\'est pertinent : c\'est la '
              'convention de tout l\'écosystème Rust, et les autres développeurs (et les outils) '
              's\'y attendent.',
          exerciseId: 'ex-l-6-1-2',
          correction:
              'new() initialise valeur à 0, puis deux appels à incrementer ajoutent 3 puis 4, soit '
              '0 + 3 + 4 = 7 : chaque appel modifie l\'instance via &mut self, en s\'accumulant.',
          summary:
              'impl attache des méthodes (avec self) et des fonctions associées (sans self, comme '
              'new) à une struct.',
        ),
      ],
    ),
    Chapter(
      id: 'n6-c2',
      levelId: 'niveau-6',
      title: 'Les énumérations et le pattern matching',
      description: 'Modéliser un choix entre plusieurs variantes et le traiter avec match.',
      lessons: [
        Lesson(
          id: 'l-6-2-1',
          chapterId: 'n6-c2',
          title: 'Les énumérations et Option<T>',
          objective: 'Définir un enum avec des variantes (avec ou sans données) et comprendre Option<T> comme enum standard.',
          estimatedMinutes: 8,
          introduction:
              'Un enum définit un type qui ne peut prendre qu\'une valeur parmi un ensemble fini '
              'de variantes, chacune pouvant transporter ses propres données.',
          explanation: const [
            'La syntaxe de base : `enum Direction { Nord, Sud, Est, Ouest }`. Une variable de '
                'type Direction ne peut valoir qu\'une seule de ces quatre variantes à la fois.',
            'Contrairement à beaucoup de langages, les variantes d\'un enum Rust peuvent '
                'transporter des données différentes : `enum Message { Quitter, Deplacer { x: '
                'i32, y: i32 }, Ecrire(String) }`. Chaque variante a sa propre « forme ».',
            'Option<T> est l\'enum le plus utilisé de la bibliothèque standard : `enum Option<T> '
                '{ Some(T), None }`. Il remplace l\'idée de « valeur nulle » présente dans d\'autres '
                'langages : au lieu qu\'une valeur puisse être null n\'importe où, Rust oblige à '
                'exprimer explicitement l\'absence de valeur via Option.',
            'Comme Option est utilisé partout, il est directement disponible sans import, avec '
                'Some et None accessibles sans préfixe.',
          ],
          analogy:
              'Un enum est comme un interrupteur à plusieurs positions bien définies (feu '
              'tricolore : Rouge, Orange, Vert) — impossible d\'être « entre deux » positions. '
              'Option<T> est comme une boîte qui soit contient un objet (Some), soit est vide '
              '(None), mais qui existe toujours : on ne peut pas « oublier » de vérifier si elle '
              'est vide.',
          codeExample: const CodeExample(
            caption: 'Un enum avec données et Option<T>',
            code: 'enum Message {\n'
                '    Quitter,\n'
                '    Deplacer { x: i32, y: i32 },\n'
                '    Ecrire(String),\n'
                '}\n'
                '\n'
                'fn chercher_index(valeurs: &[i32], cible: i32) -> Option<usize> {\n'
                '    for (i, &v) in valeurs.iter().enumerate() {\n'
                '        if v == cible {\n'
                '            return Some(i);\n'
                '        }\n'
                '    }\n'
                '    None\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let m = Message::Ecrire(String::from("bonjour"));\n'
                '    let resultat = chercher_index(&[10, 20, 30], 20);\n'
                '    println!("Trouvé ? {}", resultat.is_some());\n'
                '}',
            lineNotes: [
              LineNote(line: 3, explanation: 'Cette variante transporte des champs nommés, comme une mini struct.'),
              LineNote(line: 4, explanation: 'Cette variante transporte une seule donnée positionnelle (comme une tuple struct).'),
              LineNote(line: 10, explanation: 'Some(i) enveloppe la valeur trouvée.'),
              LineNote(line: 13, explanation: 'None indique explicitement l\'absence de résultat, sans valeur nulle implicite.'),
            ],
          ),
          keyPoints: const [
            'Un enum regroupe un ensemble fini de variantes ; une valeur ne peut être qu\'une seule variante à la fois.',
            'Les variantes peuvent transporter des données : rien, un tuple de valeurs, ou des champs nommés.',
            'Option<T> = Some(T) | None remplace la notion de valeur nulle par un choix explicite, vérifié à la compilation.',
          ],
          warnings: const [
            'Il n\'existe pas de null en Rust : une valeur potentiellement absente doit être '
                'modélisée avec Option<T>, sinon le compilateur garantit qu\'elle existe toujours.',
          ],
          commonMistakes: const [
            'Essayer d\'utiliser une valeur Option<T> directement comme un T (par exemple '
                'l\'additionner) : il faut d\'abord « l\'extraire » (par match, unwrap, ou une méthode dédiée).',
            'Créer un enum « à la main » pour représenter une absence de valeur (ex. un champ '
                'optionnel avec -1) alors qu\'Option<T> fait exactement ce travail, en plus sûr.',
          ],
          devTip:
              'Dès qu\'une fonction « peut ne pas trouver » ou « peut ne pas avoir » quelque '
              'chose, pensez immédiatement à Option<T> plutôt qu\'à une valeur sentinelle (-1, '
              'chaîne vide, etc.).',
          exerciseId: 'ex-l-6-2-1',
          correction:
              'i32 n\'est pas un type nullable : seule une valeur de type Option<i32> peut valoir '
              'None. Une variable i32 est toujours un vrai nombre, initialisé avant d\'être lue.',
          summary:
              'Un enum modélise un choix parmi plusieurs variantes, éventuellement porteuses de '
              'données ; Option<T> est l\'enum standard pour représenter une valeur potentiellement absente.',
        ),
        Lesson(
          id: 'l-6-2-2',
          chapterId: 'n6-c2',
          title: 'Le pattern matching et la déstructuration',
          objective: 'Utiliser match pour traiter toutes les variantes d\'un enum, et déstructurer structs/enums pour extraire leurs données.',
          estimatedMinutes: 9,
          introduction:
              'match est l\'outil central de Rust pour réagir différemment selon la forme exacte '
              'd\'une valeur, tout en garantissant qu\'aucun cas n\'est oublié.',
          explanation: const [
            'match compare une valeur à une série de motifs (patterns) et exécute le premier '
                'bloc qui correspond. Le compilateur exige que match soit exhaustif : tous les cas '
                'possibles doivent être couverts, sinon la compilation échoue — c\'est une garantie '
                'forte contre les oublis.',
            'match permet aussi de déstructurer : extraire directement les données transportées '
                'par une variante. `Message::Deplacer { x, y } => ...` lie x et y aux champs de la '
                'variante ; `Message::Ecrire(texte) => ...` lie texte au contenu.',
            'Le même principe de déstructuration fonctionne sur les structs, indépendamment de '
                'match : `let Point { x, y } = mon_point;` extrait x et y en une seule ligne, '
                'plutôt que d\'écrire mon_point.x puis mon_point.y séparément.',
            'Le joker `_` capture « tout le reste » sans lier de nom, utile quand on ne '
                's\'intéresse qu\'à certains cas. `if let` est une forme allégée de match, pratique '
                'quand un seul motif nous intéresse et qu\'on ignore les autres.',
          ],
          analogy:
              'match est comme un tri postal exhaustif : chaque colis (valeur) doit '
              'obligatoirement partir dans un casier prévu (un bras du match) ; il est impossible '
              'qu\'un colis reste « sans destination », le système vous forcerait à créer un casier '
              'pour lui.',
          codeExample: const CodeExample(
            caption: 'match exhaustif avec déstructuration',
            code: 'enum Message {\n'
                '    Quitter,\n'
                '    Deplacer { x: i32, y: i32 },\n'
                '    Ecrire(String),\n'
                '}\n'
                '\n'
                'fn traiter(msg: Message) {\n'
                '    match msg {\n'
                '        Message::Quitter => println!("Arrêt du programme."),\n'
                '        Message::Deplacer { x, y } => println!("Déplacement vers ({x}, {y})"),\n'
                '        Message::Ecrire(texte) => println!("Message : {texte}"),\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    traiter(Message::Deplacer { x: 5, y: 10 });\n'
                '\n'
                '    let score: Option<i32> = Some(42);\n'
                '    if let Some(valeur) = score {\n'
                '        println!("Score obtenu : {valeur}");\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 8, explanation: 'match doit couvrir toutes les variantes de Message, sinon le compilateur refuse de compiler.'),
              LineNote(line: 10, explanation: 'Déstructuration : x et y sont extraits directement des champs de la variante.'),
              LineNote(line: 11, explanation: 'Déstructuration : texte reçoit la String transportée par la variante Ecrire.'),
              LineNote(line: 19, explanation: 'if let est une forme allégée de match pour ne traiter qu\'un seul motif, ici Some(valeur).'),
            ],
          ),
          keyPoints: const [
            'match doit être exhaustif : le compilateur refuse de compiler si un cas possible n\'est pas couvert.',
            'match peut déstructurer les données transportées par chaque variante et les lier à des noms.',
            'if let simplifie un match qui ne s\'intéresse qu\'à un seul motif.',
          ],
          warnings: const [
            'Utiliser _ pour « tout le reste » est pratique mais peut masquer l\'oubli d\'un cas '
                'important si de nouvelles variantes sont ajoutées plus tard à l\'enum.',
          ],
          commonMistakes: const [
            'Oublier une variante dans un match : le compilateur le signale clairement, mais les '
                'débutants sont parfois surpris par cette exigence d\'exhaustivité.',
            'Confondre if let Some(x) = option (déstructuration conditionnelle) avec une simple '
                'comparaison ==, qui ne permet pas d\'extraire la valeur interne.',
          ],
          devTip:
              'Quand vous ajoutez une variante à un enum existant, laissez volontairement le '
              'compilateur vous lister tous les match à mettre à jour : c\'est un filet de sécurité '
              'gratuit contre les oublis.',
          exerciseId: 'ex-l-6-2-2',
          correction:
              'Il faut ajouter un bras pour chaque variante manquante (Orange et Vert) : un match '
              'sur un enum à trois variantes exige exactement trois bras, sinon la compilation '
              'échoue avec « non-exhaustive patterns ».',
          summary:
              'match traite chaque variante d\'un enum de façon exhaustive et permet de '
              'déstructurer les données transportées ; if let en est une version allégée pour un seul motif.',
        ),
      ],
    ),
  ],
);
