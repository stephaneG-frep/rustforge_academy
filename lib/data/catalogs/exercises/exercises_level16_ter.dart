import '../../../domain/models/exercise.dart';

/// Exercices des leçons complémentaires du niveau 16 (3 par leçon,
/// l'exercice principal en premier).
final exercisesLevel16Ter = <Exercise>[
  // l-16-4-1 — Tests de propriétés avec proptest
  Exercise(
    id: 'ex-l-16-4-1',
    type: ExerciseType.qcm,
    levelId: 'niveau-16',
    lessonId: 'l-16-4-1',
    title: 'La réduction des cas d\'échec',
    prompt: "Quand un test proptest échoue, l'outil affiche un « minimal failing input ». Comment l'a-t-il obtenu ?",
    choices: const [
      'En réduisant pas à pas l\'entrée fautive, tant que le test échoue encore',
      'En relançant le test avec les entrées triées par taille',
      'En choisissant la plus petite des 256 entrées générées',
      'En demandant au compilateur la valeur qui provoque l\'erreur',
    ],
    correctAnswer: 'En réduisant pas à pas l\'entrée fautive, tant que le test échoue encore',
    explanation: "C'est la réduction (shrinking) : proptest simplifie l'entrée qui échoue jusqu'à un cas minimal.",
    detailedCorrection:
        "Dès qu'une entrée générée fait échouer le test, proptest essaie des versions plus simples : un vecteur plus court, des nombres plus proches de 0, une chaîne plus courte. Il garde chaque simplification qui échoue encore, jusqu'à ne plus pouvoir réduire. Le cas affiché est donc à la fois minimal et toujours en échec, ce qui rend la cause du bug bien plus visible que l'entrée aléatoire d'origine.",
  ),
  Exercise(
    id: 'ex-l-16-4-1-b',
    type: ExerciseType.vraiFaux,
    levelId: 'niveau-16',
    lessonId: 'l-16-4-1',
    title: 'Ce que prouve un test de propriété',
    prompt: "Vrai ou faux ? Si un test proptest passe, la propriété est démontrée pour toutes les entrées possibles.",
    choices: const ['Vrai', 'Faux'],
    correctAnswer: 'Faux',
    explanation: "proptest essaie un nombre limité d'entrées (256 par défaut) : il trouve beaucoup de bugs, mais ne démontre rien.",
    detailedCorrection:
        "C'est faux. Les entrées sont tirées au hasard, avec un penchant pour les valeurs limites, mais un bug qui ne survient que pour une valeur très précise peut passer à travers. On peut augmenter le nombre de cas avec la variable d'environnement PROPTEST_CASES. Pour une vraie preuve, il faudrait un outil de vérification formelle, comme Kani pour Rust.",
  ),
  Exercise(
    id: 'ex-l-16-4-1-c',
    type: ExerciseType.comprendreErreur,
    levelId: 'niveau-16',
    lessonId: 'l-16-4-1',
    title: 'Une valeur absolue négative ?',
    prompt: "Ce test échoue avec : Test failed: attempt to negate with overflow; minimal failing input: n = -2147483648. Que révèle-t-il ?",
    codeSnippet: r'''use proptest::prelude::*;

proptest! {
    #[test]
    fn valeur_absolue_positive(n in any::<i32>()) {
        prop_assert!(n.abs() >= 0);
    }
}''',
    correctAnswer: "i32::MIN (-2147483648) n'a pas d'opposé dans un i32, puisque le maximum est 2147483647 : n.abs() déborde et panique. Il faut traiter ce cas, par exemple avec n.unsigned_abs(), qui renvoie un u32, ou n.checked_abs(), qui renvoie None.",
    explanation: "La réduction a isolé le seul i32 dont la valeur absolue ne tient pas dans un i32 : i32::MIN.",
    detailedCorrection:
        "Les entiers signés ne sont pas symétriques : un i32 va de -2147483648 à 2147483647. La valeur absolue de i32::MIN vaudrait 2147483648, hors de l'intervalle : en mode debug, abs() panique avec « attempt to negate with overflow ». Ce cas limite est exactement le genre de bug qu'un test par exemples rate, et que proptest trouve car il essaie volontiers les valeurs extrêmes. unsigned_abs() renvoie un u32 qui peut contenir le résultat, et checked_abs() permet de traiter l'erreur.",
  ),

  // l-16-4-2 — Les doublures de test
  Exercise(
    id: 'ex-l-16-4-2',
    type: ExerciseType.qcm,
    levelId: 'niveau-16',
    lessonId: 'l-16-4-2',
    title: 'Un test qui dépend de l\'heure',
    prompt: "Ce test passe le matin et échoue l'après-midi : assert_eq!(salutation(), \"Bonjour\");, où salutation() lit SystemTime::now(). Quelle est la meilleure correction ?",
    choices: const [
      'Faire passer l\'heure par un trait Horloge, et fournir une horloge fixe dans le test',
      'Lancer les tests uniquement le matin',
      'Marquer le test #[ignore]',
      'Accepter les deux réponses dans l\'assertion',
    ],
    correctAnswer: 'Faire passer l\'heure par un trait Horloge, et fournir une horloge fixe dans le test',
    explanation: "Injecter l'horloge rend le test reproductible, et permet de tester chaque tranche horaire.",
    detailedCorrection:
        "Le problème vient de la dépendance cachée à l'heure réelle. Avec salutation(&horloge), où horloge implémente un trait Horloge, le test passe une HorlogeFixe(9) et obtient toujours le même résultat ; d'autres tests peuvent vérifier 14 h ou minuit. Restreindre l'heure des tests ou ignorer le test cache le problème, et une assertion qui accepte tout ne vérifie plus rien.",
  ),
  Exercise(
    id: 'ex-l-16-4-2-b',
    type: ExerciseType.completerCode,
    levelId: 'niveau-16',
    lessonId: 'l-16-4-2',
    title: 'Écrire la doublure',
    prompt: "Complétez la doublure pour qu'elle renvoie l'heure qu'on lui a donnée à sa création.",
    codeSnippet: r'''trait Horloge {
    fn heure(&self) -> u32;
}

struct HorlogeFixe(u32);

impl Horloge for HorlogeFixe {
    fn heure(&self) -> u32 {
        ___
    }
}''',
    correctAnswer: "self.0",
    explanation: "HorlogeFixe est une tuple struct : self.0 est l'heure stockée à sa création.",
    detailedCorrection:
        "HorlogeFixe(9) stocke 9 dans son unique champ, auquel on accède avec self.0. La méthode heure renvoie toujours cette valeur, quel que soit le moment de l'exécution : c'est ce qui rend les tests reproductibles. Comme u32 est Copy, renvoyer self.0 copie la valeur sans rien déplacer.",
  ),
  Exercise(
    id: 'ex-l-16-4-2-c',
    type: ExerciseType.predireSortie,
    levelId: 'niveau-16',
    lessonId: 'l-16-4-2',
    title: 'Un espion qui note tout',
    prompt: "Quelle est la sortie de ce programme ?",
    codeSnippet: r'''use std::cell::RefCell;

trait Notifieur {
    fn envoyer(&self, message: &str);
}

struct NotifieurEspion {
    envois: RefCell<Vec<String>>,
}

impl Notifieur for NotifieurEspion {
    fn envoyer(&self, message: &str) {
        self.envois.borrow_mut().push(message.to_string());
    }
}

fn alerter(n: &impl Notifieur, temperatures: &[i32]) {
    for t in temperatures {
        if *t > 30 {
            n.envoyer(&format!("chaud : {t}"));
        }
    }
}

fn main() {
    let espion = NotifieurEspion { envois: RefCell::new(Vec::new()) };
    alerter(&espion, &[25, 31, 40, 12]);
    println!("{:?}", espion.envois.borrow());
}''',
    correctAnswer: "[\"chaud : 31\", \"chaud : 40\"]",
    explanation: "Seules 31 et 40 dépassent 30 : l'espion a enregistré exactement ces deux messages.",
    detailedCorrection:
        "alerter n'envoie un message que pour les températures supérieures à 30, soit 31 et 40. L'espion ne prévient personne : il range chaque message dans son Vec. Comme envoyer prend &self, le Vec est placé dans un RefCell pour pouvoir être modifié malgré l'emprunt partagé. Un test peut ensuite vérifier exactement les alertes émises, sans envoyer de vrai message.",
  ),
];
