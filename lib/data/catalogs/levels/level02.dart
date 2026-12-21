import '../../../domain/models/lesson.dart';
import 'extra/level02_extra.dart';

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
    Chapter(
      id: 'n2-c3',
      levelId: 'niveau-2',
      title: 'Approfondir les types et les opérateurs',
      description: 'Les opérateurs Rust, les subtilités des types numériques, et les booléens/caractères en pratique.',
      lessons: [
        Lesson(
          id: 'l-2-3-1',
          chapterId: 'n2-c3',
          title: 'Opérateurs arithmétiques, de comparaison et logiques',
          objective: 'Connaître les opérateurs arithmétiques, de comparaison et logiques de Rust, et leur comportement précis (priorité, court-circuit).',
          estimatedMinutes: 7,
          introduction:
              'Rust propose un jeu d\'opérateurs classique mais avec quelques subtilités : pas '
              'd\'opérateur d\'incrémentation ++, une division entière qui tronque, et des '
              'opérateurs logiques en court-circuit.',
          explanation: const [
            'Les opérateurs arithmétiques sont + - * / % , appliqués entre valeurs de même type. '
                'Contrairement à C ou JavaScript, Rust n\'a pas ++ ni -- : il faut écrire x += 1; '
                'ou x = x + 1;. La division entre deux entiers (i32 / i32) est une division '
                'entière qui tronque le résultat, alors que la division entre deux f64 est une '
                'division flottante classique.',
            'Les opérateurs de comparaison == != < > <= >= renvoient toujours un bool, et ne '
                'comparent que des valeurs de même type : comparer un i32 à un i64 directement ne '
                'compile pas, il faut d\'abord convertir avec as.',
            'Les opérateurs logiques && (ET) et || (OU) fonctionnent en court-circuit : dans '
                'a() && b(), b() n\'est évalué que si a() est vrai ; dans a() || b(), b() n\'est '
                'évalué que si a() est faux. C\'est utile pour éviter des appels coûteux ou '
                'risqués (comme diviser par une valeur potentiellement nulle) quand la première '
                'condition suffit déjà à trancher.',
            'Les opérateurs d\'affectation composée (+=, -=, *=, /=, %=) combinent une opération '
                'et une affectation en une seule instruction, et nécessitent que la variable soit '
                'mut. La priorité des opérateurs suit les règles mathématiques usuelles (* et / '
                'avant + et -), et les parenthèses permettent de forcer un ordre d\'évaluation précis.',
          ],
          analogy:
              'Les opérateurs logiques en court-circuit sont comme un videur de boîte de nuit qui '
              'vérifie d\'abord la pièce d\'identité (a()) : si elle est invalide, il ne prend '
              'même pas la peine de vérifier la liste des invités (b()) — le refus est déjà acquis.',
          codeExample: const CodeExample(
            caption: 'Opérateurs arithmétiques, de comparaison et logiques',
            code: '''fn division_sure(a: i32, b: i32) -> bool {
    b != 0 && a / b > 1
}

fn main() {
    let a = 7;
    let b = 2;
    println!("division entiere: {}", a / b);
    println!("reste: {}", a % b);

    let c = 7.0 / 2.0;
    println!("division flottante: {}", c);

    println!("comparaison: {}", a > b);
    println!("securise: {}", division_sure(10, 0));
}''',
            lineNotes: [
              LineNote(line: 2, explanation: '&& est en court-circuit : si b != 0 est faux, a / b n\'est jamais évalué, évitant une division par zéro.'),
              LineNote(line: 8, explanation: 'a / b est une division entière : 7 / 2 vaut 3, pas 3.5.'),
              LineNote(line: 9, explanation: '% renvoie le reste de la division entière : 7 % 2 vaut 1.'),
              LineNote(line: 11, explanation: '7.0 / 2.0 est une division flottante classique : le résultat est 3.5.'),
            ],
          ),
          keyPoints: const [
            'Rust n\'a pas ++ ni -- : on utilise += 1 ou x = x + 1.',
            'La division entre deux entiers tronque (division entière) ; entre deux flottants, elle est exacte.',
            '&& et || sont évalués en court-circuit : le second opérande n\'est évalué que si nécessaire.',
          ],
          warnings: const [
            'Diviser un entier par zéro (a / 0 avec a: i32) provoque une panique à l\'exécution ; '
                'il n\'y a pas d\'exception à intercepter comme dans d\'autres langages, il faut '
                'vérifier b != 0 avant.',
          ],
          commonMistakes: const [
            'Écrire x++ ou x-- en pensant que ça compile : Rust ne les supporte pas, il faut '
                'x += 1; ou x -= 1;.',
            'Oublier que la division entière tronque : s\'attendre à 3.5 pour 7 / 2 alors que le '
                'résultat est 3 (i32).',
          ],
          devTip:
              'Placez toujours la condition la plus rapide/sûre en premier dans un && ou un ||, '
              'comme b != 0 && a / b > 1 : le court-circuit protège naturellement la suite de l\'expression.',
          exerciseId: 'ex-l-2-3-1',
          correction:
              'b != 0 && a / b > 1 : avec b = 0, b != 0 est faux, donc grâce au court-circuit de '
              '&&, a / b n\'est jamais évalué et la fonction renvoie directement false sans jamais '
              'provoquer de panique par division par zéro.',
          summary:
              'Les opérateurs arithmétiques suivent les règles usuelles (division entière vs '
              'flottante), et && / || s\'évaluent en court-circuit, ce qui permet d\'écrire des '
              'vérifications sûres en une seule expression.',
        ),
        Lesson(
          id: 'l-2-3-2',
          chapterId: 'n2-c3',
          title: 'Entiers et flottants : limites, précision et dépassement',
          objective: 'Comprendre les limites de représentation des entiers (dépassement de capacité) et des flottants (imprécision), et savoir les anticiper.',
          estimatedMinutes: 8,
          introduction:
              'Chaque type numérique a des limites précises : un i32 ne peut pas dépasser environ '
              '2,1 milliards, et un f64 ne représente pas toujours exactement les nombres décimaux.',
          explanation: const [
            'Chaque type entier a un minimum et un maximum accessibles via des constantes '
                'associées : i32::MAX vaut 2147483647, i32::MIN vaut -2147483648, u8::MAX vaut '
                '255. Dépasser cette limite (overflow) a un comportement différent selon le mode '
                'de compilation : en mode debug, Rust panique immédiatement ; en mode release '
                '(optimisé), le comportement par défaut est de « wrap around » (revenir '
                'silencieusement au minimum), ce qui peut cacher des bugs si on ne s\'en méfie pas.',
            'Pour gérer un dépassement explicitement, Rust propose des méthodes dédiées : '
                'checked_add renvoie une Option (None en cas de dépassement), saturating_add '
                'plafonne à la valeur maximale/minimale du type, et wrapping_add effectue '
                'volontairement un rebouclage. Ces méthodes rendent l\'intention du développeur '
                'explicite, plutôt que de compter sur le comportement implicite du mode de compilation.',
            'Les flottants (f32, f64) ne représentent pas exactement tous les nombres décimaux, à '
                'cause de leur codage en base 2 : 0.1 + 0.2 ne vaut pas exactement 0.3 en mémoire, '
                'mais quelque chose de très proche (0.30000000000000004). Comparer deux flottants '
                'avec == est donc risqué ; on préfère vérifier que leur différence est inférieure '
                'à une petite tolérance (epsilon).',
            'Ces subtilités ne sont pas des défauts de Rust : elles existent dans presque tous les '
                'langages qui utilisent la représentation IEEE 754 pour les flottants (C, Java, '
                'Python...). Rust a simplement le mérite de vous forcer à y penser explicitement '
                'plutôt que de les cacher.',
          ],
          analogy:
              'Un type entier est comme un compteur kilométrique à nombre de chiffres fixe : une '
              'fois le maximum atteint, soit il refuse d\'avancer (panique en debug), soit il '
              'repart silencieusement à zéro (wrap en release). Un flottant est comme une règle '
              'graduée dont les graduations les plus fines ne tombent jamais exactement sur '
              'certaines valeurs décimales : on lit une valeur très proche, mais rarement pile exacte.',
          codeExample: const CodeExample(
            caption: 'Dépassement d\'entier et imprécision des flottants',
            code: '''fn main() {
    let presque_max: u8 = 255;
    match presque_max.checked_add(1) {
        Some(valeur) => println!("resultat: {}", valeur),
        None => println!("depassement detecte !"),
    }

    let plafonne = presque_max.saturating_add(10);
    println!("plafonne a: {}", plafonne);

    let somme = 0.1 + 0.2;
    println!("0.1 + 0.2 = {}", somme);
    println!("egal a 0.3 ? {}", (somme - 0.3).abs() < f64::EPSILON);
}''',
            lineNotes: [
              LineNote(line: 2, explanation: '255 est déjà u8::MAX : ajouter 1 dépasserait la capacité du type.'),
              LineNote(line: 3, explanation: 'checked_add renvoie une Option : None signale explicitement le dépassement.'),
              LineNote(line: 8, explanation: 'saturating_add plafonne au maximum du type (255) plutôt que de déborder.'),
              LineNote(line: 13, explanation: 'Comparer des flottants nécessite une tolérance (epsilon) plutôt qu\'une égalité stricte ==.'),
            ],
          ),
          keyPoints: const [
            'Chaque type entier a des bornes (i32::MAX, u8::MAX...) ; les dépasser provoque une '
                'panique en debug, un rebouclage silencieux en release.',
            'checked_add, saturating_add et wrapping_add rendent la gestion du dépassement '
                'explicite et intentionnelle.',
            'Les flottants ne représentent pas exactement tous les nombres décimaux : comparez-les '
                'avec une tolérance, jamais avec ==.',
          ],
          warnings: const [
            'Ne comparez jamais deux f64 avec == pour tester une égalité mathématique attendue : '
                'utilisez (a - b).abs() < epsilon.',
          ],
          commonMistakes: const [
            'Compter sur le comportement de rebouclage (wrap) en mode release sans le documenter '
                'explicitement : ce comportement diffère du mode debug et peut surprendre en production.',
            'Ignorer les dépassements possibles sur des types étroits comme u8 ou i8 lors '
                'd\'additions répétées dans une boucle.',
          ],
          devTip:
              'Dès qu\'une opération arithmétique peut dépasser les bornes du type dans un '
              'contexte réel (compteur, somme cumulée), préférez checked_add/checked_sub/checked_mul '
              'à l\'opérateur brut : le code documente alors explicitement le cas d\'erreur.',
          exerciseId: 'ex-l-2-3-2',
          correction:
              'presque_max vaut déjà 255 (u8::MAX) ; checked_add(1) dépasse cette borne et renvoie '
              'donc None, ce qui affiche « depassement detecte ! », tandis que saturating_add(10) '
              'plafonne le résultat à 255 au lieu de déborder.',
          summary:
              'Les types entiers ont des bornes précises qu\'on peut dépasser (overflow) ; '
              'checked_add/saturating_add rendent ce risque explicite, et les flottants doivent '
              'être comparés avec une tolérance plutôt qu\'avec ==.',
        ),
        Lesson(
          id: 'l-2-3-3',
          chapterId: 'n2-c3',
          title: 'Booléens et caractères',
          objective: 'Manipuler le type bool au-delà des conditions simples, et exploiter les méthodes utiles du type char.',
          estimatedMinutes: 6,
          introduction:
              'bool et char semblent être de « petits » types, mais ils offrent des méthodes '
              'pratiques trop souvent ignorées par les débutants.',
          explanation: const [
            'Le type bool ne contient que deux valeurs, true et false, mais il se combine avec '
                'les opérateurs logiques (&&, ||, !) pour construire des conditions complexes. Une '
                'expression booléenne peut aussi être stockée dans une variable et réutilisée, ce '
                'qui améliore souvent la lisibilité par rapport à une condition longue répétée '
                'plusieurs fois.',
            'Le type char représente un caractère Unicode complet (pas seulement ASCII), ce qui '
                'lui permet de contenir des lettres accentuées (\'é\'), des symboles (\'€\') ou '
                'même des emojis (\'🦀\'), chacun occupant jusqu\'à 4 octets en mémoire.',
            'char propose des méthodes utiles pour l\'analyse de texte : is_alphabetic(), '
                'is_numeric(), is_whitespace(), is_uppercase(), to_uppercase(), to_lowercase(). '
                'Ces méthodes évitent d\'écrire des comparaisons manuelles fragiles comme '
                'c >= \'a\' && c <= \'z\', qui de plus ne fonctionnent pas correctement pour '
                'l\'Unicode au-delà de l\'alphabet latin.',
            'On peut convertir un char en son code numérique Unicode avec as u32, et inversement '
                'tenter de convertir un u32 en char avec char::from_u32(...), qui renvoie une '
                'Option car tous les nombres ne correspondent pas à un caractère Unicode valide.',
          ],
          analogy:
              'bool est un interrupteur à deux positions, mais on peut câbler plusieurs '
              'interrupteurs ensemble (&&, ||) pour piloter un système plus complexe. char est '
              'comme une carte d\'identité individuelle qui, en plus de porter un symbole, sait '
              'elle-même répondre à des questions sur sa propre nature (« suis-je une lettre ? », '
              '« suis-je un chiffre ? »).',
          codeExample: const CodeExample(
            caption: 'Méthodes utiles de bool et char',
            code: '''fn main() {
    let age = 20;
    let a_un_diplome = true;
    let est_eligible = age >= 18 && a_un_diplome;
    println!("eligible: {}", est_eligible);

    let caracteres = ['a', 'Z', '9', ' ', 'é'];
    for c in caracteres {
        println!(
            "{} -> alphabetique: {}, numerique: {}, espace: {}",
            c,
            c.is_alphabetic(),
            c.is_numeric(),
            c.is_whitespace()
        );
    }

    let code = 'A' as u32;
    println!("code Unicode de A : {}", code);
}''',
            lineNotes: [
              LineNote(line: 4, explanation: 'est_eligible combine deux conditions avec && dans une variable nommée, plus lisible qu\'une condition répétée.'),
              LineNote(line: 7, explanation: 'Un tableau de char peut mélanger lettres, chiffres, espace et caractères accentués.'),
              LineNote(line: 12, explanation: 'is_alphabetic() fonctionne aussi pour les lettres accentuées comme é, contrairement à une comparaison manuelle a-z.'),
              LineNote(line: 18, explanation: 'as u32 convertit un char en son code Unicode numérique.'),
            ],
          ),
          keyPoints: const [
            'bool se combine avec &&, || et ! pour construire des conditions lisibles, '
                'éventuellement nommées dans une variable.',
            'char représente un caractère Unicode complet, avec des méthodes comme '
                'is_alphabetic(), is_numeric(), is_whitespace().',
            'as u32 convertit un char en son code Unicode ; char::from_u32(n) fait l\'inverse et '
                'renvoie une Option.',
          ],
          warnings: const [
            'Une comparaison manuelle comme c >= \'a\' && c <= \'z\' ignore les lettres accentuées '
                'et les majuscules : préférez les méthodes is_alphabetic()/is_uppercase() fournies par char.',
          ],
          commonMistakes: const [
            'Écrire une condition booléenne complexe directement dans un if sans la nommer, ce qui '
                'nuit à la lisibilité (préférer let est_eligible = ...; puis if est_eligible {...}).',
            'Oublier que char::from_u32 renvoie une Option<char> et non un char directement, car '
                'certains nombres ne correspondent à aucun caractère Unicode valide.',
          ],
          devTip:
              'Pour valider une saisie utilisateur caractère par caractère (mot de passe, code '
              'postal...), préférez toujours les méthodes is_* de char à des comparaisons '
              'manuelles de plages : elles sont plus sûres et plus lisibles.',
          exerciseId: 'ex-l-2-3-3',
          correction:
              '\'9\'.is_numeric() vaut true (c\'est un chiffre), \'a\'.is_alphabetic() vaut true '
              '(c\'est une lettre), et \' \'.is_whitespace() vaut true (c\'est une espace) : les '
              'trois méthodes ciblent chacune une catégorie précise de caractère.',
          summary:
              'bool se combine avec des opérateurs logiques pour des conditions lisibles ; char '
              'offre des méthodes comme is_alphabetic(), is_numeric() et is_whitespace() bien plus '
              'fiables que des comparaisons manuelles.',
        ),
      ],
    ),
    chapterN2C4,
  ],
);
