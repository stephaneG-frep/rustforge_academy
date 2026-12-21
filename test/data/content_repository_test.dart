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

    test('niveaux 1 à 15 : au moins 3 exercices par leçon, de formats tous différents', () {
      for (final level in repository.levels.take(15)) {
        for (final lesson in level.allLessons) {
          final exercises = repository.exercisesForLesson(lesson);
          expect(exercises.length, greaterThanOrEqualTo(3), reason: lesson.id);
          expect(exercises.first.id, lesson.exerciseId, reason: '${lesson.id} : l\'exercice principal vient en premier');
          final types = exercises.map((e) => e.type).toList();
          expect(types.toSet().length, types.length, reason: '${lesson.id} : formats en double $types');
        }
      }
    });

    test('contient les 8 entrées de la bibliothèque d\'erreurs attendues', () {
      expect(repository.errors.length, greaterThanOrEqualTo(8));
    });

    test('contient au moins 15 fiches de révision', () {
      expect(repository.revisionCards.length, greaterThanOrEqualTo(15));
    });

    test('contient les 15 mini-projets, numérotés 1 à 15', () {
      expect(repository.projects.length, 15);
      final indices = repository.projects.map((p) => p.index).toList()..sort();
      expect(indices, List.generate(15, (i) => i + 1));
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

    test('searchReference filtre par mot-clé insensible à la casse', () {
      final results = repository.searchReference('hashmap');
      expect(results, isNotEmpty);
      expect(results.every((e) => e.title.toLowerCase().contains('hashmap') || e.description.toLowerCase().contains('hashmap') || e.category.toLowerCase().contains('hashmap') || e.syntax.toLowerCase().contains('hashmap')), isTrue);
    });
  });
}
