import '../../../domain/models/lesson.dart';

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
  ],
);
