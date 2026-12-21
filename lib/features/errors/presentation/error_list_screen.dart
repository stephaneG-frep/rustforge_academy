import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../shared/widgets/kit.dart';

class ErrorListScreen extends ConsumerStatefulWidget {
  const ErrorListScreen({super.key});

  @override
  ConsumerState<ErrorListScreen> createState() => _ErrorListScreenState();
}

class _ErrorListScreenState extends ConsumerState<ErrorListScreen> {
  final _searchController = TextEditingController();
  String? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentRepositoryProvider);

    var errors = content.searchErrors(_searchController.text);
    if (_category != null) {
      errors = errors.where((e) => e.category == _category).toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Explique-moi cette erreur')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Code ou message (ex. E0382, borrow, unwrap...)',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                ChoiceChip(
                  label: const Text('Toutes'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final category in content.errorCategories)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: errors.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Aucune erreur trouvée',
                    message: 'Essayez le code (E0382) ou un mot du message (borrow, moved...).',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: errors.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final error = errors[index];
                      return SectionCard(
                        onTap: () => context.push('/more/errors/${error.id}'),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      BadgeChip(label: error.code, color: AppColors.danger, icon: Icons.bug_report_rounded),
                                      Text(error.category, style: Theme.of(context).textTheme.labelSmall),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    error.title,
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    error.originalMessage,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 12),
                                  ),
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
