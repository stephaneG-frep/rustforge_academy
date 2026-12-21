import '../../../../domain/models/lesson.dart';

/// Niveau 4 — chapitre complémentaire : récursivité et premiers tests.
final chapterN4C4 = Chapter(
  id: 'n4-c4',
  levelId: 'niveau-4',
  title: 'Récursivité et premiers tests',
  description: "Écrire des fonctions qui s'appellent elles-mêmes, puis vérifier automatiquement ses fonctions avec #[test] et cargo test.",
  lessons: [
    Lesson(
      id: 'l-4-4-1',
      chapterId: 'n4-c4',
      title: 'Les fonctions récursives',
      objective: "Écrire une fonction récursive correcte, avec un cas de base qui arrête les appels, et connaître ses limites.",
      estimatedMinutes: 8,
      introduction:
          "Une fonction récursive s'appelle elle-même, sur un problème plus petit. C'est une façon naturelle de résoudre les problèmes qui se décomposent en versions plus petites d'eux-mêmes.",
      explanation: const [
        "Toute fonction récursive a deux parties. Le cas de base traite le problème le plus simple directement, sans appel récursif : factorielle(0) vaut 1. Le cas récursif ramène le problème à un problème plus petit : factorielle(n) vaut n × factorielle(n - 1).",
        "À chaque appel, Rust empile un nouveau cadre sur la pile d'appels, avec ses propres paramètres. factorielle(3) appelle factorielle(2), qui appelle factorielle(1), puis factorielle(0). Celui-ci renvoie 1 sans rien appeler, et les résultats remontent : 1, puis 1, puis 2, puis 6.",
        "Sans cas de base, ou si le problème ne rétrécit pas, la fonction s'appelle à l'infini. La pile d'appels finit par déborder et le programme s'arrête avec « thread 'main' has overflowed its stack ». Le compilateur repère les cas évidents et affiche le warning « function cannot return without recursing ».",
        "Rust ne garantit pas l'optimisation des appels terminaux : une récursion très profonde, de plusieurs centaines de milliers d'appels, peut déborder même si elle est correcte. Dans ce cas, une boucle est préférable. La récursion reste idéale pour les structures naturellement récursives, comme les arbres ou les dossiers.",
      ],
      analogy:
          "La récursion, ce sont des poupées russes : pour compter les poupées, vous ouvrez la première et comptez celles qu'elle contient, avec la même méthode. Le cas de base est la plus petite poupée, pleine, qui ne s'ouvre pas : c'est elle qui arrête le processus.",
      codeExample: const CodeExample(
        caption: 'Deux fonctions récursives',
        code: r'''fn factorielle(n: u64) -> u64 {
    if n == 0 {
        1
    } else {
        n * factorielle(n - 1)
    }
}

fn somme_chiffres(n: u32) -> u32 {
    if n < 10 {
        return n;
    }
    n % 10 + somme_chiffres(n / 10)
}

fn main() {
    println!("5! = {}", factorielle(5));
    println!("somme des chiffres de 1234 = {}", somme_chiffres(1234));
}''',
        lineNotes: [
          LineNote(line: 2, explanation: 'Le cas de base : 0! vaut 1, sans nouvel appel.'),
          LineNote(line: 5, explanation: 'Le cas récursif, sur un problème plus petit (n - 1).'),
          LineNote(line: 10, explanation: 'Un nombre d\'un seul chiffre est sa propre somme : cas de base.'),
          LineNote(line: 13, explanation: 'Le dernier chiffre (n % 10) plus la somme des autres (n / 10) : 4 + somme(123).'),
          LineNote(line: 17, explanation: 'Affiche « 5! = 120 ».'),
          LineNote(line: 18, explanation: 'Affiche 10, car 1 + 2 + 3 + 4 = 10.'),
        ],
      ),
      diagram: r'''factorielle(3)
  = 3 * factorielle(2)
        = 2 * factorielle(1)
              = 1 * factorielle(0)
                    = 1          <- cas de base
              = 1 * 1 = 1
        = 2 * 1 = 2
  = 3 * 2 = 6''',
      keyPoints: const [
        "Une fonction récursive a toujours un cas de base, traité sans appel récursif.",
        "Chaque appel récursif doit porter sur un problème plus petit, qui finit par atteindre le cas de base.",
        "Une récursion trop profonde fait déborder la pile : pour de très longues répétitions, préférez une boucle.",
      ],
      warnings: const [
        "Les résultats grossissent vite : factorielle(21) dépasse la capacité d'un u64. En mode debug, le programme s'arrête alors avec « attempt to multiply with overflow ».",
      ],
      commonMistakes: const [
        "Oublier le cas de base : la fonction s'appelle à l'infini et la pile déborde.",
        "Écrire un cas de base qui n'est jamais atteint, par exemple tester n == 0 en partant d'un nombre négatif qui décroît.",
        "Utiliser la récursion naïve pour Fibonacci sur de grandes valeurs : fib(n - 1) + fib(n - 2) recalcule les mêmes valeurs un nombre exponentiel de fois.",
      ],
      devTip:
          "Pour écrire une fonction récursive, commencez toujours par le cas de base, puis supposez que l'appel récursif fonctionne déjà et demandez-vous seulement comment l'utiliser. C'est plus simple que de suivre tous les appels de tête.",
      exerciseId: 'ex-l-4-4-1',
      correction:
          "compte(3) affiche 3 puis appelle compte(2), qui affiche 2 puis appelle compte(1), qui affiche 1 puis appelle compte(0). Celui-ci atteint le cas de base et affiche « décollage ».",
      summary:
          "Une fonction récursive s'appelle elle-même sur un problème plus petit, jusqu'à un cas de base traité directement. Sans cas de base, la pile d'appels déborde.",
    ),
    Lesson(
      id: 'l-4-4-2',
      chapterId: 'n4-c4',
      title: 'Premiers tests unitaires avec #[test]',
      objective: "Écrire de petites fonctions de test avec #[test], assert! et assert_eq!, et les lancer avec cargo test.",
      estimatedMinutes: 8,
      introduction:
          "Plutôt que de vérifier vos fonctions à la main avec des println!, vous pouvez écrire des tests que Cargo exécute automatiquement. Rust intègre cet outil directement, sans rien installer.",
      explanation: const [
        "Un test est une fonction sans paramètre précédée de l'attribut #[test]. Elle appelle le code à vérifier et compare le résultat à la valeur attendue. Si elle se termine normalement, le test réussit ; si elle panique, il échoue.",
        "assert!(condition) panique si la condition est fausse. assert_eq!(obtenu, attendu) panique si les deux valeurs diffèrent, et affiche les deux, ce qui aide beaucoup à comprendre l'échec. assert_ne! vérifie au contraire que deux valeurs diffèrent.",
        "On regroupe les tests dans un module tests, placé en bas du fichier et précédé de #[cfg(test)] : ce module n'est compilé que pour cargo test, pas dans le programme final. La ligne use super::*; rend accessibles les fonctions du fichier.",
        "cargo test compile le projet en mode test, lance chaque test et affiche un bilan : « test result: ok. 2 passed; 0 failed ». On peut ne lancer que les tests dont le nom contient un mot : cargo test pair.",
        "Le niveau 16 approfondit les tests : tests d'intégration, tests de documentation, organisation. Mais ces quelques lignes suffisent déjà à vérifier chaque fonction que vous écrivez.",
      ],
      analogy:
          "Un test, c'est la grille de correction d'un exercice : au lieu de revérifier chaque copie à la main, vous écrivez une fois les réponses attendues, et cargo test corrige tout le programme en quelques secondes, à chaque modification.",
      codeExample: const CodeExample(
        caption: 'Une fonction et ses tests',
        code: r'''fn est_pair(n: i32) -> bool {
    n % 2 == 0
}

fn main() {
    println!("4 est pair : {}", est_pair(4));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn quatre_est_pair() {
        assert!(est_pair(4));
    }

    #[test]
    fn moins_trois_est_impair() {
        assert_eq!(est_pair(-3), false);
    }
}''',
        lineNotes: [
          LineNote(line: 9, explanation: 'Le module n\'est compilé que pour cargo test.'),
          LineNote(line: 11, explanation: 'Importe tout ce que définit le fichier, dont est_pair.'),
          LineNote(line: 13, explanation: '#[test] marque la fonction comme un test.'),
          LineNote(line: 15, explanation: 'Échoue si est_pair(4) renvoie false.'),
          LineNote(line: 20, explanation: 'Compare la valeur obtenue à la valeur attendue.'),
        ],
      ),
      keyPoints: const [
        "Une fonction marquée #[test] réussit si elle se termine, et échoue si elle panique.",
        "assert! vérifie une condition, assert_eq! compare deux valeurs et les affiche en cas d'échec.",
        "Les tests vont dans un module tests marqué #[cfg(test)], avec use super::*;.",
        "cargo test lance tous les tests et affiche le bilan.",
      ],
      warnings: const [
        "Un test qui passe ne prouve pas que la fonction est juste : il prouve seulement qu'elle donne le bon résultat pour ces valeurs-là. Testez aussi les cas limites : 0, les nombres négatifs, une chaîne vide…",
      ],
      commonMistakes: const [
        "Oublier #[test] : la fonction est compilée mais jamais lancée, et cargo test affiche « 0 passed ».",
        "Oublier use super::*; : le module tests ne voit pas les fonctions du fichier.",
        "Inverser l'ordre des valeurs dans assert_eq! : par convention, la valeur obtenue vient en premier (left), la valeur attendue en second (right).",
      ],
      devTip:
          "Prenez l'habitude d'écrire un test dès qu'une fonction est finie, et un test qui reproduit chaque bug avant de le corriger : le bug ne pourra plus revenir sans que cargo test le signale.",
      exerciseId: 'ex-l-4-4-2',
      correction:
          "#[cfg(test)] demande de ne compiler le module tests que pour cargo test : il n'alourdit pas le programme final et n'est pas compilé par cargo build.",
      summary:
          "Les tests unitaires sont des fonctions #[test] rangées dans un module #[cfg(test)] ; assert! et assert_eq! vérifient les résultats, et cargo test les lance tous.",
    ),
  ],
);
