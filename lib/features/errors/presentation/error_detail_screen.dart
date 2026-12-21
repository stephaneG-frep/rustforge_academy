import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../shared/widgets/code_block.dart';
import '../../../shared/widgets/kit.dart';

class ErrorDetailScreen extends ConsumerWidget {
  const ErrorDetailScreen({super.key, required this.errorId});

  final String errorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final error = content.errorById(errorId);
    if (error == null) return const NotFoundScaffold(title: 'Erreur introuvable');

    return Scaffold(
      appBar: AppBar(title: const Text('Erreur expliquée')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              BadgeChip(label: error.code, color: AppColors.danger, icon: Icons.bug_report_rounded),
              BadgeChip(label: error.category),
            ],
          ),
          const SizedBox(height: 10),
          Text(error.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(error.originalMessage, style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 13)),
          ),
          const SizedBox(height: 18),
          Text('En clair', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(error.pedagogicalTranslation, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 18),
          Text('Pourquoi ça arrive', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(error.cause, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 18),
          Text('Exemple qui déclenche l\'erreur', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          CodeBlock(code: error.wrongExample, caption: 'Incorrect'),
          const SizedBox(height: 18),
          CalloutBox(kind: CalloutKind.tip, title: 'Comment corriger', items: [error.fix]),
          const SizedBox(height: 18),
          Text('Version corrigée', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          CodeBlock(code: error.correctExample, caption: 'Correct'),
          const SizedBox(height: 18),
          Text('Explication visuelle', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(error.visualExplanation, style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 12.5, height: 1.5)),
          ),
        ],
      ),
    );
  }
}
