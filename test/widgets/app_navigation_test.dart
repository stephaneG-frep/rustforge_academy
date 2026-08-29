import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rustforge_academy/app.dart';
import 'package:rustforge_academy/core/router/app_router.dart';

import '../support/test_hive.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    // google_fonts récupère les polices à la demande (et les met en cache
    // localement) : on laisse le chargement réseau actif plutôt que de
    // bundler des fichiers .ttf uniquement pour les tests.
    PackageInfo.setMockInitialValues(
      appName: 'RustForge Academy',
      packageName: 'com.rustforge.rustforge_academy',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  setUp(() async {
    tempDir = await initTestHive();
    // appRouter est un singleton de module partagé par tous les tests de ce
    // fichier : on force un retour à l'accueil pour qu'aucun test ne parte
    // de la route où le précédent s'est arrêté (ex. un push non « popé »).
    appRouter.go('/home');
  });

  tearDown(() async {
    await tearDownTestHive(tempDir);
  });

  testWidgets('l\'accueil s\'affiche avec le tableau de bord', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RustForgeApp()));
    await tester.pumpAndSettle();

    expect(find.text('RustForge Academy'), findsOneWidget);
    expect(find.text('Progression globale'), findsOneWidget);
    expect(find.text('Continuer mon apprentissage'), findsOneWidget);
  });

  testWidgets('la navigation par onglets fonctionne entre les 5 sections principales', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RustForgeApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cours'));
    await tester.pumpAndSettle();
    expect(find.text('Parcours'), findsOneWidget);
    expect(find.text('Mini-projets'), findsOneWidget);

    await tester.tap(find.text('Exercices'));
    await tester.pumpAndSettle();
    expect(find.text('Exercices'), findsWidgets);

    await tester.tap(find.text('Playground'));
    await tester.pumpAndSettle();
    expect(find.text('Exécuter'), findsOneWidget);

    await tester.tap(find.text('Plus'));
    await tester.pumpAndSettle();
    expect(find.text('Révisions'), findsOneWidget);
    expect(find.text('Référence'), findsOneWidget);
    expect(find.text('Progression'), findsOneWidget);
    expect(find.text('Paramètres'), findsOneWidget);

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    expect(find.text('Progression globale'), findsOneWidget);
  });

  // Ce test déclenche une écriture réelle sur disque (Hive) via le contrôleur
  // de réglages : on isole l'interaction dans tester.runAsync() pour sortir
  // du temps « simulé » du binding de test et laisser l'I/O réelle aboutir.
  testWidgets('le changement de thème sombre dans les paramètres fonctionne', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RustForgeApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Plus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paramètres'));
    await tester.pumpAndSettle();

    expect(find.text('Thème sombre'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text('Thème sombre'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('marquer une leçon comme terminée met à jour la progression', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RustForgeApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continuer mon apprentissage'));
    await tester.pumpAndSettle();

    expect(find.text('Marquer comme terminée'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text('Marquer comme terminée'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    expect(find.text('Leçon terminée'), findsWidgets);
  });
}
