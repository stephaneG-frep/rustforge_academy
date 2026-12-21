import '../../../../domain/models/lesson.dart';

/// Niveau 17 — chapitre complémentaire : scripts de build et lints.
final chapterN17C4 = Chapter(
  id: 'n17-c4',
  levelId: 'niveau-17',
  title: 'Personnaliser la compilation',
  description: "Exécuter du code avant la compilation avec un script build.rs, puis régler précisément les avertissements du compilateur et de clippy.",
  lessons: [
    Lesson(
      id: 'l-17-4-1',
      chapterId: 'n17-c4',
      title: 'Les scripts de build : build.rs',
      objective: "Écrire un script build.rs qui prépare la compilation : générer du code, transmettre une information au programme, et indiquer à Cargo quand le relancer.",
      estimatedMinutes: 9,
      introduction:
          "Parfois, il faut faire quelque chose avant de compiler : générer du code à partir d'un fichier de données, compiler une bibliothèque C, ou intégrer le numéro de commit dans le programme. C'est le rôle du script de build.",
      explanation: const [
        "Un fichier build.rs placé à la racine du package, à côté de Cargo.toml, est compilé et exécuté par Cargo avant le reste du package. C'est un programme Rust ordinaire, avec sa propre fonction main ; ses dépendances se déclarent dans [build-dependencies].",
        "Le script communique avec Cargo en affichant des instructions sur sa sortie standard. cargo::rustc-env=NOM=valeur définit une variable lue dans le code avec env!(\"NOM\") ; cargo::rustc-link-lib indique une bibliothèque à lier ; cargo::warning=… affiche un avertissement. Avant Rust 1.77, la syntaxe utilisait un seul deux-points (cargo:…).",
        "Les fichiers générés doivent être écrits dans le dossier donné par la variable d'environnement OUT_DIR, jamais dans src/. Le code les inclut ensuite avec include!(concat!(env!(\"OUT_DIR\"), \"/fichier.rs\")).",
        "Par défaut, Cargo relance le script dès qu'un fichier du package change. Avec cargo::rerun-if-changed=chemin, il ne le relance que si les fichiers indiqués changent : la compilation est plus rapide, à condition de lister toutes les entrées du script.",
        "Usages typiques : compiler du C avec la crate cc, générer des liaisons avec bindgen, compiler des schémas protobuf, ou intégrer des informations de version. Un script de build doit rester rapide et ne pas dépendre du réseau.",
      ],
      analogy:
          "Le script de build, c'est la mise en place en cuisine avant le service : éplucher, découper, préparer les sauces. Le cuisinier (le compilateur) trouve ensuite tout prêt sur son plan de travail (OUT_DIR). rerun-if-changed, c'est ne refaire la mise en place que si les ingrédients ont changé.",
      codeExample: const CodeExample(
        caption: 'Un build.rs qui transmet le commit et génère une table',
        code: r'''// build.rs, à la racine du package
use std::{env, fs, path::Path, process::Command};

fn main() {
    println!("cargo::rerun-if-changed=build.rs");
    println!("cargo::rerun-if-changed=.git/HEAD");

    let commit = Command::new("git")
        .args(["rev-parse", "--short", "HEAD"])
        .output()
        .ok()
        .filter(|sortie| sortie.status.success())
        .map(|sortie| String::from_utf8_lossy(&sortie.stdout).trim().to_string())
        .unwrap_or_else(|| "inconnu".to_string());
    println!("cargo::rustc-env=COMMIT={commit}");

    let dossier = env::var("OUT_DIR").unwrap();
    let code = format!("pub const CARRES: [u32; 5] = {:?};", [0, 1, 4, 9, 16]);
    fs::write(Path::new(&dossier).join("carres.rs"), code).unwrap();
}

// src/main.rs
include!(concat!(env!("OUT_DIR"), "/carres.rs"));

fn main() {
    println!("version {} ({})", env!("CARGO_PKG_VERSION"), env!("COMMIT"));
    println!("{:?}", CARRES);
}''',
        lineNotes: [
          LineNote(line: 5, explanation: 'Ne relancer le script que si build.rs ou le commit courant changent.'),
          LineNote(line: 8, explanation: 'Le script peut faire tout ce que fait un programme : ici, interroger git.'),
          LineNote(line: 14, explanation: 'Si git est absent ou échoue, on se rabat sur « inconnu » au lieu de faire échouer la compilation.'),
          LineNote(line: 15, explanation: 'Définit la variable COMMIT, lue à la compilation avec env!.'),
          LineNote(line: 17, explanation: 'Le dossier réservé aux fichiers générés.'),
          LineNote(line: 23, explanation: 'Le code généré est inclus comme s\'il avait été écrit à cet endroit.'),
          LineNote(line: 26, explanation: 'CARGO_PKG_VERSION est fourni par Cargo ; COMMIT par notre script.'),
        ],
      ),
      keyPoints: const [
        "build.rs est compilé et exécuté avant le package ; ses dépendances vont dans [build-dependencies].",
        "Il parle à Cargo par des lignes cargo::… affichées sur sa sortie standard.",
        "Les fichiers générés vont dans OUT_DIR, et sont inclus avec include!.",
        "cargo::rerun-if-changed limite les relances du script aux fichiers qui comptent.",
      ],
      warnings: const [
        "Dès qu'une instruction rerun-if-changed est présente, Cargo ne surveille plus que les fichiers listés : oublier une entrée du script, comme un fichier de données, empêche la régénération quand elle change.",
      ],
      commonMistakes: const [
        "Écrire les fichiers générés dans src/ : ils se retrouvent dans le dépôt et peuvent être modifiés à la main par erreur.",
        "Faire échouer la compilation quand un outil optionnel, comme git, est absent : prévoyez une valeur de repli.",
        "Télécharger des fichiers depuis le script : la compilation devient impossible hors ligne et non reproductible.",
      ],
      devTip:
          "Les messages d'un script de build sont masqués par défaut. Pour déboguer, lancez cargo build -vv : la sortie complète du script s'affiche.",
      exerciseId: 'ex-l-17-4-1',
      correction:
          "Cargo fournit au script la variable d'environnement OUT_DIR, un dossier réservé dans target/. C'est là que doivent être écrits les fichiers générés, jamais dans src/.",
      summary:
          "build.rs s'exécute avant la compilation du package : il génère du code dans OUT_DIR, transmet des informations avec cargo::rustc-env, et déclare ses entrées avec rerun-if-changed pour ne pas tourner inutilement.",
    ),
    Lesson(
      id: 'l-17-4-2',
      chapterId: 'n17-c4',
      title: 'Configurer les lints : [lints], allow et expect',
      objective: "Régler le niveau des lints de rustc et de clippy pour tout un projet dans Cargo.toml, et faire des exceptions locales justifiées avec allow et expect.",
      estimatedMinutes: 8,
      introduction:
          "Un lint est une vérification du compilateur ou de clippy, comme « variable inutilisée » ou « unwrap utilisé ». Chaque projet peut décider lesquels sont ignorés, signalés ou bloquants, au même endroit pour tout le code.",
      explanation: const [
        "Chaque lint a un niveau : allow (ignoré), warn (avertissement), deny (erreur de compilation) ou forbid (erreur, et impossible à rétablir localement). On le règle avec un attribut, comme #[allow(dead_code)] sur un élément ou #![deny(missing_docs)] en tête de fichier pour tout le crate.",
        "Depuis Rust 1.74, la section [lints] de Cargo.toml règle les lints de tout le package : [lints.rust] pour ceux du compilateur, [lints.clippy] pour ceux de clippy. Dans un workspace, [workspace.lints] partage la même configuration entre toutes les crates, qui l'adoptent avec lints.workspace = true.",
        "Clippy regroupe ses lints en catégories. pedantic, désactivé par défaut, est très strict ; on l'active souvent globalement avec une priorité basse (priority = -1), pour pouvoir ensuite désactiver quelques lints précis.",
        "Pour une exception locale, #[expect(lint, reason = \"…\")] (Rust 1.81) vaut mieux que #[allow] : il fait taire le lint, mais signale à son tour un avertissement si le lint ne se déclenche plus, par exemple après une correction. L'exception ne reste pas oubliée dans le code. reason documente pourquoi l'exception est justifiée.",
        "En intégration continue, cargo clippy -- -D warnings transforme tous les avertissements en erreurs : le code ne peut pas être fusionné tant qu'il en reste.",
      ],
      analogy:
          "Les lints, c'est le règlement intérieur d'un atelier : certaines règles sont des conseils, d'autres des obligations. [lints] affiche le règlement à l'entrée pour tout le monde ; #[expect] est une dérogation signée, avec sa justification et une date de fin automatique.",
      codeExample: const CodeExample(
        caption: 'Des exceptions locales justifiées',
        code: r'''//! Petite bibliothèque de conversions monétaires.

/// Convertit des centimes en euros.
pub fn en_euros(centimes: u64) -> f64 {
    centimes as f64 / 100.0
}

/// Moyenne d'une liste de montants en centimes.
#[allow(clippy::cast_precision_loss, reason = "les montants restent bien inférieurs à 2^52")]
pub fn moyenne(valeurs: &[u64]) -> Option<f64> {
    if valeurs.is_empty() {
        return None;
    }
    Some(valeurs.iter().sum::<u64>() as f64 / valeurs.len() as f64)
}

#[expect(dead_code, reason = "sera utilisé par l'export CSV")]
fn format_csv(valeur: f64) -> String {
    format!("{valeur:.2}")
}''',
        lineNotes: [
          LineNote(line: 1, explanation: 'Avec missing_docs activé dans Cargo.toml, chaque élément public doit être documenté.'),
          LineNote(line: 9, explanation: 'Une exception locale à un lint pedantic, avec sa justification.'),
          LineNote(line: 17, explanation: 'expect : si format_csv finit par être utilisée, le compilateur signalera que l\'exception est devenue inutile.'),
        ],
      ),
      diagram: r'''# Cargo.toml : règles communes à tout le package
[lints.rust]
unsafe_code = "forbid"
missing_docs = "warn"

[lints.clippy]
pedantic = { level = "warn", priority = -1 }
unwrap_used = "warn"
module_name_repetitions = "allow"''',
      keyPoints: const [
        "Quatre niveaux : allow, warn, deny, et forbid, qui ne peut pas être rétabli localement.",
        "[lints.rust] et [lints.clippy] dans Cargo.toml règlent les lints de tout le package.",
        "#[expect(…, reason = …)] fait une exception locale qui signale elle-même quand elle devient inutile.",
        "cargo clippy -- -D warnings en CI bloque tout avertissement restant.",
      ],
      warnings: const [
        "Activer pedantic ou deny sur un projet existant peut faire apparaître des centaines d'avertissements d'un coup. Activez les lints progressivement, catégorie par catégorie.",
      ],
      commonMistakes: const [
        "Ajouter #![allow(warnings)] en tête de crate pour « avoir la paix » : on masque aussi les avertissements qui signalent de vrais bugs.",
        "Multiplier les #[allow] sans raison : personne ne sait ensuite s'ils sont encore nécessaires. Préférez #[expect] avec reason.",
        "Oublier priority = -1 sur un groupe comme pedantic : les réglages individuels qui suivent risquent d'être écrasés.",
      ],
      devTip:
          "cargo clippy --fix applique automatiquement les corrections que clippy sait faire. Lancez-le sur une branche propre, puis relisez le diff : c'est un excellent moyen d'apprendre les tournures idiomatiques.",
      exerciseId: 'ex-l-17-4-2',
      correction:
          "#[expect] fait taire le lint comme #[allow], mais produit lui-même un avertissement si le lint ne se déclenche plus. Une exception devenue inutile est donc signalée, au lieu de rester oubliée dans le code.",
      summary:
          "Les lints se règlent pour tout le package dans la section [lints] de Cargo.toml, et localement avec des attributs. #[expect] avec reason documente une exception et signale quand elle n'est plus nécessaire.",
    ),
  ],
);
