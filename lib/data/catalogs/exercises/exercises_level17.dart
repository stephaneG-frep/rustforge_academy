import '../../../domain/models/exercise.dart';

final exercisesLevel17 = <Exercise>[
  Exercise(
    id: 'ex-l-17-1-1',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-17',
    title: 'Versionnage sémantique des dépendances',
    prompt: 'Vrai ou faux : avec la ligne serde = "1.4" dans Cargo.toml, Cargo peut automatiquement mettre à jour la dépendance vers la version 2.0.0 si elle est publiée, sans aucune intervention de votre part.',
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: 'Faux : "1.4" est une contrainte caret (^1.4) qui autorise les versions compatibles jusqu\'à la version majeure suivante exclue (>= 1.4.0, < 2.0.0) ; passer en 2.0.0 nécessite de modifier Cargo.toml manuellement.',
    detailedCorrection:
        'La réponse correcte est Faux (index 1). Écrire serde = "1.4" dans Cargo.toml équivaut par défaut à '
        'une contrainte caret ^1.4, qui selon les règles semver de Cargo autorise toute version >= 1.4.0 et '
        '< 2.0.0 (c\'est-à-dire tous les correctifs et nouvelles fonctionnalités compatibles au sein de la '
        'même version majeure). Cargo ne choisira jamais automatiquement 2.0.0, car un passage de version '
        'majeure est par convention semver un changement potentiellement incompatible (breaking change) : le '
        'mainteneur du crate signale ainsi qu\'une mise à jour manuelle et une vérification de compatibilité '
        'sont nécessaires. Pour passer à 2.x, il faut éditer explicitement Cargo.toml. Répondre Vrai '
        'reviendrait à ignorer tout l\'intérêt du semver, qui est justement de protéger les utilisateurs des '
        'mises à jour majeures silencieuses.',
  ),
  Exercise(
    id: 'ex-l-17-1-2',
    type: ExerciseType.remettreOrdre,
    levelId: 'niveau-17',
    title: 'Activer une fonctionnalité conditionnelle',
    prompt: 'Remettez dans l\'ordre logique les étapes nécessaires pour ajouter une feature optionnelle "couleurs" à un crate et l\'utiliser dans le code.',
    orderedLines: const [
      'Déclarer la feature dans Cargo.toml : [features] puis couleurs = [].',
      'Ajouter #[cfg(feature = "couleurs")] au-dessus du code qui doit être conditionnel.',
      'Écrire éventuellement une variante alternative avec #[cfg(not(feature = "couleurs"))].',
      'Compiler en activant la feature avec cargo build --features couleurs.',
    ],
    correctAnswer:
        'Déclarer la feature dans Cargo.toml : [features] puis couleurs = [].|'
        'Ajouter #[cfg(feature = "couleurs")] au-dessus du code qui doit être conditionnel.|'
        'Écrire éventuellement une variante alternative avec #[cfg(not(feature = "couleurs"))].|'
        'Compiler en activant la feature avec cargo build --features couleurs.',
    explanation: 'On déclare d\'abord la feature dans Cargo.toml, puis on conditionne le code source avec #[cfg(feature = ...)], avant de compiler en l\'activant explicitement.',
    detailedCorrection:
        'L\'ordre logique est : (1) déclarer la feature dans la section [features] de Cargo.toml — sans '
        'cette déclaration, le compilateur ne connaît même pas le nom "couleurs" ; (2) annoter le code '
        'conditionnel avec #[cfg(feature = "couleurs")] pour qu\'il ne soit compilé que si la feature est '
        'active ; (3) écrire, si besoin, la branche inverse avec #[cfg(not(feature = "couleurs"))] pour '
        'fournir un comportement par défaut quand la feature est absente ; (4) enfin, compiler en demandant '
        'explicitement l\'activation avec cargo build --features couleurs (ou en la mettant dans default = '
        '[...] pour qu\'elle soit active sans rien préciser). Inverser ces étapes — par exemple compiler avec '
        '--features avant même d\'avoir déclaré la feature dans Cargo.toml — provoquerait une erreur Cargo du '
        'type « feature `couleurs` does not exist ».',
  ),
  Exercise(
    id: 'ex-l-17-2-1',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-17',
    title: 'Comprendre une erreur de workspace',
    prompt: 'Vous ajoutez un nouveau crate utils/ à votre projet, avec un utils/Cargo.toml valide, et vous essayez d\'y faire référence depuis cli/Cargo.toml avec utils = { path = "../utils" }. Cargo affiche : error: failed to load source for dependency "utils" ... package "utils" is not a member of workspace. Qu\'est-ce qui cause cette erreur, et comment la corriger ?',
    codeSnippet:
        '# Cargo.toml (racine du workspace)\n'
        '[workspace]\n'
        'members = ["core", "cli"]',
    correctAnswer:
        'Le nouveau crate utils n\'a pas été ajouté à la liste members du Cargo.toml racine du workspace ; '
        'il faut ajouter "utils" à members = ["core", "cli", "utils"].',
    explanation: 'Un crate présent sur le disque n\'est reconnu par le workspace que s\'il figure explicitement dans members du Cargo.toml racine.',
    detailedCorrection:
        'Le message d\'erreur précis (« package is not a member of workspace ») indique que Cargo a bien '
        'trouvé un Cargo.toml valide au chemin indiqué, mais que ce chemin ne fait pas partie de la liste '
        'members déclarée dans le Cargo.toml racine du workspace. Créer physiquement le dossier utils/ avec '
        'son propre Cargo.toml ne suffit pas : il faut explicitement l\'ajouter à members = ["core", "cli", '
        '"utils"] pour que Cargo le traite comme un membre du workspace (partageant le même Cargo.lock et le '
        'même dossier target/). Une fois cette ligne ajoutée, la dépendance utils = { path = "../utils" } '
        'déclarée dans cli/Cargo.toml se résout normalement. C\'est une erreur très fréquente lors de l\'ajout '
        'd\'un nouveau crate à un workspace existant : on pense souvent, à tort, que la simple présence d\'un '
        'Cargo.toml au bon endroit suffit.',
  ),
  Exercise(
    id: 'ex-l-17-2-2',
    type: ExerciseType.miniProbleme,
    levelId: 'niveau-17',
    title: 'Choisir la bonne version après un changement',
    prompt: 'Votre crate publié sur crates.io est en version 1.3.2. Vous venez de renommer une fonction publique pub fn calculer(...) en pub fn calculer_total(...), ce qui casse le code de tous les utilisateurs actuels de l\'ancienne fonction. Quelle doit être la prochaine version publiée, et pourquoi ?',
    correctAnswer:
        '2.0.0 : renommer/supprimer une fonction publique est un changement incompatible (breaking change), '
        'ce qui impose, selon semver, d\'incrémenter le numéro de version MAJEURE (1.x.x -> 2.0.0), pas '
        'seulement le mineur ou le patch.',
    explanation: 'Toute rupture de l\'API publique impose un incrément de version majeure en semver.',
    detailedCorrection:
        'Selon les règles semver (MAJOR.MINOR.PATCH) suivies par l\'écosystème Cargo/crates.io : un '
        'incrément de PATCH (1.3.2 -> 1.3.3) est réservé aux corrections de bugs sans changement d\'API ; un '
        'incrément de MINOR (1.3.2 -> 1.4.0) est réservé à l\'ajout de nouvelles fonctionnalités '
        'rétrocompatibles ; un incrément de MAJOR (1.3.2 -> 2.0.0) est obligatoire dès qu\'un changement '
        'CASSE la compatibilité avec le code existant des utilisateurs. Renommer calculer en calculer_total '
        'supprime purement et simplement un symbole public que d\'autres crates peuvent déjà utiliser via use '
        'votre_crate::calculer; — leur code cesserait de compiler. C\'est donc un breaking change typique, '
        'qui impose 2.0.0. Publier ce changement en 1.3.3 ou 1.4.0 serait trompeur : les utilisateurs qui '
        'suivent la contrainte par défaut ^1.3 verraient Cargo mettre à jour automatiquement leur dépendance '
        'et leur build casserait sans avertissement — exactement ce que semver est censé empêcher. Une '
        'alternative plus douce est de garder calculer comme fonction dépréciée (#[deprecated] renvoyant vers '
        'calculer_total) le temps d\'une transition, avant de la supprimer réellement dans la version majeure suivante.',
  ),
  Exercise(
    id: 'ex-l-17-3-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-17',
    title: 'Package, crate ou module ?',
    prompt: 'Un projet Cargo contient src/lib.rs, src/main.rs, et src/bin/second_outil.rs. Combien de crates ce package compile-t-il au total ?',
    choices: const [
      'Un seul crate : tout le dossier src/ forme un unique crate.',
      'Deux crates : le crate bibliothèque (src/lib.rs) et le crate binaire principal (src/main.rs).',
      'Trois crates : le crate bibliothèque (src/lib.rs), le crate binaire principal (src/main.rs), et le crate binaire src/bin/second_outil.rs.',
      'Zéro crate : seul le package compte, la notion de crate n\'existe pas pour Cargo.',
    ],
    correctAnswer: 'Trois crates : le crate bibliothèque (src/lib.rs), le crate binaire principal (src/main.rs), et le crate binaire src/bin/second_outil.rs.',
    explanation: 'src/lib.rs et src/main.rs sont chacun une racine de crate, et chaque fichier de src/bin/ ajoute un crate binaire supplémentaire : trois crates au total ici.',
    detailedCorrection:
        'La réponse correcte est C (index 2) : trois crates. src/lib.rs est la racine du crate bibliothèque, '
        'src/main.rs est la racine du crate binaire principal (portant par défaut le même nom que le package), '
        'et src/bin/second_outil.rs constitue un crate binaire supplémentaire et indépendant, compilé en un '
        'exécutable séparé nommé second_outil. La réponse A est fausse : chaque racine de crate (main.rs, '
        'lib.rs, chaque fichier de src/bin/) démarre bien un arbre de compilation distinct, ce n\'est pas un '
        'unique bloc fusionné. La réponse B oublie le crate binaire supplémentaire de src/bin/. La réponse D '
        'est fausse : la notion de crate est absolument centrale pour rustc, c\'est l\'unité qu\'il compile à '
        'chaque invocation ; le package (décrit par Cargo.toml) est simplement le regroupement Cargo de un ou '
        'plusieurs crates avec leurs métadonnées.',
  ),
  Exercise(
    id: 'ex-l-17-3-2',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-17',
    title: 'Pourquoi cargo publish échoue',
    prompt: 'Vous lancez cargo publish sur ce Cargo.toml et Cargo refuse avec une erreur du type missing field `license`. Identifiez le problème et corrigez le Cargo.toml.',
    codeSnippet:
        '[package]\n'
        'name = "boite_a_outils_rustforge"\n'
        'version = "0.1.0"\n'
        'edition = "2021"\n'
        '\n'
        '[dependencies]',
    correctAnswer:
        'Il manque les métadonnées obligatoires license (ou license-file) et description dans la section '
        '[package] : crates.io refuse toute publication sans au moins ces informations.',
    explanation: 'crates.io exige a minima license (ou license-file) et description avant d\'accepter une publication.',
    detailedCorrection:
        'Le Cargo.toml présenté ne contient que name, version et edition dans [package], mais crates.io '
        'impose des métadonnées minimales pour qu\'une crate publiée soit exploitable et légalement '
        'identifiable : au moins un champ license (ou license-file pour une licence non standard) et un champ '
        'description. Sans eux, cargo publish s\'arrête avant même de tenter l\'upload, avec une erreur '
        'explicite listant les champs manquants. La correction consiste à ajouter, par exemple, license = '
        '"MIT" et description = "..." dans la section [package]. Il est également fortement recommandé (bien '
        'que non bloquant) d\'ajouter repository, keywords et categories pour la découvrabilité de la crate sur '
        'crates.io, mais ceux-ci ne provoquent pas d\'erreur s\'ils sont absents, contrairement à license et description.',
  ),
];
