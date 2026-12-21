import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../shared/widgets/code_block.dart';
import '../../../shared/widgets/kit.dart';
import '../../progress/presentation/progress_controller.dart';

class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressControllerProvider);
    final lesson = content.lessonById(lessonId);

    if (lesson == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Leçon introuvable',
          message: 'Cette leçon n\'existe pas ou plus.',
        ),
      );
    }

    final level = content.levelOfLesson(lessonId);
    final exercises = content.exercisesForLesson(lesson);
    final isCompleted = progress.completedLessonIds.contains(lessonId);

    return Scaffold(
      appBar: AppBar(
        title: Text(level != null ? 'Niveau ${level.index}' : 'Leçon'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              BadgeChip(label: '${lesson.estimatedMinutes} min', icon: Icons.schedule_rounded),
              if (isCompleted) const BadgeChip(label: 'Terminée', icon: Icons.check_rounded, color: AppColors.success),
            ],
          ),
          const SizedBox(height: 12),
          Text(lesson.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            lesson.objective,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
          ),
          const SizedBox(height: 20),

          Text(lesson.introduction, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 20),

          _SectionTitle('Explication'),
          for (final paragraph in lesson.explanation)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(paragraph, style: Theme.of(context).textTheme.bodyMedium),
            ),
          const SizedBox(height: 8),

          _SectionTitle('Analogie'),
          SectionCard(
            color: AppColors.copper.withValues(alpha: 0.08),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.psychology_alt_rounded, color: AppColors.copper),
                const SizedBox(width: 10),
                Expanded(child: Text(lesson.analogy, style: Theme.of(context).textTheme.bodyMedium)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          _SectionTitle('Exemple'),
          CodeBlock(
            code: lesson.codeExample.code,
            caption: lesson.codeExample.caption,
          ),
          if (lesson.codeExample.lineNotes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final note in lesson.codeExample.lineNotes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.copper.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('L${note.line}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.copper)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(note.explanation, style: Theme.of(context).textTheme.bodySmall)),
                      ],
                    ),
                  ),
              ],
            ),
          ],

          if (lesson.diagram != null) ...[
            const SizedBox(height: 20),
            _SectionTitle('Schéma'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                lesson.diagram!,
                style: const TextStyle(fontFamily: 'JetBrains Mono', height: 1.5, fontSize: 12.5),
              ),
            ),
          ],

          const SizedBox(height: 20),
          CalloutBox(kind: CalloutKind.keyPoint, title: 'À retenir', items: lesson.keyPoints),
          const SizedBox(height: 12),
          CalloutBox(kind: CalloutKind.warning, title: 'Attention', items: lesson.warnings),
          const SizedBox(height: 12),
          CalloutBox(kind: CalloutKind.mistake, title: 'Erreurs courantes', items: lesson.commonMistakes),
          const SizedBox(height: 12),
          CalloutBox(kind: CalloutKind.tip, title: 'Conseil de développeur', items: [lesson.devTip]),

          const SizedBox(height: 24),
          _SectionTitle(exercises.length > 1 ? 'Exercices (${exercises.length})' : 'Exercice'),
          for (final exercise in exercises)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SectionCard(
                onTap: () => context.push('/exercises/${exercise.id}'),
                child: Row(
                  children: [
                    Icon(
                      progress.exerciseResults[exercise.id] == true
                          ? Icons.check_circle_rounded
                          : Icons.fitness_center_rounded,
                      color: progress.exerciseResults[exercise.id] == true
                          ? AppColors.success
                          : AppColors.copper,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise.title,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            exercise.type.label,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 20),
          _SectionTitle('Mini résumé'),
          Text(lesson.summary, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () async {
              await ref.read(progressControllerProvider.notifier).completeLesson(lessonId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Leçon marquée comme terminée !')),
                );
              }
            },
            icon: Icon(isCompleted ? Icons.check_rounded : Icons.done_all_rounded),
            label: Text(isCompleted ? 'Leçon terminée' : 'Marquer comme terminée'),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}
