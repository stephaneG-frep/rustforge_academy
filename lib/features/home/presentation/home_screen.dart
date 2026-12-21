import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/progress_calculator.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/models/lesson.dart';
import '../../../domain/models/user_progress.dart';
import '../../../shared/widgets/forge_logo.dart';
import '../../../shared/widgets/kit.dart';
import '../../progress/presentation/progress_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressControllerProvider);
    final levels = content.levels;

    final globalPercent = ProgressCalculator.globalPercent(levels: levels, progress: progress);
    final grade = RustGrade.fromPercent(globalPercent);
    final nextLesson = content.nextLesson(
      afterLessonId: progress.lastLessonId,
      completed: progress.completedLessonIds,
    );
    final completedProjectsCount = progress.completedProjectIds.length;
    final streak = progress.currentStreak(DateTime.now());

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    const ForgeLogo(size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RustForge Academy',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            grade.label,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.copper,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (streak > 0)
                      BadgeChip(
                        label: '$streak j',
                        icon: Icons.local_fire_department_rounded,
                        color: AppColors.ember,
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              sliver: SliverToBoxAdapter(
                child: SectionCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Progression globale',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${globalPercent.round()}%',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.copper,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LabeledProgressBar(percent: globalPercent),
                      const SizedBox(height: 18),
                      if (nextLesson != null) ...[
                        Text(
                          progress.lastLessonId == null ? 'Commencer par' : 'Reprendre',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          nextLesson.title,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => context.push('/courses/lesson/${nextLesson.id}'),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('Continuer mon apprentissage'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                delegate: SliverChildListDelegate([
                  StatTile(
                    label: 'Leçons terminées',
                    value: '${progress.completedLessonIds.length}/${content.totalLessonCount}',
                    icon: Icons.school_rounded,
                    color: AppColors.copper,
                  ),
                  StatTile(
                    label: 'Exercices réussis',
                    value: '${progress.exercisesSucceededCount}/${content.totalExerciseCount}',
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                  ),
                  StatTile(
                    label: 'Défis (mini-projets)',
                    value: '$completedProjectsCount/${content.projects.length}',
                    icon: Icons.flag_rounded,
                    color: AppColors.info,
                  ),
                  StatTile(
                    label: 'Niveau actuel',
                    value: '${_currentLevelIndex(levels: levels, progress: progress)}/20',
                    icon: Icons.trending_up_rounded,
                    color: AppColors.warning,
                  ),
                ]),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Raccourcis',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _ShortcutCard(
                            icon: Icons.style_rounded,
                            label: 'Révisions',
                            color: AppColors.info,
                            onTap: () => context.push('/more/revision'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ShortcutCard(
                            icon: Icons.terminal_rounded,
                            label: 'Playground',
                            color: AppColors.ember,
                            onTap: () => context.go('/playground'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _currentLevelIndex({
    required List<LearningLevel> levels,
    required UserProgress progress,
  }) {
    for (final level in levels) {
      final done = ProgressCalculator.isLevelCompleted(level: level, progress: progress);
      if (!done) return level.index;
    }
    return 20;
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          ),
          const Icon(Icons.chevron_right_rounded, size: 18),
        ],
      ),
    );
  }
}
