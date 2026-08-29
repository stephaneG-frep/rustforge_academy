import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/core/utils/progress_calculator.dart';
import 'package:rustforge_academy/domain/models/lesson.dart';
import 'package:rustforge_academy/domain/models/user_progress.dart';

Lesson _lesson(String id, String chapterId) => Lesson(
      id: id,
      chapterId: chapterId,
      title: 'Titre $id',
      objective: 'Objectif',
      estimatedMinutes: 5,
      introduction: 'Intro',
      explanation: const ['Explication'],
      analogy: 'Analogie',
      codeExample: const CodeExample(code: 'fn main() {}'),
      keyPoints: const ['Point'],
      warnings: const ['Attention'],
      commonMistakes: const ['Erreur'],
      devTip: 'Conseil',
      exerciseId: 'ex-$id',
      correction: 'Correction',
      summary: 'Résumé',
    );

void main() {
  final chapter = Chapter(
    id: 'c1',
    levelId: 'niveau-test',
    title: 'Chapitre test',
    description: 'Description',
    lessons: [_lesson('l1', 'c1'), _lesson('l2', 'c1'), _lesson('l3', 'c1'), _lesson('l4', 'c1')],
  );
  final level = LearningLevel(
    id: 'niveau-test',
    index: 1,
    title: 'Niveau test',
    subtitle: 'Sous-titre',
    chapters: [chapter],
  );

  group('ProgressCalculator', () {
    test('globalPercent est 0 sans progression', () {
      final percent = ProgressCalculator.globalPercent(levels: [level], progress: const UserProgress());
      expect(percent, 0);
    });

    test('globalPercent reflète les leçons terminées', () {
      final progress = const UserProgress().copyWith(completedLessonIds: {'l1', 'l2'});
      final percent = ProgressCalculator.globalPercent(levels: [level], progress: progress);
      expect(percent, 50);
    });

    test('levelPercent est 100 quand toutes les leçons du niveau sont terminées', () {
      final progress = const UserProgress().copyWith(completedLessonIds: {'l1', 'l2', 'l3', 'l4'});
      expect(ProgressCalculator.levelPercent(level: level, progress: progress), 100);
      expect(ProgressCalculator.isLevelCompleted(level: level, progress: progress), isTrue);
    });

    test('isLevelCompleted est faux tant qu\'il manque une leçon', () {
      final progress = const UserProgress().copyWith(completedLessonIds: {'l1', 'l2', 'l3'});
      expect(ProgressCalculator.isLevelCompleted(level: level, progress: progress), isFalse);
    });
  });

  group('RustGrade', () {
    test('fromPercent retourne Apprenti à 0%', () {
      expect(RustGrade.fromPercent(0), RustGrade.apprenti);
    });

    test('fromPercent retourne Maître Rust au-delà du seuil', () {
      expect(RustGrade.fromPercent(90), RustGrade.maitre);
    });

    test('fromPercent respecte les paliers intermédiaires', () {
      expect(RustGrade.fromPercent(25), RustGrade.forgeron);
      expect(RustGrade.fromPercent(45), RustGrade.artisan);
      expect(RustGrade.fromPercent(70), RustGrade.ingenieur);
    });
  });
}
