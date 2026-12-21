import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/models/revision_card.dart';
import '../../../shared/widgets/kit.dart';
import '../../progress/presentation/progress_controller.dart';

class RevisionScreen extends ConsumerStatefulWidget {
  const RevisionScreen({super.key});

  @override
  ConsumerState<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends ConsumerState<RevisionScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Révisions'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'Toutes'), Tab(text: 'Favoris'), Tab(text: 'Historique')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [_AllCards(), _FavoriteCards(), _HistoryCards()],
      ),
    );
  }
}

class _AllCards extends ConsumerStatefulWidget {
  const _AllCards();

  @override
  ConsumerState<_AllCards> createState() => _AllCardsState();
}

class _AllCardsState extends ConsumerState<_AllCards> {
  final _searchController = TextEditingController();
  int? _level;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentRepositoryProvider);
    final levels = {for (final card in content.revisionCards) card.level}.toList()..sort();

    var cards = content.searchRevisionCards(_searchController.text);
    if (_level != null) {
      cards = cards.where((c) => c.level == _level).toList();
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Rechercher (ex. lifetime, Vec, tests...)',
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
                label: const Text('Tous'),
                selected: _level == null,
                onSelected: (_) => setState(() => _level = null),
              ),
              for (final level in levels)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: Text('Niv. $level'),
                    selected: _level == level,
                    onSelected: (_) => setState(() => _level = level),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: cards.isEmpty
              ? const EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Aucune fiche trouvée',
                  message: 'Essayez un autre mot-clé ou un autre niveau.',
                )
              : _CardList(cards: cards),
        ),
      ],
    );
  }
}

class _FavoriteCards extends ConsumerWidget {
  const _FavoriteCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressControllerProvider);
    final favorites = content.revisionCards.where((c) => progress.favoriteRevisionIds.contains(c.id)).toList();
    if (favorites.isEmpty) {
      return const EmptyState(
        icon: Icons.star_border_rounded,
        title: 'Aucun favori',
        message: 'Appuyez sur l\'étoile d\'une fiche pour la retrouver ici rapidement.',
      );
    }
    return _CardList(cards: favorites);
  }
}

class _HistoryCards extends ConsumerWidget {
  const _HistoryCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressControllerProvider);
    final history = [
      for (final id in progress.revisionHistory)
        ...content.revisionCards.where((c) => c.id == id),
    ];
    if (history.isEmpty) {
      return const EmptyState(
        icon: Icons.history_rounded,
        title: 'Aucun historique',
        message: 'Les fiches consultées récemment apparaîtront ici.',
      );
    }
    return _CardList(cards: history);
  }
}

class _CardList extends StatelessWidget {
  const _CardList({required this.cards});
  final List<RevisionCard> cards;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: cards.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _RevisionCardTile(key: ValueKey(cards[index].id), card: cards[index]),
    );
  }
}

class _RevisionCardTile extends ConsumerStatefulWidget {
  const _RevisionCardTile({super.key, required this.card});
  final RevisionCard card;

  @override
  ConsumerState<_RevisionCardTile> createState() => _RevisionCardTileState();
}

class _RevisionCardTileState extends ConsumerState<_RevisionCardTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressControllerProvider);
    final isFavorite = progress.favoriteRevisionIds.contains(widget.card.id);

    return SectionCard(
      onTap: () {
        setState(() => _expanded = !_expanded);
        if (_expanded) {
          ref.read(progressControllerProvider.notifier).recordRevisionView(widget.card.id);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        BadgeChip(label: 'Niveau ${widget.card.level}', color: AppColors.info, icon: Icons.school_rounded),
                        BadgeChip(label: widget.card.category),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(widget.card.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(isFavorite ? Icons.star_rounded : Icons.star_border_rounded, color: isFavorite ? AppColors.warning : null),
                onPressed: () => ref.read(progressControllerProvider.notifier).toggleFavoriteRevision(widget.card.id),
              ),
            ],
          ),
          Text(widget.card.summary, style: Theme.of(context).textTheme.bodySmall),
          if (_expanded) ...[
            const SizedBox(height: 12),
            for (final point in widget.card.keyPoints)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $point', style: Theme.of(context).textTheme.bodySmall),
              ),
            if (widget.card.miniExample != null) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(widget.card.miniExample!, style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 12)),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
