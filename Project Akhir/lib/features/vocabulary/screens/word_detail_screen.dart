import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../shared/models/result.dart';
import '../../../shared/models/vocabulary_entry.dart';
import '../providers/vocabulary_provider.dart';
import '../widgets/favorite_button.dart';

class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({super.key, required this.word});
  final String word;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  LoadStatus _status = LoadStatus.loading;
  VocabularyEntry? _entry;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _status = LoadStatus.loading;
      _error = null;
    });
    final res = await context.read<VocabularyProvider>().fetchDetail(widget.word);
    if (!mounted) return;
    setState(() {
      switch (res) {
        case Success<VocabularyEntry>(:final data):
          _status = LoadStatus.success;
          _entry = data;
        case Failure<VocabularyEntry>(:final message):
          _status = LoadStatus.error;
          _error = message;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.word,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700),
              ),
              background: Container(
                color: AppColors.primary,
              ),
            ),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          SliverToBoxAdapter(child: _buildBody(isDark)),
        ],
      ),
    );
  }

  Widget _buildBody(bool isDark) {
    if (_status == LoadStatus.loading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final entry = _entry;
    if (_status == LoadStatus.error || entry == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StateMessage(
                icon: Icons.error_outline,
                color: AppColors.error,
                title: _error ?? 'Terjadi kesalahan.',
              ),
              OutlinedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return _DetailContent(entry: entry, isDark: isDark);
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.entry, required this.isDark});
  final VocabularyEntry entry;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final phonetic = entry.phonetic;

    // Kumpulkan semua sinonim dan contoh kalimat dari seluruh meanings
    final synonyms = <String>[];
    final examples = <String>[];
    for (final m in entry.meanings) {
      if (m.example != null && m.example!.isNotEmpty) {
        examples.add(m.example!);
      }
      synonyms.addAll(m.synonyms);
    }

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header Card ──
          AppCard(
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
                              style: text.headlineMedium?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800)),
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
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    FavoriteButton(entry: entry),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Makna-makna ──
          ..._meaningSection(context, text),

          // ── Contoh Kalimat (maks 3) ──
          if (examples.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Contoh Kalimat', style: text.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            ...examples.take(3).toList().asMap().entries.map((e) =>
                _ExampleTile(index: e.key + 1, text: e.value, isDark: isDark)),
          ],

          // ── Sinonim ──
          if (synonyms.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Sinonim', style: text.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: synonyms
                  .take(10)
                  .map((s) => ActionChip(
                        label: Text(s),
                        onPressed: () {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => WordDetailScreen(word: s)));
                        },
                      ))
                  .toList(),
            ),
          ],

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  List<Widget> _meaningSection(BuildContext context, TextTheme text) {
    final definitions = <String>[];
    for (final m in entry.meanings) {
      final def = m.definition.trim();
      if (def.isNotEmpty && !definitions.contains(def)) {
        definitions.add(def);
      }
    }
    if (definitions.isEmpty) return const [];

    return [
      Text('Makna', style: text.titleMedium),
      const SizedBox(height: AppSpacing.sm),
      ...definitions.take(3).map(
            (def) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm + 4),
                child: Text(def, style: text.bodyMedium),
              ),
            ),
          ),
    ];
  }
}

class _ExampleTile extends StatelessWidget {
  const _ExampleTile(
      {required this.index, required this.text, required this.isDark});
  final int index;
  final String text;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm + 4),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBorder
            : AppColors.primarySoft.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Text('$index',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: theme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
