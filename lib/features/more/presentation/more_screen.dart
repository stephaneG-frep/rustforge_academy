import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/kit.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        icon: Icons.style_rounded,
        title: 'Révisions',
        subtitle: 'Fiches rapides, favoris et historique',
        color: AppColors.info,
        route: '/more/revision',
      ),
      (
        icon: Icons.menu_book_rounded,
        title: 'Référence',
        subtitle: 'Aide-mémoire Rust consultable',
        color: AppColors.copper,
        route: '/more/reference',
      ),
      (
        icon: Icons.bug_report_rounded,
        title: 'Explique-moi cette erreur',
        subtitle: 'Comprendre les messages du compilateur',
        color: AppColors.danger,
        route: '/more/errors',
      ),
      (
        icon: Icons.bar_chart_rounded,
        title: 'Progression',
        subtitle: 'Votre parcours, vos grades, vos statistiques',
        color: AppColors.success,
        route: '/more/progress',
      ),
      (
        icon: Icons.settings_rounded,
        title: 'Paramètres',
        subtitle: 'Thème, taille du texte, données',
        color: AppColors.steel,
        route: '/more/settings',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Plus')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = items[index];
          return SectionCard(
            onTap: () => context.push(item.route),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon, color: item.color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text(item.subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          );
        },
      ),
    );
  }
}
