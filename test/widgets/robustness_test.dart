import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/core/theme/app_theme.dart';
import 'package:rustforge_academy/features/courses/presentation/level_detail_screen.dart';
import 'package:rustforge_academy/features/courses/presentation/project_detail_screen.dart';
import 'package:rustforge_academy/features/errors/presentation/error_detail_screen.dart';

import '../support/test_hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await initTestHive();
  });

  tearDown(() async {
    await tearDownTestHive(tempDir);
  });

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp(home: screen)));
    await tester.pumpAndSettle();
  }

  group('un identifiant inconnu affiche « introuvable » au lieu de planter', () {
    testWidgets('niveau', (tester) async {
      await pump(tester, const LevelDetailScreen(levelId: 'niveau-inexistant'));
      expect(tester.takeException(), isNull);
      expect(find.text('Niveau introuvable'), findsOneWidget);
    });

    testWidgets('erreur du compilateur', (tester) async {
      await pump(tester, const ErrorDetailScreen(errorId: 'erreur-inexistante'));
      expect(tester.takeException(), isNull);
      expect(find.text('Erreur introuvable'), findsOneWidget);
    });

    testWidgets('projet', (tester) async {
      await pump(tester, const ProjectDetailScreen(projectId: 'projet-inexistant'));
      expect(tester.takeException(), isNull);
      expect(find.text('Projet introuvable'), findsOneWidget);
    });
  });

  test('désactiver les animations supprime les transitions de page', () {
    final animated = AppTheme.light().pageTransitionsTheme.builders;
    final still = AppTheme.light(animationsEnabled: false).pageTransitionsTheme.builders;
    expect(animated[TargetPlatform.android], isA<FadeForwardsPageTransitionsBuilder>());
    for (final platform in TargetPlatform.values) {
      expect(still[platform], isNotNull, reason: '$platform');
      expect(still[platform], isNot(isA<FadeForwardsPageTransitionsBuilder>()), reason: '$platform');
    }
  });

  test('les polices embarquées sont utilisées (aucun téléchargement)', () {
    final theme = AppTheme.light();
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Manrope');
  });
}
