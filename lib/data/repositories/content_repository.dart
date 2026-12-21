import '../../domain/models/exercise.dart';
import '../../domain/models/lesson.dart';
import '../../domain/models/project_item.dart';
import '../../domain/models/reference_entry.dart';
import '../../domain/models/revision_card.dart';
import '../../domain/models/rust_error_entry.dart';
import '../catalogs/errors_catalog.dart';
import '../catalogs/exercises_catalog.dart';
import '../catalogs/levels_catalog.dart';
import '../catalogs/playground_examples_catalog.dart';
import '../catalogs/projects_catalog.dart';
import '../catalogs/reference_catalog.dart';
import '../catalogs/revision_catalog.dart';

/// Point d'accès unique et en lecture seule à tout le contenu pédagogique
/// de RustForge Academy (données statiques embarquées dans l'application).
///
/// Sépare clairement les données pédagogiques (catalogues Dart const/final)
/// de la couche présentation : aucun widget ne lit directement un catalogue.
class ContentRepository {
  const ContentRepository();

  List<LearningLevel> get levels => levelsCatalog;

  /// `null` si l'identifiant est inconnu (lien obsolète, URL saisie à la main).
  LearningLevel? levelById(String id) =>
      levels.where((l) => l.id == id).cast<LearningLevel?>().firstOrNull;

  /// Niveau d'index [index] (1 à 20), ou `null` s'il n'existe pas.
  LearningLevel? levelByIndex(int index) =>
      levels.where((l) => l.index == index).cast<LearningLevel?>().firstOrNull;

  Lesson? lessonById(String id) {
    for (final level in levels) {
      for (final chapter in level.chapters) {
        for (final lesson in chapter.lessons) {
          if (lesson.id == id) return lesson;
        }
      }
    }
    return null;
  }

  Chapter? chapterOfLesson(String lessonId) {
    for (final level in levels) {
      for (final chapter in level.chapters) {
        if (chapter.lessons.any((l) => l.id == lessonId)) return chapter;
      }
    }
    return null;
  }

  LearningLevel? levelOfLesson(String lessonId) {
    for (final level in levels) {
      if (level.allLessons.any((l) => l.id == lessonId)) return level;
    }
    return null;
  }

  int get totalLessonCount =>
      levels.fold(0, (sum, level) => sum + level.lessonCount);

  List<Exercise> get exercises => exercisesCatalog;

  Exercise? exerciseById(String id) =>
      exercises.where((e) => e.id == id).cast<Exercise?>().firstOrNull;

  int get totalExerciseCount => exercises.length;

  /// Tous les exercices d'une leçon : l'exercice principal
  /// ([Lesson.exerciseId]) puis les exercices d'entraînement supplémentaires.
  List<Exercise> exercisesForLesson(Lesson lesson) => [
        ?exerciseById(lesson.exerciseId),
        ...exercises.where((e) => e.lessonId == lesson.id && e.id != lesson.exerciseId),
      ];

  List<RustErrorEntry> get errors => errorsCatalog;

  RustErrorEntry? errorById(String id) =>
      errors.where((e) => e.id == id).cast<RustErrorEntry?>().firstOrNull;

  /// Catégories d'erreurs, dans l'ordre du catalogue (celui du parcours).
  List<String> get errorCategories => errors.map((e) => e.category).toSet().toList();

  /// Erreurs dont le code, le titre, le message ou la traduction contiennent
  /// [query] (insensible à la casse). Une requête vide renvoie tout.
  List<RustErrorEntry> searchErrors(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return errors;
    return errors
        .where((e) => [e.code, e.title, e.originalMessage, e.pedagogicalTranslation]
            .any((champ) => champ.toLowerCase().contains(q)))
        .toList();
  }

  /// Fiches de révision triées par niveau (ordre du catalogue conservé
  /// à niveau égal).
  List<RevisionCard> get revisionCards => _revisionCardsByLevel;

  static final List<RevisionCard> _revisionCardsByLevel = () {
    final indexed = revisionCatalog.indexed.toList()
      ..sort((a, b) {
        final byLevel = a.$2.level.compareTo(b.$2.level);
        return byLevel != 0 ? byLevel : a.$1.compareTo(b.$1);
      });
    return List<RevisionCard>.unmodifiable(indexed.map((e) => e.$2));
  }();

  List<RevisionCard> revisionCardsForLevel(int level) =>
      revisionCards.where((c) => c.level == level).toList();

  /// Recherche dans le titre, la catégorie, le résumé et les points clés.
  List<RevisionCard> searchRevisionCards(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return revisionCards;
    return revisionCards
        .where((c) => [c.title, c.category, c.summary, ...c.keyPoints]
            .any((champ) => champ.toLowerCase().contains(q)))
        .toList();
  }

  List<ReferenceEntry> get referenceEntries => referenceCatalog;

  List<String> get referenceCategories =>
      referenceEntries.map((e) => e.category).toSet().toList()..sort();

  List<ProjectItem> get projects => projectsCatalog;

  ProjectItem? projectById(String id) =>
      projects.where((p) => p.id == id).cast<ProjectItem?>().firstOrNull;

  List<PlaygroundExample> get playgroundExamples => playgroundExamplesCatalog;

  /// Retourne la prochaine leçon non terminée après [afterLessonId], ou la
  /// toute première leçon du parcours si [afterLessonId] est nul.
  Lesson? nextLesson({String? afterLessonId, required Set<String> completed}) {
    final all = levels.expand((l) => l.allLessons).toList();
    if (afterLessonId != null) {
      final index = all.indexWhere((l) => l.id == afterLessonId);
      if (index != -1 && index + 1 < all.length) {
        for (var i = index + 1; i < all.length; i++) {
          if (!completed.contains(all[i].id)) return all[i];
        }
      }
    }
    for (final lesson in all) {
      if (!completed.contains(lesson.id)) return lesson;
    }
    return all.isEmpty ? null : all.last;
  }

  /// Recherche simple, insensible à la casse, dans l'aide-mémoire.
  List<ReferenceEntry> searchReference(String query) {
    if (query.trim().isEmpty) return referenceEntries;
    final q = query.toLowerCase();
    return referenceEntries
        .where((e) =>
            e.title.toLowerCase().contains(q) ||
            e.description.toLowerCase().contains(q) ||
            e.category.toLowerCase().contains(q) ||
            e.syntax.toLowerCase().contains(q))
        .toList();
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
