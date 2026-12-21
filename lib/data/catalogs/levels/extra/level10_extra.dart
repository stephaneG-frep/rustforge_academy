import '../../../../domain/models/lesson.dart';

/// Niveau 10 — chapitre complémentaire : les lifetimes en pratique.
final chapterN10C3 = Chapter(
  id: 'n10-c3',
  levelId: 'niveau-10',
  title: 'Les lifetimes en pratique',
  description: "Écrire des méthodes sur une struct qui emprunte, avec impl<'a> et la lifetime anonyme '_, puis rendre une valeur tantôt empruntée, tantôt possédée avec Cow.",
  lessons: [
    Lesson(
      id: 'l-10-3-1',
      chapterId: 'n10-c3',
      title: "Les lifetimes dans les blocs impl : impl<'a> et '_",
      objective: "Écrire les méthodes d'une struct qui contient une référence, et choisir à quelle lifetime rattacher les références renvoyées.",
      estimatedMinutes: 9,
      introduction:
          "Une struct qui emprunte des données porte une lifetime, et ses méthodes aussi. Le choix de la lifetime renvoyée décide de ce que l'appelant pourra faire ensuite.",
      explanation: const [
        "Pour une struct Lecteur<'a>, le bloc d'implémentation déclare la lifetime puis l'utilise : impl<'a> Lecteur<'a> { … }. Comme pour un type générique, le premier <'a> déclare le paramètre, le second l'applique au type.",
        "Dans les méthodes, les règles d'élision s'appliquent : quand une méthode prend &self ou &mut self, une référence renvoyée sans annotation est rattachée à self. fn mot_suivant(&mut self) -> Option<&str> veut donc dire : le mot reste valide tant que l'emprunt mutable de self dure.",
        "C'est souvent trop restrictif. Le mot est une tranche du texte d'origine, qui vit 'a, pas une partie de l'emprunt de self. En écrivant -> Option<&'a str>, on le dit au compilateur : l'appelant peut alors garder plusieurs mots en même temps tout en continuant à appeler mot_suivant.",
        "Quand une fonction reçoit une struct à lifetime sans avoir besoin de nommer celle-ci, on écrit '_, la lifetime anonyme : fn afficher(l: &Lecteur<'_>). Elle signale au lecteur que la struct emprunte quelque chose, sans ajouter de paramètre <'a> inutile. On la voit aussi dans impl fmt::Display for Lecteur<'_>.",
      ],
      analogy:
          "Un lecteur de bibliothèque qui recopie des citations d'un livre : les citations dépendent du livre ('a), pas de la séance de lecture (&mut self). Les rattacher à la séance reviendrait à jeter ses notes chaque fois qu'on tourne une page.",
      codeExample: const CodeExample(
        caption: 'Des mots qui vivent aussi longtemps que le texte',
        code: r'''struct Lecteur<'a> {
    texte: &'a str,
    position: usize,
}

impl<'a> Lecteur<'a> {
    fn new(texte: &'a str) -> Self {
        Lecteur { texte, position: 0 }
    }

    fn mot_suivant(&mut self) -> Option<&'a str> {
        let reste = self.texte[self.position..].trim_start();
        if reste.is_empty() {
            return None;
        }
        let debut = self.texte.len() - reste.len();
        let fin = reste.find(' ').map_or(self.texte.len(), |i| debut + i);
        self.position = fin;
        Some(&self.texte[debut..fin])
    }
}

fn mot_en_majuscules(lecteur: &mut Lecteur<'_>) -> Option<String> {
    lecteur.mot_suivant().map(|m| m.to_uppercase())
}

fn main() {
    let phrase = String::from("les lifetimes protègent");
    let mut lecteur = Lecteur::new(&phrase);
    let premier = lecteur.mot_suivant();
    let second = lecteur.mot_suivant();
    println!("{premier:?} {second:?}");
    println!("{:?}", mot_en_majuscules(&mut lecteur));
    println!("{:?}", lecteur.mot_suivant());
}''',
        lineNotes: [
          LineNote(line: 6, explanation: 'On déclare \'a, puis on l\'applique au type.'),
          LineNote(line: 11, explanation: 'Le mot renvoyé vit \'a, comme le texte, et non le temps de l\'emprunt de self.'),
          LineNote(line: 23, explanation: '\'_ : la struct emprunte quelque chose, inutile de nommer la lifetime.'),
          LineNote(line: 30, explanation: 'premier est encore utilisé ligne 32 : c\'est possible grâce à &\'a str.'),
          LineNote(line: 32, explanation: 'Affiche Some("les") Some("lifetimes").'),
          LineNote(line: 33, explanation: 'Affiche Some("PROTÈGENT").'),
          LineNote(line: 34, explanation: 'Le texte est épuisé : affiche None.'),
        ],
      ),
      keyPoints: const [
        "impl<'a> Lecteur<'a> déclare la lifetime puis l'applique au type.",
        "Sans annotation, une référence renvoyée par une méthode &self ou &mut self est rattachée à self.",
        "Renvoyer &'a str rattache le résultat aux données d'origine, ce qui libère l'emprunt de self.",
        "'_ est la lifetime anonyme : on l'utilise quand il est inutile de la nommer.",
      ],
      warnings: const [
        "On ne peut renvoyer &'a str que si la référence provient vraiment de self.texte. Renvoyer une référence vers une donnée créée dans la méthode, ou vers un champ possédé par self, ne compilera pas avec 'a.",
      ],
      commonMistakes: const [
        "Laisser l'élision rattacher le résultat à &mut self, puis obtenir E0499 en gardant un premier résultat pendant un second appel.",
        "Écrire impl Lecteur<'a> sans déclarer <'a> après impl : le compilateur signale « use of undeclared lifetime name ».",
        "Ajouter des lifetimes nommées partout « au cas où » : l'élision et '_ suffisent dans la plupart des signatures.",
      ],
      devTip:
          "Devant une erreur d'emprunt sur une méthode qui renvoie une référence, demandez-vous d'où vient vraiment la donnée renvoyée : de self, ou des données que self emprunte ? La réponse donne la bonne lifetime.",
      exerciseId: 'ex-l-10-3-1',
      correction:
          "Avec -> Option<&str>, l'élision rattache le mot à l'emprunt mutable de lecteur : tant que premier est utilisé, lecteur reste emprunté, et le second appel est refusé. Écrire -> Option<&'a str> rattache le mot au texte d'origine et corrige l'erreur.",
      summary:
          "Les méthodes d'une struct à lifetime s'écrivent dans impl<'a> Type<'a>. Rattacher une référence renvoyée à 'a plutôt qu'à self laisse l'appelant libre de continuer à utiliser la struct ; '_ évite de nommer une lifetime inutile.",
    ),
    Lesson(
      id: 'l-10-3-2',
      chapterId: 'n10-c3',
      title: 'Cow : emprunter quand on peut, posséder quand il faut',
      objective: "Utiliser Cow pour renvoyer une donnée empruntée quand elle n'a pas besoin de changer, et une copie modifiée seulement quand c'est nécessaire.",
      estimatedMinutes: 8,
      introduction:
          "Une fonction qui nettoie un texte n'a souvent rien à changer. Renvoyer systématiquement une nouvelle String alloue pour rien ; Cow permet de rendre le texte d'origine tel quel, et de n'allouer que lorsqu'une modification est nécessaire.",
      explanation: const [
        "Cow, pour « clone on write », est un enum de std::borrow à deux variantes : Cow::Borrowed(&'a str) contient un emprunt, Cow::Owned(String) une valeur possédée. Le type Cow<'a, str> peut donc contenir l'un ou l'autre.",
        "Une fonction qui renvoie un Cow<'_, str> renvoie Cow::Borrowed(texte) quand le texte est déjà correct, sans aucune allocation, et Cow::Owned(nouveau) seulement quand elle a dû le modifier.",
        "Pour l'appelant, la différence est presque invisible : Cow implémente Deref, on peut donc l'afficher, appeler len() ou le passer là où un &str est attendu. into_owned() le convertit en String, en clonant seulement si c'était un emprunt.",
        "to_mut() donne un accès en écriture : si le Cow contient un emprunt, il est d'abord cloné en valeur possédée, d'où le nom « clone on write » ; s'il possède déjà sa valeur, rien n'est copié. Cow fonctionne aussi avec les slices : Cow<'a, [i32]> contient un &[i32] ou un Vec<i32>.",
      ],
      analogy:
          "Un correcteur qui relit vos documents : si un document est sans faute, il vous rend l'original, sans le photocopier. S'il y a une faute, il fait une copie corrigée. Vous recevez toujours un document lisible, mais les photocopies ne sont faites que lorsqu'elles sont utiles.",
      codeExample: const CodeExample(
        caption: 'Remplacer les tabulations sans allouer pour rien',
        code: r'''use std::borrow::Cow;

fn normaliser(texte: &str) -> Cow<'_, str> {
    if texte.contains('\t') {
        Cow::Owned(texte.replace('\t', "    "))
    } else {
        Cow::Borrowed(texte)
    }
}

fn main() {
    let lignes = ["fn main() {", "\tprintln!(\"ok\");", "}"];
    for ligne in lignes {
        let propre = normaliser(ligne);
        let origine = match &propre {
            Cow::Borrowed(_) => "empruntée",
            Cow::Owned(_) => "nouvelle",
        };
        println!("{origine:>9} | {propre}");
    }

    let mut texte = normaliser("abc");
    texte.to_mut().push('!');
    println!("{texte}");
}''',
        lineNotes: [
          LineNote(line: 3, explanation: 'Le résultat peut emprunter le paramètre, d\'où la lifetime \'_.'),
          LineNote(line: 5, explanation: 'Une modification est nécessaire : on alloue une nouvelle String.'),
          LineNote(line: 7, explanation: 'Rien à changer : on rend l\'original, sans allocation.'),
          LineNote(line: 19, explanation: 'Un Cow s\'affiche comme un &str. Seule la deuxième ligne est « nouvelle ».'),
          LineNote(line: 23, explanation: 'to_mut clone l\'emprunt en String avant de le modifier.'),
          LineNote(line: 24, explanation: 'Affiche abc!.'),
        ],
      ),
      keyPoints: const [
        "Cow<'a, str> contient soit un &'a str (Borrowed), soit une String (Owned).",
        "Une fonction renvoie Borrowed quand rien ne change, et Owned seulement quand elle modifie.",
        "Un Cow s'utilise comme un &str grâce à Deref ; to_mut et into_owned ne clonent que si nécessaire.",
      ],
      warnings: const [
        "Cow complique un peu les signatures : ne l'utilisez que lorsque le cas « rien à changer » est fréquent et que les allocations comptent vraiment, par exemple dans une boucle sur de nombreuses lignes.",
      ],
      commonMistakes: const [
        "Renvoyer Cow::Owned(texte.to_string()) même quand rien n'a changé : on perd tout l'intérêt de Cow.",
        "Oublier la lifetime dans la signature : Cow<str> seul ne compile pas en retour de fonction, il faut Cow<'_, str>.",
        "Confondre Cow avec un pointeur partagé comme Rc : Cow n'est pas partagé, il évite seulement une copie.",
      ],
      devTip:
          "La bibliothèque standard renvoie déjà des Cow : String::from_utf8_lossy, par exemple, emprunte les octets s'ils sont de l'UTF-8 valide, et n'alloue que pour remplacer les octets invalides.",
      exerciseId: 'ex-l-10-3-2',
      correction:
          "Cow évite l'allocation quand le texte est déjà correct : la fonction renvoie alors un emprunt de l'original, et ne crée une String que si elle doit vraiment le modifier.",
      summary:
          "Cow renvoie un emprunt quand la donnée n'a pas à changer, et une valeur possédée seulement quand elle est modifiée. Il s'utilise comme un &str, et to_mut ne clone qu'au moment d'écrire.",
    ),
  ],
);
