import '../../../domain/models/lesson.dart';
import 'extra/level18_extra.dart';

final level18 = LearningLevel(
  id: 'niveau-18',
  index: 18,
  title: 'Rust avancé',
  subtitle:
      'unsafe, pointeurs bruts, FFI, et macros déclaratives et procédurales.',
  chapters: [
    Chapter(
      id: 'n18-c1',
      levelId: 'niveau-18',
      title: 'unsafe et FFI',
      description: 'Ce que unsafe autorise réellement, les pointeurs bruts, et l\'interopérabilité avec du code C.',
      lessons: [
        Lesson(
          id: 'l-18-1-1',
          chapterId: 'n18-c1',
          title: 'Le bloc unsafe et les pointeurs bruts',
          objective: 'Comprendre ce que unsafe autorise réellement, et manipuler des pointeurs bruts (*const T, *mut T) en toute connaissance des risques.',
          estimatedMinutes: 9,
          introduction:
              'unsafe ne désactive PAS le borrow checker : il ouvre l\'accès à un petit nombre '
              'd\'opérations supplémentaires, entièrement sous la responsabilité du développeur.',
          explanation: const [
            'Un bloc unsafe { ... } autorise exactement cinq opérations, ni plus ni moins : déréférencer '
                'un pointeur brut, appeler une fonction ou méthode unsafe, accéder à ou modifier une variable '
                'statique mutable, implémenter un trait unsafe, et accéder aux champs d\'une union. Tout le '
                'reste du code, même à l\'intérieur d\'un bloc unsafe, reste vérifié normalement par le '
                'compilateur : le borrow checker continue de s\'appliquer partout ailleurs.',
            'Les pointeurs bruts *const T (lecture) et *mut T (écriture) se créent de façon parfaitement '
                'sûre, par exemple avec &valeur as *const T. Rien ne garantit en revanche qu\'ils restent '
                'valides : ils peuvent être nuls, mal alignés, ou pointer vers de la mémoire déjà libérée '
                '(pendouillants). C\'est précisément pour cela que les DÉRÉFÉRENCER exige un bloc unsafe.',
            'Contrairement aux références (&T, &mut T), plusieurs pointeurs bruts mutables peuvent coexister '
                'sur la même donnée sans que le compilateur s\'y oppose : les règles d\'aliasing du borrow '
                'checker ne s\'appliquent tout simplement pas aux pointeurs bruts. C\'est le développeur qui '
                'doit garantir manuellement l\'absence de comportements incohérents.',
            'Déréférencer un pointeur brut invalide n\'est pas une simple « erreur probable » : c\'est un '
                'comportement indéfini (undefined behavior) au sens strict du terme. Le programme peut '
                'planter immédiatement, corrompre silencieusement de la mémoire sans le moindre message '
                'd\'erreur, ou fonctionner en apparence puis échouer bien plus tard, dans une toute autre '
                'partie du programme, rendant le bug presque impossible à retracer.',
          ],
          analogy:
              'unsafe, c\'est comme retirer les carters de sécurité d\'une machine-outil industrielle pour '
              'une opération de maintenance précise : la machine elle-même ne devient pas plus dangereuse. '
              'Ce qui change, c\'est que ce n\'est plus la machine qui vous protège de vos gestes — c\'est '
              'entièrement à vous de vérifier chaque mouvement avant de l\'exécuter.',
          codeExample: const CodeExample(
            caption: 'Créer et déréférencer des pointeurs bruts',
            code:
                'fn main() {\n'
                '    let mut valeur = 10;\n'
                '\n'
                '    let pointeur_lecture: *const i32 = &valeur;\n'
                '    let pointeur_ecriture: *mut i32 = &mut valeur;\n'
                '\n'
                '    unsafe {\n'
                '        println!("Valeur lue via pointeur brut : {}", *pointeur_lecture);\n'
                '        *pointeur_ecriture = 20;\n'
                '        println!("Nouvelle valeur : {}", *pointeur_ecriture);\n'
                '    }\n'
                '}',
            lineNotes: [
              LineNote(
                line: 4,
                explanation: 'Créer un pointeur brut (&valeur as *const i32) est une opération parfaitement sûre.',
              ),
              LineNote(
                line: 7,
                explanation: 'Le bloc unsafe n\'est requis qu\'à partir d\'ici, car c\'est le déréférencement (*...) qui exige la vérification manuelle du développeur.',
              ),
              LineNote(
                line: 8,
                explanation: 'Ce déréférencement est valide car pointeur_lecture vient bien de &valeur, qui est vivante et alignée à cet instant.',
              ),
            ],
          ),
          keyPoints: const [
            'unsafe autorise 5 opérations précises (dont déréférencer un pointeur brut) ; tout le reste du code reste vérifié normalement par le compilateur.',
            'Créer un pointeur brut est sûr ; c\'est le DÉRÉFÉRENCER qui exige un bloc unsafe.',
            'Un pointeur brut peut être nul, non aligné ou pendouillant : rien ne garantit sa validité, contrairement à une référence.',
          ],
          warnings: const [
            'Déréférencer un pointeur invalide est un comportement indéfini : le programme peut planter '
                'immédiatement, corrompre des données silencieusement, ou sembler fonctionner puis échouer '
                'bien plus tard dans une tout autre partie du code, rendant le bug très difficile à localiser.',
            'unsafe ne signifie jamais « je désactive les vérifications » mais « je garantis moi-même les '
                'invariants que le compilateur ne peut plus vérifier ici » : gardez chaque bloc unsafe aussi '
                'petit et localisé que possible, jamais étendu « par prudence » à toute une fonction.',
          ],
          commonMistakes: const [
            'Croire que le code à l\'intérieur d\'une fonction unsafe fn devient automatiquement autorisé à tout faire sans réfléchir : les invariants doivent toujours être respectés, unsafe fn signale simplement qu\'ils sont désormais à la charge de l\'appelant.',
            'Étendre un bloc unsafe à toute une fonction « pour être tranquille » au lieu de l\'entourer strictement autour de la ou des opérations qui en ont réellement besoin.',
          ],
          devTip:
              'Documentez systématiquement, juste au-dessus de chaque bloc unsafe, un commentaire // '
              'SAFETY: ... qui explique pourquoi l\'opération est valide ici : c\'est une convention forte de '
              'tout l\'écosystème Rust, et elle vous forcera vous-même à vérifier réellement vos invariants avant d\'écrire le code.',
          exerciseId: 'ex-l-18-1-1',
          correction:
              'Il faut entourer *pointeur d\'un bloc unsafe { ... } : déréférencer un pointeur brut exige '
              'toujours unsafe, car le compilateur ne peut garantir sa validité, son alignement, ni son absence de nullité.',
          summary: 'unsafe ouvre 5 opérations précises sous votre responsabilité ; le borrow checker continue de s\'appliquer partout ailleurs dans le code.',
        ),
        Lesson(
          id: 'l-18-1-2',
          chapterId: 'n18-c1',
          title: 'FFI : appeler du code C depuis Rust',
          objective: 'Déclarer et appeler des fonctions C depuis Rust avec extern "C", et exposer une fonction Rust à C avec #[no_mangle].',
          estimatedMinutes: 9,
          introduction:
              'La FFI (Foreign Function Interface) permet à Rust d\'appeler du code écrit dans un autre '
              'langage — le plus souvent du C — et réciproquement, au prix de garanties de sécurité réduites.',
          explanation: const [
            'Un bloc extern "C" { ... } déclare la signature de fonctions implémentées ailleurs, en '
                'utilisant la convention d\'appel C. Appeler une telle fonction exige toujours unsafe, car '
                'Rust ne peut absolument pas vérifier que l\'implémentation étrangère respecte le contrat '
                'annoncé par sa signature.',
            '#[no_mangle] pub extern "C" fn ... expose une fonction Rust sous un nom de symbole stable et '
                'prévisible, pour qu\'un compilateur C (ou tout autre langage) puisse la retrouver et '
                'l\'appeler au moment de l\'édition de liens. Sans #[no_mangle], Rust renomme les symboles '
                '(name mangling) et le linker C ne retrouve jamais la fonction.',
            'Pour lier une bibliothèque C existante, on ajoute #[link(name = "nom_lib")] au-dessus du bloc '
                'extern, ou on configure la liaison via un script build.rs. Traverser la frontière FFI '
                'implique aussi de gérer manuellement l\'agencement mémoire (#[repr(C)] sur les structs '
                'échangées) et les chaînes de caractères, qui ne sont pas compatibles telles quelles (une '
                'String Rust n\'est pas nul-terminée ; il faut passer par CString et CStr).',
            'Une panique Rust ne doit jamais traverser une frontière FFI vers du code C : la pile d\'appel C '
                'ne sait pas dérouler ("unwind") une panique Rust, ce qui produit un comportement indéfini. '
                'On protège les fonctions exposées en C avec std::panic::catch_unwind si un panic est possible.',
          ],
          analogy:
              'La FFI, c\'est comme brancher l\'installation électrique Rust sur le réseau d\'un pays '
              'étranger : la forme de la prise et la tension (convention d\'appel, agencement mémoire) '
              'doivent correspondre exactement, et ni le compilateur Rust ni le compilateur C ne vérifient '
              'cette compatibilité à votre place à travers cette frontière.',
          codeExample: const CodeExample(
            caption: 'Appeler une fonction C et exposer une fonction Rust à C',
            code:
                'extern "C" {\n'
                '    fn abs(entree: i32) -> i32;\n'
                '}\n'
                '\n'
                '#[no_mangle]\n'
                'pub extern "C" fn double(valeur: i32) -> i32 {\n'
                '    valeur * 2\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let a = unsafe { abs(-7) };\n'
                '    let b = double(a);\n'
                '    println!("a = {}, b = {}", a, b);\n'
                '}',
            lineNotes: [
              LineNote(
                line: 1,
                explanation: 'Ce bloc déclare la signature d\'une fonction C existante (ici, abs de la libc), sans en fournir le code.',
              ),
              LineNote(
                line: 5,
                explanation: '#[no_mangle] fige le nom du symbole pour qu\'un programme C puisse retrouver cette fonction Rust au lien.',
              ),
              LineNote(
                line: 11,
                explanation: 'Appeler abs exige unsafe : Rust ne peut vérifier le contrat d\'une fonction implémentée en C.',
              ),
              LineNote(
                line: 12,
                explanation: 'Appeler double ne nécessite PAS unsafe : c\'est une fonction Rust normale, dont le corps reste vérifié par le compilateur.',
              ),
            ],
          ),
          keyPoints: const [
            'Toute fonction déclarée dans un bloc extern "C" est appelée avec unsafe : Rust ne peut vérifier son contrat.',
            '#[no_mangle] fige le nom du symbole exporté pour que d\'autres langages puissent le retrouver au moment du lien.',
            '#[repr(C)] impose à une struct Rust le même agencement mémoire qu\'une struct C équivalente, indispensable pour échanger des données entre les deux mondes.',
          ],
          warnings: const [
            'Une signature extern "C" incorrecte (mauvais type, mauvaise arité) n\'est PAS détectée par le '
                'compilateur Rust : c\'est un comportement indéfini silencieux, qui peut se manifester des semaines plus tard, très loin du code fautif.',
            'Ne jamais laisser une panique Rust traverser une frontière FFI vers du code C : la pile C ne '
                'sait pas dérouler une panique Rust, ce qui provoque un comportement indéfini. Protégez le code exposé avec catch_unwind si nécessaire.',
          ],
          commonMistakes: const [
            'Oublier #[no_mangle] sur une fonction destinée à être appelée depuis C : le compilateur renomme alors la fonction (name mangling) et le linker C ne la retrouve jamais.',
            'Passer une String Rust directement à une fonction C attendant une chaîne C : il faut passer par CString/CStr, une String Rust n\'étant ni nul-terminée ni compatible en mémoire.',
          ],
          devTip:
              'Pour un premier projet FFI, utilisez le crate bindgen, qui génère automatiquement les '
              'déclarations extern "C" Rust à partir d\'un header .h : c\'est bien plus fiable qu\'écrire les signatures à la main.',
          exerciseId: 'ex-l-18-1-2',
          correction: 'abs(-7) renvoie 7 (valeur absolue), puis double(7) renvoie 14 : le programme affiche a = 7, b = 14.',
          summary: 'extern "C" déclare des fonctions étrangères (appel toujours unsafe) ; #[no_mangle] expose une fonction Rust à un autre langage.',
        ),
      ],
    ),
    Chapter(
      id: 'n18-c2',
      levelId: 'niveau-18',
      title: 'Macros déclaratives et procédurales',
      description: 'Générer du code à la compilation avec macro_rules!, et découvrir les macros procédurales et les attributs.',
      lessons: [
        Lesson(
          id: 'l-18-2-1',
          chapterId: 'n18-c2',
          title: 'Macros déclaratives avec macro_rules!',
          objective: 'Écrire une macro déclarative simple avec macro_rules! pour générer du code répétitif à la compilation.',
          estimatedMinutes: 8,
          introduction:
              'Une macro s\'exécute à la compilation et génère du code Rust avant même que celui-ci ne soit '
              'vérifié par le compilateur — contrairement à une fonction, elle peut accepter un nombre variable d\'arguments hétérogènes.',
          explanation: const [
            'macro_rules! nom { (motif) => { expansion }; } filtre du code source non pas sur des valeurs, '
                'mais sur des arbres de tokens (token trees). Un motif utilise des métavariables comme '
                '\$x:expr ou \$nom:ident : le fragment specifier après les deux-points contraint ce que la métavariable peut capturer.',
            'Parce qu\'une macro s\'étend AVANT la vérification de type, elle peut être générique sur la '
                'SYNTAXE elle-même, pas seulement sur les types : c\'est ainsi que vec! accepte un nombre '
                'quelconque d\'expressions séparées par des virgules, ce qu\'une fonction générique classique ne pourrait pas faire.',
            'La répétition \$(...),+ (une ou plusieurs fois) ou \$(...),* (zéro ou plusieurs fois) permet de '
                'capturer une liste d\'éléments séparés par un délimiteur, puis de la réinjecter dans l\'expansion de la macro.',
            'Une macro macro_rules! doit être définie, ou importée via #[macro_export] puis use, AVANT son '
                'point d\'utilisation dans le fichier : contrairement aux fonctions, l\'ordre textuel de déclaration compte.',
          ],
          analogy:
              'Une macro déclarative est comme un tampon encreur personnalisable avec des cases vierges : '
              'on définit une fois le patron de ce qui peut aller dans les cases, puis on l\'applique autant '
              'de fois que nécessaire pour reproduire du code répétitif, toujours selon le même modèle.',
          codeExample: const CodeExample(
            caption: 'Une macro simple et une macro récursive avec répétition',
            code:
                'macro_rules! carre {\n'
                '    (\$x:expr) => {\n'
                '        \$x * \$x\n'
                '    };\n'
                '}\n'
                '\n'
                'macro_rules! min_de {\n'
                '    (\$premier:expr) => { \$premier };\n'
                '    (\$premier:expr, \$(\$reste:expr),+) => {\n'
                '        {\n'
                '            let min_reste = min_de!(\$(\$reste),+);\n'
                '            if \$premier < min_reste { \$premier } else { min_reste }\n'
                '        }\n'
                '    };\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    println!("carre(5) = {}", carre!(5));\n'
                '    println!("minimum = {}", min_de!(8, 3, 9, 1));\n'
                '}',
            lineNotes: [
              LineNote(
                line: 2,
                explanation: '\$x:expr capture une expression Rust complète et évaluable.',
              ),
              LineNote(
                line: 8,
                explanation: 'Cas de base de la récursion : un seul argument, on le retourne directement.',
              ),
              LineNote(
                line: 9,
                explanation: '\$(\$reste:expr),+ capture une ou plusieurs expressions restantes, séparées par des virgules.',
              ),
              LineNote(
                line: 11,
                explanation: 'Appel récursif de la macro sur elle-même avec le reste des arguments capturés.',
              ),
            ],
          ),
          keyPoints: const [
            'macro_rules! fait du filtrage de motif sur des arbres de tokens, pas sur des valeurs.',
            '\$x:expr, \$nom:ident... sont des fragment specifiers qui contraignent ce qu\'une métavariable peut capturer.',
            '\$(...),+ et \$(...),* expriment une répétition (une ou plusieurs fois / zéro ou plusieurs fois) séparée par un délimiteur.',
          ],
          warnings: const [
            'Une macro macro_rules! doit être définie AVANT son point d\'utilisation dans le fichier — '
                'contrairement aux fonctions, l\'ordre textuel compte réellement ici.',
          ],
          commonMistakes: const [
            'Confondre \$x:expr (une expression déjà évaluable) avec \$x:tt (un unique arbre de tokens brut), ce qui provoque des erreurs de motif inattendues.',
            'Écrire une macro trop générique dès le départ, difficile à relire, plutôt que de partir d\'un exemple concret dupliqué à la main.',
          ],
          devTip:
              'Commencez toujours par écrire le code répété « à la main » deux ou trois fois avant de le '
              'transformer en macro : cela révèle le vrai motif à généraliser et évite une macro illisible.',
          exerciseId: 'ex-l-18-2-1',
          correction:
              'Le cas récursif rappelle la macro sur le reste des arguments avec min_de!(\$(\$reste),+), '
              'pour calculer le minimum des éléments restants avant de le comparer au premier.',
          summary: 'macro_rules! filtre des motifs de tokens et génère du code à la compilation, avec des répétitions comme \$(...),+.',
        ),
        Lesson(
          id: 'l-18-2-2',
          chapterId: 'n18-c2',
          title: 'Macros procédurales et attributs',
          objective: 'Distinguer les trois formes de macros procédurales (derive, attribut, fonction-like) et comprendre le rôle des attributs comme #[derive(...)].',
          estimatedMinutes: 8,
          introduction:
              'Les macros procédurales manipulent directement l\'arbre syntaxique du code Rust, sous forme '
              'de code Rust compilé à part, dans un crate dédié de type proc-macro.',
          explanation: const [
            'Il existe trois formes de macros procédurales, toutes basées sur une transformation d\'un '
                'TokenStream en un autre TokenStream réalisée à la compilation : les macros derive '
                '(#[derive(MonTrait)]), les macros attribut (#[mon_attribut]), et les macros de type fonction (mon_macro!(...)).',
            'Un crate de macros procédurales déclare proc-macro = true dans son [lib] au sein de Cargo.toml, '
                'et s\'appuie typiquement sur les crates syn (pour analyser le TokenStream en un arbre '
                'syntaxique exploitable) et quote (pour regénérer du code Rust à partir de cet arbre).',
            'Un attribut externe #[...] s\'applique à l\'élément qui le suit immédiatement (une fonction, une '
                'struct...). Un attribut interne #![...] s\'applique à l\'élément qui l\'englobe : placé en '
                'tête de fichier, #![allow(dead_code)] désactive un lint pour tout le fichier ou tout le crate.',
            '#[derive(...)] est la forme la plus utilisée en pratique : au lieu d\'écrire à la main '
                'l\'implémentation d\'un trait comme Debug, Clone ou PartialEq, on laisse la macro derive '
                'générer cette implémentation automatiquement à partir de la structure des champs.',
          ],
          analogy:
              'Une macro derive est comme un photocopieur automatique qui lit la forme de votre struct et '
              'imprime lui-même l\'implémentation de trait correspondante, plutôt que de vous la faire '
              'retaper à la main pour chaque nouvelle struct.',
          codeExample: const CodeExample(
            caption: 'Un attribut interne et une macro derive en action',
            code:
                '#![allow(dead_code)]\n'
                '\n'
                '#[derive(Debug, Clone, PartialEq)]\n'
                'struct Utilisateur {\n'
                '    nom: String,\n'
                '    age: u8,\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let u1 = Utilisateur { nom: String::from("Ada"), age: 30 };\n'
                '    let u2 = u1.clone();\n'
                '\n'
                '    println!("{:?}", u1);\n'
                '    assert_eq!(u1, u2);\n'
                '}',
            lineNotes: [
              LineNote(
                line: 1,
                explanation: 'Attribut interne (#![...]) : s\'applique à tout le fichier, pas seulement à l\'élément suivant.',
              ),
              LineNote(
                line: 3,
                explanation: 'Attribut externe #[derive(...)] : génère automatiquement les implémentations de Debug, Clone et PartialEq.',
              ),
              LineNote(
                line: 11,
                explanation: '.clone() n\'est utilisable ici que grâce à #[derive(Clone)].',
              ),
              LineNote(
                line: 14,
                explanation: 'assert_eq! exige que Utilisateur implémente PartialEq (comparaison) et Debug (affichage en cas d\'échec), tous deux obtenus par derive.',
              ),
            ],
          ),
          keyPoints: const [
            'Il existe 3 formes de macros procédurales : derive (#[derive(...)]), attribut (#[mon_attribut]), et fonction-like (macro!(...)).',
            '#[...] est un attribut externe (s\'applique à l\'item suivant) ; #![...] est un attribut interne (s\'applique à l\'élément englobant).',
            '#[derive(Trait)] génère automatiquement une implémentation de trait à partir de la structure des champs.',
          ],
          warnings: const [
            'Une macro procédurale s\'exécute lors de la compilation avec un accès quasi total au code : du '
                'code malveillant dans une dépendance proc-macro peut exécuter n\'importe quel code arbitraire '
                'au moment du build. Ne dépendez que de crates proc-macro dignes de confiance.',
          ],
          commonMistakes: const [
            'Utiliser assert_eq! sur une struct sans #[derive(PartialEq)] (et souvent Debug, nécessaire à l\'affichage du message d\'échec) : la compilation échoue.',
            'Confondre #[attribut] (sur l\'item suivant) et #![attribut] (sur l\'élément englobant), et se retrouver avec un effet appliqué au mauvais endroit du code.',
          ],
          devTip:
              'Pour écrire vos propres macros procédurales, commencez par les crates syn et quote : elles '
              'font l\'essentiel du travail de parsing et de génération de code à votre place.',
          exerciseId: 'ex-l-18-2-2',
          correction:
              'Il existe trois formes de macros procédurales (derive, attribut, fonction-like), toutes '
              'basées sur une transformation de TokenStream réalisée entièrement à la compilation.',
          summary: 'Les macros procédurales transforment un TokenStream en un autre à la compilation ; #[derive(...)] en est la forme la plus courante.',
        ),
      ],
    ),
    Chapter(
      id: 'n18-c3',
      levelId: 'niveau-18',
      title: 'unsafe fn, traits avancés et types avancés',
      description: 'Déclarer ses propres fonctions unsafe, exploiter les traits avancés (types associés, disambiguïsation) et les types avancés (newtype, alias, types dynamiquement dimensionnés).',
      lessons: [
        Lesson(
          id: 'l-18-3-1',
          chapterId: 'n18-c3',
          title: 'Déclarer et appeler ses propres fonctions unsafe',
          objective: 'Comprendre quand et pourquoi marquer une fonction unsafe fn, et documenter le contrat qu\'elle impose à ses appelants.',
          estimatedMinutes: 8,
          introduction:
              'unsafe fn n\'est pas une fonction « plus dangereuse » qu\'une autre : c\'est une fonction dont '
              'le CONTRAT de sécurité ne peut pas être vérifié par le compilateur, et qui reporte donc cette '
              'responsabilité sur l\'appelant.',
          explanation: const [
            'Marquer unsafe fn nom(...) signale que la fonction a des préconditions que le compilateur ne '
                'peut pas vérifier (par exemple, un pointeur brut passé en paramètre doit être non nul et '
                'valide, un indice doit être dans les limites...). Appeler une unsafe fn EXIGE d\'entourer '
                'l\'appel lui-même d\'un bloc unsafe, exactement comme pour déréférencer un pointeur brut : le '
                'compilateur force ainsi l\'appelant à accepter consciemment la responsabilité.',
            'Le corps d\'une unsafe fn ne devient PAS pour autant une zone où « tout est permis » : il doit '
                'toujours respecter les règles normales de Rust pour tout ce qui ne fait pas partie des cinq '
                'superpouvoirs unsafe. Marquer une fonction unsafe est une promesse faite au compilateur que, '
                'là où ces superpouvoirs sont utilisés à l\'intérieur, le développeur a vérifié les préconditions '
                '— c\'est un mécanisme de documentation et de frontière d\'API, pas un interrupteur de sécurité global.',
            'La convention est de documenter chaque unsafe fn avec une section # Safety dans son commentaire '
                'de documentation, expliquant EXACTEMENT ce que l\'appelant doit garantir avant l\'appel (par '
                'exemple : « l\'appelant doit garantir que pointeur est non nul et pointe vers une zone mémoire '
                'valide d\'au moins N éléments »).',
            'Un usage réel très courant : get_unchecked sur un slice évite la vérification des limites pour '
                'la performance — l\'appeler avec un indice hors limites est un comportement indéfini, alors que '
                'la version sûre get renvoie un Option. Envelopper un tel appel dans une petite fonction sûre et '
                'bien documentée est l\'idiome recommandé pour exposer une API sûre construite sur de l\'unsafe interne.',
          ],
          analogy:
              'Une unsafe fn est comme un médicament vendu uniquement sur ordonnance : le pharmacien (le '
              'compilateur) ne vérifie plus lui-même que la dose est appropriée à ce patient précis — c\'est au '
              'médecin prescripteur (l\'appelant, dans son propre bloc unsafe) d\'avoir vérifié le dossier avant de le prescrire.',
          codeExample: const CodeExample(
            caption: 'Une unsafe fn documentée, enveloppée dans une API publique sûre',
            code:
                '/// Retourne le premier element d\'un slice sans verifier qu\'il n\'est pas vide.\n'
                '///\n'
                '/// # Safety\n'
                '///\n'
                '/// L\'appelant doit garantir que `valeurs` contient au moins un element.\n'
                '/// Appeler cette fonction sur un slice vide est un comportement indefini.\n'
                'unsafe fn premier_sans_verification(valeurs: &[i32]) -> i32 {\n'
                '    unsafe { *valeurs.get_unchecked(0) }\n'
                '}\n'
                '\n'
                'fn premier_ou_zero(valeurs: &[i32]) -> i32 {\n'
                '    if valeurs.is_empty() {\n'
                '        0\n'
                '    } else {\n'
                '        // SAFETY: on vient de verifier que valeurs n\'est pas vide.\n'
                '        unsafe { premier_sans_verification(valeurs) }\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    let donnees = vec![10, 20, 30];\n'
                '    println!("Premier element : {}", premier_ou_zero(&donnees));\n'
                '}',
            lineNotes: [
              LineNote(
                line: 7,
                explanation: 'unsafe fn signale un contrat (des préconditions) que le compilateur ne peut pas vérifier ici.',
              ),
              LineNote(
                line: 8,
                explanation: 'Le corps utilise explicitement un bloc unsafe { ... } pour l\'opération à risque, même à l\'intérieur d\'une unsafe fn.',
              ),
              LineNote(
                line: 16,
                explanation: 'L\'appel à premier_sans_verification exige lui aussi un bloc unsafe côté appelant.',
              ),
              LineNote(
                line: 12,
                explanation: 'premier_ou_zero vérifie la précondition (slice non vide) avant d\'atteindre le code unsafe : elle reste une fonction sûre.',
              ),
            ],
          ),
          keyPoints: const [
            'unsafe fn documente un contrat (des préconditions) que le compilateur ne peut pas vérifier lui-même.',
            'Appeler une unsafe fn exige un bloc unsafe côté appelant, exactement comme déréférencer un pointeur brut.',
            'La convention est de documenter chaque unsafe fn avec une section # Safety expliquant précisément ce que l\'appelant doit garantir.',
          ],
          warnings: const [
            'Marquer une fonction unsafe fn ne rend pas magiquement le CODE À L\'INTÉRIEUR de son corps plus '
                'permissif que d\'habitude : toutes les opérations qui ne font pas partie des 5 superpouvoirs unsafe restent vérifiées normalement par le compilateur.',
            'Envelopper un appel unsafe risqué dans une fonction sûre sans avoir réellement vérifié la '
                'précondition annule toute la protection : la fonction sûre affichée à l\'extérieur devient elle-même un vecteur de comportement indéfini.',
          ],
          commonMistakes: const [
            'Déclarer une fonction unsafe fn sans documenter sa section # Safety : l\'appelant n\'a alors aucun moyen de savoir quelles préconditions respecter.',
            'Oublier qu\'un appel à une fonction unsafe doit être entouré d\'un bloc unsafe explicite au point d\'appel, même lorsqu\'on se trouve déjà à l\'intérieur d\'une autre unsafe fn.',
          ],
          devTip:
              'Le meilleur usage de unsafe fn est de l\'enfermer immédiatement dans une petite fonction '
              'PUBLIQUE et SÛRE qui vérifie la précondition avant d\'appeler la version unsafe en interne : '
              'exposez le moins de surface unsafe possible à vos utilisateurs.',
          exerciseId: 'ex-l-18-3-1',
          correction:
              'premier_ou_zero vérifie d\'abord que le slice n\'est pas vide (is_empty), garantissant ainsi la '
              'précondition exigée par premier_sans_verification, avant de l\'appeler dans un bloc unsafe : la '
              'fonction publique reste sûre malgré son usage interne d\'unsafe.',
          summary: 'unsafe fn documente et reporte un contrat de sécurité sur l\'appelant ; l\'idiome consiste à l\'envelopper dans une API publique sûre qui vérifie la précondition avant l\'appel.',
        ),
        Lesson(
          id: 'l-18-3-2',
          chapterId: 'n18-c3',
          title:
              'Traits avancés : types associés, opérateurs et disambiguïsation',
          objective: 'Utiliser les types associés d\'un trait, surcharger un opérateur via un trait standard, et lever une ambiguïté entre deux méthodes de même nom avec la syntaxe pleinement qualifiée.',
          estimatedMinutes: 9,
          introduction:
              'Au-delà des traits simples vus jusqu\'ici, Rust permet des traits avec un type associé '
              'configurable, une surcharge d\'opérateurs via des traits standard, et une syntaxe pour lever toute '
              'ambiguïté entre plusieurs implémentations.',
          explanation: const [
            'Un type associé (trait Iterator { type Item; fn next(&mut self) -> Option<Self::Item>; }) '
                'permet à un trait d\'être générique sur UN type par implémentation, sans paramètre générique sur '
                'le trait lui-même. Conséquence importante : un type ne peut implémenter Iterator qu\'UNE seule '
                'fois (avec un seul Item fixé), contrairement à un trait générique Trait<T> qui pourrait être '
                'implémenté plusieurs fois pour des T différents.',
            'La surcharge d\'opérateurs passe par les traits de std::ops : implémenter std::ops::Add pour un '
                'type personnalisé permet d\'utiliser + directement dessus. Add possède un type associé Output '
                'et un paramètre générique par défaut Rhs = Self, illustrant comment un paramètre de type par '
                'défaut simplifie le cas courant (additionner deux valeurs du même type) tout en restant personnalisable.',
            'Quand deux traits en portée définissent une méthode de même nom pour un même type, appeler '
                'valeur.methode() devient ambigu. La syntaxe de disambiguïsation Trait::methode(&valeur), ou sa '
                'forme pleinement qualifiée <Type as Trait>::methode(&valeur), indique explicitement au '
                'compilateur quelle implémentation utiliser.',
            'Un supertrait (trait Affichable: std::fmt::Display { ... }) exige que tout type implémentant '
                'Affichable implémente AUSSI Display, ce qui permet aux méthodes par défaut d\'Affichable de '
                's\'appuyer en toute sécurité sur les fonctionnalités de Display (par exemple appeler '
                'self.to_string() à l\'intérieur d\'une méthode par défaut d\'Affichable).',
          ],
          analogy:
              'Un type associé, c\'est comme une case « à remplir une seule fois » sur un formulaire '
              'administratif attaché à votre identité (une seule adresse officielle par personne), alors qu\'un '
              'paramètre générique de trait, c\'est comme pouvoir déposer plusieurs formulaires différents pour '
              'la même personne selon le contexte.',
          codeExample: const CodeExample(
            caption: 'Un type associé (Add), et une disambiguïsation entre deux traits',
            code:
                'use std::ops::Add;\n'
                '\n'
                '#[derive(Debug, Clone, Copy, PartialEq)]\n'
                'struct Point {\n'
                '    x: i32,\n'
                '    y: i32,\n'
                '}\n'
                '\n'
                'impl Add for Point {\n'
                '    type Output = Point;\n'
                '\n'
                '    fn add(self, autre: Point) -> Point {\n'
                '        Point { x: self.x + autre.x, y: self.y + autre.y }\n'
                '    }\n'
                '}\n'
                '\n'
                'trait Pilote {\n'
                '    fn voler(&self) -> String {\n'
                '        String::from("Le pilote fait voler l\'appareil")\n'
                '    }\n'
                '}\n'
                '\n'
                'trait Copilote {\n'
                '    fn voler(&self) -> String {\n'
                '        String::from("Le copilote prend les commandes")\n'
                '    }\n'
                '}\n'
                '\n'
                'struct Avion;\n'
                'impl Pilote for Avion {}\n'
                'impl Copilote for Avion {}\n'
                '\n'
                'fn main() {\n'
                '    let somme = Point { x: 1, y: 2 } + Point { x: 3, y: 4 };\n'
                '    println!("{:?}", somme);\n'
                '\n'
                '    let avion = Avion;\n'
                '    println!("{}", Pilote::voler(&avion));\n'
                '    println!("{}", Copilote::voler(&avion));\n'
                '}',
            lineNotes: [
              LineNote(
                line: 10,
                explanation: 'type Output = Point; est le type associé du trait Add : il fixe ce que + doit produire pour ce type.',
              ),
              LineNote(
                line: 12,
                explanation: 'fn add(...) implémente réellement l\'opérateur + pour Point.',
              ),
              LineNote(
                line: 37,
                explanation: 'Pilote::voler(&avion) lève l\'ambiguïté : avion.voler() seul serait rejeté par le compilateur.',
              ),
            ],
          ),
          keyPoints: const [
            'Un type associé (type Item;) autorise une seule implémentation du trait par type, contrairement à un paramètre générique de trait qui en autorise plusieurs.',
            'Implémenter std::ops::Add (avec son type associé Output) permet d\'utiliser l\'opérateur + directement sur un type personnalisé.',
            'Trait::methode(&valeur) (syntaxe pleinement qualifiée) lève l\'ambiguïté quand deux traits définissent une méthode de même nom.',
          ],
          warnings: const [
            'avion.voler() seul ne compile pas dès que deux traits en portée définissent voler pour le même '
                'type : le compilateur refuse de deviner, il faut la syntaxe explicite Trait::methode(&valeur).',
          ],
          commonMistakes: const [
            'Essayer d\'implémenter Iterator deux fois pour le même type avec des Item différents : un type associé n\'autorise qu\'UNE implémentation du trait par type, contrairement à un trait générique.',
            'Oublier le type associé Output en implémentant Add, ce qui provoque une erreur de compilation car le trait l\'exige explicitement.',
          ],
          devTip:
              'Utilisez systématiquement Self comme paramètre générique par défaut d\'une méthode de trait '
              '(comme Rhs = Self sur Add) : cela couvre le cas d\'usage le plus courant sans imposer de paramètre supplémentaire à chaque appel.',
          exerciseId: 'ex-l-18-3-2',
          correction:
              'Pilote::voler(&avion) et Copilote::voler(&avion) utilisent la syntaxe de disambiguïsation '
              'explicite : avion.voler() seul serait ambigu car deux traits en portée définissent une méthode voler pour Avion.',
          summary: 'Les types associés fixent un type par implémentation de trait, les traits std::ops permettent la surcharge d\'opérateurs, et la syntaxe pleinement qualifiée lève les ambiguïtés entre méthodes de même nom.',
        ),
        Lesson(
          id: 'l-18-3-3',
          chapterId: 'n18-c3',
          title: 'Types avancés : newtype, alias de type et types dynamiquement dimensionnés',
          objective: 'Utiliser le pattern newtype pour renforcer la sécurité de type, créer des alias avec type, et comprendre pourquoi dyn Trait doit toujours être manipulé derrière une référence ou un pointeur.',
          estimatedMinutes: 8,
          introduction:
              'Le système de types de Rust offre plusieurs outils avancés pour exprimer des garanties '
              'supplémentaires (newtype), réduire la verbosité (alias de type), ou représenter des tailles inconnues à la compilation (types dynamiquement dimensionnés).',
          explanation: const [
            'Le pattern newtype, struct Kilometres(f64);, enveloppe un type existant dans une tuple struct à '
                'un seul champ, créant un type RÉELLEMENT DISTINCT pour le compilateur, même si sa '
                'représentation mémoire est identique au type enveloppé. Cela empêche de mélanger des valeurs '
                'représentationnellement identiques mais sémantiquement différentes (Kilometres et Miles, tous '
                'deux des f64), et permet aussi de contourner la règle de l\'orphelin (qui interdit d\'implémenter '
                'un trait étranger sur un type étranger) en enveloppant le type dans un newtype local.',
            'Un alias de type, type Kilometres = f64;, ne crée qu\'un SYNONYME, pas un nouveau type : '
                'Kilometres et f64 restent totalement interchangeables, sans aucune distinction vérifiée par le '
                'compilateur. Les alias servent surtout à raccourcir des signatures de type longues et répétées, '
                'par exemple type ResultatIo<T> = Result<T, std::io::Error>;.',
            'Le type ! (never, « jamais ») est le type des expressions qui ne rendent jamais la main, comme '
                'le corps d\'une boucle loop sans break, un appel à panic!(), ou continue/return utilisés comme '
                'expression. ! se force vers n\'importe quel autre type attendu, ce qui explique pourquoi un bras '
                'de match qui panique peut cohabiter avec des bras qui renvoient une vraie valeur.',
            'Les types dynamiquement dimensionnés (DST), comme str (et non &str) ou dyn Trait, ont une taille '
                'connue seulement à l\'exécution, pas à la compilation. La règle de Rust est qu\'un DST doit '
                'toujours être manipulé derrière un pointeur (&str, Box<dyn Trait>, &dyn Trait...). Tout '
                'paramètre générique T porte implicitement une contrainte invisible T: Sized, sauf si elle est '
                'explicitement relâchée avec T: ?Sized pour accepter des DST comme dyn Trait.',
          ],
          analogy:
              'Le pattern newtype, c\'est comme mettre deux liquides identiques en apparence (de l\'eau et de '
              'l\'alcool à 90°, tous deux transparents) dans des bouteilles de formes différentes, étiquetées '
              'distinctement : chimiquement rien ne change dans le contenu, mais il devient impossible de les '
              'confondre par erreur au moment de servir. Un alias de type, à l\'inverse, c\'est juste coller une '
              'deuxième étiquette sur la MÊME bouteille : ça ne protège de rien, ça sert juste à s\'y retrouver plus vite.',
          codeExample: const CodeExample(
            caption: 'newtype, alias de type, et le type ! dans un match',
            code:
                '// newtype : Kilometres et Miles sont deux types distincts, non interchangeables\n'
                'struct Kilometres(f64);\n'
                'struct Miles(f64);\n'
                '\n'
                'fn afficher_distance(distance: Kilometres) {\n'
                '    println!("{} km", distance.0);\n'
                '}\n'
                '\n'
                '// alias de type : juste un raccourci, aucune verification supplementaire\n'
                'type ResultatIo<T> = Result<T, std::io::Error>;\n'
                '\n'
                'fn lire_config() -> ResultatIo<String> {\n'
                '    Ok(String::from("config chargee"))\n'
                '}\n'
                '\n'
                '// le type ! (never) : le bras qui panique n\'a pas besoin de renvoyer un i32\n'
                'fn valeur_ou_echec(entree: Option<i32>) -> i32 {\n'
                '    match entree {\n'
                '        Some(v) => v,\n'
                '        None => panic!("aucune valeur fournie"),\n'
                '    }\n'
                '}\n'
                '\n'
                'fn main() {\n'
                '    afficher_distance(Kilometres(42.0));\n'
                '    // afficher_distance(Miles(42.0)); // ne compilerait pas : types distincts\n'
                '\n'
                '    println!("{:?}", lire_config());\n'
                '    println!("{}", valeur_ou_echec(Some(10)));\n'
                '}',
            lineNotes: [
              LineNote(
                line: 2,
                explanation: 'struct Kilometres(f64) est un newtype : distinct de Miles malgré une représentation identique.',
              ),
              LineNote(
                line: 10,
                explanation: 'type ResultatIo<T> est un simple alias : ResultatIo<String> et Result<String, io::Error> sont strictement le même type.',
              ),
              LineNote(
                line: 20,
                explanation: 'Le bras None => panic!(...) a le type !, qui se force vers i32, le type des autres bras.',
              ),
            ],
          ),
          keyPoints: const [
            'struct Km(f64) (newtype) crée un type réellement distinct ; type Km = f64 (alias) ne crée qu\'un synonyme totalement interchangeable.',
            'Le type ! (never) est le type des expressions qui ne rendent jamais la main (panic!, boucle infinie sans break) ; il se force vers n\'importe quel autre type attendu.',
            'Un type dynamiquement dimensionné (str, dyn Trait) doit toujours être manipulé derrière un pointeur (&str, Box<dyn Trait>) ; ?Sized lève explicitement la contrainte Sized implicite.',
          ],
          warnings: const [
            'Le pattern newtype et l\'alias de type se ressemblent syntaxiquement mais offrent des garanties '
                'opposées : confondre les deux (utiliser un alias en pensant obtenir une vérification de type) supprime silencieusement la protection recherchée.',
          ],
          commonMistakes: const [
            'Utiliser type Kilometres = f64; en pensant empêcher d\'additionner par erreur des kilomètres et des miles : un alias ne crée aucune barrière de type, il faut le pattern newtype pour cela.',
            'Ajouter ?Sized par réflexe sur tous les génériques : ?Sized ne doit être ajouté que lorsque le générique doit explicitement accepter des types dynamiquement dimensionnés comme dyn Trait.',
          ],
          devTip:
              'Dès qu\'une valeur numérique ou textuelle a une UNITÉ ou une SIGNIFICATION précise '
              '(kilomètres, identifiant utilisateur, email validé), préférez un newtype à un alias : le '
              'compilateur devient votre filet de sécurité contre les confusions.',
          exerciseId: 'ex-l-18-3-3',
          correction:
              'struct Kilometres(f64) et struct Miles(f64) sont deux types distincts pour le compilateur '
              'malgré une représentation mémoire identique (un seul f64) : afficher_distance(Kilometres(...)) '
              'accepte un Kilometres mais refuserait un Miles, contrairement à un simple alias de type qui ne '
              'créerait aucune distinction.',
          summary: 'Le newtype crée un type distinct pour plus de sécurité, l\'alias de type est un simple raccourci, ! est le type des expressions sans retour, et les DST (str, dyn Trait) exigent toujours un pointeur.',
        ),
      ],
    ),
    chapterN18C4,
  ],
);
