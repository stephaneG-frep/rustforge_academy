import '../../../domain/models/lesson.dart';
import 'extra/level03_extra.dart';

final level03 = LearningLevel(
  id: 'niveau-3',
  index: 3,
  title: 'Contrôle du programme',
  subtitle: 'Conditions, boucles et pattern matching pour piloter l\'exécution du programme.',
  chapters: [
    Chapter(
      id: 'n3-c1',
      levelId: 'niveau-3',
      title: 'Conditions et boucles',
      description: 'if/else, loop, while, for et les intervalles pour contrôler le flux d\'exécution.',
      lessons: [
        Lesson(
          id: 'l-3-1-1',
          chapterId: 'n3-c1',
          title: 'if / else en tant qu\'expression',
          objective: 'Utiliser if/else comme expression pour produire une valeur, pas seulement comme instruction de branchement.',
          estimatedMinutes: 6,
          introduction:
              'En Rust, if est une expression : il peut directement produire une valeur assignée à '
              'une variable, sans passer par une variable temporaire ni un opérateur ternaire.',
          explanation: const [
            'La syntaxe de base ressemble à d\'autres langages : if condition { ... } else { ... }. '
                'Contrairement à C ou JavaScript, la condition n\'a pas besoin d\'être entourée de '
                'parenthèses, mais les accolades sont obligatoires, même pour un bloc d\'une seule ligne.',
            'La condition d\'un if doit impérativement être un bool : contrairement à Python ou '
                'JavaScript, if 0 ou if "" ne compilent pas en Rust. Il faut une expression '
                'explicite qui produit true ou false, comme if age >= 18.',
            'Puisque if est une expression, on peut écrire let statut = if age >= 18 { "majeur" } '
                'else { "mineur" };. Les deux branches doivent alors renvoyer une valeur du même '
                'type, sans point-virgule sur la dernière ligne de chaque bloc (sinon ce n\'est plus '
                'une valeur retournée mais une instruction vide).',
            'Rust n\'a pas d\'opérateur ternaire (condition ? a : b) comme C ou JavaScript : '
                'if/else utilisé comme expression le remplace avantageusement, en restant lisible '
                'même avec des blocs multi-lignes.',
          ],
          analogy:
              'if en tant qu\'instruction, c\'est un aiguillage de train qui dirige vers une voie ou '
              'une autre. if en tant qu\'expression, c\'est un distributeur automatique : peu '
              'importe le bouton pressé, on récupère toujours un objet en sortie, du même type.',
          codeExample: const CodeExample(
            caption: 'if comme expression',
            code: '''fn main() {
    let age = 16;

    let statut = if age >= 18 {
        "majeur"
    } else {
        "mineur"
    };

    println!("Statut : {}", statut);

    if age >= 18 {
        println!("Peut voter");
    } else {
        println!("Ne peut pas encore voter");
    }
}''',
            lineNotes: [
              LineNote(line: 4, explanation: 'if age >= 18 { ... } else { ... } est ici une expression assignée à statut.'),
              LineNote(line: 5, explanation: 'Pas de point-virgule après "majeur" : c\'est la valeur retournée par le bloc.'),
              LineNote(line: 12, explanation: 'Ici if est utilisé comme instruction classique, sans valeur de retour attendue.'),
            ],
          ),
          keyPoints: const [
            'La condition d\'un if doit être un bool explicite : pas de conversion implicite depuis un entier ou une chaîne.',
            'if peut être utilisé comme expression pour produire une valeur, à condition que toutes les branches renvoient le même type.',
            'Rust n\'a pas d\'opérateur ternaire : if/else expression le remplace.',
          ],
          warnings: const [
            'Si les deux branches d\'un if utilisé comme expression ne renvoient pas le même type, le code ne compile pas.',
          ],
          commonMistakes: const [
            'Mettre un point-virgule après la valeur de retour d\'une branche ("majeur";) : cela '
                'transforme l\'expression en instruction qui renvoie (), et le code ne compile plus.',
            'Oublier la branche else d\'un if utilisé comme expression : sans else, une branche '
                'pourrait ne rien renvoyer, ce qui n\'est valide que si le type de retour attendu est ().',
          ],
          devTip:
              'Si votre if-expression devient difficile à lire à cause de branches longues, extrayez '
              'la logique dans une fonction séparée plutôt que d\'empiler les niveaux d\'indentation.',
          exerciseId: 'ex-l-3-1-1',
          correction:
              'Il fallait écrire let statut = if age >= 18 { "majeur" } else { "mineur" };, sans '
              'point-virgule à la fin de chaque branche, pour que if soit traité comme une '
              'expression et non comme une instruction séparée de l\'assignation.',
          summary:
              'if est une expression en Rust : ses branches peuvent renvoyer une valeur directement '
              'assignable, à condition d\'avoir le même type et l\'absence de point-virgule final.',
        ),
        Lesson(
          id: 'l-3-1-2',
          chapterId: 'n3-c1',
          title: 'loop, while, for et les intervalles',
          objective: 'Choisir entre loop, while et for selon le besoin, et utiliser les ranges pour itérer sur des séquences de nombres.',
          estimatedMinutes: 8,
          introduction:
              'Rust propose trois formes de boucles complémentaires : loop pour une boucle infinie '
              'contrôlée, while pour répéter tant qu\'une condition est vraie, et for pour itérer '
              'sur une séquence.',
          explanation: const [
            'loop { ... } répète indéfiniment son bloc jusqu\'à un break explicite. Contrairement à '
                'while true { }, loop peut renvoyer une valeur via break valeur;, ce qui en fait '
                'aussi une expression : let resultat = loop { break 42; };.',
            'while condition { ... } répète le bloc tant que la condition reste vraie, en la '
                'revérifiant à chaque tour. C\'est le choix naturel quand le nombre d\'itérations '
                'dépend d\'un état qui évolue, sans qu\'on connaisse à l\'avance combien de tours '
                'seront nécessaires.',
            'for element in collection { ... } itère sur les éléments d\'une collection ou d\'un '
                'intervalle (range). L\'intervalle 0..5 produit les valeurs 0, 1, 2, 3, 4 (borne '
                'haute exclue) ; 0..=5 inclut la borne haute (0 à 5 inclus). for est la boucle la '
                'plus utilisée en Rust car elle élimine les erreurs classiques d\'index hors limites.',
            'break interrompt immédiatement la boucle courante ; continue passe directement à '
                'l\'itération suivante sans exécuter le reste du bloc. Une boucle peut aussi porter '
                'une étiquette (\'exterieur: loop { ... }) pour permettre à un break ou continue '
                'imbriqué de cibler précisément la boucle englobante plutôt que la plus proche.',
          ],
          analogy:
              'loop est un tourniquet qui ne s\'arrête que si quelqu\'un pousse la barrière (break). '
              'while est une sentinelle qui vérifie une condition avant chaque tour de garde. for '
              'est un facteur qui distribue le courrier boîte après boîte, sans jamais se tromper '
              'd\'adresse ni en oublier une.',
          codeExample: const CodeExample(
            caption: 'Les trois boucles et un range',
            code: '''fn main() {
    let mut compteur = 0;
    let resultat = loop {
        compteur += 1;
        if compteur == 5 {
            break compteur * 2;
        }
    };
    println!("resultat de loop : {}", resultat);

    let mut n = 3;
    while n > 0 {
        println!("decompte : {}", n);
        n -= 1;
    }

    for i in 0..3 {
        println!("for classique : {}", i);
    }
}''',
            lineNotes: [
              LineNote(line: 3, explanation: 'loop répète indéfiniment jusqu\'au break de la ligne 6.'),
              LineNote(line: 6, explanation: 'break compteur * 2; arrête la boucle et lui fait renvoyer une valeur (10).'),
              LineNote(line: 12, explanation: 'while revérifie n > 0 avant chaque tour.'),
              LineNote(line: 17, explanation: '0..3 produit 0, 1, 2 (la borne haute 3 est exclue).'),
            ],
          ),
          keyPoints: const [
            'loop répète indéfiniment jusqu\'à break, et peut renvoyer une valeur avec break valeur;.',
            'while répète tant qu\'une condition reste vraie, revérifiée à chaque tour.',
            'for itère sur une collection ou un range ; 0..5 exclut 5, 0..=5 l\'inclut.',
            'Une étiquette de boucle (\'label: loop) permet de cibler un break ou continue précis dans des boucles imbriquées.',
          ],
          warnings: const [
            'while true { } compile mais loop { } est préféré : le compilateur sait que loop ne se termine que par break, ce qui aide certaines analyses statiques.',
          ],
          commonMistakes: const [
            'Confondre 0..5 (exclut 5) et 0..=5 (inclut 5), ce qui décale les résultats d\'une itération.',
            'Écrire une boucle while dont la condition ne devient jamais fausse (oubli de '
                'décrémenter n par exemple), créant une boucle infinie involontaire.',
          ],
          devTip:
              'Préférez toujours for avec un range ou un itérateur à une boucle while manuelle avec '
              'un compteur : c\'est plus court, plus sûr (pas de risque d\'oublier d\'incrémenter) '
              'et plus idiomatique en Rust.',
          exerciseId: 'ex-l-3-1-2',
          correction:
              'La boucle while ici ne modifie jamais n : il manque n -= 1; dans le corps de la '
              'boucle, ce qui provoque une boucle infinie puisque n > 0 reste vrai indéfiniment.',
          summary:
              'loop, while et for couvrent des besoins différents : répétition indéfinie contrôlée, '
              'répétition conditionnelle, ou itération sur une séquence — for avec un range étant '
              'le choix le plus idiomatique en Rust.',
        ),
      ],
    ),
    Chapter(
      id: 'n3-c2',
      levelId: 'niveau-3',
      title: 'Le pattern matching avec match',
      description: 'match, if let et let else pour comparer une valeur à des motifs de façon sûre et exhaustive.',
      lessons: [
        Lesson(
          id: 'l-3-2-1',
          chapterId: 'n3-c2',
          title: 'match et l\'exhaustivité',
          objective: 'Utiliser match pour brancher sur toutes les valeurs possibles d\'une expression, en garantissant l\'exhaustivité vérifiée par le compilateur.',
          estimatedMinutes: 8,
          introduction:
              'match compare une valeur à une série de motifs (patterns) et exécute la branche '
              'correspondante ; le compilateur exige que tous les cas possibles soient couverts.',
          explanation: const [
            'La syntaxe est match valeur { motif1 => resultat1, motif2 => resultat2, _ => '
                'resultat_par_defaut, }. Chaque branche est appelée un « bras » (arm). Le symbole _ '
                '(underscore) capture tout le reste, un peu comme un default dans un switch d\'autres '
                'langages, mais son absence est une erreur si tous les cas ne sont pas déjà couverts.',
            'L\'exhaustivité est vérifiée à la compilation : si vous oubliez un cas possible (par '
                'exemple une valeur d\'énumération non traitée), le code ne compile pas, avec un '
                'message d\'erreur clair listant les motifs manquants. C\'est une garantie forte que '
                'while/if ne peuvent pas offrir.',
            'match peut aussi être utilisé comme expression, exactement comme if : let message = '
                'match note { 0..=9 => "insuffisant", 10..=13 => "passable", _ => "bien", };. On '
                'peut regrouper plusieurs valeurs dans un même bras avec | (OR), comme 1 | 2 | 3 => '
                '"petit",.',
            'Contrairement à un switch en C ou Java, il n\'y a pas de « fall-through » implicite : '
                'chaque bras est indépendant, aucun risque d\'oublier un break qui ferait exécuter '
                'le bras suivant par erreur.',
          ],
          analogy:
              'match est comme un tri postal exhaustif : chaque lettre doit obligatoirement '
              'correspondre à un casier prévu (ou au casier générique « autres »), sinon le système '
              'de tri refuse de fonctionner. Rien ne peut se perdre entre les mailles.',
          codeExample: const CodeExample(
            caption: 'match exhaustif avec plage de valeurs',
            code: '''fn main() {
    let note = 14;

    let mention = match note {
        0..=9 => "insuffisant",
        10..=13 => "passable",
        14..=15 => "assez bien",
        16..=17 => "bien",
        18..=20 => "tres bien",
        _ => "note invalide",
    };

    println!("Mention : {}", mention);
}''',
            lineNotes: [
              LineNote(line: 4, explanation: 'match note { ... } est ici une expression assignée à mention.'),
              LineNote(line: 5, explanation: '0..=9 est un motif de plage inclusive : couvre 0 à 9.'),
              LineNote(line: 10, explanation: '_ capture toute valeur non couverte par les plages précédentes (ex. négative ou > 20).'),
            ],
          ),
          keyPoints: const [
            'match doit couvrir tous les cas possibles ; le compilateur refuse de compiler un match non exhaustif.',
            '_ capture toutes les valeurs restantes, comme un cas par défaut.',
            'match peut être utilisé comme expression et peut regrouper plusieurs valeurs avec |.',
            'Aucun fall-through implicite : chaque bras est indépendant.',
          ],
          warnings: const [
            'Oublier le bras _ alors que tous les cas concrets ne sont pas listés (par exemple pour '
                'un i32, lister seulement 0 à 20 sans couvrir le reste) empêche la compilation.',
          ],
          commonMistakes: const [
            'Utiliser des virgules à la place de => entre le motif et le résultat d\'un bras.',
            'Croire qu\'un match sur un type comme bool nécessite forcément un bras _ : match sur '
                'true et false suffit déjà à être exhaustif, _ devient alors superflu (le '
                'compilateur avertit).',
          ],
          devTip:
              'Laissez le compilateur vous guider : si vous ajoutez une nouvelle variante à une '
              'énumération plus tard, tout match non exhaustif sur cette énumération deviendra une '
              'erreur de compilation, ce qui vous évite d\'oublier de le mettre à jour.',
          exerciseId: 'ex-l-3-2-1',
          correction:
              'L\'ordre correct place d\'abord la déclaration de note, puis le match avec ses bras '
              'du plus petit intervalle au plus grand, terminé par le bras _ qui capture le reste, '
              'puis l\'affichage du résultat.',
          summary:
              'match compare une valeur à des motifs exhaustifs vérifiés par le compilateur, avec un '
              'bras _ pour capturer le reste, et peut être utilisé comme expression.',
        ),
        Lesson(
          id: 'l-3-2-2',
          chapterId: 'n3-c2',
          title: 'if let et let else',
          objective: 'Simplifier un match à deux branches dont une seule vous intéresse grâce à if let, et gérer le cas d\'échec avec let else.',
          estimatedMinutes: 7,
          introduction:
              'if let et let else permettent d\'extraire une valeur d\'un motif sans écrire un match '
              'complet, quand un seul cas vous intéresse vraiment.',
          explanation: const [
            'if let motif = valeur { ... } exécute le bloc uniquement si valeur correspond au '
                'motif, sans avoir besoin d\'un bras _ pour tous les autres cas. C\'est un raccourci '
                'pour un match où une seule branche a un code intéressant : if let Some(x) = '
                'peut_etre_un_nombre { println!("{}", x); } remplace un match Option avec un bras '
                'Some et un bras None vide.',
            'On peut ajouter un else à if let pour gérer le cas où le motif ne correspond pas : if '
                'let Some(x) = valeur { ... } else { ... }. C\'est utile quand on veut réagir aux '
                'deux cas mais que le cas positif porte l\'essentiel de la logique.',
            'let else (stabilisé plus récemment) inverse la logique : let motif = valeur else { '
                '... }; extrait la valeur dans la portée courante si le motif correspond, et '
                'exécute le bloc else (qui doit obligatoirement quitter la fonction, via return, '
                'break, ou panic!) si ce n\'est pas le cas. Cela évite d\'imbriquer tout le reste du '
                'code dans un bloc if let.',
            'Le choix entre match, if let et let else dépend du nombre de cas à traiter : match '
                'pour plusieurs branches significatives, if let pour un seul cas positif (avec ou '
                'sans else), let else pour extraire une valeur tôt et continuer le code normalement '
                'au même niveau d\'indentation en cas de succès.',
          ],
          analogy:
              'match est un contrôle douanier qui traite chaque type de déclaration. if let est un '
              'agent qui ne s\'intéresse qu\'aux passagers ayant un passeport valide et ignore les '
              'autres. let else est ce même agent qui laisse passer directement les voyageurs '
              'valides, mais refoule immédiatement (et sans détour) ceux qui ne le sont pas, sans '
              'bloquer la file.',
          codeExample: const CodeExample(
            caption: 'if let et let else',
            code: '''fn main() {
    let peut_etre_un_nombre: Option<i32> = Some(7);

    if let Some(valeur) = peut_etre_un_nombre {
        println!("Trouvé : {}", valeur);
    } else {
        println!("Rien trouvé");
    }

    let Some(valeur) = peut_etre_un_nombre else {
        println!("Rien à traiter, on arrête");
        return;
    };

    println!("Valeur extraite avec let else : {}", valeur);
}''',
            lineNotes: [
              LineNote(line: 4, explanation: 'if let extrait valeur seulement si peut_etre_un_nombre est Some(...).'),
              LineNote(line: 10, explanation: 'let else extrait valeur dans la portée normale si le motif correspond.'),
              LineNote(line: 12, explanation: 'Le bloc else doit obligatoirement interrompre le flux (ici return).'),
              LineNote(line: 15, explanation: 'valeur reste utilisable après le let else, sans indentation supplémentaire.'),
            ],
          ),
          keyPoints: const [
            'if let exécute un bloc seulement si un motif correspond, sans nécessiter d\'exhaustivité comme match.',
            'if let peut avoir un else pour gérer le cas où le motif ne correspond pas.',
            'let else extrait une valeur au même niveau d\'indentation, et son bloc else doit quitter la fonction (return, break, panic!...).',
          ],
          warnings: const [
            'Le bloc else d\'un let else doit obligatoirement interrompre le flux normal (return, '
                'break, continue, panic!) : on ne peut pas simplement y afficher un message et '
                'continuer, sinon valeur ne serait jamais définie plus loin.',
          ],
          commonMistakes: const [
            'Utiliser if let là où un match serait plus clair, quand en réalité plusieurs cas ont un '
                'traitement significatif à faire (préférer match dès que 2 branches ou plus '
                'contiennent une vraie logique).',
            'Oublier que if let sans else ignore silencieusement le cas où le motif ne correspond '
                'pas : utile si voulu, mais source de bug si on pensait couvrir tous les cas.',
          ],
          devTip:
              'Utilisez let else pour les vérifications amont d\'une fonction (« sortir tôt » si une '
              'condition n\'est pas remplie) : le code utile reste ensuite au niveau d\'indentation '
              'principal, ce qui le rend beaucoup plus lisible qu\'une pyramide de if imbriqués.',
          exerciseId: 'ex-l-3-2-2',
          correction:
              'L\'erreur E0308 indique que le bloc else d\'un let else doit forcer une sortie de la '
              'fonction (return, break, continue ou panic!) : ici, il se contente d\'un println! et '
              'continue, ce qui laisserait valeur non définie si le motif ne correspondait pas — le '
              'compilateur refuse ce risque.',
          summary:
              'if let simplifie un match à une seule branche intéressante, éventuellement avec else ; '
              'let else extrait une valeur au niveau normal du code et force une sortie explicite en '
              'cas d\'échec du motif.',
        ),
      ],
    ),
    Chapter(
      id: 'n3-c3',
      levelId: 'niveau-3',
      title: 'Maîtriser break et continue',
      description: 'Contrôler précisément l\'arrêt et la poursuite des boucles, y compris imbriquées, avec break, continue et les étiquettes.',
      lessons: [
        Lesson(
          id: 'l-3-3-1',
          chapterId: 'n3-c3',
          title: 'break, continue et étiquettes de boucle',
          objective: 'Utiliser break et continue pour contrôler précisément l\'exécution d\'une boucle, y compris dans des boucles imbriquées grâce aux étiquettes.',
          estimatedMinutes: 7,
          introduction:
              'break et continue permettent d\'interrompre ou de sauter une itération, et les '
              'étiquettes de boucle permettent de cibler précisément quelle boucle contrôler quand '
              'plusieurs sont imbriquées.',
          explanation: const [
            'break interrompt immédiatement la boucle englobante la plus proche (loop, while ou '
                'for) et passe à l\'instruction suivant la boucle. continue interrompt uniquement '
                'l\'itération courante et fait directement repartir la boucle pour le tour suivant, '
                'en revérifiant sa condition (pour while) ou en passant à l\'élément suivant (pour for).',
            'Dans une boucle loop, break peut transporter une valeur (break valeur;), qui devient '
                'la valeur de l\'expression loop tout entière. Ce n\'est possible qu\'avec loop, '
                'pas avec while ni for, car ces deux dernières n\'ont pas vocation à produire une '
                'valeur unique en sortie.',
            'Quand des boucles sont imbriquées, break et continue ciblent par défaut la boucle la '
                'plus proche (la plus interne). Pour cibler une boucle englobante, on lui donne une '
                'étiquette avec \'nom: avant sa déclaration (\'exterieur: for ... { ... }), puis on '
                'écrit break \'exterieur; ou continue \'exterieur; depuis la boucle interne.',
            'Ces étiquettes évitent d\'introduire des variables booléennes artificielles (comme '
                'trouve = true; puis un test après la boucle) juste pour simuler une sortie '
                'anticipée d\'une boucle externe : le code reste direct et lisible, sans état '
                'intermédiaire à gérer.',
          ],
          analogy:
              'continue, c\'est sauter directement à la case suivante d\'un jeu de l\'oie sans '
              'jouer le tour en cours. break, c\'est quitter la partie. Une étiquette de boucle, '
              'c\'est écrire le nom de la table de jeu sur laquelle on veut agir quand plusieurs '
              'parties se déroulent en même temps dans la même salle.',
          codeExample: const CodeExample(
            caption: 'break avec valeur et étiquettes de boucles imbriquées',
            code: '''fn main() {
    let mut n = 0;
    let premier_multiple_de_7 = loop {
        n += 1;
        if n % 7 == 0 {
            break n;
        }
    };
    println!("premier multiple de 7 : {}", premier_multiple_de_7);

    'lignes: for i in 0..5 {
        for j in 0..5 {
            if i == j {
                continue 'lignes;
            }
            if i + j == 4 {
                break 'lignes;
            }
            println!("i={}, j={}", i, j);
        }
    }
}''',
            lineNotes: [
              LineNote(line: 6, explanation: 'break n; arrête la boucle loop et lui fait renvoyer n comme valeur.'),
              LineNote(line: 11, explanation: '\'lignes: étiquette la boucle for externe.'),
              LineNote(line: 14, explanation: 'continue \'lignes; passe directement au tour suivant de la boucle externe, en ignorant le reste de la boucle interne.'),
              LineNote(line: 17, explanation: 'break \'lignes; arrête directement la boucle externe, pas seulement la boucle interne.'),
            ],
          ),
          keyPoints: const [
            'break arrête complètement la boucle la plus proche ; continue passe seulement à l\'itération suivante.',
            'break valeur; n\'est possible qu\'avec loop, et devient la valeur de l\'expression loop.',
            'Une étiquette (\'nom: avant une boucle) permet à break \'nom; ou continue \'nom; de cibler une boucle englobante précise.',
          ],
          warnings: const [
            'Sans étiquette, break et continue ciblent toujours la boucle la plus interne : '
                'oublier ce détail dans des boucles imbriquées est une source fréquente de bugs '
                'logiques silencieux (le programme continue de boucler alors qu\'on voulait tout arrêter).',
          ],
          commonMistakes: const [
            'Utiliser une variable booléenne artificielle pour simuler la sortie d\'une boucle '
                'externe, alors qu\'une étiquette rend le code plus direct et moins sujet à erreur.',
            'Oublier l\'apostrophe devant le nom de l\'étiquette (\'lignes et non lignes), qui est '
                'obligatoire en Rust pour la distinguer d\'un identifiant normal.',
          ],
          devTip:
              'N\'utilisez des étiquettes de boucle que lorsque c\'est vraiment nécessaire (boucles '
              'imbriquées avec sortie croisée) : pour une boucle simple, break et continue sans '
              'étiquette restent les plus lisibles.',
          exerciseId: 'ex-l-3-3-1',
          correction:
              'continue \'lignes; saute directement au i suivant dès que i == j (aux tours i=0, '
              'i=1 et i=2) ; dès que i=3 et j=1, la condition i + j == 4 déclenche break \'lignes;, '
              'qui arrête immédiatement les deux boucles avant même d\'atteindre i=4.',
          summary:
              'break interrompt une boucle, continue saute à l\'itération suivante, et une '
              'étiquette (\'nom:) permet de cibler précisément une boucle englobante en cas d\'imbrication.',
        ),
      ],
    ),
    chapterN3C4,
  ],
);
