import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/models/exercise.dart';
import '../../../shared/widgets/kit.dart';
import '../../progress/presentation/progress_controller.dart';

class ExercisesScreen extends ConsumerStatefulWidget {
  const ExercisesScreen({super.key});

  @override
  ConsumerState<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends ConsumerState<ExercisesScreen> {
  ExerciseType? _filter;

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressControllerProvider);
    final exercises = content.exercises.where((e) => _filter == null || e.type == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Exercices')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChip(label: 'Tous', selected: _filter == null, onTap: () => setState(() => _filter = null)),
                for (final type in ExerciseType.values)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _FilterChip(
                      label: type.label,
                      selected: _filter == type,
                      onTap: () => setState(() => _filter = type),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: exercises.isEmpty
                ? const EmptyState(icon: Icons.filter_alt_off_rounded, title: 'Aucun exercice', message: 'Essayez un autre filtre.')
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: exercises.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final exercise = exercises[index];
                      final result = progress.exerciseResults[exercise.id];
                      return SectionCard(
                        onTap: () => context.push('/exercises/${exercise.id}'),
                        child: Row(
                          children: [
                            Icon(
                              result == null
                                  ? Icons.circle_outlined
                                  : (result ? Icons.check_circle_rounded : Icons.cancel_rounded),
                              color: result == null
                                  ? Theme.of(context).colorScheme.outlineVariant
                                  : (result ? AppColors.success : AppColors.danger),
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(exercise.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  BadgeChip(label: exercise.type.label),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.copper.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: selected ? AppColors.copper : null,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}
