import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 8 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel08Ter = <Exercise>[
  // l-8-4-1 — Transformer un Result : map, map_err et and_then
  Exercise(
    id: 'ex-l-8-4-1',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-8',
    lessonId: 'l-8-4-1',
    title: 'Le trajet des Ok et des Err',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''fn main() {
    let a: Result<i32, String> = Ok(4);
    let b: Result<i32, String> = Err(String::from("vide"));
    println!("{:?}", a.clone().map(|x| x * 3));
    println!("{:?}", b.clone().map(|x| x * 3));
    println!("{:?}", b.map_err(|e| e.len()));
    println!("{}", a.unwrap_or(0));
}''',
    correctAnswer: "Ok(12)\nErr(\"vide\")\nErr(4)\n4",
    explanation: "map ne touche qu'aux Ok, map_err qu'aux Err, et unwrap_or renvoie la valeur d'un Ok.",
    detailedCorrection:
        "a est Ok(4) : map applique x * 3 et donne Ok(12). b est une erreur : map ne fait rien et l'erreur passe telle quelle, affichée Err(\"vide\") avec les guillemets de Debug. map_err transforme l'erreur de b en sa longueur : « vide » fait 4 octets, d'où Err(4), un Result<i32, usize>. Enfin a est Ok, unwrap_or(0) renvoie donc 4 et ignore le défaut. Les clone() sont nécessaires, car map consomme le Result.",
  ),
  Exercise(
    id: 'ex-l-8-4-1-b',
    type: ExerciseType.qcm,
    levelId: 'niveau-8',
    lessonId: 'l-8-4-1',
    title: 'Enchaîner deux étapes',
    prompt: "lire(texte) renvoie un Result<u32, String>, et verifier(n: u32) renvoie aussi un Result<u32, String>. Quel combinateur permet d'écrire lire(texte).___(verifier) pour obtenir un simple Result<u32, String> ?",
    choices: const ['map', 'map_err', 'and_then', 'unwrap_or'],
    correctAnswer: 'and_then',
    explanation: "verifier renvoie elle-même un Result : and_then enchaîne sans imbriquer.",
    detailedCorrection:
        "and_then appelle verifier avec la valeur si lire a réussi, et renvoie directement son Result. Avec map, le résultat serait un Result<Result<u32, String>, String>, imbriqué. map_err ne s'occupe que de l'erreur, et unwrap_or sort du Result au lieu d'enchaîner. Si lire échoue, and_then n'appelle pas verifier et transmet l'erreur.",
  ),
  Exercise(
    id: 'ex-l-8-4-1-c',
    type: ExerciseType.completerCode,
    levelId: 'niveau-8',
    lessonId: 'l-8-4-1',
    title: 'Ajouter du contexte à une erreur',
    prompt: "La fonction doit renvoyer un Result<u16, String>, avec un message qui précise le texte fautif. Complétez le combinateur manquant.",
    codeSnippet: r'''fn lire_port(texte: &str) -> Result<u16, String> {
    texte
        .parse::<u16>()
        .___(|e| format!("port « {texte} » invalide : {e}"))
}''',
    correctAnswer: "map_err",
    explanation: "map_err transforme le ParseIntError en String, en y ajoutant le texte fautif.",
    detailedCorrection:
        "parse::<u16>() renvoie un Result<u16, ParseIntError>, alors que la fonction promet un Result<u16, String>. map_err convertit l'erreur, en laissant la valeur intacte si tout s'est bien passé. Pour « 99999 », le message serait « port « 99999 » invalide : number too large to fit in target type ».",
  ),

  // l-8-4-2 — Valider dès la construction : FromStr et TryFrom
  Exercise(
    id: 'ex-l-8-4-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-8',
    lessonId: 'l-8-4-2',
    title: 'Pourquoi implémenter FromStr ?',
    prompt: "Quel est l'avantage principal d'implémenter FromStr pour un type Pourcentage ?",
    choices: const [
      'On peut écrire "75%".parse::<Pourcentage>()',
      'Le type peut être affiché avec {}',
      'La conversion ne peut plus jamais échouer',
      'Le type devient Copy',
    ],
    correctAnswer: 'On peut écrire "75%".parse::<Pourcentage>()',
    explanation: "parse s'appuie sur FromStr : l'implémenter rend parse utilisable sur votre type.",
    detailedCorrection:
        "La méthode parse des chaînes appelle FromStr::from_str du type demandé : en implémentant ce trait, votre type se convertit depuis un texte comme un nombre, avec la même gestion d'erreur. L'affichage avec {} demande Display, un autre trait. La conversion peut toujours échouer, c'est même tout son intérêt : elle renvoie un Result. Copy n'a aucun rapport.",
  ),
  Exercise(
    id: 'ex-l-8-4-2-b',
    type: ExerciseType.trouverErreur,
    levelId: 'niveau-8',
    lessonId: 'l-8-4-2',
    title: 'Un type associé mal nommé',
    prompt: "Ce code ne compile pas. Quelle est l'erreur ?",
    codeSnippet: r'''use std::str::FromStr;

struct Couleur(u8, u8, u8);

impl FromStr for Couleur {
    type Error = String;

    fn from_str(texte: &str) -> Result<Self, Self::Error> {
        match texte {
            "rouge" => Ok(Couleur(255, 0, 0)),
            "noir" => Ok(Couleur(0, 0, 0)),
            _ => Err(format!("couleur inconnue : {texte}")),
        }
    }
}''',
    correctAnswer: "Pour FromStr, le type d'erreur s'appelle Err, pas Error : il faut écrire type Err = String; et Result<Self, Self::Err>.",
    explanation: "FromStr nomme son type d'erreur Err ; c'est TryFrom qui l'appelle Error.",
    detailedCorrection:
        "Le compilateur signale que Error n'est pas un membre du trait FromStr (E0437) et que le type associé Err manque (E0046). Cette différence de nom entre FromStr (Err) et TryFrom (Error) est historique, et piège tout le monde au moins une fois. Une fois les deux occurrences renommées, \"rouge\".parse::<Couleur>() fonctionne.",
  ),
  Exercise(
    id: 'ex-l-8-4-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-8',
    lessonId: 'l-8-4-2',
    title: 'try_from ou as ?',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''fn main() {
    let a = u8::try_from(200_i32);
    let b = u8::try_from(300_i32);
    let c = 300_i32 as u8;
    println!("{} {} {}", a.is_ok(), b.is_ok(), c);
}''',
    correctAnswer: "true false 44",
    explanation: "200 tient dans un u8, 300 non : try_from le signale, alors que as tronque silencieusement 300 en 44.",
    detailedCorrection:
        "Un u8 va de 0 à 255. u8::try_from(200) réussit, et u8::try_from(300) renvoie une erreur (TryFromIntError). La conversion as, elle, ne vérifie rien : elle garde les 8 bits de poids faible, soit 300 - 256 = 44. Un bug de ce genre peut passer inaperçu longtemps : utilisez try_from dès que la valeur peut sortir de l'intervalle du type cible.",
  ),
];
