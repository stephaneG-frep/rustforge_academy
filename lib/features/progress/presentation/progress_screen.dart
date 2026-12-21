import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/progress_calculator.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/models/user_progress.dart';
import '../../../shared/widgets/kit.dart';
import 'progress_controller.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressControllerProvider);
    final levels = content.levels;
    final globalPercent = ProgressCalculator.globalPercent(levels: levels, progress: progress);
    final grade = RustGrade.fromPercent(globalPercent);

    return Scaffold(
      appBar: AppBar(title: const Text('Progression')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _GradeBadge(grade: grade),
                const SizedBox(height: 14),
                Text(grade.label, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('${globalPercent.round()}% du parcours complet', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 14),
                LabeledProgressBar(percent: globalPercent),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.05,
            children: [
              StatTile(label: 'Leçons terminées', value: '${progress.completedLessonIds.length}/${content.totalLessonCount}', icon: Icons.school_rounded),
              StatTile(label: 'Exercices réussis', value: '${progress.exercisesSucceededCount}/${content.totalExerciseCount}', icon: Icons.check_circle_rounded, color: AppColors.success),
              StatTile(label: 'Favoris', value: '${progress.favoriteRevisionIds.length + progress.favoriteReferenceIds.length}', icon: Icons.star_rounded, color: AppColors.warning),
              StatTile(label: 'Projets réalisés', value: '${progress.completedProjectIds.length}/${content.projects.length}', icon: Icons.flag_rounded, color: AppColors.info),
            ],
          ),
          const SizedBox(height: 20),
          Text('Progression par niveau', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          SectionCard(
            child: SizedBox(
              height: 220,
              child: BarChart(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 150),
                BarChartData(
                  maxY: 100,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= levels.length) return const SizedBox.shrink();
                          if (index % 2 != 0) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text('${index + 1}', style: const TextStyle(fontSize: 10)),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < levels.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: ProgressCalculator.levelPercent(level: levels[i], progress: progress),
                            color: AppColors.copper,
                            width: 10,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GradeBadge extends StatelessWidget {
  const _GradeBadge({required this.grade});
  final RustGrade grade;

  @override
  Widget build(BuildContext context) {
    final color = switch (grade) {
      RustGrade.apprenti => AppColors.gradeApprenti,
      RustGrade.forgeron => AppColors.gradeForgeron,
      RustGrade.artisan => AppColors.gradeArtisan,
      RustGrade.ingenieur => AppColors.gradeIngenieur,
      RustGrade.maitre => AppColors.gradeMaitre,
    };
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color.withValues(alpha: 0.9), color.withValues(alpha: 0.5)]),
      ),
      child: const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 34),
    );
  }
}
