import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/data/repositories/content_repository.dart';
import 'package:rustforge_academy/features/errors/presentation/error_detail_screen.dart';
import 'package:rustforge_academy/features/errors/presentation/error_list_screen.dart';

import '../support/test_hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await initTestHive();
  });

  tearDown(() async {
    await tearDownTestHive(tempDir);
  });

  testWidgets('chaque fiche d\'erreur s\'affiche en entier sans erreur sur un écran étroit', (tester) async {
    tester.view.physicalSize = const Size(360, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final error in const ContentRepository().errors) {
      await tester.pumpWidget(ProviderScope(
        key: ValueKey(error.id),
        child: MaterialApp(home: ErrorDetailScreen(errorId: error.id)),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: error.id);
      expect(find.text(error.title), findsOneWidget, reason: error.id);
    }
  });

  testWidgets('la liste filtre les erreurs par recherche et par catégorie', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ErrorListScreen())));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), 'E0499');
    await tester.pumpAndSettle();
    expect(find.text('Deux emprunts mutables en même temps'), findsOneWidget);
    expect(find.text('Types incompatibles'), findsNothing);

    await tester.enterText(find.byType(TextField), 'aucune-erreur-de-ce-nom');
    await tester.pumpAndSettle();
    expect(find.text('Aucune erreur trouvée'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    final puce = find.widgetWithText(ChoiceChip, 'Lifetimes');
    // La rangée de catégories défile horizontalement : on l'amène à l'écran.
    await tester.dragUntilVisible(puce, find.byType(ListView).first, const Offset(-150, 0));
    await tester.tap(puce);
    await tester.pumpAndSettle();
    expect(find.text('Lifetime manquante dans une signature'), findsOneWidget);
    expect(find.text('Types incompatibles'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
