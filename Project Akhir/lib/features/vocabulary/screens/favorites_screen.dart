import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_message.dart';
import '../providers/favorites_provider.dart';
import '../providers/vocabulary_provider.dart' show LoadStatus;
import '../widgets/word_card.dart';
import 'word_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  /// Kata yang kartunya sedang dibuka (menampilkan Example).
  final Set<String> _expanded = {};

  void _toggle(String key) {
    setState(() {
      if (!_expanded.add(key)) _expanded.remove(key);
    });
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'Kata Favorit'),
            Expanded(child: _buildBody(favorites)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(FavoritesProvider favorites) {
    switch (favorites.status) {
      case LoadStatus.idle:
        return const StateMessage(
          icon: Icons.lock_outline_rounded,
          title: 'Masuk untuk melihat kata favorit',
        );
      case LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case LoadStatus.error:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StateMessage(
                icon: Icons.error_outline_rounded,
                color: AppColors.error,
                title: favorites.error ?? 'Terjadi kesalahan.',
              ),
              OutlinedButton.icon(
                onPressed: favorites.retry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      case LoadStatus.success:
        final items = favorites.items;
        if (items.isEmpty) {
          return const StateMessage(
            icon: Icons.star_border_rounded,
            title: 'Belum ada kata favorit',
            subtitle: 'Ketuk ikon bintang pada sebuah kata untuk menyimpannya.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          itemCount: items.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, i) {
            final entry = items[i];
            final key = entry.word.toLowerCase();

            return WordCard(
              entry: entry,
              showExample: _expanded.contains(key),
              onTap: () => _toggle(key),
              onOpenDetail: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => WordDetailScreen(word: entry.word),
                ),
              ),
            );
          },
        );
    }
  }
}