import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/data/repositories/content_repository.dart';
import 'package:rustforge_academy/features/courses/presentation/lesson_screen.dart';

import '../support/test_hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await initTestHive();
  });

  tearDown(() async {
    await tearDownTestHive(tempDir);
  });

  testWidgets('chaque leçon s\'affiche en entier sans erreur sur un écran étroit', (tester) async {
    // Écran étroit mais très haut : toute la leçon est construite d'un coup.
    tester.view.physicalSize = const Size(360, 20000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final level in const ContentRepository().levels) {
      for (final lesson in level.allLessons) {
        await tester.pumpWidget(ProviderScope(
          key: ValueKey(lesson.id),
          child: MaterialApp(home: LessonScreen(lessonId: lesson.id)),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: lesson.id);
        expect(find.text(lesson.title), findsWidgets, reason: lesson.id);
      }
    }
  });
}
