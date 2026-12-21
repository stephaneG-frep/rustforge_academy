import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/core/storage/hive_boxes.dart';
import 'package:rustforge_academy/data/providers/repository_providers.dart';
import 'package:rustforge_academy/data/repositories/content_repository.dart';
import 'package:rustforge_academy/data/repositories/progress_repository.dart';
import 'package:rustforge_academy/domain/models/exercise.dart';
import 'package:rustforge_academy/domain/models/user_progress.dart';
import 'package:rustforge_academy/features/courses/presentation/lesson_screen.dart';
import 'package:rustforge_academy/features/exercises/presentation/exercise_screen.dart';
import 'package:rustforge_academy/features/progress/presentation/progress_controller.dart';

import '../support/test_hive.dart';

void main() {
  late Directory tempDir;
  const content = ContentRepository();

  setUp(() async {
    tempDir = await initTestHive();
  });

  tearDown(() async {
    await tearDownTestHive(tempDir);
  });

  Future<ProviderContainer> pumpExercise(WidgetTester tester, String exerciseId) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    // Pas d'écriture Hive réelle : une I/O disque ne se termine jamais dans
    // le temps simulé de testWidgets.
    final container = ProviderContainer(overrides: [
      progressRepositoryProvider.overrideWithValue(_NoWriteProgressRepository()),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: ExerciseScreen(exerciseId: exerciseId)),
    ));
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('une leçon liste tous ses exercices, principal en premier', (tester) async {
    final lesson = content.levels.first.allLessons.first;
    final exercises = content.exercisesForLesson(lesson);
    expect(exercises.length, greaterThanOrEqualTo(3));
    tester.view.physicalSize = const Size(1080, 12000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(child: MaterialApp(home: LessonScreen(lessonId: lesson.id))));
    await tester.pumpAndSettle();

    expect(find.text('Exercices (${exercises.length})'), findsOneWidget);
    final positions = [for (final e in exercises) tester.getTopLeft(find.text(e.title)).dy];
    expect(positions, orderedEquals([...positions]..sort()));
  });

  testWidgets('choisir la bonne réponse d\'un QCM est validé comme réussi', (tester) async {
    final exercise = content.exerciseById('ex-l-2-1-1')!;
    expect(exercise.type, ExerciseType.qcm);
    final container = await pumpExercise(tester, exercise.id);

    await tester.tap(find.text(exercise.correctAnswer));
    await tester.pump();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();

    expect(find.text('Bonne réponse !'), findsOneWidget);
    expect(container.read(progressControllerProvider).exerciseResults[exercise.id], isTrue);
  });

  testWidgets('un exercice « remettre en ordre » avec des lignes identiques s\'affiche sans erreur',
      (tester) async {
    final exercise = content.exercises.firstWhere((e) =>
        e.type == ExerciseType.remettreOrdre &&
        e.orderedLines.toSet().length != e.orderedLines.length);
    await pumpExercise(tester, exercise.id);

    expect(tester.takeException(), isNull);
    final duplicated = exercise.orderedLines
        .firstWhere((l) => exercise.orderedLines.where((x) => x == l).length > 1);
    expect(find.text(duplicated), findsNWidgets(2));
  });
}

class _NoWriteProgressRepository extends ProgressRepository {
  _NoWriteProgressRepository() : super(HiveBoxes.progressBox);

  @override
  Future<void> save(UserProgress progress) async {}
}
