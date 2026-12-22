import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/data/repositories/content_repository.dart';
import 'package:rustforge_academy/features/reference/presentation/reference_screen.dart';

import '../support/test_hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await initTestHive();
  });

  tearDown(() async {
    await tearDownTestHive(tempDir);
  });

  testWidgets('chaque entrée de l\'aide-mémoire s\'affiche sans erreur sur un écran étroit', (tester) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ReferenceScreen())));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final entry in const ContentRepository().referenceEntries) {
      // Le champ de recherche tient sur une ligne : on cherche la première ligne de la syntaxe.
      await tester.enterText(find.byType(TextField), entry.syntax.split('\n').first);
      await tester.pumpAndSettle();
      final exemple = find.text(entry.example);
      await tester.scrollUntilVisible(exemple, 300, scrollable: find.byType(Scrollable).last);
      expect(tester.takeException(), isNull, reason: entry.id);
      expect(exemple, findsWidgets, reason: entry.id);
    }
  });
}
