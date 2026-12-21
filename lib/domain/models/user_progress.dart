import 'package:flutter/foundation.dart';

/// Les grades de progression de RustForge Academy, du débutant à l'expert.
enum RustGrade {
  apprenti('Apprenti', 0),
  forgeron('Forgeron', 20),
  artisan('Artisan', 40),
  ingenieur('Ingénieur Rust', 65),
  maitre('Maître Rust', 88);

  const RustGrade(this.label, this.minPercent);
  final String label;
  final int minPercent;

  static RustGrade fromPercent(double percent) {
    RustGrade current = RustGrade.apprenti;
    for (final grade in RustGrade.values) {
      if (percent >= grade.minPercent) current = grade;
    }
    return current;
  }
}

/// État de progression de l'utilisateur, chargé depuis Hive et exposé
/// en lecture seule aux widgets via Riverpod.
@immutable
class UserProgress {
  const UserProgress({
    this.completedLessonIds = const {},
    this.exerciseResults = const {},
    this.favoriteRevisionIds = const {},
    this.favoriteReferenceIds = const {},
    this.completedProjectIds = const {},
    this.revisionHistory = const [],
    this.lastLessonId,
    this.streakDays = 0,
    this.lastActiveDay,
  });

  final Set<String> completedLessonIds;

  /// id exercice -> a été réussi au moins une fois.
  final Map<String, bool> exerciseResults;
  final Set<String> favoriteRevisionIds;
  final Set<String> favoriteReferenceIds;
  final Set<String> completedProjectIds;

  /// Historique des fiches de révision consultées, plus récent en premier.
  final List<String> revisionHistory;
  final String? lastLessonId;
  final int streakDays;

  /// Jour ISO (yyyy-MM-dd) de la dernière activité, pour calculer la série.
  final String? lastActiveDay;

  int get exercisesSucceededCount =>
      exerciseResults.values.where((v) => v).length;

  /// Série de jours d'activité encore en cours à la date [now] : la série
  /// stockée n'est valable que si la dernière activité date d'aujourd'hui ou
  /// d'hier, sinon elle est rompue et vaut 0.
  int currentStreak(DateTime now) {
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (lastActiveDay == isoDay(now) || lastActiveDay == isoDay(yesterday)) {
      return streakDays;
    }
    return 0;
  }

  /// Jour au format ISO `yyyy-MM-dd` (heure locale).
  static String isoDay(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  UserProgress copyWith({
    Set<String>? completedLessonIds,
    Map<String, bool>? exerciseResults,
    Set<String>? favoriteRevisionIds,
    Set<String>? favoriteReferenceIds,
    Set<String>? completedProjectIds,
    List<String>? revisionHistory,
    String? lastLessonId,
    int? streakDays,
    String? lastActiveDay,
  }) {
    return UserProgress(
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      exerciseResults: exerciseResults ?? this.exerciseResults,
      favoriteRevisionIds: favoriteRevisionIds ?? this.favoriteRevisionIds,
      favoriteReferenceIds:
          favoriteReferenceIds ?? this.favoriteReferenceIds,
      completedProjectIds: completedProjectIds ?? this.completedProjectIds,
      revisionHistory: revisionHistory ?? this.revisionHistory,
      lastLessonId: lastLessonId ?? this.lastLessonId,
      streakDays: streakDays ?? this.streakDays,
      lastActiveDay: lastActiveDay ?? this.lastActiveDay,
    );
  }
}
