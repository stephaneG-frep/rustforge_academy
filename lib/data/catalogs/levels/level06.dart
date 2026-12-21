import '../../../domain/models/lesson.dart';
import 'extra/level06_extra.dart';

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
    Chapter(
      id: 'n6-c3',
      levelId: 'niveau-6',
      title: 'Aller plus loin avec les structures et enums',
      description: 'Traits dérivés, constantes associées, méthodes sur enum et déstructuration avancée.',
      lessons: [
        Lesson(
          id: 'l-6-3-1',
          chapterId: 'n6-c3',
          title: 'Traits dérivés et syntaxe de mise à jour de structs',
          objective: 'Utiliser #[derive(...)] pour obtenir automatiquement Debug/Clone/PartialEq, et créer une struct à partir d\'une autre avec la syntaxe de mise à jour ..',
          estimatedMinutes: 7,
          introduction:
              'Écrire soi-même Debug, Clone ou l\'égalité pour chaque struct serait fastidieux ; '
              'Rust peut générer ce code automatiquement, et permet aussi de dupliquer une struct '
              'existante en ne changeant que certains champs.',
          explanation: const [
            '#[derive(Debug)] au-dessus d\'une struct génère automatiquement une implémentation '
                'permettant de l\'afficher avec {:?} (utile pour déboguer). #[derive(Clone)] '
                'ajoute une méthode .clone() qui duplique explicitement la valeur (contrairement '
                'à Copy, .clone() est toujours un appel explicite, jamais implicite). '
                '#[derive(PartialEq)] permet de comparer deux instances avec == champ par champ.',
            'Ces attributs derive ne fonctionnent que si tous les champs de la struct implémentent '
                'eux-mêmes le trait demandé : une struct contenant un champ non-Debug ne peut pas '
                'dériver Debug automatiquement.',
            'La syntaxe de mise à jour `..autre` permet de créer une nouvelle instance à partir '
                'd\'une existante, en ne précisant que les champs qui changent : les autres sont '
                'copiés (ou déplacés) depuis `autre`. C\'est très pratique pour des structs de '
                'configuration avec de nombreux champs.',
            'Ces deux mécanismes se combinent bien : une struct de configuration dérive souvent '
                'Debug et Clone, et se construit à partir d\'une valeur existante via `..config.clone()`.',
          ],
          analogy:
              '#[derive(...)] est comme cocher des options standard sur un formulaire '
              'd\'inscription plutôt que de tout rédiger à la main ; la syntaxe ..autre est comme '
              'photocopier un dossier existant en ne modifiant que la case qui change.',
          codeExample: const CodeExample(
            caption: 'derive et syntaxe de mise à jour de struct',
            code: '#[derive(Debug, Clone, PartialEq)]\n'
                'struct Config {\n'
                '    nom: String,\n'
                '    largeur: u32,\n'
                '    hauteur: u32,\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let defaut = Config { nom: String::from("standard"), largeur: 800, hauteur: 600 };\n'
                '    let mode_jeu = Config { largeur: 1920, ..defaut.clone() };\n'
                '\n'
                '    println!("{:?}", mode_jeu);\n'
                '    println!("Identiques ? {}", defaut == mode_jeu);\n'
                '}',
            lineNotes: [
              LineNote(line: 1, explanation: 'derive génère automatiquement Debug ({:?}), Clone (.clone()) et PartialEq (==) pour Config.'),
              LineNote(line: 9, explanation: 'nom est un String (non-Copy) ; largeur et hauteur sont des u32 (Copy).'),
              LineNote(line: 10, explanation: '..defaut.clone() clone explicitement defaut avant de le partager, pour que nom reste disponible dans defaut après cette ligne.'),
              LineNote(line: 13, explanation: 'PartialEq dérivé permet de comparer deux Config champ par champ avec ==.'),
            ],
          ),
          keyPoints: const [
            '#[derive(Debug, Clone, PartialEq)] génère automatiquement l\'affichage, la duplication explicite et la comparaison.',
            'derive exige que chaque champ implémente lui-même le trait demandé.',
            '..autre complète les champs manquants d\'une nouvelle instance à partir d\'une instance existante.',
          ],
          warnings: const [
            '..autre déplace (move) les champs non-Copy de autre s\'ils ne sont pas explicitement '
                'clonés avant : ici, .clone() est nécessaire pour garder defaut utilisable ensuite.',
          ],
          commonMistakes: const [
            'Oublier .clone() avant ..autre quand autre doit être réutilisée après : ses champs '
                'non-Copy sont déplacés, la rendant partiellement invalide.',
            'Essayer de dériver Debug sur une struct contenant un champ d\'un type qui ne '
                'l\'implémente pas lui-même : le compilateur signale précisément le champ fautif.',
          ],
          devTip:
              'Ajoutez systématiquement #[derive(Debug)] à toutes vos structs dès leur création : '
              'le coût est nul et cela vous fera gagner un temps précieux au premier '
              'println!("{:?}", ...) de débogage.',
          exerciseId: 'ex-l-6-3-1',
          correction:
              'La ligne fautive utilise defaut après que son champ nom (String) a été déplacé par '
              '..defaut sans .clone() préalable : defaut devient partiellement invalide pour tout '
              'usage global comme {:?}.',
          summary:
              'derive génère Debug/Clone/PartialEq automatiquement ; ..autre construit une struct '
              'à partir d\'une autre en ne précisant que les champs qui changent.',
        ),
        Lesson(
          id: 'l-6-3-2',
          chapterId: 'n6-c3',
          title: 'Constantes et fonctions associées multiples',
          objective: 'Définir plusieurs fonctions associées (constructeurs) et des constantes associées dans un impl.',
          estimatedMinutes: 7,
          introduction:
              'Un impl peut contenir plus d\'une fonction associée (plusieurs façons de construire '
              'un type) ainsi que des constantes propres au type.',
          explanation: const [
            'Rien n\'empêche de définir plusieurs fonctions associées dans un même impl : par '
                'exemple `carre(cote)` et `new(largeur, hauteur)` peuvent coexister pour offrir '
                'différentes façons pratiques de construire un Rectangle.',
            'Une constante associée se déclare avec `const NOM: Type = valeur;` à l\'intérieur du '
                'impl. Elle appartient au type, pas à une instance : on y accède avec `Type::NOM`, '
                'sans jamais créer d\'instance.',
            'Les constantes associées sont utiles pour des valeurs intrinsèquement liées au type : '
                '`Rectangle::AIRE_MAXIMALE`, ou des constantes mathématiques propres à un type géométrique.',
            'Contrairement à un champ, une constante associée ne consomme aucune mémoire par '
                'instance : elle est intégrée directement dans le binaire, comme une valeur '
                'globale spécifique au type.',
          ],
          analogy:
              'Les fonctions associées multiples sont comme plusieurs portes d\'entrée différentes '
              'menant au même bâtiment (par la façade, par le garage...) ; une constante associée '
              'est comme un règlement affiché à l\'entrée du bâtiment, valable pour tout le monde, '
              'pas juste pour un visiteur en particulier.',
          codeExample: const CodeExample(
            caption: 'Plusieurs constructeurs et une constante associée',
            code: 'struct Rectangle {\n'
                '    largeur: f64,\n'
                '    hauteur: f64,\n'
                '}\n'
                '\n'
                'impl Rectangle {\n'
                '    const AIRE_MAXIMALE: f64 = 10_000.0;\n'
                '\n'
                '    fn new(largeur: f64, hauteur: f64) -> Self {\n'
                '        Rectangle { largeur, hauteur }\n'
                '    }\n'
                '\n'
                '    fn carre(cote: f64) -> Self {\n'
                '        Rectangle { largeur: cote, hauteur: cote }\n'
                '    }\n'
                '\n'
                '    fn depasse_limite(&self) -> bool {\n'
                '        self.largeur * self.hauteur > Self::AIRE_MAXIMALE\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let r1 = Rectangle::new(3.0, 4.0);\n'
                '    let r2 = Rectangle::carre(5.0);\n'
                '    println!("r1 dépasse ? {}", r1.depasse_limite());\n'
                '    println!("r2 dépasse ? {}", r2.depasse_limite());\n'
                '}',
            lineNotes: [
              LineNote(line: 7, explanation: 'const dans un impl : une constante associée au type, indépendante de toute instance.'),
              LineNote(line: 13, explanation: 'Un second constructeur : carre offre une autre façon pratique de créer un Rectangle.'),
              LineNote(line: 18, explanation: 'Self::AIRE_MAXIMALE accède à la constante associée depuis une méthode, sans créer d\'instance.'),
              LineNote(line: 24, explanation: 'Rectangle::carre(5.0) : fonction associée, appelée avec :: comme new.'),
            ],
          ),
          keyPoints: const [
            'Un impl peut contenir plusieurs fonctions associées (plusieurs constructeurs nommés différemment).',
            'const NOM: Type = valeur; dans un impl déclare une constante associée au type, accessible via Type::NOM.',
            'Une constante associée ne consomme aucune mémoire par instance, contrairement à un champ.',
          ],
          warnings: const [
            'Une constante associée n\'est pas un champ : on ne peut pas la modifier par instance, elle est fixe pour tout le type.',
          ],
          commonMistakes: const [
            'Essayer d\'accéder à une constante associée via une instance modifiée '
                '(r1.AIRE_MAXIMALE = ...) : les constantes associées ne sont pas mutables ni '
                'propres à une instance.',
            'Nommer tous les constructeurs new alors que plusieurs constructeurs coexistent : '
                'Rust autorise un seul new par impl direct, les autres doivent porter un nom '
                'distinct (carre, depuis_json, etc.).',
          ],
          devTip:
              'Utilisez des noms de constructeurs explicites (depuis_fichier, carre, vide...) dès '
              'qu\'un type a plusieurs façons cohérentes d\'être construit : cela rend le code '
              'appelant immédiatement lisible, sans avoir à deviner ce que fait new().',
          exerciseId: 'ex-l-6-3-2',
          correction:
              'AIRE_MAXIMALE est déclarée avec le type f64 ; Rectangle::AIRE_MAXIMALE renvoie donc '
              'directement une valeur f64, ni une instance de Rectangle, ni une référence, ni un Option.',
          summary:
              'Un impl peut regrouper plusieurs fonctions associées (constructeurs nommés) et des '
              'constantes associées au type, accessibles via Type::NOM sans instance.',
        ),
        Lesson(
          id: 'l-6-3-3',
          chapterId: 'n6-c3',
          title: 'Méthodes sur les enums et pattern matching avec gardes',
          objective: 'Ajouter des méthodes à un enum via impl, et affiner un match avec des gardes et l\'opérateur |.',
          estimatedMinutes: 8,
          introduction:
              'Un enum peut avoir son propre bloc impl exactement comme une struct, et match peut '
              'être affiné avec des conditions supplémentaires.',
          explanation: const [
            'Un enum peut recevoir un bloc impl comme n\'importe quel type : `impl Direction { fn '
                'opposee(&self) -> Direction { ... } }`. À l\'intérieur, on utilise généralement '
                'match sur self pour traiter chaque variante.',
            'Une garde de match ajoute une condition supplémentaire à un bras avec `if` : `Some(n) '
                'if n > 0 => ...` ne matche que si n est positif ET que le motif Some(n) '
                'correspond. Si la condition est fausse, Rust continue d\'évaluer les bras suivants.',
            'L\'opérateur `|` dans un motif permet de regrouper plusieurs valeurs qui déclenchent '
                'le même traitement : `1 | 2 | 3 => "petit"` évite de dupliquer le même bloc pour '
                'chaque valeur.',
            'Ces deux outils (gardes et |) rendent match beaucoup plus expressif qu\'un simple '
                'aiguillage par variante, tout en conservant l\'exigence d\'exhaustivité du compilateur.',
          ],
          analogy:
              'Une garde de match est comme un videur à l\'entrée d\'une boîte de nuit qui vérifie '
              'd\'abord la catégorie du visiteur (le motif), puis une condition supplémentaire '
              '(l\'âge, la tenue) avant de le laisser entrer ; l\'opérateur | est comme une liste '
              'd\'invités VIP qui donne tous accès au même salon.',
          codeExample: const CodeExample(
            caption: 'impl sur enum et match avec garde',
            code: 'enum Direction {\n'
                '    Nord,\n'
                '    Sud,\n'
                '    Est,\n'
                '    Ouest,\n'
                '}\n'
                '\n'
                'impl Direction {\n'
                '    fn opposee(&self) -> Direction {\n'
                '        match self {\n'
                '            Direction::Nord => Direction::Sud,\n'
                '            Direction::Sud => Direction::Nord,\n'
                '            Direction::Est => Direction::Ouest,\n'
                '            Direction::Ouest => Direction::Est,\n'
                '        }\n'
                '    }\n'
                '}\n'
                '\n'
                'fn categoriser(n: i32) -> &\'static str {\n'
                '    match n {\n'
                '        n if n < 0 => "négatif",\n'
                '        0 | 1 | 2 => "petit positif",\n'
                '        _ => "grand",\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let d = Direction::Nord.opposee();\n'
                '    println!("Catégorie de -5 : {}", categoriser(-5));\n'
                '    println!("Catégorie de 2 : {}", categoriser(2));\n'
                '    match d {\n'
                '        Direction::Sud => println!("Direction opposée : Sud"),\n'
                '        _ => println!("Autre direction"),\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(line: 9, explanation: 'Un enum peut avoir un impl exactement comme une struct.'),
              LineNote(line: 21, explanation: 'Garde de match : ce bras ne s\'applique que si n est strictement négatif.'),
              LineNote(line: 22, explanation: 'L\'opérateur | regroupe 0, 1 et 2 dans un seul bras, évitant la duplication.'),
              LineNote(line: 28, explanation: 'opposee() est une méthode définie dans impl Direction, appelée avec .'),
            ],
          ),
          keyPoints: const [
            'Un enum peut avoir un bloc impl comme n\'importe quel type, avec ses propres méthodes.',
            'Une garde (`motif if condition`) ajoute une condition supplémentaire à un bras de match.',
            'L\'opérateur | regroupe plusieurs valeurs déclenchant le même traitement dans un seul bras.',
          ],
          warnings: const [
            'Une garde peut rendre un match non exhaustif aux yeux du compilateur même si '
                'logiquement tous les cas semblent couverts : gardez toujours un bras _ ou par '
                'défaut pour les cas non capturés par la garde.',
          ],
          commonMistakes: const [
            'Oublier que si une garde est fausse, Rust continue d\'essayer les bras suivants '
                'plutôt que d\'échouer : cela peut créer des comportements inattendus si l\'ordre '
                'des bras est mal pensé.',
            'Utiliser plusieurs if imbriqués dans le corps d\'un bras au lieu d\'une garde ou de |, '
                'ce qui alourdit inutilement le code.',
          ],
          devTip:
              'Utilisez | pour regrouper des valeurs équivalentes plutôt que de dupliquer un bras '
              'identique plusieurs fois : le code reste lisible et le compilateur vérifie toujours '
              'l\'exhaustivité globale.',
          exerciseId: 'ex-l-6-3-3',
          correction:
              'L\'enum doit être défini avant son impl, qui doit lui-même précéder son utilisation '
              'dans main : type, puis comportement, puis usage, dans cet ordre logique.',
          summary:
              'Un enum peut avoir ses propres méthodes via impl ; les gardes (if) et l\'opérateur | '
              'rendent match plus expressif tout en restant exhaustif.',
        ),
        Lesson(
          id: 'l-6-3-4',
          chapterId: 'n6-c3',
          title: 'Déstructuration avancée : tuples, .. et alias @',
          objective: 'Déstructurer des tuples et structs imbriqués, ignorer des champs avec .., et nommer une valeur capturée avec @.',
          estimatedMinutes: 8,
          introduction:
              'Au-delà de la déstructuration simple, Rust permet d\'ignorer certains champs et de '
              'capturer une valeur tout en vérifiant un motif sur elle.',
          explanation: const [
            'On peut déstructurer un tuple directement dans une affectation : `let (x, y) = (3, '
                '4);` lie x à 3 et y à 4 en une seule ligne. Cela fonctionne aussi pour les tuples '
                'retournés par une fonction.',
            'Pour une struct avec de nombreux champs dont on ne veut extraire que certains, `..` '
                'ignore le reste : `let Config { largeur, .. } = config;` extrait uniquement '
                'largeur, sans avoir à nommer tous les autres champs.',
            'L\'alias `@` permet de capturer une valeur dans une variable tout en vérifiant '
                'qu\'elle correspond à un motif (souvent une plage) : `n @ 1..=5 => println!("petit '
                ': {n}")` lie n à la valeur tout en garantissant qu\'elle est comprise entre 1 et 5.',
            'Ces outils se combinent naturellement avec match et if let, permettant d\'extraire '
                'précisément l\'information utile d\'une structure de données complexe, sans code '
                'de « désassemblage » manuel répétitif.',
          ],
          analogy:
              '`..` dans une déstructuration est comme dire « donne-moi juste le nom et l\'âge de '
              'ce dossier, peu importe le reste » ; `@` est comme accepter un colis en vérifiant '
              'd\'abord son poids (le motif) tout en gardant une étiquette avec la valeur exacte '
              '(la variable liée).',
          codeExample: const CodeExample(
            caption: 'Tuples, .. et alias @ en déstructuration',
            code: 'struct Config {\n'
                '    largeur: u32,\n'
                '    hauteur: u32,\n'
                '    plein_ecran: bool,\n'
                '}\n'
                '\n'
                'fn categoriser_age(age: u32) -> String {\n'
                '    match age {\n'
                '        n @ 0..=12 => format!("enfant ({n} ans)"),\n'
                '        n @ 13..=17 => format!("adolescent ({n} ans)"),\n'
                '        n => format!("adulte ({n} ans)"),\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let (x, y) = (3, 4);\n'
                '    println!("x = {x}, y = {y}");\n'
                '\n'
                '    let config = Config { largeur: 1920, hauteur: 1080, plein_ecran: true };\n'
                '    let Config { largeur, .. } = config;\n'
                '    println!("Largeur seule : {largeur}");\n'
                '\n'
                '    println!("{}", categoriser_age(15));\n'
                '}',
            lineNotes: [
              LineNote(line: 9, explanation: '@ lie n à la valeur tout en vérifiant qu\'elle est dans la plage 0..=12.'),
              LineNote(line: 16, explanation: 'Déstructuration directe d\'un tuple : x et y sont liés en une seule ligne.'),
              LineNote(line: 20, explanation: '.. ignore hauteur et plein_ecran, ne conservant que largeur.'),
              LineNote(line: 11, explanation: 'Un simple n sans plage capture tout le reste (motif « catch-all » nommé, plus utile qu\'un _ muet).'),
            ],
          ),
          keyPoints: const [
            'let (x, y) = tuple; déstructure un tuple directement dans une liaison.',
            '.. dans une déstructuration de struct ignore les champs non nommés explicitement.',
            '@ capture une valeur dans une variable tout en vérifiant qu\'elle correspond à un motif (souvent une plage).',
          ],
          warnings: const [
            '.. ne peut être utilisé qu\'une seule fois par motif de déstructuration : on ne peut '
                'pas l\'utiliser deux fois pour ignorer des champs à deux endroits différents d\'un '
                'même motif.',
          ],
          commonMistakes: const [
            'Utiliser _ à la place de n @ ... quand on a justement besoin de la valeur capturée en '
                'plus de vérifier le motif : _ ignore la valeur, @ la conserve.',
            'Oublier que let Config { largeur, .. } = config; déplace ou emprunte config selon le '
                'type des champs restants : si un champ non extrait n\'est pas Copy, config peut '
                'devenir partiellement invalide.',
          ],
          devTip:
              'Préférez .. dès qu\'une struct a plus de 3-4 champs et que vous n\'avez besoin que '
              'd\'un ou deux d\'entre eux : cela évite d\'avoir à lister explicitement tous les '
              'champs juste pour les ignorer.',
          exerciseId: 'ex-l-6-3-4',
          correction:
              'nom (String) est déplacé hors de config par la déstructuration partielle ; '
              'réutiliser config comme un tout ensuite (ex. {:?}) échoue, mais accéder à un champ '
              'individuel restant (comme config.largeur) reste possible.',
          summary:
              'La déstructuration avancée (tuples, .., @) permet d\'extraire précisément '
              'l\'information utile d\'une donnée structurée, en restant lisible et concis.',
        ),
      ],
    ),
    chapterN6C4,
  ],
);
