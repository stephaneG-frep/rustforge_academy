import '../../../../domain/models/lesson.dart';

/// Niveau 8 — chapitre complémentaire : transformer et valider.
final chapterN8C4 = Chapter(
  id: 'n8-c4',
  levelId: 'niveau-8',
  title: 'Transformer et valider',
  description: "Transformer un Result sans match grâce aux combinateurs, puis valider les données dès leur construction avec FromStr et TryFrom.",
  lessons: [
    Lesson(
      id: 'l-8-4-1',
      chapterId: 'n8-c4',
      title: 'Transformer un Result : map, map_err et and_then',
      objective: "Transformer la valeur ou l'erreur d'un Result, et enchaîner des opérations qui peuvent échouer, sans écrire de match.",
      estimatedMinutes: 8,
      introduction:
          "Un match sur chaque Result alourdit vite le code. Les combinateurs sont des méthodes qui transforment un Result en un autre, en ne touchant qu'au cas qui les concerne.",
      explanation: const [
        "map(f) applique f à la valeur si le Result est Ok, et laisse une erreur intacte : Ok(4).map(|x| x * 3) donne Ok(12), Err(e).map(…) reste Err(e). La fonction f est une closure, une fonction écrite sur place avec |paramètre| corps, que vous étudierez en détail au niveau 11.",
        "map_err(f) fait l'inverse : il transforme l'erreur et laisse la valeur intacte. On s'en sert surtout pour convertir une erreur dans le type attendu par la fonction, ou pour y ajouter du contexte : .map_err(|e| format!(\"lecture de {nom} : {e}\")).",
        "and_then(f) enchaîne une opération qui peut elle-même échouer : f reçoit la valeur et renvoie un Result. Avec map, on obtiendrait un Result<Result<…>> imbriqué ; and_then l'aplatit. Si le premier Result est une erreur, f n'est même pas appelée.",
        "Pour sortir du Result, unwrap_or(defaut) donne la valeur ou un défaut, et unwrap_or_else(|e| …) calcule le défaut à partir de l'erreur. ok() convertit un Result en Option, en oubliant l'erreur. Les mêmes combinateurs (map, and_then, unwrap_or…) existent pour Option.",
        "Combinateurs et opérateur ? se complètent : ? propage l'erreur et convient dans une fonction qui renvoie un Result, les combinateurs transforment sur place. Un .map_err(…)? est d'ailleurs très courant : on convertit l'erreur, puis on la propage.",
      ],
      analogy:
          "Un Result, c'est un colis qui contient soit l'article commandé, soit un avis d'incident. map, c'est emballer l'article pour un cadeau, sans toucher à l'avis s'il y en a un. map_err, c'est traduire l'avis d'incident. and_then, c'est envoyer l'article à un second service, qui peut lui-même produire un incident.",
      codeExample: const CodeExample(
        caption: 'Transformer et enchaîner sans match',
        code: r'''use std::num::ParseIntError;

fn lire_age(texte: &str) -> Result<u32, ParseIntError> {
    texte.trim().parse::<u32>()
}

fn verifier_majeur(age: u32) -> Result<u32, String> {
    if age >= 18 { Ok(age) } else { Err(format!("{age} ans : mineur")) }
}

fn age_dans_dix_ans(texte: &str) -> Result<u32, String> {
    lire_age(texte)
        .map(|age| age + 10)
        .map_err(|e| format!("« {texte} » n'est pas un âge : {e}"))
}

fn main() {
    println!("{:?}", age_dans_dix_ans("25"));
    println!("{:?}", age_dans_dix_ans("abc"));

    let resultat = lire_age("16")
        .map_err(|e| e.to_string())
        .and_then(verifier_majeur);
    println!("{resultat:?}");

    let age = lire_age("??").unwrap_or_else(|_| 0);
    println!("{age}");
}''',
        lineNotes: [
          LineNote(line: 13, explanation: 'map transforme la valeur si tout va bien.'),
          LineNote(line: 14, explanation: 'map_err transforme l\'erreur, ici en message lisible.'),
          LineNote(line: 18, explanation: 'Affiche Ok(35).'),
          LineNote(line: 19, explanation: 'Affiche Err("« abc » n\'est pas un âge : invalid digit found in string").'),
          LineNote(line: 22, explanation: 'Les deux étapes doivent avoir le même type d\'erreur : on convertit d\'abord en String.'),
          LineNote(line: 23, explanation: 'and_then enchaîne une opération qui peut échouer : affiche Err("16 ans : mineur").'),
          LineNote(line: 26, explanation: 'Une valeur de repli calculée en cas d\'erreur : affiche 0.'),
        ],
      ),
      keyPoints: const [
        "map transforme la valeur d'un Ok, map_err transforme l'erreur d'un Err.",
        "and_then enchaîne une opération qui renvoie elle-même un Result, sans imbrication.",
        "unwrap_or et unwrap_or_else sortent du Result avec une valeur de repli.",
        "Les mêmes combinateurs existent pour Option.",
      ],
      warnings: const [
        "and_then exige que les deux étapes aient le même type d'erreur : convertissez d'abord avec map_err si nécessaire, sinon le compilateur signale « expected …, found … ».",
      ],
      commonMistakes: const [
        "Utiliser map avec une fonction qui renvoie un Result : on obtient un Result<Result<T, E>, E> difficile à manipuler. C'est and_then qu'il faut.",
        "Enchaîner tant de combinateurs que le code devient illisible : au-delà de trois ou quatre, un match ou des ? sont souvent plus clairs.",
        "Écrire unwrap_or(calcul()) avec un calcul coûteux : il est évalué même quand le Result est Ok. unwrap_or_else ne l'évalue qu'en cas d'erreur.",
      ],
      devTip:
          "Lisez une chaîne de combinateurs comme un trajet : la valeur suit le chemin des Ok, et la première erreur saute directement à la fin. Si vous avez du mal à suivre le trajet, découpez-le en variables intermédiaires nommées.",
      exerciseId: 'ex-l-8-4-1',
      correction:
          "map ne touche que les Ok : a donne Ok(12), b reste Err(\"vide\"). map_err ne touche que les erreurs : « vide » devient sa longueur, 4. Enfin, a vaut Ok(4), donc unwrap_or(0) renvoie 4.",
      summary:
          "map et map_err transforment respectivement la valeur et l'erreur d'un Result ; and_then enchaîne une opération qui peut échouer ; unwrap_or_else fournit une valeur de repli.",
    ),
    Lesson(
      id: 'l-8-4-2',
      chapterId: 'n8-c4',
      title: 'Valider dès la construction : FromStr et TryFrom',
      objective: "Implémenter FromStr et TryFrom pour qu'une valeur invalide ne puisse jamais être construite, et utiliser parse sur ses propres types.",
      estimatedMinutes: 9,
      introduction:
          "Plutôt que de vérifier une donnée à chaque utilisation, on la vérifie une seule fois, au moment de la créer. Les traits FromStr et TryFrom sont les façons standard de construire une valeur en contrôlant sa validité.",
      explanation: const [
        "TryFrom<T> décrit une conversion qui peut échouer. On définit le type d'erreur avec type Error, puis la méthode try_from(valeur: T) -> Result<Self, Self::Error>. La bibliothèque standard l'utilise déjà : u8::try_from(300) renvoie une erreur, alors que 300 as u8 donne silencieusement 44.",
        "FromStr décrit la conversion depuis un texte. On définit type Err (attention, pas Error) et from_str(texte: &str) -> Result<Self, Self::Err>. En échange, parse fonctionne sur votre type : \"75%\".parse::<Pourcentage>(), exactement comme pour un nombre.",
        "Si le champ de la struct n'est pas public, ces conversions deviennent le seul moyen de créer une valeur depuis l'extérieur du module. Une fois construit, un Pourcentage est donc forcément compris entre 0 et 100, et aucune fonction qui le reçoit n'a besoin de le revérifier.",
        "Implémenter TryFrom fournit gratuitement TryInto dans l'autre sens : let p: Result<Pourcentage, _> = 42.try_into();. C'est le même mécanisme que From et Into, vu au niveau 9, mais pour les conversions qui peuvent échouer.",
      ],
      analogy:
          "Le contrôle des bagages à l'aéroport a lieu une seule fois, à l'entrée de la zone d'embarquement. Ensuite, personne ne refouille votre valise à chaque porte : tout ce qui est dans la zone a déjà été vérifié. TryFrom et FromStr sont ce contrôle à l'entrée.",
      codeExample: const CodeExample(
        caption: 'Un pourcentage forcément valide',
        code: r'''use std::str::FromStr;

#[derive(Debug)]
struct Pourcentage(u8);

impl TryFrom<i32> for Pourcentage {
    type Error = String;

    fn try_from(valeur: i32) -> Result<Self, Self::Error> {
        if (0..=100).contains(&valeur) {
            Ok(Pourcentage(valeur as u8))
        } else {
            Err(format!("{valeur} n'est pas entre 0 et 100"))
        }
    }
}

impl FromStr for Pourcentage {
    type Err = String;

    fn from_str(texte: &str) -> Result<Self, Self::Err> {
        let nombre: i32 = texte
            .trim_end_matches('%')
            .parse()
            .map_err(|_| format!("« {texte} » n'est pas un nombre"))?;
        Pourcentage::try_from(nombre)
    }
}

fn main() {
    println!("{:?}", Pourcentage::try_from(42));
    println!("{:?}", Pourcentage::try_from(150));
    let p: Result<Pourcentage, _> = "75%".parse();
    println!("{p:?}");
    println!("{:?}", "abc".parse::<Pourcentage>());
}''',
        lineNotes: [
          LineNote(line: 7, explanation: 'Pour TryFrom, le type d\'erreur s\'appelle Error.'),
          LineNote(line: 11, explanation: 'La conversion as est sûre ici : la valeur a été vérifiée juste avant.'),
          LineNote(line: 19, explanation: 'Pour FromStr, il s\'appelle Err.'),
          LineNote(line: 25, explanation: 'L\'erreur de parse est convertie en String, puis propagée avec ?.'),
          LineNote(line: 26, explanation: 'On réutilise la validation de TryFrom au lieu de la réécrire.'),
          LineNote(line: 31, explanation: 'Affiche Ok(Pourcentage(42)).'),
          LineNote(line: 32, explanation: 'Affiche Err("150 n\'est pas entre 0 et 100").'),
          LineNote(line: 33, explanation: 'Grâce à FromStr, parse fonctionne sur notre type : Ok(Pourcentage(75)).'),
        ],
      ),
      keyPoints: const [
        "TryFrom<T> : conversion qui peut échouer, avec type Error et try_from.",
        "FromStr : conversion depuis un texte, avec type Err et from_str ; elle rend parse utilisable.",
        "Valider à la construction garantit que toute valeur existante est valide.",
        "TryFrom fournit automatiquement try_into dans l'autre sens.",
      ],
      warnings: const [
        "La conversion as ne vérifie rien : 300 as u8 donne 44 et -1 as u8 donne 255, sans erreur. Pour une conversion entre entiers qui peut déborder, utilisez try_from.",
      ],
      commonMistakes: const [
        "Écrire type Error dans un impl FromStr : ce trait attend type Err, et le compilateur signale que Error n'en fait pas partie.",
        "Rendre le champ public (pub u8) : n'importe qui peut alors écrire Pourcentage(200) et contourner la validation.",
        "Dupliquer la validation dans from_str au lieu de réutiliser try_from.",
      ],
      devTip:
          "Ce motif porte un nom : « parse, don't validate ». Convertissez les données brutes (textes, nombres reçus) en types qui garantissent leur validité, le plus tôt possible. Le reste du programme ne manipule plus que des valeurs sûres.",
      exerciseId: 'ex-l-8-4-2',
      correction:
          "Implémenter FromStr permet d'utiliser parse sur son propre type, exactement comme sur un nombre : \"75%\".parse::<Pourcentage>(). La validation est écrite une seule fois, dans from_str.",
      summary:
          "TryFrom et FromStr construisent une valeur en vérifiant sa validité, et renvoient une erreur sinon. Avec un champ privé, toute valeur du type est garantie valide, et parse fonctionne sur vos propres types.",
    ),
  ],
);
