import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../shared/widgets/code_block.dart';
import '../../../shared/widgets/kit.dart';
import '../../progress/presentation/progress_controller.dart';

class ProjectDetailScreen extends ConsumerStatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends ConsumerState<ProjectDetailScreen> {
  bool _showSolution = false;

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressControllerProvider);
    final project = content.projectById(widget.projectId);
    if (project == null) return const NotFoundScaffold(title: 'Projet introuvable');
    final done = progress.completedProjectIds.contains(project.id);
    final level = content.levelByIndex(project.recommendedLevel);

    return Scaffold(
      appBar: AppBar(title: Text('Projet ${project.index}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(project.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              ),
              if (done) const Icon(Icons.check_circle_rounded, color: AppColors.success),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(5, (i) => Icon(
                  Icons.circle,
                  size: 8,
                  color: i < project.difficulty ? AppColors.copper : Theme.of(context).colorScheme.surfaceContainerHighest,
                )).expand((w) => [w, const SizedBox(width: 4)]).toList(),
          ),
          const SizedBox(height: 12),
          BadgeChip(
            icon: Icons.school_rounded,
            label: level == null
                ? 'Après le niveau ${project.recommendedLevel}'
                : 'Après le niveau ${level.index} · ${level.title}',
          ),
          const SizedBox(height: 18),
          Text('Objectif', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(project.objective, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 18),
          Text('Compétences utilisées', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final s in project.skills) BadgeChip(label: s)]),
          const SizedBox(height: 20),
          Text('Étapes', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (var i = 0; i < project.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(radius: 12, backgroundColor: AppColors.copper.withValues(alpha: 0.16), child: Text('${i + 1}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.copper))),
                  const SizedBox(width: 10),
                  Expanded(child: Text(project.steps[i], style: Theme.of(context).textTheme.bodyMedium)),
                ],
              ),
            ),
          const SizedBox(height: 12),
          CalloutBox(kind: CalloutKind.tip, title: 'Indices', items: project.hints),
          if (project.challenges.isNotEmpty) ...[
            const SizedBox(height: 12),
            CalloutBox(kind: CalloutKind.keyPoint, title: 'Pour aller plus loin', items: project.challenges),
          ],
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => setState(() => _showSolution = !_showSolution),
            icon: Icon(_showSolution ? Icons.visibility_off_rounded : Icons.visibility_rounded),
            label: Text(_showSolution ? 'Masquer la solution' : 'Afficher la solution'),
          ),
          if (_showSolution) ...[
            const SizedBox(height: 14),
            CodeBlock(code: project.solutionCode, caption: '${project.title} — solution'),
            const SizedBox(height: 14),
            Text('Explication', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(project.explanation, style: Theme.of(context).textTheme.bodyMedium),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: done
                  ? null
                  : () async {
                      await ref.read(progressControllerProvider.notifier).completeProject(project.id);
                    },
              icon: Icon(done ? Icons.check_rounded : Icons.flag_rounded),
              label: Text(done ? 'Projet terminé' : 'Marquer comme réalisé'),
            ),
          ),
        ],
      ),
    );
  }
}
