import '../../../domain/models/exercise.dart';

final exercisesLevel04 = <Exercise>[
  Exercise(
    id: 'ex-l-4-1-1',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-4',
    title: 'Écrire une fonction est_pair',
    prompt:
        'Écrivez une fonction est_pair qui prend un entier i32 en paramètre et renvoie un bool '
        'indiquant si ce nombre est pair (true) ou non (false), sans utiliser de mot-clé return explicite.',
    correctAnswer: '''fn est_pair(nombre: i32) -> bool {
    nombre % 2 == 0
}''',
    explanation:
        'La fonction prend un paramètre nombre: i32, déclare un retour -> bool, et renvoie '
        'directement l\'expression nombre % 2 == 0 (sans point-virgule) qui vaut true si le reste '
        'de la division par 2 est nul.',
    detailedCorrection:
        'La signature fn est_pair(nombre: i32) -> bool précise un paramètre typé i32 nommé nombre '
        'et un retour de type bool. Le corps de la fonction contient une seule expression, nombre '
        '% 2 == 0, qui évalue à true quand le reste de la division entière de nombre par 2 vaut 0 '
        '(nombre pair), et à false sinon. L\'absence de point-virgule à la fin de cette ligne est '
        'essentielle : c\'est ce qui en fait la valeur de retour implicite de la fonction, '
        'équivalent à un return nombre % 2 == 0; explicite mais plus idiomatique en Rust. Une '
        'version avec return fonctionnerait aussi mais l\'énoncé demandait explicitement de ne pas '
        'l\'utiliser.',
  ),
  Exercise(
    id: 'ex-l-4-1-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-4',
    title: 'Pourquoi ce code ne compile-t-il pas ?',
    prompt: 'Ce code ne compile pas. Quelle est la cause de l\'erreur ?',
    codeSnippet: '''fn carre(x: i32) -> i32 {
    x * x;
}''',
    choices: const [
      'x * x n\'est pas une opération valide en Rust',
      'Le point-virgule transforme x * x en statement qui vaut (), incompatible avec le retour attendu i32',
      'Il manque le mot-clé return devant x * x',
      'Le paramètre x devrait être mut',
    ],
    correctAnswer: 'Le point-virgule transforme x * x en statement qui vaut (), incompatible avec le retour attendu i32',
    explanation:
        'Le point-virgule après x * x en fait un statement qui s\'évalue à (), alors que la '
        'fonction annonce -> i32 : les types ne correspondent pas.',
    detailedCorrection:
        'La bonne réponse est que le point-virgule transforme x * x en statement de valeur (). '
        'x * x est une opération parfaitement valide (élimine la première proposition), et return '
        'n\'est pas obligatoire : la dernière expression sans point-virgule suffit à devenir la '
        'valeur de retour (élimine la troisième proposition). Le paramètre x n\'a besoin de mut '
        'que s\'il est réassigné à l\'intérieur de la fonction, ce qui n\'est pas le cas ici '
        '(élimine la quatrième proposition). La véritable cause est que x * x; avec point-virgule '
        'est un statement qui ne produit aucune valeur utilisable (type ()), alors que la '
        'signature -> i32 exige que le corps de la fonction s\'évalue en un i32 : retirer le '
        'point-virgule (x * x) corrige l\'erreur en restaurant le retour implicite.',
  ),
  Exercise(
    id: 'ex-l-4-2-1',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-4',
    title: 'Visibilité d\'une fonction de module',
    prompt:
        'Vrai ou faux ? Dans le code suivant, l\'appel mathematiques::interne_non_publique() '
        'depuis fn main() compile sans erreur.',
    codeSnippet: '''mod mathematiques {
    pub fn addition(a: i32, b: i32) -> i32 {
        a + b
    }

    fn interne_non_publique() -> i32 {
        42
    }
}

fn main() {
    println!("{}", mathematiques::interne_non_publique());
}''',
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation:
        'Faux : interne_non_publique n\'est pas déclarée pub, elle est donc privée au module '
        'mathematiques et inaccessible depuis main.',
    detailedCorrection:
        'Par défaut, tout élément déclaré dans un module est privé, c\'est-à-dire visible '
        'uniquement à l\'intérieur de ce module (et de ses descendants). Ici, fn '
        'interne_non_publique() -> i32 n\'est précédée d\'aucun pub, contrairement à pub fn '
        'addition. Tenter de l\'appeler depuis fn main(), qui est en dehors du module '
        'mathematiques, provoque donc l\'erreur de compilation « function `interne_non_publique` '
        'is private ». Pour que l\'appel fonctionne, il faudrait ajouter pub devant sa '
        'déclaration : pub fn interne_non_publique() -> i32. Ce ne serait vrai que si la fonction '
        'avait été explicitement marquée pub, ce qui n\'est pas le cas dans ce code.',
  ),
  Exercise(
    id: 'ex-l-4-2-2',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-4',
    title: 'Que va afficher ce programme réparti sur deux fichiers ?',
    prompt: 'Ce projet Cargo contient deux fichiers. Quelle sera la sortie du programme une fois compilé et exécuté ?',
    codeSnippet: '''// Fichier src/operations.rs
pub fn addition(a: i32, b: i32) -> i32 {
    a + b
}

// Fichier src/main.rs
mod operations;

fn main() {
    let resultat = operations::addition(2, 3);
    println!("2 + 3 = {}", resultat);
}''',
    correctAnswer: '2 + 3 = 5',
    explanation:
        'mod operations; charge le fichier src/operations.rs, dont la fonction addition(2, 3) '
        'renvoie 5 (2 + 3), affiché via println!.',
    detailedCorrection:
        'mod operations; dans src/main.rs (sans accolades ni corps) indique à Rust de charger le '
        'contenu du module operations depuis le fichier src/operations.rs. Ce fichier définit pub '
        'fn addition(a: i32, b: i32) -> i32 { a + b }, rendue accessible depuis l\'extérieur du '
        'module grâce à pub. L\'appel operations::addition(2, 3) exécute donc a + b avec a = 2 et '
        'b = 3, ce qui renvoie 5. Ce résultat est stocké dans resultat, puis affiché par '
        'println!("2 + 3 = {}", resultat);, qui remplace {} par la valeur de resultat. La sortie '
        'exacte est donc « 2 + 3 = 5 ».',
  ),
  Exercise(
    id: 'ex-l-4-3-1',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-4',
    title: 'Trouver l\'erreur : panique sur un tableau vide',
    prompt:
        'Cette fonction plante avec \'index out of bounds\' quand on l\'appelle avec un tableau '
        'vide. Quelle est l\'erreur et comment la corriger avec une clause de garde ?',
    codeSnippet: '''fn min_max(nombres: &[i32]) -> (i32, i32) {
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

    (min, max)
}

fn main() {
    let valeurs: [i32; 0] = [];
    let (min, max) = min_max(&valeurs);
    println!("min: {}, max: {}", min, max);
}''',
    correctAnswer:
        'Il manque une clause de garde en début de fonction qui vérifie nombres.is_empty() et '
        'retourne un résultat spécial (par exemple en changeant le type de retour en '
        'Option<(i32, i32)> et en faisant return None;) avant d\'accéder à nombres[0], qui '
        'panique sur un tableau vide.',
    explanation:
        'nombres[0] est exécuté sans vérifier que nombres contient au moins un élément ; sur un '
        'tableau vide, cet accès provoque une panique \'index out of bounds\'.',
    detailedCorrection:
        'La fonction accède directement à nombres[0] pour initialiser min et max, en supposant '
        'implicitement que le tableau contient au moins un élément. Or valeurs est ici un tableau '
        'vide ([i32; 0]), donc nombres[0] tente d\'accéder à un index qui n\'existe pas, ce qui '
        'déclenche une panique à l\'exécution \'index out of bounds: the len is 0 but the index '
        'is 0\'. La correction idiomatique consiste à changer le type de retour en '
        'Option<(i32, i32)> et à ajouter une clause de garde tout au début : if '
        'nombres.is_empty() { return None; }, avant toute utilisation de nombres[0]. Le reste de '
        'la fonction se termine alors par Some((min, max)) plutôt que (min, max), et l\'appelant '
        'doit gérer le cas None (par exemple avec if let ou match), ce qui rend le cas du tableau '
        'vide explicite plutôt que de provoquer un crash.',
  ),
  Exercise(
    id: 'ex-l-4-3-2',
    type: ExerciseType.completerCode,
    levelId: 'niveau-4',
    title: 'Regrouper des imports avec use',
    prompt:
        'Complétez la ligne use pour importer à la fois addition et avance::carre du module '
        'mathematiques, en une seule instruction groupée.',
    codeSnippet: '''mod mathematiques {
    pub fn addition(a: i32, b: i32) -> i32 {
        a + b
    }

    pub mod avance {
        pub fn carre(x: i32) -> i32 {
            x * x
        }
    }
}

use ___;

fn main() {
    println!("{}", addition(2, 3));
    println!("{}", carre(4));
}''',
    correctAnswer: 'mathematiques::{addition, avance::carre}',
    explanation:
        'Les accolades permettent de regrouper plusieurs chemins partageant le même préfixe '
        'mathematiques:: en une seule instruction use.',
    detailedCorrection:
        'use mathematiques::{addition, avance::carre}; importe à la fois la fonction addition '
        'directement dans mathematiques, et la fonction carre située plus profondément dans '
        'mathematiques::avance, en partageant le préfixe commun mathematiques:: grâce aux '
        'accolades. Cela évite d\'écrire deux lignes séparées (use mathematiques::addition; puis '
        'use mathematiques::avance::carre;), qui fonctionneraient tout aussi bien mais de façon '
        'plus répétitive. Une fois cet import fait, addition(2, 3) et carre(4) sont utilisables '
        'directement dans main() sans préfixe.',
  ),
];
