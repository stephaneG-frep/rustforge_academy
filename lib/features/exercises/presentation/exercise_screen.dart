import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/models/exercise.dart';
import '../../../shared/widgets/code_block.dart';
import '../../../shared/widgets/kit.dart';
import '../../progress/presentation/progress_controller.dart';

class ExerciseScreen extends ConsumerStatefulWidget {
  const ExerciseScreen({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  ConsumerState<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends ConsumerState<ExerciseScreen> {
  String? _selectedChoice;
  /// Ordre affiché, exprimé en index dans [Exercise.orderedLines] : deux
  /// lignes identiques (ex. deux `}`) restent ainsi distinctes.
  List<int> _order = [];
  bool _revealed = false;
  bool? _isCorrect;
  Exercise? _initedFor;

  void _initIfNeeded(Exercise exercise) {
    if (_initedFor?.id == exercise.id) return;
    _initedFor = exercise;
    _selectedChoice = null;
    _revealed = false;
    _isCorrect = null;
    if (exercise.type == ExerciseType.remettreOrdre) {
      _order = List<int>.generate(exercise.orderedLines.length, (i) => i)
        ..shuffle(Random(exercise.id.hashCode));
      // Le mélange peut retomber sur la solution : on décale alors d'un cran
      // pour ne jamais présenter un exercice déjà résolu.
      if (_order.length > 1 && _joinedOrder(exercise) == exercise.correctAnswer) {
        _order.add(_order.removeAt(0));
      }
    }
  }

  /// Lignes dans l'ordre actuellement affiché, au format de [Exercise.correctAnswer].
  String _joinedOrder(Exercise exercise) =>
      _order.map((i) => exercise.orderedLines[i]).join('|');

  bool get _isChoiceBased =>
      _initedFor!.type == ExerciseType.qcm ||
      _initedFor!.type == ExerciseType.vraiFaux ||
      _initedFor!.type == ExerciseType.choisirType;

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentRepositoryProvider);
    final exercise = content.exerciseById(widget.exerciseId);

    if (exercise == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.search_off_rounded, title: 'Exercice introuvable', message: ''),
      );
    }
    _initIfNeeded(exercise);

    return Scaffold(
      appBar: AppBar(title: Text(exercise.type.label)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          Text(exercise.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Text(exercise.prompt, style: Theme.of(context).textTheme.bodyLarge),
          if (exercise.codeSnippet != null) ...[
            const SizedBox(height: 16),
            CodeBlock(code: exercise.codeSnippet!),
          ],
          const SizedBox(height: 20),
          if (_isChoiceBased) _buildChoices(exercise),
          if (exercise.type == ExerciseType.remettreOrdre) _buildReorder(exercise),
          if (!_isChoiceBased && exercise.type != ExerciseType.remettreOrdre) _buildOpenEnded(exercise),
          if (_revealed) ...[
            const SizedBox(height: 20),
            _buildFeedback(exercise),
          ],
        ],
      ),
    );
  }

  Widget _buildChoices(Exercise exercise) {
    return Column(
      children: [
        for (final choice in exercise.choices)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ChoiceTile(
              label: choice,
              selected: _selectedChoice == choice,
              revealed: _revealed,
              isCorrectChoice: choice == exercise.correctAnswer,
              onTap: _revealed ? null : () => setState(() => _selectedChoice = choice),
            ),
          ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _revealed || _selectedChoice == null
                ? null
                : () => _submit(exercise, _selectedChoice == exercise.correctAnswer),
            child: const Text('Valider'),
          ),
        ),
      ],
    );
  }

  Widget _buildReorder(Exercise exercise) {
    return Column(
      children: [
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          onReorderItem: _revealed
              ? (_, _) {}
              : (oldIndex, newIndex) {
                  setState(() {
                    final item = _order.removeAt(oldIndex);
                    _order.insert(newIndex, item);
                  });
                },
          children: [
            for (final index in _order)
              Padding(
                key: ValueKey(index),
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.drag_handle_rounded, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(exercise.orderedLines[index], style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _revealed
                ? null
                : () => _submit(exercise, _joinedOrder(exercise) == exercise.correctAnswer),
            child: const Text('Valider l\'ordre'),
          ),
        ),
      ],
    );
  }

  Widget _buildOpenEnded(Exercise exercise) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TextField(
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Notez votre réponse ici (optionnel), puis comparez à la correction.',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _revealed ? null : () => setState(() => _revealed = true),
          icon: const Icon(Icons.visibility_rounded),
          label: const Text('Voir la correction'),
        ),
      ],
    );
  }

  void _submit(Exercise exercise, bool correct) {
    setState(() {
      _revealed = true;
      _isCorrect = correct;
    });
    ref.read(progressControllerProvider.notifier).recordExerciseResult(exercise.id, correct);
  }

  Widget _buildFeedback(Exercise exercise) {
    final isOpenEnded = !_isChoiceBased && exercise.type != ExerciseType.remettreOrdre;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isOpenEnded)
          SectionCard(
            color: (_isCorrect ?? false) ? AppColors.success.withValues(alpha: 0.1) : AppColors.danger.withValues(alpha: 0.1),
            child: Row(
              children: [
                Icon(
                  (_isCorrect ?? false) ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: (_isCorrect ?? false) ? AppColors.success : AppColors.danger,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    (_isCorrect ?? false) ? 'Bonne réponse !' : 'Ce n\'est pas ça — regardez pourquoi ci-dessous.',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Text('Réponse attendue', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(exercise.correctAnswer, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 14),
        CalloutBox(kind: CalloutKind.tip, title: 'Explication', items: [exercise.explanation]),
        const SizedBox(height: 12),
        CalloutBox(kind: CalloutKind.keyPoint, title: 'Correction détaillée', items: [exercise.detailedCorrection]),
        if (isOpenEnded) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _submit(exercise, false),
                  child: const Text('À revoir'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => _submit(exercise, true),
                  child: const Text('J\'ai réussi'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.revealed,
    required this.isCorrectChoice,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool revealed;
  final bool isCorrectChoice;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Color? borderColor;
    Color? bgColor;
    IconData? icon;
    if (revealed) {
      if (isCorrectChoice) {
        borderColor = AppColors.success;
        bgColor = AppColors.success.withValues(alpha: 0.1);
        icon = Icons.check_circle_rounded;
      } else if (selected) {
        borderColor = AppColors.danger;
        bgColor = AppColors.danger.withValues(alpha: 0.1);
        icon = Icons.cancel_rounded;
      }
    } else if (selected) {
      borderColor = AppColors.copper;
      bgColor = AppColors.copper.withValues(alpha: 0.08);
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor ?? Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor ?? Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            if (icon != null) Icon(icon, size: 18, color: borderColor),
          ],
        ),
      ),
    );
  }
}
