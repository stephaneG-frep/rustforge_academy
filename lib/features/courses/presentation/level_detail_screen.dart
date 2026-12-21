import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../shared/widgets/kit.dart';
import '../../progress/presentation/progress_controller.dart';

class LevelDetailScreen extends ConsumerWidget {
  const LevelDetailScreen({super.key, required this.levelId});

  final String levelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressControllerProvider);
    final level = content.levelById(levelId);
    if (level == null) return const NotFoundScaffold(title: 'Niveau introuvable');

    return Scaffold(
      appBar: AppBar(title: Text('Niveau ${level.index}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(level.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(level.subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 20),
          for (final chapter in level.chapters) ...[
            Text(chapter.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(chapter.description, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 10),
            for (final lesson in chapter.lessons) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SectionCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => context.push('/courses/lesson/${lesson.id}'),
                  child: Row(
                    children: [
                      Icon(
                        progress.completedLessonIds.contains(lesson.id)
                            ? Icons.check_circle_rounded
                            : Icons.play_circle_outline_rounded,
                        color: progress.completedLessonIds.contains(lesson.id) ? AppColors.success : AppColors.copper,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(lesson.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            Text('${lesson.estimatedMinutes} min', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}
