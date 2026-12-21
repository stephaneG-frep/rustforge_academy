import '../../../domain/models/lesson.dart';
import 'extra/level04_extra.dart';

final level04 = LearningLevel(
  id: 'niveau-4',
  index: 4,
  title: 'Fonctions et modules',
  subtitle: 'Écrire des fonctions et organiser son code en modules et en crates.',
  chapters: [
    Chapter(
      id: 'n4-c1',
      levelId: 'niveau-4',
      title: 'Écrire des fonctions',
      description: 'Déclarer des fonctions, typer leurs paramètres et comprendre le retour implicite.',
      lessons: [
        Lesson(
          id: 'l-4-1-1',
          chapterId: 'n4-c1',
          title: 'Déclarer des fonctions et leurs paramètres',
          objective: 'Déclarer des fonctions avec des paramètres typés et une valeur de retour explicite.',
          estimatedMinutes: 7,
          introduction:
              'Une fonction Rust se déclare avec fn, exige un type explicite pour chaque paramètre, '
              'et précise son type de retour après une flèche ->.',
          explanation: const [
            'La syntaxe générale est fn nom_fonction(parametre1: Type1, parametre2: Type2) -> '
                'TypeRetour { ... }. Contrairement à des langages comme Python ou JavaScript, '
                'chaque paramètre doit avoir un type explicite : Rust n\'infère jamais les types de '
                'paramètres d\'une fonction, même s\'il infère très bien les types des variables locales.',
            'Si une fonction ne renvoie rien d\'utile, on omet -> TypeRetour : son type de retour '
                'implicite est () (le « tuple unité », équivalent d\'un « rien » explicite). C\'est '
                'le cas de la plupart des fonctions qui ne font qu\'afficher quelque chose avec println!.',
            'Les paramètres sont passés par valeur par défaut : la fonction reçoit une copie (pour '
                'les types simples comme i32) ou prend possession de la valeur (pour les types comme '
                'String), selon les règles d\'ownership vues plus tard. Pour l\'instant, il suffit '
                'de savoir que chaque paramètre a un type précis et fixe.',
            'L\'ordre des fonctions dans un fichier n\'a pas d\'importance en Rust : on peut appeler '
                'une fonction définie plus bas dans le fichier, contrairement à certains langages qui '
                'exigent une déclaration préalable. Seule fn main() a besoin d\'exister quelque part '
                'dans le crate binaire.',
          ],
          analogy:
              'Une fonction Rust est comme une recette de cuisine avec une liste d\'ingrédients '
              'typée avec précision (200g de farine, pas juste « de la farine ») et un plat de '
              'sortie annoncé à l\'avance : impossible de commencer sans connaître exactement ce '
              'qu\'on met dedans et ce qu\'on va obtenir.',
          codeExample: const CodeExample(
            caption: 'Fonctions avec paramètres typés et valeur de retour',
            code: '''fn saluer(nom: &str) {
    println!("Bonjour, {} !", nom);
}

fn addition(a: i32, b: i32) -> i32 {
    a + b
}

fn main() {
    saluer("RustForge");
    let somme = addition(3, 4);
    println!("3 + 4 = {}", somme);
}''',
            lineNotes: [
              LineNote(line: 1, explanation: 'nom: &str est un paramètre typé explicitement ; pas de -> donc retour implicite ().'),
              LineNote(line: 5, explanation: '-> i32 annonce le type de retour de addition.'),
              LineNote(line: 6, explanation: 'a + b sans point-virgule : c\'est la valeur retournée par la fonction.'),
              LineNote(line: 11, explanation: 'L\'appel addition(3, 4) renvoie un i32 stocké dans somme.'),
            ],
          ),
          keyPoints: const [
            'Chaque paramètre d\'une fonction doit avoir un type explicite : aucune inférence sur les paramètres.',
            'Le type de retour se déclare après -> ; son absence signifie un retour implicite ().',
            'L\'ordre de déclaration des fonctions dans le fichier n\'a pas d\'importance.',
          ],
          warnings: const [
            'Une fonction déclarée avec -> TypeRetour doit obligatoirement renvoyer une valeur de ce '
                'type sur tous ses chemins d\'exécution, sinon le code ne compile pas.',
          ],
          commonMistakes: const [
            'Oublier le type d\'un paramètre (fn addition(a, b) -> i32) : Rust exige toujours fn '
                'addition(a: i32, b: i32) -> i32.',
            'Mettre un point-virgule après la dernière expression d\'une fonction censée la '
                'retourner (a + b;) : cela transforme l\'expression en instruction qui renvoie (), '
                'provoquant une erreur de type au niveau du -> i32.',
          ],
          devTip:
              'Donnez des noms de paramètres explicites même quand le type semble suffire (préférez '
              'fn addition(premier: i32, second: i32) à fn addition(a: i32, b: i32) dans du code '
              'réel) : cela documente l\'intention pour les futurs lecteurs.',
          exerciseId: 'ex-l-4-1-1',
          correction:
              'La fonction demandée est fn est_pair(nombre: i32) -> bool { nombre % 2 == 0 }, avec '
              'un paramètre typé i32, un retour bool, et le corps qui renvoie directement le '
              'résultat du test de parité sans point-virgule ni return explicite.',
          summary:
              'Une fonction Rust exige des paramètres explicitement typés et un type de retour '
              'annoncé après -> ; sans -> le retour implicite est ().',
        ),
        Lesson(
          id: 'l-4-1-2',
          chapterId: 'n4-c1',
          title: 'Expressions, statements et retour implicite',
          objective: 'Distinguer une expression (qui produit une valeur) d\'un statement (qui ne produit aucune valeur), et comprendre le retour implicite d\'une fonction.',
          estimatedMinutes: 7,
          introduction:
              'En Rust, presque tout est une expression qui produit une valeur, sauf les statements '
              'qui se terminent par un point-virgule : cette distinction explique pourquoi le '
              'point-virgule change tout.',
          explanation: const [
            'Un statement (instruction) exécute une action mais ne produit pas de valeur '
                'utilisable ; il se termine typiquement par un point-virgule. let x = 5; est un '
                'statement : il ne peut pas être utilisé comme valeur, contrairement à certains '
                'langages comme le C.',
            'Une expression, à l\'inverse, s\'évalue en une valeur : 5 + 3, addition(2, 4), ou un '
                'bloc { ... } dont la dernière ligne n\'a pas de point-virgule sont toutes des '
                'expressions. Un bloc { instructions; expression_finale } s\'évalue lui-même à la '
                'valeur de son expression finale, s\'il en a une.',
            'C\'est ce mécanisme qui permet le retour implicite d\'une fonction : la dernière '
                'expression du corps de la fonction (sans point-virgule) devient automatiquement sa '
                'valeur de retour, sans besoin de return. return reste utile pour sortir tôt d\'une '
                'fonction, avant sa dernière ligne, typiquement dans une branche conditionnelle.',
            'Ajouter un point-virgule à la fin d\'une expression la transforme en statement qui '
                's\'évalue à () : c\'est l\'erreur la plus fréquente chez les débutants venant d\'un '
                'autre langage, où le point-virgule est une simple habitude syntaxique sans '
                'conséquence sur le type.',
          ],
          analogy:
              'Une expression est comme une balance qui rend toujours un poids en résultat. Un '
              'point-virgule, c\'est comme jeter ce résultat à la poubelle juste après l\'avoir '
              'pesé : l\'action a eu lieu, mais plus personne ne récupère la valeur obtenue.',
          codeExample: const CodeExample(
            caption: 'Expression vs statement et retour implicite',
            code: '''fn carre(x: i32) -> i32 {
    x * x
}

fn carre_avec_return(x: i32) -> i32 {
    return x * x;
}

fn main() {
    let resultat = {
        let a = 3;
        let b = 4;
        a + b
    };

    println!("resultat du bloc : {}", resultat);
    println!("carre(5) = {}", carre(5));
    println!("carre_avec_return(5) = {}", carre_avec_return(5));
}''',
            lineNotes: [
              LineNote(line: 2, explanation: 'x * x sans point-virgule : c\'est l\'expression finale, donc la valeur retournée.'),
              LineNote(line: 6, explanation: 'return x * x; sort explicitement de la fonction avec la même valeur.'),
              LineNote(line: 10, explanation: 'Le bloc { ... } s\'évalue à la valeur de sa dernière expression (a + b), assignée à resultat.'),
              LineNote(line: 13, explanation: 'a + b sans point-virgule : expression finale du bloc, donc sa valeur.'),
            ],
          ),
          keyPoints: const [
            'Un statement (terminé par ;) ne produit aucune valeur utilisable ; une expression s\'évalue en une valeur.',
            'La dernière expression sans point-virgule d\'un bloc de fonction devient sa valeur de retour implicite.',
            'return permet de sortir tôt d\'une fonction, avant sa dernière ligne.',
            'Un bloc { } est lui-même une expression : il s\'évalue à sa dernière expression interne.',
          ],
          warnings: const [
            'Ajouter un point-virgule après la dernière ligne d\'une fonction censée retourner une '
                'valeur (x * x;) transforme cette ligne en statement qui vaut (), ce qui provoque '
                'une erreur de type au niveau du -> i32.',
          ],
          commonMistakes: const [
            'Mettre systématiquement un point-virgule par réflexe, y compris sur la dernière ligne '
                'd\'un bloc dont on attend la valeur.',
            'Croire que return est obligatoire pour retourner une valeur en Rust : c\'est un outil '
                'pour sortir tôt, pas la façon normale de retourner la valeur finale.',
          ],
          devTip:
              'Si le compilateur vous dit qu\'une fonction censée retourner un i32 « retourne () » '
              'alors que la dernière ligne semble correcte, la première chose à vérifier est un '
              'point-virgule oublié sur cette dernière ligne.',
          exerciseId: 'ex-l-4-1-2',
          correction:
              'La fonction carre a un type de retour -> i32 mais son corps se termine par x * x; '
              '(avec point-virgule), ce qui en fait un statement de valeur () : le compilateur '
              'refuse car () ne correspond pas à i32. Retirer le point-virgule corrige l\'erreur.',
          summary:
              'Un statement (terminé par ;) ne produit pas de valeur ; une expression si. La '
              'dernière expression sans point-virgule d\'une fonction devient automatiquement sa '
              'valeur de retour.',
        ),
      ],
    ),
    Chapter(
      id: 'n4-c2',
      levelId: 'niveau-4',
      title: 'Organiser le code avec les modules',
      description: 'Organiser le code en modules, contrôler leur visibilité et structurer un projet multi-fichiers.',
      lessons: [
        Lesson(
          id: 'l-4-2-1',
          chapterId: 'n4-c2',
          title: 'Modules avec mod, pub et use',
          objective: 'Organiser du code en modules avec mod, contrôler leur visibilité avec pub, et les importer avec use.',
          estimatedMinutes: 8,
          introduction:
              'Les modules permettent de regrouper du code lié et de contrôler ce qui est visible '
              'depuis l\'extérieur, à l\'aide des mots-clés mod, pub et use.',
          explanation: const [
            'mod nom_module { ... } déclare un module et regroupe des fonctions, structures ou '
                'd\'autres modules à l\'intérieur. Par défaut, tout ce qui est déclaré dans un '
                'module est privé : seul le module lui-même et ses descendants y ont accès.',
            'Le mot-clé pub rend un élément public, c\'est-à-dire visible depuis l\'extérieur du '
                'module qui le contient. On peut rendre publique une fonction (pub fn), une '
                'structure (pub struct) et même le module lui-même (pub mod), chaque niveau devant '
                'être marqué pub pour rester accessible de l\'extérieur.',
            'On accède à un élément d\'un module via le chemin complet séparé par :: , comme '
                'mathematiques::operations::addition(2, 3). Pour éviter de répéter ce chemin à '
                'chaque appel, use mathematiques::operations::addition; importe le nom dans la '
                'portée courante, permettant d\'écrire simplement addition(2, 3).',
            'Les modules peuvent être imbriqués (un mod dans un mod), et chaque module a accès aux '
                'éléments privés de ses parents et de lui-même, mais pas l\'inverse : un enfant peut '
                'voir ce que son parent expose en interne, tandis qu\'un élément privé reste '
                'invisible à l\'extérieur du module qui le déclare, même pour un module frère.',
          ],
          analogy:
              'Un module est comme un service dans une entreprise : chaque service a ses dossiers '
              'internes (privés, consultables seulement par ses membres) et son guichet public (pub) '
              'où les autres services peuvent venir chercher exactement ce qui est autorisé. use, '
              'c\'est se faire livrer directement le document à son propre bureau plutôt que d\'aller '
              'le chercher au guichet à chaque fois.',
          codeExample: const CodeExample(
            caption: 'Module, visibilité et import',
            code: '''mod mathematiques {
    pub fn addition(a: i32, b: i32) -> i32 {
        a + b
    }

    fn interne_non_publique() -> i32 {
        42
    }

    pub mod avance {
        pub fn carre(x: i32) -> i32 {
            x * x
        }
    }
}

use mathematiques::addition;

fn main() {
    println!("addition : {}", addition(2, 3));
    println!("carre : {}", mathematiques::avance::carre(5));
}''',
            lineNotes: [
              LineNote(line: 1, explanation: 'mod mathematiques { ... } déclare un module regroupant du code lié.'),
              LineNote(line: 2, explanation: 'pub fn rend addition accessible depuis l\'extérieur du module.'),
              LineNote(line: 6, explanation: 'interne_non_publique n\'est pas pub : inaccessible en dehors de mathematiques.'),
              LineNote(line: 17, explanation: 'use importe addition dans la portée courante pour l\'appeler sans préfixe.'),
            ],
          ),
          keyPoints: const [
            'mod regroupe du code lié dans un module ; tout y est privé par défaut.',
            'pub rend un élément (fonction, struct, module) visible depuis l\'extérieur, chaque niveau devant être marqué pub.',
            'use importe un chemin dans la portée courante pour éviter de le répéter à chaque appel.',
          ],
          warnings: const [
            'Rendre un module pub ne rend pas automatiquement publics les éléments qu\'il contient : '
                'chaque fonction ou struct doit être marquée pub individuellement.',
          ],
          commonMistakes: const [
            'Oublier pub sur une fonction censée être appelée depuis l\'extérieur du module, ce qui '
                'provoque une erreur « function is private » à la compilation.',
            'Confondre le chemin complet mathematiques::addition (toujours valide) avec le nom '
                'court addition (valide seulement après un use).',
          ],
          devTip:
              'Ne rendez pub que ce qui doit réellement faire partie de l\'interface publique de '
              'votre module : garder le reste privé facilite les refactorisations futures sans '
              'casser le code qui utilise votre module.',
          exerciseId: 'ex-l-4-2-1',
          correction:
              'Faux : interne_non_publique n\'est pas marquée pub, donc elle reste privée au module '
              'mathematiques et inaccessible depuis main, même si addition (qui est pub) pourrait '
              'l\'appeler en interne.',
          summary:
              'mod organise le code, pub en contrôle la visibilité niveau par niveau, et use '
              'raccourcit les chemins d\'accès répétés.',
        ),
        Lesson(
          id: 'l-4-2-2',
          chapterId: 'n4-c2',
          title: 'Crates, packages et organisation du code',
          objective: 'Comprendre la différence entre crate et package, et savoir organiser du code Rust sur plusieurs fichiers.',
          estimatedMinutes: 8,
          introduction:
              'Un projet Rust réel s\'organise en package contenant un ou plusieurs crates, eux-mêmes '
              'découpés en modules répartis sur plusieurs fichiers.',
          explanation: const [
            'Un crate est l\'unité de compilation de Rust : soit un crate binaire (produit un '
                'exécutable, point d\'entrée src/main.rs), soit un crate bibliothèque (produit une '
                'bibliothèque réutilisable, point d\'entrée src/lib.rs). Un même package peut '
                'contenir un crate bibliothèque et plusieurs crates binaires (dans src/bin/), mais '
                'au plus un seul crate bibliothèque.',
            'Un package est ce que décrit un fichier Cargo.toml : il regroupe un ou plusieurs '
                'crates liés, avec leurs métadonnées communes (nom, version, dépendances). Dans la '
                'pratique quotidienne, on parle souvent de « projet » pour désigner un package.',
            'Les modules définis avec mod peuvent vivre dans des fichiers séparés plutôt que tous '
                'imbriqués dans un seul fichier : mod operations; (sans accolades ni corps) dans '
                'main.rs indique à Rust de chercher le contenu du module soit dans '
                'src/operations.rs, soit dans src/operations/mod.rs. Cela permet de garder chaque '
                'fichier de taille raisonnable à mesure que le projet grossit.',
            'Les dépendances externes (crates publiés, appelées aussi bibliothèques tierces) se '
                'déclarent dans la section [dependencies] du Cargo.toml, avec leur nom et leur '
                'version ; Cargo les télécharge automatiquement depuis crates.io et les rend '
                'disponibles via use nom_du_crate::...;.',
          ],
          analogy:
              'Le package est l\'immeuble entier décrit sur le permis de construire (Cargo.toml). '
              'Chaque crate est un appartement autonome dans cet immeuble (un exécutable ou une '
              'bibliothèque). Les modules sont les pièces de chaque appartement, et on peut choisir '
              'de les répartir sur plusieurs fichiers plutôt que de tout entasser dans une seule '
              'grande pièce.',
          codeExample: const CodeExample(
            caption: 'Organisation multi-fichiers d\'un module',
            code: '''// Fichier src/operations.rs
pub fn addition(a: i32, b: i32) -> i32 {
    a + b
}

// Fichier src/main.rs
mod operations;

fn main() {
    let resultat = operations::addition(2, 3);
    println!("2 + 3 = {}", resultat);
}''',
            lineNotes: [
              LineNote(line: 2, explanation: 'pub fn addition est définie dans son propre fichier operations.rs.'),
              LineNote(line: 7, explanation: 'mod operations; (sans corps) charge le contenu de src/operations.rs comme module.'),
              LineNote(line: 10, explanation: 'operations::addition est appelée avec le chemin complet du module.'),
            ],
          ),
          keyPoints: const [
            'Un crate est l\'unité de compilation (binaire ou bibliothèque) ; un package (Cargo.toml) '
                'peut contenir plusieurs crates, dont au plus un crate bibliothèque.',
            'mod nom; (sans accolades) charge le module depuis un fichier séparé (src/nom.rs ou src/nom/mod.rs).',
            'Les dépendances externes se déclarent dans [dependencies] du Cargo.toml et s\'importent avec use.',
          ],
          warnings: const [
            'mod operations; dans main.rs doit correspondre à un fichier réellement présent '
                '(src/operations.rs) : sinon la compilation échoue avec une erreur de fichier introuvable.',
          ],
          commonMistakes: const [
            'Confondre crate et package : un package peut contenir plusieurs crates, mais chaque '
                'crate est une unité de compilation distincte, pas l\'inverse.',
            'Oublier de déclarer mod operations; dans main.rs après avoir créé src/operations.rs : '
                'le fichier existe mais n\'est jamais compilé car aucun mod ne le référence.',
          ],
          devTip:
              'Découpez vos modules en fichiers séparés dès qu\'un fichier dépasse quelques '
              'centaines de lignes ou regroupe des responsabilités clairement différentes : la '
              'structure de fichiers doit refléter la structure logique du code.',
          exerciseId: 'ex-l-4-2-2',
          correction:
              'Le programme affiche « 2 + 3 = 5 » : main.rs déclare mod operations; qui charge '
              'src/operations.rs, puis appelle operations::addition(2, 3), qui renvoie 5 (a + b).',
          summary:
              'Un package regroupe des crates (binaires et/ou une bibliothèque) décrits par '
              'Cargo.toml ; chaque crate peut répartir ses modules sur plusieurs fichiers via mod '
              'nom; sans corps.',
        ),
      ],
    ),
    Chapter(
      id: 'n4-c3',
      levelId: 'niveau-4',
      title: 'Aller plus loin avec les fonctions et les modules',
      description: 'Retour anticipé, valeurs multiples, visibilité restreinte et regroupement des imports.',
      lessons: [
        Lesson(
          id: 'l-4-3-1',
          chapterId: 'n4-c3',
          title: 'Retour multiple et sortie anticipée d\'une fonction',
          objective: 'Renvoyer plusieurs valeurs depuis une fonction grâce à un tuple, et sortir tôt d\'une fonction avec return dans une clause de garde.',
          estimatedMinutes: 7,
          introduction:
              'Une fonction peut renvoyer plusieurs valeurs à la fois via un tuple, et return '
              'permet de sortir immédiatement d\'une fonction avant sa dernière ligne, typiquement '
              'pour traiter des cas particuliers en premier.',
          explanation: const [
            'Pour renvoyer plusieurs valeurs, on utilise un tuple comme type de retour : fn '
                'min_max(nombres: &[i32]) -> (i32, i32) { ... }. À l\'appel, on récupère le tuple '
                'entier ou on le déstructure directement : let (min, max) = min_max(&valeurs);.',
            'return permet de sortir immédiatement d\'une fonction, à n\'importe quel endroit de '
                'son corps, sans attendre la dernière ligne. C\'est très utile pour les « clauses '
                'de garde » : traiter d\'abord les cas limites ou invalides en tout début de '
                'fonction, avec un return, pour que le reste du corps se concentre sur le cas '
                'normal sans imbrication de if.',
            'Cette approche (guard clause) rend le code plus plat et plus lisible qu\'une pyramide '
                'de if/else imbriqués : au lieu de if condition_ok { ... beaucoup de code ... } '
                'else { return erreur; }, on écrit if !condition_ok { return erreur; } suivi '
                'directement du code normal, sans indentation supplémentaire.',
            'Combiner tuple de retour et sortie anticipée est courant : une fonction peut par '
                'exemple vérifier une entrée invalide et renvoyer immédiatement une valeur par '
                'défaut, avant de calculer normalement le tuple attendu dans le cas général.',
          ],
          analogy:
              'Un tuple de retour est comme un plateau-repas qui contient plusieurs compartiments '
              'remplis en une seule fois, plutôt que de faire plusieurs allers-retours en cuisine. '
              'Une clause de garde avec return, c\'est un videur qui règle d\'abord les cas '
              'simples à l\'entrée (pas de billet -> refus immédiat) avant de laisser le reste du '
              'processus se dérouler normalement, sans avoir à vérifier le billet à chaque étape suivante.',
          codeExample: const CodeExample(
            caption: 'Tuple de retour et sortie anticipée avec return',
            code: '''fn min_max(nombres: &[i32]) -> Option<(i32, i32)> {
    if nombres.is_empty() {
        return None;
    }

    let mut min = nombres[0];
    let mut max = nombres[0];

    for &n in nombres {
        if n < min {
            min = n;
        }
        if n > max {
            max = n;
        }
    }

    Some((min, max))
}

fn main() {
    let valeurs = [4, 8, 1, 9, 3];
    if let Some((min, max)) = min_max(&valeurs) {
        println!("min: {}, max: {}", min, max);
    }
}''',
            lineNotes: [
              LineNote(line: 1, explanation: 'Le type de retour Option<(i32, i32)> combine un tuple (deux valeurs) et une Option (cas d\'échec possible).'),
              LineNote(line: 3, explanation: 'return None; sort immédiatement de la fonction : c\'est une clause de garde pour le cas d\'un tableau vide.'),
              LineNote(line: 18, explanation: 'Some((min, max)) est la dernière expression : le tuple (min, max) est renvoyé, enveloppé dans Some.'),
              LineNote(line: 23, explanation: 'if let déstructure directement le tuple à l\'intérieur du Some renvoyé par la fonction.'),
            ],
          ),
          keyPoints: const [
            'Un tuple comme type de retour permet de renvoyer plusieurs valeurs en un seul appel de fonction.',
            'return permet de sortir tôt d\'une fonction, typiquement pour traiter en premier les cas limites (clause de garde).',
            'Une clause de garde en début de fonction évite d\'imbriquer tout le code normal dans un bloc if.',
          ],
          warnings: const [
            'Sans la vérification nombres.is_empty() en tout début de fonction, accéder à '
                'nombres[0] sur un tableau vide provoquerait une panique à l\'exécution.',
          ],
          commonMistakes: const [
            'Écrire toute la logique normale à l\'intérieur d\'un if condition_ok { ... } sans '
                'else, plutôt que d\'utiliser une clause de garde avec return, ce qui ajoute un '
                'niveau d\'indentation inutile.',
            'Oublier que return dans une fonction dont le type de retour est Option<...> doit '
                'renvoyer une valeur de ce type précis (return None; et non return; seul).',
          ],
          devTip:
              'Réservez return aux sorties anticipées (clauses de garde, cas d\'erreur) et laissez '
              'le retour implicite (dernière expression sans point-virgule) gérer le cas normal en '
              'fin de fonction : cette convention rend immédiatement visible, à la lecture, où sont '
              'les cas particuliers.',
          exerciseId: 'ex-l-4-3-1',
          correction:
              'Il fallait ajouter une clause de garde if nombres.is_empty() { return None; } tout '
              'au début de la fonction, avant toute utilisation de nombres[0], pour éviter la '
              'panique sur un tableau vide tout en conservant un code normal non imbriqué pour le cas général.',
          summary:
              'Un tuple en type de retour permet de renvoyer plusieurs valeurs à la fois ; return, '
              'utilisé en clause de garde, permet de sortir tôt d\'une fonction pour traiter les '
              'cas particuliers sans imbriquer le reste du code.',
        ),
        Lesson(
          id: 'l-4-3-2',
          chapterId: 'n4-c3',
          title: 'Visibilité restreinte et regroupement des imports',
          objective: 'Affiner la visibilité d\'un élément avec pub(crate), et regrouper plusieurs imports d\'un même module avec use.',
          estimatedMinutes: 7,
          introduction:
              'Au-delà de pub et privé, Rust permet des niveaux de visibilité intermédiaires, et '
              'use propose une syntaxe groupée pour importer plusieurs éléments d\'un même chemin '
              'en une seule ligne.',
          explanation: const [
            'pub seul rend un élément visible depuis n\'importe où, y compris depuis l\'extérieur '
                'du crate (si le module racine est aussi exposé). pub(crate) restreint la '
                'visibilité à l\'intérieur du crate courant uniquement : utile pour une fonction '
                'utilitaire interne, utilisable par plusieurs modules du même projet, mais qu\'on '
                'ne veut pas exposer comme faisant partie de l\'API publique d\'une bibliothèque.',
            'Il existe aussi pub(super), qui rend un élément visible uniquement depuis le module '
                'parent direct, et pub(in chemin), qui restreint la visibilité à un module précis '
                'et ses descendants. Ces nuances permettent de construire une API avec plusieurs '
                'cercles de confiance, plutôt qu\'un simple choix binaire public/privé.',
            'Quand on importe plusieurs éléments d\'un même module, on peut les regrouper avec des '
                'accolades plutôt que d\'écrire un use par ligne : use '
                'mathematiques::{addition, soustraction, avance::carre};. On peut aussi renommer '
                'un import avec as, utile en cas de conflit de nom entre deux modules : use '
                'mathematiques::addition as add_math;.',
            'Ces outils de visibilité et d\'import ne changent rien au comportement du programme : '
                'ils documentent et contrôlent l\'intention architecturale du code, ce qui devient '
                'précieux à mesure qu\'un projet grossit et qu\'on souhaite protéger certaines '
                'parties internes contre une utilisation non prévue depuis l\'extérieur.',
          ],
          analogy:
              'pub est une porte d\'entrée ouverte à tout le monde, pub(crate) est un badge '
              'd\'accès valable uniquement à l\'intérieur du bâtiment (le crate), et pub(super) '
              'est une clé qui n\'ouvre que le bureau juste au-dessus. use groupé, c\'est demander '
              'plusieurs documents au même guichet en une seule requête plutôt que de faire la '
              'queue plusieurs fois.',
          codeExample: const CodeExample(
            caption: 'pub(crate) et import groupé avec use',
            code: '''mod mathematiques {
    pub fn addition(a: i32, b: i32) -> i32 {
        a + b
    }

    pub(crate) fn verification_interne(a: i32) -> bool {
        a >= 0
    }

    pub mod avance {
        pub fn carre(x: i32) -> i32 {
            x * x
        }
    }
}

use mathematiques::{addition, avance::carre};

fn main() {
    println!("addition : {}", addition(2, 3));
    println!("carre : {}", carre(4));
    println!("verification : {}", mathematiques::verification_interne(5));
}''',
            lineNotes: [
              LineNote(line: 6, explanation: 'pub(crate) rend la fonction visible dans tout le crate, mais pas depuis un autre crate qui dépendrait de celui-ci.'),
              LineNote(line: 17, explanation: 'use groupé avec { } importe addition et avance::carre en une seule instruction.'),
              LineNote(line: 22, explanation: 'verification_interne reste accessible ici car main() fait partie du même crate.'),
            ],
          ),
          keyPoints: const [
            'pub(crate) rend un élément visible dans tout le crate courant, sans l\'exposer comme API publique à l\'extérieur.',
            'pub(super) restreint la visibilité au module parent direct ; pub(in chemin) cible un module précis.',
            'use mathematiques::{a, b}; regroupe plusieurs imports d\'un même chemin en une seule ligne.',
          ],
          warnings: const [
            'pub(crate) n\'a de sens que dans un crate bibliothèque destiné à être utilisé par '
                'd\'autres crates : dans un simple crate binaire autonome, pub et pub(crate) se '
                'comportent souvent de façon équivalente du point de vue de l\'utilisateur final.',
          ],
          commonMistakes: const [
            'Rendre tout pub par habitude, sans envisager pub(crate) pour les éléments réellement '
                'internes au projet mais partagés entre plusieurs de ses modules.',
            'Écrire plusieurs lignes use répétant le même préfixe de chemin (use m::a; use m::b;) '
                'au lieu de les regrouper avec use m::{a, b};.',
          ],
          devTip:
              'Dans une bibliothèque destinée à être publiée, passez régulièrement en revue vos '
              'pub : chaque élément public devient un engagement de compatibilité envers vos '
              'utilisateurs, alors que pub(crate) reste librement modifiable en interne.',
          exerciseId: 'ex-l-4-3-2',
          correction:
              'verification_interne est déclarée pub(crate) et non pub : elle reste donc appelable '
              'depuis n\'importe quel module du même crate (comme main), mais serait inaccessible '
              'depuis un autre crate qui dépendrait de celui-ci en tant que bibliothèque.',
          summary:
              'pub(crate), pub(super) et pub(in chemin) offrent des niveaux de visibilité '
              'intermédiaires entre public et privé, tandis que use { } regroupe plusieurs imports '
              'd\'un même module en une seule instruction.',
        ),
      ],
    ),
    chapterN4C4,
  ],
);
