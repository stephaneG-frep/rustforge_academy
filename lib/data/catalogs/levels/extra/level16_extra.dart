import '../../../../domain/models/lesson.dart';

/// Niveau 16 — chapitre complémentaire : tests de propriétés et doublures.
final chapterN16C4 = Chapter(
  id: 'n16-c4',
  levelId: 'niveau-16',
  title: 'Tester plus largement',
  description: "Vérifier une propriété sur des centaines d'entrées générées avec proptest, puis isoler le code de ses dépendances grâce aux traits.",
  lessons: [
    Lesson(
      id: 'l-16-4-1',
      chapterId: 'n16-c4',
      title: 'Tests de propriétés avec proptest',
      objective: "Écrire des tests qui vérifient une propriété sur des centaines d'entrées générées automatiquement, et exploiter la réduction des cas d'échec.",
      estimatedMinutes: 9,
      introduction:
          "Un test classique vérifie quelques exemples choisis à la main. Un test de propriété énonce une règle qui doit toujours être vraie, et laisse un outil chercher une entrée qui la viole. Les cas limites auxquels on n'avait pas pensé sont souvent trouvés en quelques secondes.",
      explanation: const [
        "On ajoute proptest = \"1\" dans [dev-dependencies]. La macro proptest! contient des fonctions de test dont les paramètres sont tirés d'une stratégie : s in \".*\" génère des chaînes quelconques, n in 0..100u32 des entiers de cet intervalle, any::<i32>() n'importe quel i32, prop::collection::vec(…, 0..100) des vecteurs.",
        "Chaque test est exécuté sur 256 entrées par défaut. On y vérifie la propriété avec prop_assert! et prop_assert_eq!, qui signalent l'échec proprement à proptest au lieu de paniquer directement.",
        "Quand une entrée fait échouer le test, proptest la réduit (shrinking) : il cherche une entrée plus petite qui échoue toujours, et affiche le cas minimal. Au lieu d'un vecteur aléatoire de 73 éléments, on obtient souvent [0, -1], bien plus facile à comprendre.",
        "Les cas d'échec sont enregistrés dans un dossier proptest-regressions, à versionner avec le code : ils sont rejoués à chaque exécution, et le bug ne peut pas revenir sans être détecté.",
        "Les propriétés typiques sont : un aller-retour (décoder(encoder(x)) == x), un invariant (le tri garde la longueur et produit une suite ordonnée), une comparaison avec une implémentation simple mais lente, ou simplement « la fonction ne panique jamais ».",
      ],
      analogy:
          "Les tests par exemples, ce sont quelques clients test que vous avez invités vous-même. Les tests de propriétés, c'est ouvrir le magasin à des centaines de clients imprévisibles ; et quand l'un d'eux provoque un incident, proptest retrouve le scénario le plus simple qui le reproduit.",
      codeExample: const CodeExample(
        caption: 'Deux propriétés vérifiées sur 256 entrées chacune',
        code: r'''pub fn inverser(texte: &str) -> String {
    texte.chars().rev().collect()
}

pub fn trier(mut v: Vec<i32>) -> Vec<i32> {
    v.sort();
    v
}

#[cfg(test)]
mod tests {
    use super::*;
    use proptest::prelude::*;

    proptest! {
        #[test]
        fn inverser_deux_fois_rend_l_original(s in ".*") {
            prop_assert_eq!(inverser(&inverser(&s)), s);
        }

        #[test]
        fn trier_garde_la_longueur_et_ordonne(
            v in prop::collection::vec(any::<i32>(), 0..100)
        ) {
            let trie = trier(v.clone());
            prop_assert_eq!(trie.len(), v.len());
            prop_assert!(trie.windows(2).all(|w| w[0] <= w[1]));
        }
    }
}''',
        lineNotes: [
          LineNote(line: 13, explanation: 'Le prélude de proptest : la macro, les stratégies et les assertions.'),
          LineNote(line: 17, explanation: 's est une chaîne générée, qui correspond à l\'expression régulière ".*".'),
          LineNote(line: 18, explanation: 'Propriété d\'aller-retour : inverser deux fois rend le texte d\'origine.'),
          LineNote(line: 23, explanation: 'Des vecteurs de 0 à 99 entiers quelconques, négatifs et extrêmes compris.'),
          LineNote(line: 27, explanation: 'Invariant : chaque élément est inférieur ou égal au suivant.'),
        ],
      ),
      keyPoints: const [
        "Un test de propriété énonce une règle, et proptest génère des entrées pour essayer de la mettre en défaut.",
        "Les stratégies décrivent les entrées : intervalles, expressions régulières, any::<T>(), collections.",
        "En cas d'échec, proptest réduit l'entrée jusqu'au cas minimal, et l'enregistre pour les exécutions suivantes.",
        "Propriétés classiques : aller-retour, invariant, comparaison avec une implémentation simple, absence de panique.",
      ],
      warnings: const [
        "Un test de propriété qui passe ne prouve rien pour toutes les entrées : il augmente seulement beaucoup les chances de trouver un bug. Il complète les tests par exemples, il ne les remplace pas.",
      ],
      commonMistakes: const [
        "Réécrire la fonction testée dans la propriété : le test reproduit alors les mêmes bugs que le code.",
        "Utiliser assert! au lieu de prop_assert! : la réduction fonctionne moins bien et le message est moins clair.",
        "Ne pas versionner le dossier proptest-regressions, et perdre les cas d'échec déjà découverts.",
      ],
      devTip:
          "Commencez par la propriété « ne panique jamais » sur vos fonctions d'analyse de texte ou de données : c'est la plus simple à écrire, et elle trouve étonnamment souvent des dépassements d'index ou des unwrap oubliés.",
      exerciseId: 'ex-l-16-4-1',
      correction:
          "La réduction (shrinking) cherche, à partir d'une entrée qui fait échouer le test, une entrée plus petite qui échoue encore. proptest affiche ce cas minimal, bien plus facile à analyser que l'entrée aléatoire d'origine.",
      summary:
          "Un test de propriété vérifie une règle sur des centaines d'entrées générées. proptest réduit tout cas d'échec à sa forme minimale et l'enregistre, pour que le bug ne revienne pas.",
    ),
    Lesson(
      id: 'l-16-4-2',
      chapterId: 'n16-c4',
      title: 'Isoler les dépendances avec des traits : les doublures de test',
      objective: "Rendre testable un code qui dépend de l'heure, du réseau ou d'une base de données, en plaçant la dépendance derrière un trait et en la remplaçant par une doublure dans les tests.",
      estimatedMinutes: 9,
      introduction:
          "Un code qui lit l'heure, appelle une API ou interroge une base de données est difficile à tester : le résultat change, le test est lent, ou il a besoin d'un serveur. La solution consiste à faire passer cette dépendance par un trait.",
      explanation: const [
        "On décrit ce dont le code a besoin avec un trait, comme Horloge avec une méthode heure(). Le code métier reçoit un paramètre qui implémente ce trait, au lieu d'appeler directement SystemTime::now() : c'est l'injection de dépendance.",
        "En production, on passe la vraie implémentation, HorlogeSysteme. Dans les tests, on passe une doublure (test double) : HorlogeFixe(9) renvoie toujours 9 h. Le test devient rapide, reproductible, et peut simuler n'importe quelle situation, minuit ou une panne réseau.",
        "Le paramètre peut être générique (&impl Horloge), résolu à la compilation et sans coût, ou dynamique (&dyn Horloge, Box<dyn Horloge>), plus souple quand l'implémentation est choisie à l'exécution. Les deux permettent de substituer une doublure.",
        "Une doublure peut aussi enregistrer ce qu'elle reçoit, pour vérifier que le code l'a bien appelée : on parle d'espion. Comme les méthodes du trait prennent souvent &self, l'espion range ses appels dans un RefCell<Vec<…>>. La crate mockall génère ce genre de doublure automatiquement avec #[automock].",
      ],
      analogy:
          "Pour tester un pilote, on utilise un simulateur de vol plutôt qu'un vrai avion : on peut provoquer une panne moteur ou un orage à volonté, sans risque. Le trait, c'est le tableau de bord commun aux deux : le pilote ne sait pas s'il est dans le simulateur ou dans l'avion.",
      codeExample: const CodeExample(
        caption: 'Une horloge réelle et une horloge de test',
        code: r'''pub trait Horloge {
    fn heure(&self) -> u32;
}

pub struct HorlogeSysteme;

impl Horloge for HorlogeSysteme {
    fn heure(&self) -> u32 {
        let secondes = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_secs();
        ((secondes / 3600) % 24) as u32
    }
}

pub fn salutation(horloge: &impl Horloge) -> &'static str {
    match horloge.heure() {
        5..=11 => "Bonjour",
        12..=17 => "Bon après-midi",
        _ => "Bonsoir",
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    struct HorlogeFixe(u32);

    impl Horloge for HorlogeFixe {
        fn heure(&self) -> u32 {
            self.0
        }
    }

    #[test]
    fn le_matin_on_dit_bonjour() {
        assert_eq!(salutation(&HorlogeFixe(9)), "Bonjour");
    }

    #[test]
    fn minuit_est_le_soir() {
        assert_eq!(salutation(&HorlogeFixe(0)), "Bonsoir");
    }
}''',
        lineNotes: [
          LineNote(line: 1, explanation: 'Le trait décrit uniquement ce dont le code métier a besoin.'),
          LineNote(line: 7, explanation: 'L\'implémentation réelle, utilisée en production (heure UTC).'),
          LineNote(line: 17, explanation: 'Le code métier ne sait pas quelle horloge il reçoit.'),
          LineNote(line: 29, explanation: 'La doublure : une horloge qui donne toujours l\'heure choisie.'),
          LineNote(line: 39, explanation: 'Le test est identique quelle que soit l\'heure réelle de son exécution.'),
        ],
      ),
      keyPoints: const [
        "Placez chaque dépendance difficile à tester (heure, réseau, fichiers, base de données, hasard) derrière un trait.",
        "Le code métier reçoit l'implémentation en paramètre : la vraie en production, une doublure dans les tests.",
        "&impl Trait est résolu à la compilation ; &dyn Trait permet de choisir à l'exécution.",
        "Un espion enregistre les appels reçus, souvent dans un RefCell ; mockall peut générer les doublures.",
      ],
      warnings: const [
        "Les doublures testent le code métier, pas l'intégration avec le vrai service : gardez quelques tests d'intégration qui utilisent la vraie dépendance, éventuellement lancés à part.",
      ],
      commonMistakes: const [
        "Appeler directement SystemTime::now() ou une API au milieu de la logique, puis écrire des tests qui échouent selon l'heure ou la connexion.",
        "Créer un trait géant avec toutes les méthodes du service réel : un petit trait, limité à ce dont le code a besoin, est plus simple à simuler.",
        "Vérifier dans un test chaque appel interne du code avec un mock : le test casse à chaque réorganisation. Vérifiez plutôt le résultat observable.",
      ],
      devTip:
          "Si une fonction est difficile à tester, c'est souvent un signe de conception : elle mélange calcul et entrées-sorties. Séparez la partie qui décide (pure, facile à tester) de celle qui agit (fine, testée par intégration).",
      exerciseId: 'ex-l-16-4-2',
      correction:
          "La fonction lit directement l'heure du système : le résultat du test dépend du moment où il est lancé. En lui passant l'heure via un trait Horloge, le test peut fournir une heure fixe et devient reproductible.",
      summary:
          "Faire passer les dépendances par un trait permet de leur substituer une doublure dans les tests : le code devient testable de façon rapide et reproductible, sans serveur ni horloge réelle.",
    ),
  ],
);
