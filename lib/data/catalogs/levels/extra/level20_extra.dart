import '../../../../domain/models/lesson.dart';

/// Niveau 20 — chapitre complémentaire : vérification poussée et cibles particulières.
final chapterN20C5 = Chapter(
  id: 'n20-c5',
  levelId: 'niveau-20',
  title: 'Vérifier et cibler',
  description: "Traquer les comportements indéfinis et les cas imprévus avec Miri et le fuzzing, puis écrire du Rust sans bibliothèque standard, pour l'embarqué ou WebAssembly.",
  lessons: [
    Lesson(
      id: 'l-20-5-1',
      chapterId: 'n20-c5',
      title: 'Traquer les bugs cachés : Miri et le fuzzing',
      objective: "Utiliser Miri pour détecter les comportements indéfinis dans du code unsafe, et cargo-fuzz pour trouver automatiquement les entrées qui font planter une fonction.",
      estimatedMinutes: 10,
      introduction:
          "Un code unsafe peut passer tous ses tests et contenir pourtant un comportement indéfini, qui ne se manifestera qu'avec un autre compilateur ou une autre machine. Et un analyseur peut fonctionner sur tous les exemples prévus et planter sur une entrée bizarre. Deux outils traquent ces bugs cachés.",
      explanation: const [
        "Miri est un interpréteur du code intermédiaire de Rust qui vérifie chaque opération mémoire : lecture hors limites, mémoire non initialisée, pointeur invalide, deux &mut vers la même donnée, accès concurrent non synchronisé… On l'installe avec rustup +nightly component add miri, puis cargo +nightly miri test exécute les tests sous sa surveillance.",
        "Dans l'exemple, les tests passent normalement, y compris avec une slice d'un seul élément. Pourtant, dans ce cas, le code crée deux références &mut vers le même élément : c'est un comportement indéfini, que seul Miri signale. Le compilateur aurait le droit d'optimiser ce code d'une façon qui le casse.",
        "Miri est lent, de l'ordre de cent fois plus qu'une exécution normale, et ne fonctionne pas avec les appels FFI. On le lance donc sur les tests qui exercent le code unsafe, idéalement en intégration continue.",
        "Le fuzzing génère des millions d'entrées, guidé par la couverture du code : quand une entrée atteint une nouvelle branche, l'outil la fait muter pour explorer plus loin. cargo fuzz init crée une cible, une fonction qui reçoit des octets arbitraires ; cargo +nightly fuzz run cible lance la recherche jusqu'à la première panique ou au premier dépassement.",
        "Le fuzzing est particulièrement efficace sur les analyseurs de formats (texte, binaire, réseau) et sur toute fonction qui reçoit des données non fiables. Chaque entrée trouvée est enregistrée dans un fichier : on la transforme en test unitaire pour que le bug ne revienne pas.",
      ],
      analogy:
          "Miri, c'est un contrôleur technique qui démonte la voiture pour vérifier chaque soudure, même si elle roule parfaitement. Le fuzzing, c'est un essai sur piste où des pilotes font exprès les manœuvres les plus absurdes pour voir ce qui casse en premier.",
      codeExample: const CodeExample(
        caption: 'Des tests qui passent, un comportement indéfini que seul Miri voit',
        code: r'''pub fn echanger_extremites(v: &mut [i32]) {
    let p = v.as_mut_ptr();
    unsafe {
        let premier = &mut *p;
        let dernier = &mut *p.add(v.len() - 1);
        std::mem::swap(premier, dernier);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn trois_elements() {
        let mut v = [1, 2, 3];
        echanger_extremites(&mut v);
        assert_eq!(v, [3, 2, 1]);
    }

    #[test]
    fn un_seul_element() {
        let mut v = [7];
        echanger_extremites(&mut v);
        assert_eq!(v, [7]);
    }
}''',
        lineNotes: [
          LineNote(line: 4, explanation: 'Une première référence mutable, vers le premier élément.'),
          LineNote(line: 5, explanation: 'Avec un seul élément, c\'est le même : deux &mut vers la même donnée, comportement indéfini.'),
          LineNote(line: 6, explanation: 'Les tests passent normalement ; cargo miri test signale « Undefined Behavior » ici.'),
          LineNote(line: 22, explanation: 'Le test qui déclenche le problème. Une slice vide ferait aussi paniquer v.len() - 1.'),
        ],
      ),
      diagram: r'''# Miri : exécuter les tests en vérifiant chaque accès mémoire
rustup +nightly component add miri
cargo +nightly miri test

# Fuzzing : chercher des entrées qui font planter
cargo install cargo-fuzz
cargo fuzz init
cargo +nightly fuzz run fuzz_target_1

# Une cible de fuzzing (fuzz/fuzz_targets/fuzz_target_1.rs)
#![no_main]
use libfuzzer_sys::fuzz_target;
fuzz_target!(|donnees: &[u8]| {
    if let Ok(texte) = std::str::from_utf8(donnees) {
        let _ = ma_crate::analyser(texte);
    }
});''',
      keyPoints: const [
        "Miri exécute les tests en vérifiant chaque accès mémoire, et signale les comportements indéfinis.",
        "Un code unsafe peut passer tous ses tests et contenir un comportement indéfini : Miri le révèle.",
        "Le fuzzing génère des entrées guidées par la couverture pour trouver paniques et plantages.",
        "Chaque entrée trouvée par le fuzzing devient un test unitaire de non-régression.",
      ],
      warnings: const [
        "Miri ne vérifie que le code réellement exécuté par les tests : un chemin unsafe jamais testé reste invisible. Écrivez des tests pour chaque cas limite, comme une slice vide ou d'un seul élément.",
      ],
      commonMistakes: const [
        "Conclure qu'un code unsafe est correct parce que ses tests passent en mode release.",
        "Lancer un fuzzer sur une fonction qui lit des fichiers ou le réseau : la cible doit être une fonction pure, rapide, qui ne dépend que des octets reçus.",
        "Corriger le plantage trouvé par le fuzzer sans ajouter de test : le bug peut revenir sans être détecté.",
      ],
      devTip:
          "La correction la plus sûre est souvent de supprimer le unsafe : ici, if v.len() > 1 { v.swap(0, v.len() - 1); } fait la même chose, sans risque, et aussi vite. Réservez unsafe aux cas où un gain mesuré le justifie.",
      exerciseId: 'ex-l-20-5-1',
      correction:
          "Miri détecte les comportements indéfinis à l'exécution : accès hors limites, mémoire non initialisée, références mutables en double… Il ne détecte pas les erreurs de logique, comme une formule de calcul fausse, qui restent l'affaire des tests.",
      summary:
          "Miri exécute les tests en vérifiant chaque opération mémoire et révèle les comportements indéfinis du code unsafe ; le fuzzing explore des millions d'entrées pour trouver celles qui font planter. Les deux complètent les tests classiques.",
    ),
    Lesson(
      id: 'l-20-5-2',
      chapterId: 'n20-c5',
      title: 'Rust sans bibliothèque standard : no_std et WebAssembly',
      objective: "Comprendre le découpage core, alloc et std, écrire une bibliothèque #![no_std], et connaître les cibles embarquées et WebAssembly.",
      estimatedMinutes: 9,
      introduction:
          "Rust ne s'exécute pas seulement sur un ordinateur avec un système d'exploitation. Il fonctionne aussi sur des microcontrôleurs de quelques kilo-octets, dans des noyaux, ou dans un navigateur via WebAssembly. Pour cela, on se passe d'une partie de la bibliothèque standard.",
      explanation: const [
        "La bibliothèque standard est en trois couches. core contient tout ce qui ne demande ni système ni allocation : Option, Result, les itérateurs, les slices, le formatage. alloc ajoute les types qui allouent sur le tas : Vec, String, Box, BTreeMap. std ajoute ce qui dépend du système : fichiers, threads, réseau, horloge, HashMap.",
        "#![no_std] en tête d'une crate retire std : seul core reste disponible. Si un allocateur existe, extern crate alloc; redonne accès à Vec et String. Les tests restent possibles, car ils s'exécutent sur la machine de développement.",
        "Une bibliothèque no_std reste utilisable par n'importe quel programme normal. Beaucoup de crates sont no_std et proposent une feature std qui active des fonctionnalités supplémentaires : c'est un excellent moyen d'élargir son public. Sans allocation, on travaille avec des tableaux et des tampons fournis par l'appelant.",
        "Un programme no_std doit fournir lui-même ce que std fournissait : un gestionnaire de panique (#[panic_handler]) et un point d'entrée. Dans l'embarqué, des crates comme cortex-m-rt ou le framework embassy s'en chargent.",
        "Pour WebAssembly, on ajoute une cible avec rustup target add wasm32-unknown-unknown. wasm-bindgen et wasm-pack produisent un module utilisable depuis JavaScript dans le navigateur. Les cibles WASI, comme wasm32-wasip2, donnent accès à une interface système standardisée, pour exécuter du WebAssembly côté serveur.",
      ],
      analogy:
          "std, c'est une cuisine équipée : four, frigo, eau courante. alloc, c'est une cuisine de camping avec un réchaud : on peut encore cuisiner, avec moins d'outils. core, c'est le couteau suisse qu'on emporte partout : il fonctionne même au sommet d'une montagne, sans rien d'autre.",
      codeExample: const CodeExample(
        caption: 'Une bibliothèque no_std, sans allocation',
        code: r'''#![no_std]

/// Moyenne d'une série de mesures, sans allocation.
pub fn moyenne(mesures: &[i32]) -> Option<i32> {
    if mesures.is_empty() {
        return None;
    }
    let somme: i64 = mesures.iter().map(|&m| i64::from(m)).sum();
    Some((somme / mesures.len() as i64) as i32)
}

/// Écrit un nombre en décimal dans un tampon fourni par l'appelant.
pub fn ecrire_nombre(mut n: u32, tampon: &mut [u8; 10]) -> &str {
    let mut i = tampon.len();
    loop {
        i -= 1;
        tampon[i] = b'0' + (n % 10) as u8;
        n /= 10;
        if n == 0 {
            break;
        }
    }
    core::str::from_utf8(&tampon[i..]).unwrap()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sans_allocation() {
        let mut tampon = [0u8; 10];
        assert_eq!(ecrire_nombre(4096, &mut tampon), "4096");
        assert_eq!(moyenne(&[10, 20, 31]), Some(20));
    }
}''',
        lineNotes: [
          LineNote(line: 1, explanation: 'Seul core est disponible : ni Vec, ni String, ni fichiers.'),
          LineNote(line: 8, explanation: 'Les itérateurs viennent de core : ils fonctionnent sans allocation.'),
          LineNote(line: 13, explanation: 'Pas de String : l\'appelant fournit le tampon, et on renvoie un &str qui l\'emprunte.'),
          LineNote(line: 23, explanation: 'core::str au lieu de std::str : c\'est le même module, std le réexporte.'),
          LineNote(line: 34, explanation: '61 / 3 vaut 20 en division entière.'),
        ],
      ),
      diagram: r'''std   = alloc + système : fichiers, threads, réseau, horloge, HashMap
alloc = core + tas      : Vec, String, Box, Rc, BTreeMap
core  = toujours là     : Option, Result, itérateurs, slices, fmt

# WebAssembly
rustup target add wasm32-unknown-unknown
cargo build --target wasm32-unknown-unknown --release
wasm-pack build --target web''',
      keyPoints: const [
        "core est toujours disponible, alloc demande un allocateur, std demande un système d'exploitation.",
        "#![no_std] limite la crate à core ; extern crate alloc; ajoute Vec et String si un allocateur existe.",
        "Une bibliothèque no_std reste utilisable partout ; une feature std peut ajouter des fonctionnalités.",
        "WebAssembly se cible avec wasm32-unknown-unknown, et wasm-bindgen pour dialoguer avec JavaScript.",
      ],
      warnings: const [
        "En no_std, une dépendance qui utilise std empêche la compilation : vérifiez que chaque dépendance est no_std, souvent en désactivant ses features par défaut (default-features = false).",
      ],
      commonMistakes: const [
        "Écrire use std::… dans une crate no_std : il faut use core::… ou use alloc::….",
        "Chercher HashMap dans alloc : il dépend d'une source d'aléatoire fournie par le système, et n'existe que dans std. BTreeMap, lui, est dans alloc.",
        "Oublier le #[panic_handler] dans un exécutable no_std : l'édition de liens échoue.",
      ],
      devTip:
          "Même pour une bibliothèque destinée aux ordinateurs, viser no_std (avec une feature std) oblige à séparer le calcul pur des entrées-sorties. Le code devient plus facile à tester, et utilisable dans des contextes que vous n'aviez pas prévus.",
      exerciseId: 'ex-l-20-5-2',
      correction:
          "Option, Result et les itérateurs viennent de core, disponible partout. Vec et String demandent alloc, et File demande std : aucun des deux n'est disponible dans une crate no_std sans allocateur.",
      summary:
          "La bibliothèque standard se compose de core, alloc et std. #![no_std] limite une crate à core, pour l'embarqué ou les noyaux ; WebAssembly permet en plus d'exécuter du Rust dans le navigateur ou sur un serveur.",
    ),
  ],
);
