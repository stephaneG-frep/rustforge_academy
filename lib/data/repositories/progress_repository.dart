import 'package:hive_ce/hive.dart';

import '../../domain/models/user_progress.dart';

/// Persiste et restaure la [UserProgress] dans la boîte Hive `progress`.
///
/// Les collections sont stockées sous forme de listes/maps primitives afin
/// de ne dépendre d'aucun générateur de code (pas de TypeAdapter custom).
class ProgressRepository {
  ProgressRepository(this._box);

  final Box<dynamic> _box;

  static const _kCompletedLessons = 'completedLessonIds';
  static const _kExerciseResults = 'exerciseResults';
  static const _kFavoriteRevisions = 'favoriteRevisionIds';
  static const _kFavoriteReferences = 'favoriteReferenceIds';
  static const _kCompletedProjects = 'completedProjectIds';
  static const _kRevisionHistory = 'revisionHistory';
  static const _kLastLesson = 'lastLessonId';
  static const _kStreakDays = 'streakDays';
  static const _kLastActiveDay = 'lastActiveDay';

  UserProgress load() {
    return UserProgress(
      completedLessonIds:
          _readStringSet(_kCompletedLessons),
      exerciseResults: _readBoolMap(_kExerciseResults),
      favoriteRevisionIds: _readStringSet(_kFavoriteRevisions),
      favoriteReferenceIds: _readStringSet(_kFavoriteReferences),
      completedProjectIds: _readStringSet(_kCompletedProjects),
      revisionHistory: _readStringList(_kRevisionHistory),
      lastLessonId: _box.get(_kLastLesson) as String?,
      streakDays: (_box.get(_kStreakDays) as int?) ?? 0,
      lastActiveDay: _box.get(_kLastActiveDay) as String?,
    );
  }

  Future<void> save(UserProgress progress) async {
    await _box.putAll({
      _kCompletedLessons: progress.completedLessonIds.toList(),
      _kExerciseResults: Map<String, dynamic>.from(progress.exerciseResults),
      _kFavoriteRevisions: progress.favoriteRevisionIds.toList(),
      _kFavoriteReferences: progress.favoriteReferenceIds.toList(),
      _kCompletedProjects: progress.completedProjectIds.toList(),
      _kRevisionHistory: progress.revisionHistory,
      _kLastLesson: progress.lastLessonId,
      _kStreakDays: progress.streakDays,
      _kLastActiveDay: progress.lastActiveDay,
    });
  }

  Future<void> clear() async {
    await _box.clear();
  }

  Set<String> _readStringSet(String key) {
    final raw = _box.get(key) as List<dynamic>?;
    return raw?.map((e) => e as String).toSet() ?? <String>{};
  }

  List<String> _readStringList(String key) {
    final raw = _box.get(key) as List<dynamic>?;
    return raw?.map((e) => e as String).toList() ?? <String>[];
  }

  Map<String, bool> _readBoolMap(String key) {
    final raw = _box.get(key) as Map<dynamic, dynamic>?;
    if (raw == null) return <String, bool>{};
    return raw.map((k, v) => MapEntry(k as String, v as bool));
  }
}
