import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/repository_providers.dart';
import '../../../data/repositories/progress_repository.dart';
import '../../../domain/models/user_progress.dart';

final progressControllerProvider =
    NotifierProvider<ProgressController, UserProgress>(ProgressController.new);

/// Gère l'état de progression de l'utilisateur et le persiste dans Hive
/// à chaque modification.
class ProgressController extends Notifier<UserProgress> {
  late final ProgressRepository _repository;

  @override
  UserProgress build() {
    _repository = ref.read(progressRepositoryProvider);
    return _repository.load();
  }

  Future<void> _persist() => _repository.save(state);

  Future<void> completeLesson(String lessonId) async {
    if (state.completedLessonIds.contains(lessonId)) {
      state = state.copyWith(lastLessonId: lessonId);
      await _persist();
      return;
    }
    state = state.copyWith(
      completedLessonIds: {...state.completedLessonIds, lessonId},
      lastLessonId: lessonId,
    );
    _bumpStreak();
    await _persist();
  }

  Future<void> setLastLesson(String lessonId) async {
    state = state.copyWith(lastLessonId: lessonId);
    await _persist();
  }

  Future<void> recordExerciseResult(String exerciseId, bool success) async {
    state = state.copyWith(
      exerciseResults: {...state.exerciseResults, exerciseId: success},
    );
    if (success) _bumpStreak();
    await _persist();
  }

  Future<void> toggleFavoriteRevision(String cardId) async {
    final set = {...state.favoriteRevisionIds};
    if (!set.add(cardId)) set.remove(cardId);
    state = state.copyWith(favoriteRevisionIds: set);
    await _persist();
  }

  Future<void> toggleFavoriteReference(String entryId) async {
    final set = {...state.favoriteReferenceIds};
    if (!set.add(entryId)) set.remove(entryId);
    state = state.copyWith(favoriteReferenceIds: set);
    await _persist();
  }

  Future<void> recordRevisionView(String cardId) async {
    final history = [cardId, ...state.revisionHistory.where((id) => id != cardId)];
    state = state.copyWith(
      revisionHistory: history.take(50).toList(),
    );
    await _persist();
  }

  Future<void> completeProject(String projectId) async {
    state = state.copyWith(
      completedProjectIds: {...state.completedProjectIds, projectId},
    );
    await _persist();
  }

  void _bumpStreak() {
    final today = DateTime.now();
    final todayIso = _isoDay(today);
    if (state.lastActiveDay == todayIso) return;

    final yesterday = today.subtract(const Duration(days: 1));
    final wasYesterday = state.lastActiveDay == _isoDay(yesterday);
    state = state.copyWith(
      streakDays: wasYesterday ? state.streakDays + 1 : 1,
      lastActiveDay: todayIso,
    );
  }

  String _isoDay(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> resetProgress() async {
    await _repository.clear();
    state = const UserProgress();
  }
}
