import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../shared/models/vocabulary_entry.dart';
import '../providers/vocabulary_provider.dart';
import '../widgets/favorite_button.dart';
import 'word_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Live search saat teks berubah
    _controller.addListener(_onChanged);
  }

  void _onChanged() {
    _debounce?.cancel();
    final q = _controller.text;
    if (q.isEmpty) {
      context.read<VocabularyProvider>().clearSearch();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) {
        context.read<VocabularyProvider>().search(q);
      }
    });
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    context.read<VocabularyProvider>().clearSearch();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.removeListener(_onChanged);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vocab = context.watch<VocabularyProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Search bar ──
            Container(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Cari Kata',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _controller,
                    focusNode: _focus,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (q) {
                      _debounce?.cancel();
                      context.read<VocabularyProvider>().search(q);
                    },
                    decoration: InputDecoration(
                      hintText: 'Ketik kata bahasa Inggris…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _controller.text.isNotEmpty
                          ? IconButton(
                              onPressed: _clear,
                              icon: const Icon(Icons.clear_rounded),
                              tooltip: 'Hapus',
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),

            // ── Hasil ──
            Expanded(child: _buildResult(vocab, isDark)),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(VocabularyProvider vocab, bool isDark) {
    switch (vocab.searchStatus) {
      case LoadStatus.idle:
        return const StateMessage(
          icon: Icons.menu_book_outlined,
          title: 'Mulai mencari kata',
          subtitle: 'Ketik huruf pertama untuk melihat kata yang tersedia.',
        );
      case LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case LoadStatus.error:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StateMessage(
                icon: Icons.search_off_rounded,
                color: AppColors.error,
                title: vocab.searchError ?? 'Terjadi kesalahan.',
              ),
              OutlinedButton.icon(
                onPressed: () => vocab.search(vocab.query),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      case LoadStatus.success:
        final results = vocab.searchResults;
        if (results.isEmpty) {
          return const StateMessage(
            icon: Icons.search_off,
            title: 'Tidak ada hasil',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xl),
          itemCount: results.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, i) =>
              _SearchCard(entry: results[i], isDark: isDark),
        );
    }
  }
}

class _SearchCard extends StatelessWidget {
  const _SearchCard({required this.entry, required this.isDark});
  final VocabularyEntry entry;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final phonetic = entry.phonetic;
    final first = entry.meanings.isEmpty ? null : entry.meanings.first;
    final example = first?.example;

    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => WordDetailScreen(word: entry.word)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.word,
                        style: text.titleMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                    if (phonetic != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius:
                              BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(phonetic,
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
            const SizedBox(height: AppSpacing.sm),
            if (first.partOfSpeech.isNotEmpty)
              Chip(
                label: Text(first.partOfSpeech),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                borderRadius: BorderRadius.circular(AppRadius.md),
                border:
                    Border.all(color: AppColors.primary.withOpacity(0.15)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.format_quote,
                      size: 14, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(example,
                        style: text.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: AppColors.primary)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Lihat detail →',
              style: text.bodySmall?.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
