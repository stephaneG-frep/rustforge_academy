import '../../../domain/models/lesson.dart';

final level02 = LearningLevel(
  id: 'niveau-2',
  index: 2,
  title: 'Fondamentaux',
  subtitle: 'Variables, mutabilité, types scalaires et structures de données simples.',
  chapters: [
    Chapter(
      id: 'n2-c1',
      levelId: 'niveau-2',
      title: 'Variables et mutabilité',
      description: 'Déclarer des variables avec let, contrôler leur mutabilité, et comprendre les constantes et le shadowing.',
      lessons: [
        Lesson(
          id: 'l-2-1-1',
          chapterId: 'n2-c1',
          title: 'let et l\'immutabilité par défaut',
          objective: 'Comprendre pourquoi les variables Rust sont immuables par défaut et comment les rendre mutables avec mut.',
          estimatedMinutes: 6,
          introduction:
              'En Rust, contrairement à la plupart des langages, une variable déclarée avec '
              'let est immuable par défaut : elle ne peut pas être réassignée après son initialisation.',
          explanation: const [
            'Quand on écrit let x = 5;, x est liée à la valeur 5, et cette liaison est immuable : '
                'tenter de réécrire x = 6; provoque une erreur de compilation. C\'est un choix de '
                'conception délibéré : le compilateur pousse le développeur à expliciter quand une '
                'valeur va changer.',
            'Pour permettre la réassignation, il faut ajouter le mot-clé mut : let mut x = 5;. '
                'Ensuite x = 6; est autorisé. Le type de la variable reste cependant fixe : on ne '
                'peut pas réassigner une valeur d\'un autre type.',
            'Cette immutabilité par défaut aide à raisonner sur le code : quand on lit let x = ... '
                'sans mut, on sait avec certitude que x ne changera jamais, ce qui simplifie la '
                'lecture et prévient des bugs liés à des modifications inattendues, en particulier '
                'en contexte concurrent.',
            'Le compilateur émet même un avertissement si vous déclarez mut sans jamais '
                'réassigner la variable, vous poussant à retirer mut dès que ce n\'est pas nécessaire.',
          ],
          analogy:
              'Une variable immuable est comme une étiquette collée sur une boîte scellée : le '
              'contenu ne change plus une fois la boîte fermée. Ajouter mut, c\'est utiliser une '
              'boîte avec un couvercle amovible, que l\'on peut rouvrir pour changer son contenu.',
          codeExample: const CodeExample(
            caption: 'Variable immuable vs variable mutable',
            code: '''fn main() {
    let x = 5;
    println!("x vaut {}", x);

    let mut y = 10;
    println!("y vaut {}", y);
    y = 20;
    println!("y vaut maintenant {}", y);
}''',
            lineNotes: [
              LineNote(line: 2, explanation: 'x est immuable : impossible de la réassigner plus loin.'),
              LineNote(line: 5, explanation: 'mut autorise la réassignation de y.'),
              LineNote(line: 7, explanation: 'y est modifiée : ceci ne serait pas permis sans mut.'),
            ],
          ),
          keyPoints: const [
            'let déclare une variable immuable par défaut.',
            'mut autorise la réassignation, mais pas le changement de type.',
            'L\'immutabilité par défaut facilite la lecture et prévient des bugs.',
          ],
          warnings: const [
            'let x = 5; puis x = 6; provoque une erreur de compilation « cannot assign twice to immutable variable ».',
          ],
          commonMistakes: const [
            'Oublier mut alors qu\'on a besoin de réassigner la variable plus loin dans le code.',
            'Croire que mut permet de changer le type de la variable : ce n\'est pas le cas, seule '
                'la valeur peut changer, à type constant.',
          ],
          devTip:
              'Ne mettez mut que lorsque le compilateur vous le réclame réellement : cela documente '
              'votre intention, et le compilateur vous avertira si mut est superflu.',
          exerciseId: 'ex-l-2-1-1',
          correction:
              'Sans mut, une variable est figée après son initialisation ; toute tentative de '
              'réassignation (y = 20;) échoue à la compilation avec l\'erreur cannot assign twice '
              'to immutable variable. Il faut écrire let mut y = 10; pour autoriser cette réassignation.',
          summary:
              'let crée une variable immuable par défaut ; let mut autorise sa réassignation '
              'ultérieure, sans changer son type.',
        ),
        Lesson(
          id: 'l-2-1-2',
          chapterId: 'n2-c1',
          title: 'Constantes et shadowing',
          objective: 'Distinguer les constantes (const) du shadowing de variables, et savoir quand utiliser chacun.',
          estimatedMinutes: 7,
          introduction:
              'Rust propose deux façons différentes de « fixer » une valeur : les constantes avec '
              'const, et le masquage (shadowing) d\'une variable avec un nouveau let.',
          explanation: const [
            'Une constante se déclare avec const NOM: Type = valeur; en majuscules par convention. '
                'Contrairement à let, le type est obligatoire, la valeur doit être calculable à la '
                'compilation (pas le résultat d\'un appel de fonction à l\'exécution), et une '
                'constante ne peut jamais être mut : elle est immuable pour toujours, y compris en '
                'dehors de fn main.',
            'Le shadowing consiste à redéclarer une variable avec le même nom en utilisant à '
                'nouveau let. La nouvelle variable masque (« shadow ») l\'ancienne dans la portée '
                'courante ; elles peuvent même avoir des types différents, ce que mut n\'autorise pas.',
            'Le shadowing est très utile pour transformer une valeur étape par étape (par exemple '
                'convertir un texte en nombre) tout en gardant le même nom logique, sans avoir '
                'besoin de mut ni d\'inventer des noms comme valeur2 ou valeur_finale.',
            'La portée du shadowing suit les blocs : si on masque une variable à l\'intérieur d\'un '
                'bloc { }, la variable d\'origine réapparaît une fois le bloc terminé.',
          ],
          analogy:
              'Une constante est comme le nombre de secondes dans une minute : gravé dans la loi, '
              'jamais discutable. Le shadowing, c\'est plutôt une ardoise que l\'on efface et '
              'réécrit avec le même nom, valeur après valeur, sans jamais casser l\'ardoise elle-même.',
          codeExample: const CodeExample(
            caption: 'const vs shadowing',
            code: '''const LIMITE_JOUEURS: u32 = 4;

fn main() {
    println!("Limite : {}", LIMITE_JOUEURS);

    let valeur = "42";
    let valeur: i32 = valeur.trim().parse().expect("nombre invalide");
    println!("valeur convertie : {}", valeur);

    let compteur = 5;
    {
        let compteur = compteur * 2;
        println!("compteur interne : {}", compteur);
    }
    println!("compteur externe : {}", compteur);
}''',
            lineNotes: [
              LineNote(line: 1, explanation: 'LIMITE_JOUEURS est une constante : type obligatoire, valeur figée à la compilation.'),
              LineNote(line: 6, explanation: 'valeur est d\'abord une chaîne de caractères (&str).'),
              LineNote(line: 7, explanation: 'Shadowing : le nouveau let valeur masque l\'ancien avec un type différent (i32).'),
              LineNote(line: 12, explanation: 'Ce shadowing n\'existe que dans le bloc { } : il ne modifie pas le compteur externe.'),
            ],
          ),
          keyPoints: const [
            'const exige un type explicite et une valeur calculable à la compilation ; elle est immuable pour toujours.',
            'Le shadowing (let répété) crée une nouvelle variable qui masque l\'ancienne, éventuellement avec un type différent.',
            'Le shadowing dans un bloc { } ne persiste pas hors de ce bloc.',
          ],
          warnings: const [
            'Une constante ne peut jamais être mut : const mut n\'existe pas en Rust.',
          ],
          commonMistakes: const [
            'Confondre shadowing et mutation : let x = 5; let x = x + 1; crée une nouvelle variable, '
                'ce n\'est pas modifier x en place comme le ferait mut x.',
            'Oublier le type sur une constante : const LIMITE = 4; ne compile pas, il faut '
                'const LIMITE: u32 = 4;.',
          ],
          devTip:
              'Utilisez le shadowing pour enchaîner des transformations de type (String vers nombre '
              'par exemple) sans polluer votre code de noms comme valeur_str, valeur_num.',
          exerciseId: 'ex-l-2-1-2',
          correction:
              'compteur * 2 crée une nouvelle variable compteur limitée au bloc { } (shadowing '
              'local) : elle vaut 10 à l\'intérieur du bloc, mais dès qu\'on sort du bloc, c\'est '
              'l\'ancienne variable compteur (valeur 5) qui redevient visible.',
          summary:
              'const fixe une valeur pour toujours avec un type explicite ; le shadowing permet de '
              'réutiliser un nom pour une nouvelle variable, y compris de type différent.',
        ),
      ],
    ),
    Chapter(
      id: 'n2-c2',
      levelId: 'niveau-2',
      title: 'Types et structures de données simples',
      description: 'Les types scalaires de base et les structures de données simples : tuples et tableaux.',
      lessons: [
        Lesson(
          id: 'l-2-2-1',
          chapterId: 'n2-c2',
          title: 'Types scalaires et conversions',
          objective: 'Connaître les types scalaires de base de Rust (entiers, flottants, booléens, caractères) et savoir convertir entre eux.',
          estimatedMinutes: 8,
          introduction:
              'Rust propose des types scalaires précis en taille et en signe : c\'est à vous de '
              'choisir le bon type selon les besoins de votre programme.',
          explanation: const [
            'Les entiers existent en plusieurs tailles et signes : i8/i16/i32/i64/i128 pour les '
                'entiers signés, u8/u16/u32/u64/u128 pour les non signés, plus isize/usize dont la '
                'taille dépend de l\'architecture (souvent utilisés pour indexer des collections). '
                'Par défaut, un littéral entier sans annotation est inféré en i32.',
            'Les flottants existent en f32 et f64 (f64 est le type par défaut, plus précis). Le '
                'type booléen bool ne contient que true ou false, sur un octet. Le type char '
                'représente un caractère Unicode complet (4 octets), pas juste un octet ASCII : '
                '\'é\' ou \'🦀\' sont des char valides.',
            'Rust ne convertit jamais un type numérique implicitement, contrairement à beaucoup de '
                'langages : additionner un i32 et un i64 sans conversion explicite est une erreur '
                'de compilation. Il faut utiliser l\'opérateur as pour convertir explicitement, par '
                'exemple let x: i64 = 5i32 as i64;.',
            'Cette rigueur évite des bugs silencieux liés à des conversions inattendues (perte de '
                'précision, dépassement de capacité). Le compilateur vous oblige à assumer chaque '
                'conversion, ce qui rend le comportement du programme plus prévisible.',
          ],
          analogy:
              'Les types numériques Rust sont comme des contenants de tailles différentes (un dé à '
              'coudre, un verre, un seau) : on ne verse jamais automatiquement le contenu d\'un '
              'seau dans un dé à coudre sans le dire explicitement, au risque de tout renverser '
              '(perdre de la précision).',
          codeExample: const CodeExample(
            caption: 'Types scalaires et conversion explicite',
            code: '''fn main() {
    let age: u8 = 30;
    let pi: f64 = 3.14159;
    let est_actif: bool = true;
    let initiale: char = 'R';

    let age_i64: i64 = age as i64;
    let pi_arrondi: i32 = pi as i32;

    println!("age: {}, en i64: {}", age, age_i64);
    println!("pi: {}, arrondi: {}", pi, pi_arrondi);
    println!("actif: {}, initiale: {}", est_actif, initiale);
}''',
            lineNotes: [
              LineNote(line: 2, explanation: 'u8 : entier non signé sur 8 bits, de 0 à 255.'),
              LineNote(line: 5, explanation: 'char représente un caractère Unicode complet, entre guillemets simples.'),
              LineNote(line: 7, explanation: 'as convertit explicitement age (u8) en i64.'),
              LineNote(line: 8, explanation: 'as tronque pi (3.14159) en 3 : la partie décimale est perdue, pas arrondie.'),
            ],
          ),
          keyPoints: const [
            'Les entiers signés (iN) et non signés (uN) existent en plusieurs tailles ; i32 est le type par défaut.',
            'f64 est le type flottant par défaut, plus précis que f32.',
            'char représente un caractère Unicode complet (4 octets), pas un simple octet ASCII.',
            'as effectue une conversion explicite entre types numériques ; aucune conversion n\'est implicite en Rust.',
          ],
          warnings: const [
            'as tronque les flottants vers les entiers (il coupe la partie décimale, il n\'arrondit pas) : 3.99 as i32 vaut 3, pas 4.',
          ],
          commonMistakes: const [
            'Tenter d\'additionner directement deux entiers de types différents (un i32 et un u8 '
                'par exemple) sans conversion : le compilateur refuse et affiche une erreur de type.',
            'Utiliser des guillemets simples avec plusieurs caractères pour un char : les guillemets '
                'simples n\'acceptent qu\'un seul caractère Unicode, pas une chaîne.',
          ],
          devTip:
              'Préférez i32 par défaut pour vos entiers sauf besoin spécifique (indexation -> usize, '
              'très grandes valeurs -> i64/u64, contrainte mémoire stricte -> u8/i8).',
          exerciseId: 'ex-l-2-2-1',
          correction:
              'pi est un f64 ; pour le stocker dans une variable i32, il faut une conversion '
              'explicite via as, qui tronque la partie décimale (3.14159 devient 3, pas 3 arrondi '
              'à l\'entier le plus proche).',
          summary:
              'Rust propose des types scalaires précis (entiers signés/non signés, flottants, bool, '
              'char) et exige des conversions explicites via as, sans jamais convertir implicitement.',
        ),
        Lesson(
          id: 'l-2-2-2',
          chapterId: 'n2-c2',
          title: 'Tuples et tableaux',
          objective: 'Regrouper plusieurs valeurs avec les tuples et les tableaux, et savoir quand utiliser chacun.',
          estimatedMinutes: 8,
          introduction:
              'Les tuples et les tableaux permettent de regrouper plusieurs valeurs dans une seule '
              'variable, mais répondent à des besoins différents.',
          explanation: const [
            'Un tuple regroupe des valeurs de types potentiellement différents, avec une taille '
                'fixe connue à la compilation : let point: (i32, i32, &str) = (3, 7, "origine");. '
                'On accède à ses éléments par déstructuration (let (x, y, nom) = point;) ou par '
                'index avec un point : point.0, point.1.',
            'Un tableau (array) regroupe des valeurs du même type, avec une taille fixe elle aussi '
                'connue à la compilation : let notes: [i32; 3] = [12, 15, 18];. On accède aux '
                'éléments par index entre crochets : notes[0]. La taille fait partie du type : '
                '[i32; 3] et [i32; 5] sont deux types différents.',
            'Ni le tuple ni le tableau ne peuvent changer de taille après leur création '
                '(contrairement à un Vec, vu plus tard). Un accès hors limites d\'un tableau '
                '(notes[10] sur un tableau de 3 éléments) provoque une panique (crash contrôlé) à '
                'l\'exécution, pas une erreur silencieuse.',
            'On utilise un tuple pour regrouper des valeurs hétérogènes de façon ponctuelle '
                '(souvent le retour d\'une fonction qui doit renvoyer plusieurs valeurs), et un '
                'tableau pour une collection homogène de taille fixe et connue à l\'avance, comme '
                'les 7 jours de la semaine ou les 3 coordonnées d\'un point 3D.',
          ],
          analogy:
              'Un tuple est comme une fiche d\'identité aux champs de natures différentes (nom, '
              'âge, ville) rangés dans un ordre précis. Un tableau est comme une étagère à casiers '
              'identiques : chaque casier contient le même type d\'objet, numéroté de 0 à N-1.',
          codeExample: const CodeExample(
            caption: 'Tuple et tableau',
            code: '''fn main() {
    let personne: (&str, u8) = ("Alice", 30);
    let (nom, age) = personne;
    println!("{} a {} ans", nom, personne.1);
    println!("(déstructuré) {} a {} ans", nom, age);

    let notes: [i32; 3] = [12, 15, 18];
    let moyenne = (notes[0] + notes[1] + notes[2]) / 3;
    println!("Notes: {:?}, moyenne: {}", notes, moyenne);
}''',
            lineNotes: [
              LineNote(line: 2, explanation: 'Tuple de deux types différents : &str et u8.'),
              LineNote(line: 3, explanation: 'Déstructuration : nom et age reçoivent chacun un élément du tuple.'),
              LineNote(line: 4, explanation: 'personne.1 accède directement au deuxième élément (index 1) du tuple.'),
              LineNote(line: 7, explanation: '[i32; 3] : tableau de 3 entiers i32, taille fixe.'),
            ],
          ),
          keyPoints: const [
            'Un tuple regroupe des types potentiellement différents ; on y accède par .0, .1... ou par déstructuration.',
            'Un tableau regroupe des valeurs du même type ; on y accède par index entre crochets, [0] étant le premier élément.',
            'La taille d\'un tuple et d\'un tableau est fixe et fait partie du type.',
          ],
          warnings: const [
            'Accéder à un index hors limites d\'un tableau (notes[10] sur 3 éléments) compile mais provoque une panique à l\'exécution.',
          ],
          commonMistakes: const [
            'Confondre tuple et tableau : écrire [3, "origine"] alors qu\'on veut des types '
                'différents (il faut un tuple (3, "origine"), pas un tableau).',
            'Oublier que {:?} (et non {}) est nécessaire pour afficher un tableau entier avec '
                'println!, car [i32; 3] n\'implémente pas l\'affichage simple Display.',
          ],
          devTip:
              'Si la taille doit pouvoir varier à l\'exécution, ni le tuple ni le tableau ne '
              'conviennent : il faudra un Vec, vu dans un niveau ultérieur.',
          exerciseId: 'ex-l-2-2-2',
          correction:
              'notes[0] + notes[1] + notes[2] vaut 12 + 15 + 18 = 45, divisé par 3 (division '
              'entière) donne 15. L\'affichage {:?} montre le tableau entier : [12, 15, 18].',
          summary:
              'Le tuple regroupe des valeurs de types différents en taille fixe ; le tableau '
              'regroupe des valeurs du même type, également en taille fixe, indexées à partir de 0.',
        ),
      ],
    ),
  ],
);
