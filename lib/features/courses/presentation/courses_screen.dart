import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/progress_calculator.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/models/project_item.dart';
import '../../../shared/widgets/kit.dart';
import '../../progress/presentation/progress_controller.dart';

class CoursesScreen extends ConsumerStatefulWidget {
  const CoursesScreen({super.key});

  @override
  ConsumerState<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends ConsumerState<CoursesScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cours'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Parcours'),
            Tab(text: 'Mini-projets'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [_LevelsTab(), _ProjectsTab()],
      ),
    );
  }
}

class _LevelsTab extends ConsumerWidget {
  const _LevelsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressControllerProvider);

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: content.levels.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final level = content.levels[index];
        final percent = ProgressCalculator.levelPercent(level: level, progress: progress);
        final completed = percent >= 100;
        return SectionCard(
          onTap: () => context.push('/courses/level/${level.id}'),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: completed
                      ? AppColors.success.withValues(alpha: 0.16)
                      : AppColors.copper.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: completed
                    ? const Icon(Icons.check_rounded, color: AppColors.success)
                    : Text(
                        '${level.index}',
                        style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.copper),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(level.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      level.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    LabeledProgressBar(percent: percent),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProjectsTab extends ConsumerWidget {
  const _ProjectsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressControllerProvider);

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: content.projects.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final ProjectItem project = content.projects[index];
        final done = progress.completedProjectIds.contains(project.id);
        return SectionCard(
          onTap: () => context.push('/courses/project/${project.id}'),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: done ? AppColors.success.withValues(alpha: 0.16) : AppColors.steel.withValues(alpha: 0.12),
                child: done
                    ? const Icon(Icons.check_rounded, color: AppColors.success, size: 18)
                    : Text('${project.index}', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(project.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          Icons.circle,
                          size: 7,
                          color: i < project.difficulty ? AppColors.copper : Theme.of(context).colorScheme.surfaceContainerHighest,
                        ),
                      ).expand((w) => [w, const SizedBox(width: 3)]).toList()
                        ..add(const SizedBox(width: 6))
                        ..add(Text(
                          'Niveau ${project.recommendedLevel}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        )),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        );
      },
    );
  }
}
