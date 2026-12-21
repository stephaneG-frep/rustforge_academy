import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/core/storage/hive_boxes.dart';
import 'package:rustforge_academy/data/providers/repository_providers.dart';
import 'package:rustforge_academy/data/repositories/progress_repository.dart';
import 'package:rustforge_academy/domain/models/user_progress.dart';
import 'package:rustforge_academy/data/repositories/content_repository.dart';
import 'package:rustforge_academy/features/revision/presentation/revision_screen.dart';

import '../support/test_hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await initTestHive();
  });

  tearDown(() async {
    await tearDownTestHive(tempDir);
  });

  // Ouvrir une fiche l'ajoute à l'historique : pas d'écriture Hive réelle,
  // une I/O disque ne se termine jamais dans le temps simulé de testWidgets.
  Widget ecran() => ProviderScope(
        overrides: [progressRepositoryProvider.overrideWithValue(_NoWriteProgressRepository())],
        child: const MaterialApp(home: RevisionScreen()),
      );

  testWidgets('chaque fiche de révision s\'ouvre sans erreur sur un écran étroit', (tester) async {
    tester.view.physicalSize = const Size(360, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ecran());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final card in const ContentRepository().revisionCards) {
      await tester.enterText(find.byType(TextField), card.title);
      await tester.pumpAndSettle();
      // find.text trouverait aussi le champ de recherche : on cible le titre de la fiche.
      await tester.tap(find.byWidgetPredicate((w) => w is Text && w.data == card.title));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: card.id);
      expect(find.text('• ${card.keyPoints.first}'), findsOneWidget, reason: card.id);
      expect(find.text('Niveau ${card.level}'), findsWidgets, reason: card.id);
    }
  });

  testWidgets('le filtre par niveau ne garde que les fiches du niveau choisi', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ecran());
    await tester.pumpAndSettle();

    final puce = find.widgetWithText(ChoiceChip, 'Niv. 16');
    // La rangée de niveaux défile horizontalement : on l'amène à l'écran.
    await tester.dragUntilVisible(puce, find.byType(ListView).first, const Offset(-150, 0));
    await tester.ensureVisible(puce);
    await tester.pumpAndSettle();
    await tester.tap(puce);
    await tester.pumpAndSettle();
    expect(find.text('Tests unitaires en 30 secondes'), findsOneWidget);
    expect(find.text('Ownership en 30 secondes'), findsNothing);

    await tester.enterText(find.byType(TextField), 'aucune-fiche-de-ce-nom');
    await tester.pumpAndSettle();
    expect(find.text('Aucune fiche trouvée'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _NoWriteProgressRepository extends ProgressRepository {
  _NoWriteProgressRepository() : super(HiveBoxes.progressBox);

  @override
  Future<void> save(UserProgress progress) async {}
}
