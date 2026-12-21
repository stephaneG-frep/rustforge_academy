import '../../../../domain/models/lesson.dart';

/// Niveau 7 — chapitre complémentaire : les autres collections standard.
final chapterN7C4 = Chapter(
  id: 'n7-c4',
  levelId: 'niveau-7',
  title: "D'autres collections",
  description: "Les ensembles HashSet, le dictionnaire trié BTreeMap et la file VecDeque, puis comment choisir la collection adaptée à un besoin.",
  lessons: [
    Lesson(
      id: 'l-7-4-1',
      chapterId: 'n7-c4',
      title: 'HashSet et BTreeMap : ensembles et dictionnaires triés',
      objective: "Utiliser HashSet pour des valeurs sans doublon et BTreeMap pour un dictionnaire parcouru dans l'ordre de ses clés.",
      estimatedMinutes: 8,
      introduction:
          "Vec et HashMap couvrent beaucoup de besoins, mais pas tous. Pour éliminer des doublons, on utilise un ensemble, HashSet ; pour un dictionnaire qu'on veut parcourir dans l'ordre, un BTreeMap.",
      explanation: const [
        "Un HashSet<T> contient des valeurs uniques : insérer une valeur déjà présente ne change rien. insert renvoie d'ailleurs true si la valeur était nouvelle et false sinon. contains vérifie la présence d'une valeur en temps constant, bien plus vite qu'une recherche dans un Vec.",
        "Les ensembles se combinent : a.intersection(&b) donne les valeurs communes, a.union(&b) toutes les valeurs, a.difference(&b) celles de a absentes de b. Ces méthodes renvoient des itérateurs sur des références, qu'on peut collecter.",
        "Un BTreeMap<K, V> s'utilise exactement comme un HashMap : insert, get, entry… La différence : ses clés sont toujours triées. Le parcourir avec for donne les paires dans l'ordre croissant des clés, alors qu'un HashMap les donne dans un ordre imprévisible, qui peut changer d'une exécution à l'autre.",
        "Le tri a un coût : les opérations d'un BTreeMap sont en O(log n) au lieu de O(1) en moyenne pour un HashMap. On choisit donc BTreeMap quand l'ordre compte : affichage trié, recherche des clés dans un intervalle avec range, plus petite ou plus grande clé. Il existe de même BTreeSet, un ensemble trié.",
        "Pour être stockées dans un HashSet ou servir de clé d'un HashMap, les valeurs doivent implémenter Eq et Hash ; pour un BTreeMap ou un BTreeSet, elles doivent implémenter Ord. Les types de base les implémentent, et on peut les dériver sur ses propres types.",
      ],
      analogy:
          "Un HashSet, c'est la liste des invités à l'entrée d'une soirée : chaque nom n'y figure qu'une fois, et on vérifie très vite si quelqu'un y est. Un BTreeMap, c'est un dictionnaire papier : les mots sont toujours rangés par ordre alphabétique, quel que soit l'ordre dans lequel on les a ajoutés.",
      codeExample: const CodeExample(
        caption: 'Doublons, comptage trié et valeurs communes',
        code: r'''use std::collections::{BTreeMap, HashSet};

fn main() {
    let mots = ["rust", "flutter", "rust", "dart", "rust"];

    let uniques: HashSet<&str> = mots.iter().copied().collect();
    println!("{} mots distincts", uniques.len());
    println!("contient dart : {}", uniques.contains("dart"));

    let mut occurrences: BTreeMap<&str, u32> = BTreeMap::new();
    for mot in mots {
        *occurrences.entry(mot).or_insert(0) += 1;
    }
    for (mot, n) in &occurrences {
        println!("{mot} : {n}");
    }

    let a: HashSet<i32> = [1, 2, 3].into_iter().collect();
    let b: HashSet<i32> = [2, 3, 4].into_iter().collect();
    let mut communs: Vec<&i32> = a.intersection(&b).collect();
    communs.sort();
    println!("communs : {communs:?}");
}''',
        lineNotes: [
          LineNote(line: 6, explanation: 'Collecter dans un HashSet élimine les doublons.'),
          LineNote(line: 7, explanation: 'Affiche « 3 mots distincts ».'),
          LineNote(line: 12, explanation: 'Le même comptage qu\'avec un HashMap.'),
          LineNote(line: 14, explanation: 'Parcours dans l\'ordre des clés : dart, flutter, puis rust (3 fois).'),
          LineNote(line: 20, explanation: 'Les valeurs présentes dans les deux ensembles.'),
          LineNote(line: 21, explanation: 'L\'ordre d\'un HashSet est imprévisible : on trie avant d\'afficher [2, 3].'),
        ],
      ),
      keyPoints: const [
        "HashSet stocke des valeurs uniques ; insert renvoie false si la valeur était déjà là.",
        "contains sur un HashSet est bien plus rapide qu'une recherche dans un Vec.",
        "BTreeMap s'utilise comme un HashMap, mais se parcourt dans l'ordre des clés.",
        "HashSet et HashMap demandent Eq + Hash ; BTreeMap et BTreeSet demandent Ord.",
      ],
      warnings: const [
        "Ne vous fiez jamais à l'ordre de parcours d'un HashMap ou d'un HashSet : il est volontairement aléatoire et change d'une exécution à l'autre. Un test qui en dépend échouera de temps en temps.",
      ],
      commonMistakes: const [
        "Utiliser un Vec et contains pour vérifier des doublons sur de grandes données : chaque recherche parcourt tout le Vec.",
        "Trier les clés d'un HashMap à chaque affichage, alors qu'un BTreeMap les garde triées en permanence.",
        "Essayer de mettre des f64 dans un HashSet ou un BTreeSet : les flottants n'implémentent ni Hash ni Ord, à cause de NaN.",
      ],
      devTip:
          "Pour des tests ou des sorties qui doivent être reproductibles, comme un rapport ou un fichier JSON, préférez BTreeMap à HashMap : la sortie sera identique à chaque exécution.",
      exerciseId: 'ex-l-7-4-1',
      correction:
          "insert renvoie false quand la valeur est déjà présente : 4, 1 et 2 sont nouveaux, alors que le second 4, le second 1 et le troisième 4 sont des doublons. L'ensemble contient 3 valeurs et le compteur vaut 3.",
      summary:
          "HashSet garde des valeurs uniques et teste leur présence très vite ; BTreeMap est un dictionnaire toujours trié par clé. On choisit l'ordre (BTree) ou la vitesse (Hash) selon le besoin.",
    ),
    Lesson(
      id: 'l-7-4-2',
      chapterId: 'n7-c4',
      title: 'VecDeque et choisir la bonne collection',
      objective: "Utiliser VecDeque pour une file d'attente, et savoir choisir la collection standard adaptée à un besoin.",
      estimatedMinutes: 7,
      introduction:
          "Retirer le premier élément d'un Vec oblige à décaler tous les autres. Pour une file d'attente, où l'on ajoute d'un côté et retire de l'autre, Rust propose VecDeque, efficace aux deux bouts.",
      explanation: const [
        "VecDeque<T> (double-ended queue) est une file à deux bouts : push_back et push_front ajoutent à la fin ou au début, pop_back et pop_front retirent à la fin ou au début, en renvoyant une Option. Toutes ces opérations sont en temps constant.",
        "Avec un Vec, v.remove(0) déplace tous les éléments suivants d'une case : sur une file de 100 000 éléments, chaque retrait coûte 100 000 opérations. C'est la principale raison d'utiliser VecDeque.",
        "VecDeque s'indexe comme un Vec (file[0]), se parcourt avec for, et propose front() et back() pour consulter le premier et le dernier élément sans les retirer. Il est très utile pour garder un historique de taille fixe : on retire le plus ancien au début dès qu'on dépasse la taille voulue.",
        "Pour choisir une collection, partez du besoin. Une liste ordonnée : Vec, le choix par défaut. Une file : VecDeque. Associer des clés à des valeurs : HashMap, ou BTreeMap si l'ordre compte. Des valeurs uniques : HashSet, ou BTreeSet si l'ordre compte. Toujours obtenir le plus grand élément : BinaryHeap.",
      ],
      analogy:
          "Un Vec, c'est une rangée de chaises fixées au sol : quand la première personne part, tout le monde doit se décaler d'une chaise. Une VecDeque, c'est une file au guichet : la personne en tête part, et personne n'a besoin de bouger.",
      codeExample: const CodeExample(
        caption: 'Une file au guichet et un historique limité',
        code: r'''use std::collections::VecDeque;

fn main() {
    let mut file: VecDeque<&str> = VecDeque::new();
    file.push_back("Alice");
    file.push_back("Bruno");
    file.push_front("Urgence");

    while let Some(client) = file.pop_front() {
        println!("au guichet : {client}");
    }

    let mut historique = VecDeque::new();
    for page in ["accueil", "profil", "réglages", "aide"] {
        if historique.len() == 3 {
            historique.pop_front();
        }
        historique.push_back(page);
    }
    println!("{historique:?}");
}''',
        lineNotes: [
          LineNote(line: 5, explanation: 'Les clients arrivent en fin de file.'),
          LineNote(line: 7, explanation: 'Un cas prioritaire passe devant tout le monde.'),
          LineNote(line: 9, explanation: 'On sert depuis le début : Urgence, Alice, puis Bruno.'),
          LineNote(line: 16, explanation: 'L\'historique est plein : on oublie la page la plus ancienne.'),
          LineNote(line: 20, explanation: 'Affiche ["profil", "réglages", "aide"].'),
        ],
      ),
      diagram: r'''Besoin                                  Collection
--------------------------------------  -------------
Liste ordonnée (le cas par défaut)      Vec<T>
Ajouter/retirer aux deux bouts (file)   VecDeque<T>
Clé -> valeur, accès rapide             HashMap<K, V>
Clé -> valeur, parcours trié            BTreeMap<K, V>
Valeurs uniques, test rapide            HashSet<T>
Valeurs uniques, parcours trié          BTreeSet<T>
Toujours extraire le plus grand         BinaryHeap<T>''',
      keyPoints: const [
        "VecDeque ajoute et retire en temps constant aux deux bouts : push_back, push_front, pop_front, pop_back.",
        "v.remove(0) sur un Vec décale tous les éléments : pour une file, utilisez VecDeque.",
        "Vec reste le choix par défaut ; on change de collection pour un besoin précis.",
      ],
      warnings: const [
        "Les éléments d'une VecDeque ne sont pas forcément contigus en mémoire : pour obtenir une slice, il faut appeler make_contiguous() ou as_slices().",
      ],
      commonMistakes: const [
        "Implémenter une file avec un Vec et remove(0), qui devient très lent sur de grandes files.",
        "Confondre pop_front et pop_back, et servir le dernier arrivé au lieu du premier.",
        "Choisir une collection exotique par réflexe : dans la grande majorité des cas, un Vec suffit et reste le plus rapide.",
      ],
      devTip:
          "En cas de doute, commencez avec un Vec et mesurez. Les collections plus spécialisées ne sont plus rapides que pour les opérations pour lesquelles elles ont été conçues.",
      exerciseId: 'ex-l-7-4-2',
      correction:
          "La file d'impression ajoute en fin et retire au début : c'est exactement le rôle de VecDeque, qui fait ces deux opérations en temps constant.",
      summary:
          "VecDeque est la file de Rust, efficace aux deux bouts. Pour le reste, partez du besoin : Vec par défaut, HashMap ou BTreeMap pour des clés, HashSet ou BTreeSet pour des valeurs uniques, BinaryHeap pour des priorités.",
    ),
  ],
);
