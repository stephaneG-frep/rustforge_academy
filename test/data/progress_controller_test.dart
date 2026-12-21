import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/features/progress/presentation/progress_controller.dart';

import '../support/test_hive.dart';

void main() {
  late Directory tempDir;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await initTestHive();
    container = ProviderContainer();
  });

  tearDown(() async {
    container.dispose();
    await tearDownTestHive(tempDir);
  });

  ProgressController controller() => container.read(progressControllerProvider.notifier);

  test('un échec après une réussite ne l\'efface pas', () async {
    await controller().recordExerciseResult('ex-1', true);
    await controller().recordExerciseResult('ex-1', false);
    expect(container.read(progressControllerProvider).exerciseResults['ex-1'], isTrue);
    expect(container.read(progressControllerProvider).exercisesSucceededCount, 1);
  });

  test('une réussite après un échec est bien enregistrée', () async {
    await controller().recordExerciseResult('ex-1', false);
    expect(container.read(progressControllerProvider).exerciseResults['ex-1'], isFalse);
    await controller().recordExerciseResult('ex-1', true);
    expect(container.read(progressControllerProvider).exerciseResults['ex-1'], isTrue);
  });

  test('une série rompue repart de 1 à la prochaine activité', () async {
    container.read(progressControllerProvider.notifier).state =
        container.read(progressControllerProvider).copyWith(streakDays: 12, lastActiveDay: '2000-01-01');
    await controller().completeLesson('l-1-1-1');
    expect(container.read(progressControllerProvider).streakDays, 1);
  });
}
