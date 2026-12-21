import '../../../../domain/models/lesson.dart';

/// Niveau 9 — chapitre complémentaire : comparer, ordonner, composer les traits.
final chapterN9C4 = Chapter(
  id: 'n9-c4',
  levelId: 'niveau-9',
  title: 'Traits de comparaison et composition',
  description: "Rendre ses types comparables et triables, puis composer les traits avec les supertraits et les implémentations génériques.",
  lessons: [
    Lesson(
      id: 'l-9-4-1',
      chapterId: 'n9-c4',
      title: 'Comparer et trier ses types : PartialEq, Eq, PartialOrd, Ord',
      objective: "Dériver ou implémenter les traits de comparaison pour pouvoir comparer et trier ses propres types, et comprendre pourquoi f64 ne se trie pas avec sort.",
      estimatedMinutes: 9,
      introduction:
          "== et < ne fonctionnent sur vos types que s'ils implémentent les traits de comparaison. On peut les dériver en une ligne, ou les écrire soi-même pour choisir l'ordre.",
      explanation: const [
        "PartialEq fournit == et !=. Eq ajoute une promesse : toute valeur est égale à elle-même. C'est vrai pour les entiers et les chaînes, mais pas pour f64, car NaN != NaN : f64 n'implémente donc que PartialEq. Eq est exigé par HashMap, avec Hash.",
        "PartialOrd fournit <, >, <= et >=, via partial_cmp, qui renvoie un Option<Ordering> : None quand deux valeurs ne sont pas comparables, comme NaN et 1.0. Ord fournit cmp, qui renvoie toujours un Ordering (Less, Equal ou Greater) : c'est l'ordre total qu'exigent sort, max, BTreeMap…",
        "#[derive(PartialEq, Eq, PartialOrd, Ord)] génère un ordre lexicographique : les champs sont comparés dans l'ordre de leur déclaration, le deuxième ne servant qu'en cas d'égalité sur le premier. Pour un enum, les variantes sont ordonnées selon leur ordre dans le code.",
        "Pour un autre ordre, on implémente Ord à la main : fn cmp(&self, autre: &Self) -> Ordering. Ordering::then_with permet de départager à égalité, et inverser self et autre inverse l'ordre. On implémente alors PartialOrd en renvoyant simplement Some(self.cmp(autre)), pour que les deux soient cohérents.",
        "Pour trier des f64, sort ne compile pas, faute de Ord. On écrit v.sort_by(|a, b| a.total_cmp(b)) : total_cmp définit un ordre total sur les flottants, NaN compris.",
      ],
      analogy:
          "L'ordre dérivé, c'est l'ordre du dictionnaire : on compare la première lettre, et on ne regarde la deuxième qu'en cas d'égalité. Implémenter Ord soi-même, c'est imposer un autre classement, comme ranger des dossiers par urgence avant de les ranger par nom.",
      codeExample: const CodeExample(
        caption: 'Un enum ordonné et un ordre personnalisé',
        code: r'''use std::cmp::Ordering;

#[derive(Debug, PartialEq, Eq, PartialOrd, Ord)]
enum Priorite {
    Basse,
    Normale,
    Haute,
}

#[derive(Debug, PartialEq, Eq)]
struct Tache {
    titre: String,
    priorite: Priorite,
}

impl Ord for Tache {
    fn cmp(&self, autre: &Self) -> Ordering {
        autre
            .priorite
            .cmp(&self.priorite)
            .then_with(|| self.titre.cmp(&autre.titre))
    }
}

impl PartialOrd for Tache {
    fn partial_cmp(&self, autre: &Self) -> Option<Ordering> {
        Some(self.cmp(autre))
    }
}

fn main() {
    println!("{}", Priorite::Haute > Priorite::Basse);
    let mut taches = vec![
        Tache { titre: "Lire".into(), priorite: Priorite::Basse },
        Tache { titre: "Coder".into(), priorite: Priorite::Haute },
        Tache { titre: "Ranger".into(), priorite: Priorite::Normale },
        Tache { titre: "Appeler".into(), priorite: Priorite::Haute },
    ];
    taches.sort();
    for t in &taches {
        println!("{:?} {}", t.priorite, t.titre);
    }
}''',
        lineNotes: [
          LineNote(line: 3, explanation: 'Ordre dérivé : Basse < Normale < Haute, selon l\'ordre de déclaration.'),
          LineNote(line: 18, explanation: 'autre avant self : l\'ordre des priorités est inversé, la plus haute d\'abord.'),
          LineNote(line: 21, explanation: 'À priorité égale, on départage par titre, dans l\'ordre alphabétique.'),
          LineNote(line: 27, explanation: 'PartialOrd réutilise Ord : les deux restent cohérents.'),
          LineNote(line: 32, explanation: 'Affiche true.'),
          LineNote(line: 39, explanation: 'sort utilise notre cmp : Haute Appeler, Haute Coder, Normale Ranger, Basse Lire.'),
        ],
      ),
      keyPoints: const [
        "PartialEq donne ==, PartialOrd donne < et >, Ord donne l'ordre total qu'exigent sort et BTreeMap.",
        "L'ordre dérivé compare les champs dans l'ordre de déclaration, et les variantes d'un enum selon leur position.",
        "Un Ord manuel s'écrit avec cmp et then_with ; PartialOrd renvoie alors Some(self.cmp(autre)).",
        "f64 n'est pas Ord à cause de NaN : triez avec sort_by(|a, b| a.total_cmp(b)).",
      ],
      warnings: const [
        "PartialEq, PartialOrd et Ord doivent rester cohérents : si cmp dit Equal, == doit dire true. Une incohérence ne provoque pas d'erreur de compilation, mais des tris et des BTreeMap au comportement étrange.",
      ],
      commonMistakes: const [
        "Dériver PartialOrd sur une struct sans réfléchir à l'ordre des champs : réordonner les champs change silencieusement le tri.",
        "Écrire partial_cmp et cmp séparément, avec deux logiques différentes.",
        "Appeler sort() sur un Vec<f64> et ne pas comprendre l'erreur « the trait bound f64: Ord is not satisfied ».",
      ],
      devTip:
          "Pour un tri ponctuel, inutile d'implémenter Ord : sort_by_key(|t| t.titre.clone()) ou sort_by(|a, b| b.score.cmp(&a.score)) suffisent. Réservez Ord à l'ordre « naturel » du type, celui qu'on attend partout.",
      exerciseId: 'ex-l-9-4-1',
      correction:
          "L'ordre dérivé compare d'abord majeure, puis mineure : 1.9 < 2.0, d'où true. Le tri donne 1.9, 1.10, puis 2.0 ; on affiche les mineures : [9, 10, 0].",
      summary:
          "Les traits de comparaison se dérivent (ordre des champs, puis des variantes) ou s'implémentent avec cmp. Ord, l'ordre total, est exigé par sort ; les flottants se trient avec total_cmp.",
    ),
    Lesson(
      id: 'l-9-4-2',
      chapterId: 'n9-c4',
      title: 'Supertraits et implémentations génériques',
      objective: "Exiger un trait comme prérequis d'un autre (supertrait), et implémenter un trait pour tous les types qui en vérifient un autre (blanket impl).",
      estimatedMinutes: 8,
      introduction:
          "Les traits se composent. Un trait peut en exiger un autre, et un trait peut être implémenté d'un coup pour tous les types qui remplissent une condition.",
      explanation: const [
        "trait Decrire: Display signifie : pour implémenter Decrire, un type doit d'abord implémenter Display. Display est un supertrait de Decrire. En échange, les méthodes de Decrire peuvent utiliser tout ce qu'offre Display, par exemple afficher self avec {}.",
        "Combiné avec une méthode par défaut, c'est très puissant : si Decrire a une méthode decrire déjà écrite à partir de Display, un type n'a plus qu'à écrire impl Decrire for Produit {}, avec un bloc vide.",
        "impl<T: Display> Crier for T s'appelle une implémentation générique, ou blanket impl : Crier est implémenté pour tous les types qui implémentent Display, y compris ceux de la bibliothèque standard et ceux qui n'existent pas encore. 42.crier() fonctionne, alors que personne n'a écrit impl Crier for i32.",
        "La bibliothèque standard utilise ce mécanisme partout. to_string() vient de impl<T: Display> ToString for T : c'est pourquoi tout type qui implémente Display a gratuitement to_string(). De même, implémenter From fournit Into par une blanket impl.",
        "Une règle limite ces implémentations : on ne peut implémenter un trait pour un type que si l'un des deux est défini dans votre crate (règle de cohérence, ou orphan rule). Vous ne pouvez pas implémenter Display pour Vec<i32>, car aucun des deux ne vous appartient.",
      ],
      analogy:
          "Un supertrait, c'est un prérequis de formation : pour suivre le cours de plongée avancée, il faut avoir le niveau 1. Une blanket impl, c'est une règle générale : tout titulaire du permis B peut conduire une voiturette, sans avoir besoin d'une autorisation individuelle.",
      codeExample: const CodeExample(
        caption: 'Un supertrait et une implémentation générique',
        code: r'''use std::fmt::{self, Display};

trait Decrire: Display {
    fn decrire(&self) -> String {
        format!("<< {} >>", self)
    }
}

struct Produit {
    nom: String,
    prix: u32,
}

impl Display for Produit {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{} à {} €", self.nom, self.prix)
    }
}

impl Decrire for Produit {}

trait Crier {
    fn crier(&self) -> String;
}

impl<T: Display> Crier for T {
    fn crier(&self) -> String {
        self.to_string().to_uppercase()
    }
}

fn main() {
    let p = Produit { nom: "Clavier".into(), prix: 49 };
    println!("{}", p.decrire());
    println!("{}", p.crier());
    println!("{}", 42.crier());
    println!("{}", "bonjour".crier());
}''',
        lineNotes: [
          LineNote(line: 3, explanation: 'Display est un supertrait : il faut l\'implémenter pour implémenter Decrire.'),
          LineNote(line: 5, explanation: 'La méthode par défaut peut afficher self, puisque Display est garanti.'),
          LineNote(line: 20, explanation: 'Un bloc vide suffit : tout vient de la méthode par défaut.'),
          LineNote(line: 26, explanation: 'Crier est implémenté pour tous les types qui implémentent Display.'),
          LineNote(line: 34, explanation: 'Affiche « << Clavier à 49 € >> ».'),
          LineNote(line: 35, explanation: 'Affiche « CLAVIER À 49 € ».'),
          LineNote(line: 36, explanation: 'i32 implémente Display, donc Crier : affiche 42.'),
          LineNote(line: 37, explanation: 'Affiche BONJOUR.'),
        ],
      ),
      keyPoints: const [
        "trait A: B exige que tout type qui implémente A implémente aussi B, dont A peut utiliser les méthodes.",
        "impl<T: B> A for T implémente A pour tous les types qui implémentent B.",
        "to_string() existe pour tout type Display grâce à une blanket impl de la bibliothèque standard.",
        "On ne peut implémenter un trait pour un type que si l'un des deux vient de sa propre crate.",
      ],
      warnings: const [
        "Une blanket impl empêche ensuite toute implémentation spécifique qui la chevaucherait : avec impl<T: Display> Crier for T, écrire aussi impl Crier for i32 provoque l'erreur E0119, « conflicting implementations ».",
      ],
      commonMistakes: const [
        "Implémenter Decrire pour un type sans Display : le compilateur signale E0277, « doesn't implement std::fmt::Display ».",
        "Confondre supertrait et héritage : Decrire ne « contient » pas Display, il exige seulement que le type l'implémente aussi.",
        "Implémenter ToString à la main au lieu de Display, et perdre l'affichage avec {}.",
      ],
      devTip:
          "Implémentez toujours Display plutôt que ToString : grâce à la blanket impl, vous obtenez to_string() en prime, ainsi que l'affichage avec println! et format!.",
      exerciseId: 'ex-l-9-4-2',
      correction:
          "Decrire a pour supertrait Display : un type ne peut implémenter Decrire que s'il implémente aussi Display. Point ne l'implémente pas, d'où l'erreur. Il faut écrire impl Display for Point, ou retirer le supertrait.",
      summary:
          "Un supertrait (trait A: B) fait de B un prérequis de A ; une blanket impl (impl<T: B> A for T) donne A à tous les types qui ont B. C'est ainsi que tout type Display obtient to_string().",
    ),
  ],
);
