import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 15 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel15Ter = <Exercise>[
  // l-15-4-1 — Lire ligne par ligne
  Exercise(
    id: 'ex-l-15-4-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-15',
    lessonId: 'l-15-4-1',
    title: 'Un journal de 10 Go',
    prompt: "Vous devez compter les lignes contenant « ERREUR » dans un journal de 10 Go, sur une machine qui a 4 Go de mémoire. Quelle approche choisir ?",
    choices: const [
      'BufReader::new(File::open(chemin)?) puis lines()',
      'fs::read_to_string(chemin)? puis lines()',
      'fs::read(chemin)? puis une conversion en String',
      'Lire le fichier octet par octet avec File::read, sans tampon',
    ],
    correctAnswer: 'BufReader::new(File::open(chemin)?) puis lines()',
    explanation: "BufReader lit par blocs : la mémoire utilisée reste constante, quelle que soit la taille du fichier.",
    detailedCorrection:
        "read_to_string et read chargent l'intégralité du fichier en mémoire : 10 Go ne tiennent pas dans 4 Go. Lire octet par octet sans tampon ferait un appel système par octet, soit des milliards d'appels, extrêmement lent. BufReader lit des blocs de quelques kilooctets et lines() en extrait les lignes une à une : seule la ligne courante est en mémoire.",
  ),
  Exercise(
    id: 'ex-l-15-4-1-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-15',
    lessonId: 'l-15-4-1',
    title: 'Une ligne qui n\'en est pas une',
    prompt: "Ce code ne compile pas : le compilateur signale « no method named starts_with found for enum Result ». Quelle est l'erreur ?",
    codeSnippet: r'''use std::fs::File;
use std::io::{self, BufRead, BufReader};

fn compter(chemin: &str) -> io::Result<usize> {
    let lecteur = BufReader::new(File::open(chemin)?);
    let mut n = 0;
    for ligne in lecteur.lines() {
        if ligne.starts_with("ERREUR") {
            n += 1;
        }
    }
    Ok(n)
}''',
    correctAnswer: "lines() produit des io::Result<String>, pas des String : il faut d'abord extraire la ligne, avec let ligne = ligne?; au début de la boucle.",
    explanation: "Chaque lecture de ligne peut échouer : lines() renvoie un Result qu'il faut traiter.",
    detailedCorrection:
        "Une ligne peut ne pas être lisible : erreur de disque, ou contenu qui n'est pas de l'UTF-8 valide. lines() renvoie donc des io::Result<String>, et starts_with n'existe pas sur un Result. Comme la fonction renvoie un io::Result, let ligne = ligne?; propage l'erreur éventuelle et donne la String. Écrire ligne.unwrap() compilerait aussi, mais transformerait une simple erreur de lecture en panique.",
  ),
  Exercise(
    id: 'ex-l-15-4-1-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-15',
    lessonId: 'l-15-4-1',
    title: 'Compter les lignes',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''use std::io::{BufRead, BufReader};

fn main() {
    let texte = "un\ndeux\n\ntrois\n";
    let lignes: Vec<String> = BufReader::new(texte.as_bytes())
        .lines()
        .map(|l| l.unwrap())
        .collect();
    println!("{} {:?}", lignes.len(), lignes[2]);
}''',
    correctAnswer: "4 \"\"",
    explanation: "Les lignes sont « un », « deux », une ligne vide, puis « trois » ; le retour à la ligne final n'ajoute pas de ligne.",
    detailedCorrection:
        "Un &[u8] se lit comme un fichier. lines() découpe aux retours à la ligne et les retire : on obtient \"un\", \"deux\", \"\" (la ligne vide entre deux \\n consécutifs) et \"trois\". Le \\n final termine la dernière ligne sans en créer une nouvelle, vide. Il y a donc 4 lignes, et la troisième, lignes[2], est la chaîne vide, affichée \"\" par {:?}.",
  ),

  // l-15-4-2 — Codes de sortie et programmes externes
  Exercise(
    id: 'ex-l-15-4-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-15',
    lessonId: 'l-15-4-2',
    title: 'Le code d\'une panique',
    prompt: "Quel code de sortie renvoie un programme Rust dont main panique, sans que la panique soit rattrapée ?",
    choices: const ['0', '1', '101', '255'],
    correctAnswer: '101',
    explanation: "Par convention, Rust termine un programme qui panique avec le code 101.",
    detailedCorrection:
        "0 signale un succès, et un main qui renvoie Err termine le programme avec le code 1. Une panique, elle, donne 101 : un script ou une intégration continue peut ainsi distinguer un échec prévu par le programme d'un bug qui l'a fait planter. Pour choisir un autre code, main renvoie un ExitCode.",
  ),
  Exercise(
    id: 'ex-l-15-4-2-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-15',
    lessonId: 'l-15-4-2',
    title: 'Un programme introuvable',
    prompt: "Ce programme affiche « erreur : No such file or directory (os error 2) », alors que ls est bien installé. Quelle est l'erreur ?",
    codeSnippet: r'''use std::process::Command;

fn main() {
    match Command::new("ls -l /tmp").status() {
        Ok(statut) => println!("terminé : {statut}"),
        Err(e) => println!("erreur : {e}"),
    }
}''',
    correctAnswer: "Command::new attend uniquement le nom du programme : Rust cherche un exécutable nommé littéralement « ls -l /tmp ». Il faut écrire Command::new(\"ls\").args([\"-l\", \"/tmp\"]).",
    explanation: "Command n'utilise pas de shell : les arguments ne sont pas découpés aux espaces, il faut les passer séparément.",
    detailedCorrection:
        "Dans un terminal, c'est le shell qui découpe « ls -l /tmp » en un programme et deux arguments. Command ne passe pas par un shell : la chaîne entière est prise pour un nom de programme, qui n'existe pas, d'où l'erreur « No such file or directory ». Avec Command::new(\"ls\").args([\"-l\", \"/tmp\"]), chaque argument arrive tel quel à ls, y compris s'il contient des espaces.",
  ),
  Exercise(
    id: 'ex-l-15-4-2-c',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-15',
    lessonId: 'l-15-4-2',
    title: 'Quitter brutalement',
    prompt: "Vrai ou faux ? std::process::exit(1) exécute les destructeurs (Drop) des variables encore vivantes avant d'arrêter le programme.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "process::exit arrête le programme immédiatement, sans exécuter les destructeurs.",
    detailedCorrection:
        "C'est faux. process::exit termine le processus sur-le-champ : les variables locales ne sont pas détruites proprement. Un BufWriter perd les données encore dans son tampon, un fichier temporaire n'est pas supprimé. Pour quitter avec un code d'erreur en laissant le nettoyage se faire, on renvoie un ExitCode depuis main, après avoir remonté l'erreur jusqu'à lui.",
  ),
];
