import '../../../domain/models/exercise.dart';

/// Construit un exercice « remettre en ordre » dont la réponse est déduite
/// des lignes elles-mêmes : impossible de désynchroniser [Exercise.orderedLines]
/// et [Exercise.correctAnswer].
Exercise remettreEnOrdre({
  required String id,
  required String levelId,
  required String lessonId,
  required String title,
  required String prompt,
  required List<String> lines,
  required String explanation,
  required String detailedCorrection,
}) {
  return Exercise(
    id: id,
    type: ExerciseType.remettreOrdre,
    levelId: levelId,
    lessonId: lessonId,
    title: title,
    prompt: prompt,
    orderedLines: lines,
    correctAnswer: lines.join('|'),
    explanation: explanation,
    detailedCorrection: detailedCorrection,
  );
}
