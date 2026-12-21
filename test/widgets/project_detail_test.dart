import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/data/repositories/content_repository.dart';
import 'package:rustforge_academy/features/courses/presentation/project_detail_screen.dart';

import '../support/test_hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await initTestHive();
  });

  tearDown(() async {
    await tearDownTestHive(tempDir);
  });

  testWidgets('chaque projet s\'affiche sans erreur sur un petit écran, solution comprise', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final project in const ContentRepository().projects) {
      await tester.pumpWidget(ProviderScope(
        key: ValueKey(project.id),
        child: MaterialApp(home: ProjectDetailScreen(projectId: project.id)),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: project.id);
      expect(find.textContaining('Après le niveau ${project.recommendedLevel}'), findsOneWidget, reason: project.id);

      await tester.scrollUntilVisible(find.text('Afficher la solution'), 300);
      expect(find.text('Pour aller plus loin'), findsOneWidget, reason: project.id);
      await tester.tap(find.text('Afficher la solution'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '${project.id} (solution)');
    }
  });
}
