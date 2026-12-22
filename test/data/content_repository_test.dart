import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/data/repositories/content_repository.dart';
import 'package:rustforge_academy/domain/models/exercise.dart';

void main() {
  const repository = ContentRepository();

  group('ContentRepository — intégrité du contenu pédagogique', () {
    test('contient exactement 20 niveaux, numérotés 1 à 20 dans l\'ordre', () {
      expect(repository.levels.length, 20);
      for (var i = 0; i < repository.levels.length; i++) {
        expect(repository.levels[i].index, i + 1);
      }
    });

    test('chaque niveau contient au moins un chapitre et une leçon', () {
      for (final level in repository.levels) {
        expect(level.chapters, isNotEmpty, reason: 'Niveau ${level.index} sans chapitre');
        expect(level.allLessons, isNotEmpty, reason: 'Niveau ${level.index} sans leçon');
      }
    });

    test('tous les identifiants de leçon sont uniques', () {
      final ids = repository.levels.expand((l) => l.allLessons).map((l) => l.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('tous les identifiants d\'exercice sont uniques', () {
      final ids = repository.exercises.map((e) => e.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('chaque leçon référence un exercice qui existe réellement', () {
      for (final lesson in repository.levels.expand((l) => l.allLessons)) {
        final exercise = repository.exerciseById(lesson.exerciseId);
        expect(
          exercise,
          isNotNull,
          reason: 'La leçon ${lesson.id} référence l\'exercice manquant ${lesson.exerciseId}',
        );
      }
    });

    test('chaque leçon a un contenu pédagogique complet (aucun champ vide)', () {
      for (final lesson in repository.levels.expand((l) => l.allLessons)) {
        expect(lesson.objective, isNotEmpty, reason: lesson.id);
        expect(lesson.introduction, isNotEmpty, reason: lesson.id);
        expect(lesson.explanation, isNotEmpty, reason: lesson.id);
        expect(lesson.analogy, isNotEmpty, reason: lesson.id);
        expect(lesson.codeExample.code, isNotEmpty, reason: lesson.id);
        expect(lesson.keyPoints, isNotEmpty, reason: lesson.id);
        expect(lesson.warnings, isNotEmpty, reason: lesson.id);
        expect(lesson.commonMistakes, isNotEmpty, reason: lesson.id);
        expect(lesson.devTip, isNotEmpty, reason: lesson.id);
        expect(lesson.correction, isNotEmpty, reason: lesson.id);
        expect(lesson.summary, isNotEmpty, reason: lesson.id);
      }
    });

    test('chaque exercice a une explication et une correction détaillée', () {
      for (final exercise in repository.exercises) {
        expect(exercise.explanation, isNotEmpty, reason: exercise.id);
        expect(exercise.detailedCorrection, isNotEmpty, reason: exercise.id);
        expect(exercise.correctAnswer, isNotEmpty, reason: exercise.id);
      }
    });

    test('la bonne réponse d\'un exercice à choix est le texte de l\'un des choix', () {
      // L'écran compare le texte du choix sélectionné à correctAnswer :
      // un index (ex. '1') rendrait l'exercice impossible à réussir.
      const choiceTypes = {ExerciseType.qcm, ExerciseType.vraiFaux, ExerciseType.choisirType};
      for (final exercise in repository.exercises.where((e) => choiceTypes.contains(e.type))) {
        expect(exercise.choices, isNotEmpty, reason: exercise.id);
        expect(exercise.choices, contains(exercise.correctAnswer), reason: exercise.id);
        expect(exercise.choices.toSet().length, exercise.choices.length,
            reason: '${exercise.id} : choix en double');
      }
    });

    test('un exercice « remettre en ordre » a une réponse cohérente avec ses lignes', () {
      for (final exercise in repository.exercises.where((e) => e.type == ExerciseType.remettreOrdre)) {
        expect(exercise.orderedLines.length, greaterThan(1), reason: exercise.id);
        expect(exercise.orderedLines.join('|'), exercise.correctAnswer, reason: exercise.id);
      }
    });

    test('chaque note ligne par ligne pointe vers une ligne existante de l\'exemple', () {
      for (final lesson in repository.levels.expand((l) => l.allLessons)) {
        final lineCount = '\n'.allMatches(lesson.codeExample.code).length + 1;
        for (final note in lesson.codeExample.lineNotes) {
          expect(note.line, inInclusiveRange(1, lineCount), reason: '${lesson.id} : ligne ${note.line}');
        }
      }
    });

    test('chaque exercice d\'entraînement est rattaché à une leçon existante du même niveau', () {
      for (final exercise in repository.exercises.where((e) => e.lessonId != null)) {
        final lesson = repository.lessonById(exercise.lessonId!);
        expect(lesson, isNotNull, reason: '${exercise.id} : leçon ${exercise.lessonId} inconnue');
        expect(repository.levelOfLesson(lesson!.id)?.id, exercise.levelId, reason: exercise.id);
      }
    });

    test('aucun exercice n\'est orphelin (ni principal d\'une leçon, ni rattaché à une leçon)', () {
      final principaux = repository.levels.expand((l) => l.allLessons).map((l) => l.exerciseId).toSet();
      for (final exercise in repository.exercises) {
        expect(principaux.contains(exercise.id) || exercise.lessonId != null, isTrue, reason: exercise.id);
      }
    });

    test('chaque leçon a au moins 3 exercices, de formats tous différents', () {
      for (final level in repository.levels) {
        for (final lesson in level.allLessons) {
          final exercises = repository.exercisesForLesson(lesson);
          expect(exercises.length, greaterThanOrEqualTo(3), reason: lesson.id);
          expect(exercises.first.id, lesson.exerciseId, reason: '${lesson.id} : l\'exercice principal vient en premier');
          final types = exercises.map((e) => e.type).toList();
          expect(types.toSet().length, types.length, reason: '${lesson.id} : formats en double $types');
        }
      }
    });

    test('la bibliothèque d\'erreurs couvre au moins 25 situations distinctes, chacune complète', () {
      final errors = repository.errors;
      expect(errors.length, greaterThanOrEqualTo(25));
      expect(errors.map((e) => e.id).toSet().length, errors.length, reason: 'identifiants en double');
      expect(errors.map((e) => e.originalMessage).toSet().length, errors.length, reason: 'messages en double');
      expect(errors.map((e) => e.title).toSet().length, errors.length, reason: 'titres en double');
      for (final e in errors) {
        for (final champ in [e.code, e.title, e.category, e.originalMessage, e.pedagogicalTranslation, e.cause, e.wrongExample, e.fix, e.correctExample, e.visualExplanation]) {
          expect(champ.trim(), isNotEmpty, reason: e.id);
        }
        expect(e.code, matches(RegExp(r'^(E\d{4}|lifetime|panic)$')), reason: e.id);
      }
      // Les fiches d'origine conservées gardent leur identifiant (adresse stable).
      for (final id in ['err-borrow-of-moved-value', 'err-cannot-borrow-mutable', 'err-mismatched-types', 'err-lifetime-may-not-live-long-enough', 'err-cannot-move-out-of-borrowed-content']) {
        expect(repository.errorById(id), isNotNull, reason: id);
      }
    });

    test('searchErrors trouve une erreur par son code ou un mot de son message', () {
      expect(repository.searchErrors('e0382').map((e) => e.code), everyElement('E0382'));
      expect(repository.searchErrors('E0382'), isNotEmpty);
      expect(repository.searchErrors('unwrap').map((e) => e.id), contains('panic-unwrap-none'));
      expect(repository.searchErrors(''), hasLength(repository.errors.length));
      expect(repository.searchErrors('zzz-introuvable'), isEmpty);
      expect(repository.errorCategories.first, 'Ownership et emprunts');
    });

    test('les fiches de révision couvrent chaque niveau au moins deux fois', () {
      final cards = repository.revisionCards;
      expect(cards.length, greaterThanOrEqualTo(40));
      final ids = cards.map((c) => c.id).toList();
      expect(ids.toSet().length, ids.length, reason: 'identifiants en double');
      expect(cards.map((c) => c.title).toSet().length, cards.length, reason: 'titres en double');
      // Ces identifiants sont stockés dans la progression : ils doivent rester.
      expect(ids, containsAll(['rev-ownership', 'rev-borrowing', 'rev-lifetimes', 'rev-result', 'rev-option',
          'rev-match', 'rev-traits', 'rev-generics', 'rev-vec', 'rev-hashmap', 'rev-closures',
          'rev-iterators', 'rev-threads', 'rev-async', 'rev-cargo']));
      for (var level = 1; level <= 20; level++) {
        expect(repository.revisionCardsForLevel(level).length, greaterThanOrEqualTo(2), reason: 'niveau $level');
      }
      for (final card in cards) {
        expect(card.level, inInclusiveRange(1, 20), reason: card.id);
        expect(card.summary, isNotEmpty, reason: card.id);
        expect(card.keyPoints.length, greaterThanOrEqualTo(3), reason: card.id);
      }
      final levels = cards.map((c) => c.level).toList();
      expect(levels, orderedEquals([...levels]..sort()), reason: 'fiches triées par niveau');
    });

    test('searchRevisionCards cherche dans le titre, le résumé et les points clés', () {
      expect(repository.searchRevisionCards('serde').map((c) => c.id), contains('rev-serde'));
      expect(repository.searchRevisionCards('RefCell').map((c) => c.id), contains('rev-refcell'));
      expect(repository.searchRevisionCards(''), hasLength(repository.revisionCards.length));
      expect(repository.searchRevisionCards('zzz-introuvable'), isEmpty);
    });

    test('contient les 20 mini-projets, numérotés 1 à 20 dans l\'ordre', () {
      expect(repository.projects.length, 20);
      expect(repository.projects.map((p) => p.index).toList(), List.generate(20, (i) => i + 1));
    });

    test('les identifiants de projet sont uniques, et ceux des 15 projets d\'origine sont conservés', () {
      final ids = repository.projects.map((p) => p.id).toList();
      expect(ids.toSet().length, ids.length);
      for (final id in [
        'proj-01-hello-rust', 'proj-02-calculatrice', 'proj-03-convertisseur', 'proj-04-devinette',
        'proj-05-mot-de-passe', 'proj-06-gestionnaire-taches', 'proj-07-analyseur-texte',
        'proj-08-carnet-adresses', 'proj-09-json-reader', 'proj-10-explorateur-fichiers',
        'proj-11-gestion-erreurs', 'proj-12-api-simple', 'proj-13-sqlite', 'proj-14-cli-arguments',
        'proj-15-final',
      ]) {
        expect(ids, contains(id), reason: 'la progression enregistrée sous $id serait perdue');
      }
    });

    test('chaque projet est complet et suit l\'ordre du parcours', () {
      var niveauPrecedent = 0;
      for (final p in repository.projects) {
        expect(repository.levelByIndex(p.recommendedLevel), isNotNull, reason: p.id);
        expect(p.recommendedLevel, greaterThanOrEqualTo(niveauPrecedent), reason: '${p.id} est placé avant un projet plus simple');
        niveauPrecedent = p.recommendedLevel;
        expect(p.difficulty, inInclusiveRange(1, 5), reason: p.id);
        expect(p.steps.length, greaterThanOrEqualTo(5), reason: p.id);
        expect(p.hints.length, greaterThanOrEqualTo(3), reason: p.id);
        expect(p.challenges.length, greaterThanOrEqualTo(3), reason: p.id);
        expect(p.solutionCode.trim(), isNotEmpty, reason: p.id);
      }
    });

    test('lessonById retrouve une leçon connue et null pour un id inconnu', () {
      final first = repository.levels.first.allLessons.first;
      expect(repository.lessonById(first.id)?.id, first.id);
      expect(repository.lessonById('id-inexistant'), isNull);
    });

    test('nextLesson retourne la première leçon quand rien n\'est terminé', () {
      final next = repository.nextLesson(completed: const {});
      expect(next?.id, repository.levels.first.allLessons.first.id);
    });

    test('l\'aide-mémoire couvre les thèmes du parcours, sans doublon', () {
      final entries = repository.referenceEntries;
      expect(entries.length, greaterThanOrEqualTo(85));
      final ids = entries.map((e) => e.id).toList();
      expect(ids.toSet().length, ids.length, reason: 'identifiants en double');
      expect(entries.map((e) => e.title).toSet().length, entries.length, reason: 'titres en double');
      for (final e in entries) {
        expect([e.category, e.title, e.syntax, e.description, e.example], everyElement(isNotEmpty), reason: e.id);
      }
      expect(repository.referenceCategories, containsAll(['Contrôle', 'Fonctions', 'Modules', 'Structs et enums',
          'Smart pointers', 'Concurrence', 'Fichiers et système', 'Écosystème']));
      for (final category in repository.referenceCategories) {
        expect(entries.where((e) => e.category == category).length, greaterThanOrEqualTo(1), reason: category);
      }
    });

    test('searchReference filtre par mot-clé insensible à la casse', () {
      final results = repository.searchReference('hashmap');
      expect(results, isNotEmpty);
      expect(results.every((e) => e.title.toLowerCase().contains('hashmap') || e.description.toLowerCase().contains('hashmap') || e.category.toLowerCase().contains('hashmap') || e.syntax.toLowerCase().contains('hashmap')), isTrue);
    });
  });
}
