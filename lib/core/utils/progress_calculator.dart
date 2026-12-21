import '../../domain/models/lesson.dart';
import '../../domain/models/user_progress.dart';

/// Calcule les indicateurs de progression affichés dans l'application.
abstract final class ProgressCalculator {
  static double globalPercent({
    required List<LearningLevel> levels,
    required UserProgress progress,
  }) {
    final lessons = levels.expand((l) => l.allLessons).toList();
    if (lessons.isEmpty) return 0;
    // On ne compte que les leçons qui existent encore : un identifiant
    // stocké puis renommé/supprimé ne doit pas fausser (ni dépasser) 100 %.
    final done = lessons
        .where((l) => progress.completedLessonIds.contains(l.id))
        .length;
    return (done / lessons.length) * 100;
  }

  static double levelPercent({
    required LearningLevel level,
    required UserProgress progress,
  }) {
    if (level.lessonCount == 0) return 0;
    final done = level.allLessons
        .where((l) => progress.completedLessonIds.contains(l.id))
        .length;
    return (done / level.lessonCount) * 100;
  }

  static bool isLevelCompleted({
    required LearningLevel level,
    required UserProgress progress,
  }) {
    final lessons = level.allLessons;
    return lessons.isNotEmpty &&
        lessons.every((l) => progress.completedLessonIds.contains(l.id));
  }
}
