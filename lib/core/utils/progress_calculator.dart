import '../../domain/models/lesson.dart';
import '../../domain/models/user_progress.dart';

/// Calcule les indicateurs de progression affichés dans l'application.
abstract final class ProgressCalculator {
  static double globalPercent({
    required List<LearningLevel> levels,
    required UserProgress progress,
  }) {
    final total = levels.fold<int>(0, (sum, l) => sum + l.lessonCount);
    if (total == 0) return 0;
    return (progress.completedLessonIds.length / total) * 100;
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
    return level.allLessons.every((l) => progress.completedLessonIds.contains(l.id));
  }
}
