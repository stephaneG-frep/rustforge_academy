import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/core/storage/hive_boxes.dart';
import 'package:rustforge_academy/data/repositories/progress_repository.dart';
import 'package:rustforge_academy/domain/models/user_progress.dart';

import '../support/test_hive.dart';

void main() {
  late Directory tempDir;
  late ProgressRepository repository;

  setUp(() async {
    tempDir = await initTestHive();
    repository = ProgressRepository(HiveBoxes.progressBox);
  });

  tearDown(() async {
    await tearDownTestHive(tempDir);
  });

  group('ProgressRepository — persistance locale', () {
    test('load() retourne une progression vide par défaut', () {
      final progress = repository.load();
      expect(progress.completedLessonIds, isEmpty);
      expect(progress.exerciseResults, isEmpty);
      expect(progress.streakDays, 0);
    });

    test('save() puis load() restitue fidèlement toutes les données', () async {
      final progress = const UserProgress().copyWith(
        completedLessonIds: {'l-1-1-1', 'l-1-1-2'},
        exerciseResults: {'ex-1': true, 'ex-2': false},
        favoriteRevisionIds: {'rev-ownership'},
        favoriteReferenceIds: {'ref-let'},
        completedProjectIds: {'proj-01-hello-rust'},
        revisionHistory: ['rev-ownership', 'rev-borrowing'],
        lastLessonId: 'l-1-1-2',
        streakDays: 3,
        lastActiveDay: '2026-08-28',
      );

      await repository.save(progress);
      final reloaded = repository.load();

      expect(reloaded.completedLessonIds, {'l-1-1-1', 'l-1-1-2'});
      expect(reloaded.exerciseResults, {'ex-1': true, 'ex-2': false});
      expect(reloaded.favoriteRevisionIds, {'rev-ownership'});
      expect(reloaded.favoriteReferenceIds, {'ref-let'});
      expect(reloaded.completedProjectIds, {'proj-01-hello-rust'});
      expect(reloaded.revisionHistory, ['rev-ownership', 'rev-borrowing']);
      expect(reloaded.lastLessonId, 'l-1-1-2');
      expect(reloaded.streakDays, 3);
      expect(reloaded.lastActiveDay, '2026-08-28');
    });

    test('clear() efface toutes les données persistées', () async {
      await repository.save(const UserProgress().copyWith(completedLessonIds: {'l-1-1-1'}));
      await repository.clear();
      final reloaded = repository.load();
      expect(reloaded.completedLessonIds, isEmpty);
    });
  });
}
