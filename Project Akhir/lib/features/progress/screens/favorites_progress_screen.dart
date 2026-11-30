import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../shared/models/vocabulary_entry.dart';
import '../../vocabulary/providers/favorites_provider.dart';
import '../../vocabulary/providers/vocabulary_provider.dart' show LoadStatus;
import '../../vocabulary/screens/word_detail_screen.dart';
import '../../vocabulary/widgets/favorite_button.dart';

class FavoritesProgressScreen extends StatelessWidget {
  const FavoritesProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 100,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Kata Favorit',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.gradientPrimary,
                ),
              ),
            ),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          SliverToBoxAdapter(
            child: _buildBody(context, favorites, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
      BuildContext context, FavoritesProvider favorites, bool isDark) {
    switch (favorites.status) {
      case LoadStatus.idle:
        return const StateMessage(
          icon: Icons.lock_outline,
          title: 'Masuk untuk melihat kata favorit',
        );
      case LoadStatus.loading:
        return const Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Center(child: CircularProgressIndicator()),
        );
      case LoadStatus.error:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StateMessage(
                icon: Icons.error_outline,
                color: AppColors.error,
                title: favorites.error ?? 'Terjadi kesalahan.',
              ),
              OutlinedButton.icon(
                onPressed: favorites.retry,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      case LoadStatus.success:
        if (favorites.items.isEmpty) {
          return const StateMessage(
            icon: Icons.favorite_border,
            title: 'Belum ada kata favorit',
            subtitle: 'Ketuk ikon hati pada sebuah kata untuk menyimpannya.',
          );
        }
        return _FavoritesList(items: favorites.items, isDark: isDark);
    }
  }
}

class _FavoritesList extends StatelessWidget {
  const _FavoritesList({required this.items, required this.isDark});
  final List<VocabularyEntry> items;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: items
            .map((entry) {
              final first =
                  entry.meanings.isEmpty ? null : entry.meanings.first;
              final example = first?.example;

              return Padding(
                padding:
                    const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) =>
                            WordDetailScreen(word: entry.word)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(entry.word,
                                    style: text.titleMedium?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700)),
                                if (entry.phonetic != null) ...[
                                  const SizedBox(height: 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm,
                                        vertical: 1),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(
                                          AppRadius.full),
                                    ),
                                    child: Text(entry.phonetic!,
                                        style: text.bodySmall?.copyWith(
                                            color: AppColors.primary)),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          FavoriteButton(entry: entry),
                        ],
                      ),
                      if (first != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        if (first.partOfSpeech.isNotEmpty)
                          Chip(
                            label: Text(first.partOfSpeech),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(first.definition, style: text.bodyMedium),
                      ],
                      if (example != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.primarySoft.withOpacity(0.5),
                            borderRadius:
                                BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                                color:
                                    AppColors.primary.withOpacity(0.15)),
                          ),
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.format_quote,
                                  size: 14, color: AppColors.primary),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  example,
                                  style: text.bodySmall?.copyWith(
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.primary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            })
            .toList(),
      ),
    );
  }
}
