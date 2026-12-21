import '../../../../domain/models/lesson.dart';

/// Niveau 15 — chapitre complémentaire : flux ligne par ligne et processus.
final chapterN15C4 = Chapter(
  id: 'n15-c4',
  levelId: 'niveau-15',
  title: 'Flux et processus',
  description: "Lire de gros fichiers et l'entrée standard ligne par ligne, puis communiquer avec le système : codes de sortie et lancement d'autres programmes.",
  lessons: [
    Lesson(
      id: 'l-15-4-1',
      chapterId: 'n15-c4',
      title: 'Lire ligne par ligne : BufReader, lines et stdin',
      objective: "Lire un fichier ou l'entrée standard ligne par ligne avec une mémoire constante, et écrire efficacement avec BufWriter.",
      estimatedMinutes: 8,
      introduction:
          "fs::read_to_string charge tout le fichier en mémoire : parfait pour un fichier de configuration, impossible pour un journal de plusieurs gigaoctets. BufReader lit par blocs et permet de traiter les lignes une à une.",
      explanation: const [
        "BufReader::new(fichier) enveloppe un File et lit le disque par gros blocs (8 Kio par défaut), au lieu de faire un appel système à chaque lecture. Le trait BufRead lui ajoute lines(), qui renvoie un itérateur de lignes, sans le retour à la ligne final.",
        "Chaque élément de lines() est un io::Result<String> : une ligne peut échouer, par exemple si elle n'est pas de l'UTF-8 valide. On écrit donc let ligne = ligne?; dans la boucle. La mémoire utilisée ne dépend que de la plus longue ligne, pas de la taille du fichier.",
        "L'entrée standard fonctionne de la même façon : io::stdin().lines() lit ce que l'utilisateur tape, ou ce qu'un autre programme envoie par un tube (cat nombres.txt | cargo run). La boucle se termine à la fin du flux, quand le tube se ferme ou que l'utilisateur tape Ctrl+D.",
        "lines() crée une nouvelle String par ligne. Pour des fichiers énormes, read_line(&mut tampon) avec un tampon réutilisé (tampon.clear() à chaque tour) évite ces allocations.",
        "À l'écriture, BufWriter regroupe les petits write en gros blocs. Il vide son tampon quand il est détruit, mais une erreur à ce moment-là serait ignorée : appelez flush() explicitement à la fin pour la détecter.",
      ],
      analogy:
          "read_to_string, c'est photocopier un annuaire entier pour y chercher un nom. BufReader, c'est le lire page par page : une seule page à la fois sur le bureau, quelle que soit l'épaisseur de l'annuaire.",
      codeExample: const CodeExample(
        caption: 'Filtrer un journal, puis additionner l\'entrée standard',
        code: r'''use std::fs::File;
use std::io::{self, BufRead, BufReader, BufWriter, Write};

fn main() -> io::Result<()> {
    let lecteur = BufReader::new(File::open("journal.txt")?);
    let mut erreurs = 0;
    for (numero, ligne) in lecteur.lines().enumerate() {
        let ligne = ligne?;
        if ligne.starts_with("ERREUR") {
            erreurs += 1;
            println!("ligne {} : {ligne}", numero + 1);
        }
    }
    println!("{erreurs} erreurs");

    let mut total = 0;
    for ligne in io::stdin().lines() {
        if let Ok(n) = ligne?.trim().parse::<i64>() {
            total += n;
        }
    }

    let mut sortie = BufWriter::new(io::stdout().lock());
    writeln!(sortie, "total lu sur l'entrée : {total}")?;
    sortie.flush()?;
    Ok(())
}''',
        lineNotes: [
          LineNote(line: 2, explanation: 'BufRead apporte lines() ; Write apporte writeln! et flush.'),
          LineNote(line: 5, explanation: 'Le fichier est lu par blocs, jamais en entier.'),
          LineNote(line: 8, explanation: 'Chaque ligne est un io::Result : on propage l\'erreur avec ?.'),
          LineNote(line: 11, explanation: 'enumerate compte à partir de 0 : on ajoute 1 pour un numéro de ligne humain.'),
          LineNote(line: 17, explanation: 'L\'entrée standard se lit comme un fichier, jusqu\'à la fin du flux.'),
          LineNote(line: 18, explanation: 'Les lignes qui ne sont pas des nombres sont simplement ignorées.'),
          LineNote(line: 23, explanation: 'BufWriter regroupe les écritures ; lock() évite de reverrouiller stdout à chaque écriture.'),
          LineNote(line: 25, explanation: 'flush explicite : une erreur d\'écriture finale est signalée au lieu d\'être ignorée.'),
        ],
      ),
      keyPoints: const [
        "BufReader + lines() lit un fichier ligne par ligne, avec une mémoire constante.",
        "Chaque ligne est un io::Result<String>, sans le retour à la ligne final.",
        "io::stdin().lines() lit l'entrée standard de la même façon, jusqu'à la fin du flux.",
        "BufWriter accélère les écritures ; appelez flush() pour détecter une erreur finale.",
      ],
      warnings: const [
        "lines() échoue sur une ligne qui n'est pas de l'UTF-8 valide. Pour des fichiers binaires ou d'encodage inconnu, lisez des octets avec read_until(b'\\n', &mut tampon).",
      ],
      commonMistakes: const [
        "Traiter ligne comme une String alors que c'est un io::Result<String> : la méthode starts_with « n'existe pas ».",
        "Oublier d'importer le trait BufRead : la méthode lines n'est pas trouvée sur le BufReader.",
        "Lire un fichier de plusieurs gigaoctets avec read_to_string, et saturer la mémoire.",
      ],
      devTip:
          "Un outil en ligne de commande qui lit l'entrée standard et écrit sur la sortie standard se combine avec tous les autres : grep, sort, head… Prévoyez ce mode de fonctionnement, même si votre outil accepte aussi un nom de fichier.",
      exerciseId: 'ex-l-15-4-1',
      correction:
          "BufReader lit le fichier par blocs de quelques kilooctets : la mémoire utilisée reste constante, quelle que soit la taille du fichier. read_to_string chargerait les 10 Go en mémoire.",
      summary:
          "BufReader et lines() traitent un fichier ou l'entrée standard ligne par ligne, avec une mémoire constante ; chaque ligne est un io::Result. BufWriter accélère les écritures, à condition de finir par flush().",
    ),
    Lesson(
      id: 'l-15-4-2',
      chapterId: 'n15-c4',
      title: 'Codes de sortie et programmes externes : ExitCode et Command',
      objective: "Renvoyer un code de sortie qui signale le succès ou l'échec, et lancer d'autres programmes avec std::process::Command.",
      estimatedMinutes: 9,
      introduction:
          "Un programme en ligne de commande communique aussi par son code de sortie : 0 pour un succès, une autre valeur pour un échec. Les scripts et l'intégration continue s'en servent pour enchaîner les étapes. Rust permet aussi de lancer d'autres programmes et de lire leur résultat.",
      explanation: const [
        "Par défaut, un programme qui se termine normalement renvoie 0, un main qui renvoie Err renvoie 1, et une panique renvoie 101. Pour choisir le code, main peut renvoyer un std::process::ExitCode : ExitCode::SUCCESS, ExitCode::FAILURE, ou ExitCode::from(2) pour une valeur précise.",
        "std::process::exit(code) arrête le programme immédiatement, n'importe où. Mais il n'exécute pas les destructeurs des variables en cours : un BufWriter non vidé perd son contenu, un fichier temporaire n'est pas supprimé. Renvoyer un ExitCode depuis main est plus sûr.",
        "Command::new(\"git\") prépare le lancement d'un programme ; arg et args ajoutent les arguments, current_dir et env règlent le dossier et l'environnement. output() lance le programme, attend sa fin et capture stdout, stderr et le statut ; status() le lance en laissant ses sorties s'afficher ; spawn() le lance sans attendre.",
        "Command n'utilise pas de shell : chaque argument est passé tel quel, sans interprétation des espaces, des * ou des |. C'est plus sûr, car un nom de fichier contenant ; rm -rf ne peut pas injecter de commande, mais cela signifie qu'on passe chaque argument séparément.",
        "La sortie capturée est un Vec<u8> : String::from_utf8_lossy(&sortie.stdout) la convertit en texte. sortie.status.success() indique si le programme a réussi, et status.code() donne son code exact.",
      ],
      analogy:
          "Le code de sortie, c'est le compte rendu d'un employé à la fin de sa mission : « 0, tout s'est bien passé », ou un numéro d'incident. Command, c'est déléguer une tâche à un collègue en lui donnant des consignes précises, une par une, puis lire son compte rendu.",
      codeExample: const CodeExample(
        caption: 'Interroger git et signaler le résultat',
        code: r'''use std::process::{Command, ExitCode};

fn main() -> ExitCode {
    let resultat = Command::new("git")
        .args(["rev-parse", "--short", "HEAD"])
        .output();

    let sortie = match resultat {
        Ok(sortie) => sortie,
        Err(e) => {
            eprintln!("impossible de lancer git : {e}");
            return ExitCode::from(2);
        }
    };

    if !sortie.status.success() {
        let erreur = String::from_utf8_lossy(&sortie.stderr);
        eprintln!("git a échoué : {}", erreur.trim());
        return ExitCode::FAILURE;
    }

    let commit = String::from_utf8_lossy(&sortie.stdout);
    println!("commit courant : {}", commit.trim());
    ExitCode::SUCCESS
}''',
        lineNotes: [
          LineNote(line: 3, explanation: 'main renvoie un ExitCode : on choisit le code de sortie.'),
          LineNote(line: 5, explanation: 'Chaque argument est passé séparément, sans shell.'),
          LineNote(line: 6, explanation: 'output lance git, attend sa fin et capture ses sorties.'),
          LineNote(line: 10, explanation: 'Err : git n\'a même pas pu être lancé, par exemple s\'il n\'est pas installé.'),
          LineNote(line: 12, explanation: 'Un code précis, pour distinguer ce cas dans un script.'),
          LineNote(line: 16, explanation: 'git s\'est lancé mais a échoué, par exemple hors d\'un dépôt.'),
          LineNote(line: 22, explanation: 'Les sorties sont des octets : from_utf8_lossy les convertit en texte.'),
          LineNote(line: 24, explanation: 'Code 0 : succès.'),
        ],
      ),
      keyPoints: const [
        "0 signifie succès ; un main qui renvoie Err donne 1, une panique 101.",
        "main peut renvoyer un ExitCode : SUCCESS, FAILURE ou ExitCode::from(n).",
        "process::exit ne lance pas les destructeurs : préférez renvoyer un ExitCode depuis main.",
        "Command lance un programme sans shell ; output capture ses sorties, status les laisse s'afficher.",
      ],
      warnings: const [
        "Ne passez jamais une entrée utilisateur à un shell (Command::new(\"sh\").arg(\"-c\").arg(texte)) : c'est la porte ouverte à l'injection de commandes. Avec Command et des arguments séparés, ce risque disparaît.",
      ],
      commonMistakes: const [
        "Écrire Command::new(\"ls -l\") : Rust cherche un programme nommé littéralement « ls -l ». Il faut Command::new(\"ls\").arg(\"-l\").",
        "Tester seulement le Result de output() : il dit si le programme a pu être lancé, pas s'il a réussi. Il faut aussi vérifier status.success().",
        "Appeler process::exit après avoir écrit dans un BufWriter, et perdre la fin de la sortie.",
      ],
      devTip:
          "Documentez les codes de sortie de vos outils (par exemple 0 : succès, 1 : erreur, 2 : mauvais usage), comme le font grep ou diff. Les scripts qui les utilisent pourront réagir précisément à chaque cas.",
      exerciseId: 'ex-l-15-4-2',
      correction:
          "Une panique non rattrapée dans main termine le programme avec le code 101 : c'est la convention de Rust pour distinguer une panique d'un échec ordinaire (1).",
      summary:
          "Un programme signale son résultat par un code de sortie, que main choisit en renvoyant un ExitCode. Command lance d'autres programmes sans shell, capture leurs sorties et donne leur statut.",
    ),
  ],
);
