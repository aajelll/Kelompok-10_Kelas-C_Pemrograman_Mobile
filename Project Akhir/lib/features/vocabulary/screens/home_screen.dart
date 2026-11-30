import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../shared/models/vocabulary_entry.dart';
import '../../auth/providers/auth_provider.dart';
import '../../quiz/screens/quiz_screen.dart';
import '../../streak/providers/streak_provider.dart';
import '../providers/vocabulary_provider.dart';
import '../widgets/favorite_button.dart';
import 'word_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<VocabularyProvider>().loadDaily();
    });
  }

  void _open(Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final vocab = context.watch<VocabularyProvider>();
    final auth = context.watch<AuthProvider>();
    final streak = context.watch<StreakProvider>();
    final name = auth.displayName.split(' ').first;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Header gradient ──────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.gradientHome,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.xl),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Greeting row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_greeting()},',
                                  style: text.bodyMedium?.copyWith(
                                      color: Colors.white.withOpacity(0.85)),
                                ),
                                Text(
                                  name.isNotEmpty ? name : 'Pelajar',
                                  style: text.headlineMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                          // Streak badge
                          _StreakBadge(streak: streak),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      // Tombol Mulai Kuis
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.lg)),
                          elevation: 0,
                        ),
                        onPressed: () => _open(const QuizScreen()),
                        icon: const Icon(Icons.quiz_rounded),
                        label: const Text('Mulai Kuis Sekarang',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Vocab Hari Ini ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('📖  Kata Hari Ini', style: text.titleMedium),
                  IconButton(
                    onPressed: vocab.dailyStatus == LoadStatus.loading
                        ? null
                        : () => vocab.refreshDaily(),
                    icon: const Icon(Icons.refresh_rounded),
                    color: AppColors.primary,
                    tooltip: 'Ganti kata',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primarySoft,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
            sliver: SliverToBoxAdapter(child: _buildDaily(vocab)),
          ),
        ],
      ),
    );
  }

  Widget _buildDaily(VocabularyProvider vocab) {
    switch (vocab.dailyStatus) {
      case LoadStatus.idle:
      case LoadStatus.loading:
        return const AppCard(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      case LoadStatus.error:
        return AppCard(
          child: Column(
            children: [
              StateMessage(
                icon: Icons.error_outline,
                color: AppColors.error,
                title: vocab.dailyError ?? 'Terjadi kesalahan.',
              ),
              OutlinedButton.icon(
                onPressed: () => vocab.loadDaily(),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      case LoadStatus.success:
        final entry = vocab.dailyEntry;
        if (entry == null) {
          return const AppCard(
            child: StateMessage(
              icon: Icons.search_off,
              title: 'Kata hari ini tidak tersedia',
            ),
          );
        }
        return _VocabCard(
          entry: entry,
          onDetail: () => _open(WordDetailScreen(word: entry.word)),
        );
    }
  }
}

// ── Streak Badge ────────────────────────────────────────────────────────────

class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.streak});
  final StreakProvider streak;

  @override
  Widget build(BuildContext context) {
    final count = streak.count;
    final gradient = _gradientFor(streak.level);

    return GestureDetector(
      onTap: () => _showStreakDetail(context, streak),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          gradient: streak.isAlive ? gradient : null,
          color: streak.isAlive ? null : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          children: [
            _StreakCharacter(alive: streak.isAlive, level: streak.level, size: 28),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Gradient _gradientFor(StreakLevel level) {
    switch (level) {
      case StreakLevel.yellow: return AppColors.gradientStreak1;
      case StreakLevel.orange: return AppColors.gradientStreak2;
      case StreakLevel.red: return AppColors.gradientStreak3;
      case StreakLevel.purple: return AppColors.gradientStreak3;
    }
  }

  void _showStreakDetail(BuildContext context, StreakProvider streak) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      builder: (_) => _StreakDetailSheet(streak: streak),
    );
  }
}

class _StreakDetailSheet extends StatelessWidget {
  const _StreakDetailSheet({required this.streak});
  final StreakProvider streak;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final levels = StreakLevel.values;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _StreakCharacter(alive: streak.isAlive, level: streak.level, size: 72),
          const SizedBox(height: AppSpacing.sm),
          Text(
            streak.isAlive ? '🔥 ${streak.count} Hari Beruntun!' : 'Streak Mati 😢',
            style: text.titleLarge,
          ),
          Text(
            streak.isAlive
                ? 'Kerjakan kuis setiap hari agar streakmu tetap hidup!'
                : 'Kerjakan kuis hari ini untuk memulai streak!',
            style: text.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Level Streak', style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ...levels.map((l) => _LevelRow(level: l, current: streak.level)),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({required this.level, required this.current});
  final StreakLevel level;
  final StreakLevel current;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isActive = level.index <= current.index;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          _StreakCharacter(alive: isActive, level: level, size: 32),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(level.label,
                    style: text.titleSmall?.copyWith(
                        color: isActive ? AppColors.primary : null)),
                Text(level.description, style: text.bodySmall),
              ],
            ),
          ),
          if (isActive)
            const Icon(Icons.check_circle_rounded,
                color: AppColors.success, size: 20),
        ],
      ),
    );
  }
}

/// Karakter api dengan mata dan mulut.
class _StreakCharacter extends StatelessWidget {
  const _StreakCharacter(
      {required this.alive, required this.level, required this.size});
  final bool alive;
  final StreakLevel level;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Karakter emoji api berbeda berdasarkan level
    final emoji = alive ? _emoji() : '🩶';
    return Text(emoji, style: TextStyle(fontSize: size * 0.75));
  }

  String _emoji() {
    switch (level) {
      case StreakLevel.yellow: return '🌟';
      case StreakLevel.orange: return '🔥';
      case StreakLevel.red: return '💥';
      case StreakLevel.purple: return '⚡';
    }
  }
}

// ── Vocab Card ───────────────────────────────────────────────────────────────

class _VocabCard extends StatelessWidget {
  const _VocabCard({required this.entry, required this.onDetail});

  final VocabularyEntry entry;
  final VoidCallback onDetail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final phonetic = entry.phonetic;
    final first = entry.meanings.isEmpty ? null : entry.meanings.first;
    final example = first?.example;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      onTap: onDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Word + Favorite ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.word,
                        style: text.headlineMedium?.copyWith(
                            color: AppColors.primary)),
                    if (phonetic != null)
                      Container(
                        margin: const EdgeInsets.only(top: AppSpacing.xs),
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
                ),
              ),
              FavoriteButton(entry: entry),
            ],
          ),

          if (first != null) ...[
            const SizedBox(height: AppSpacing.md),
            // Part of speech chip
            if (first.partOfSpeech.isNotEmpty)
              Chip(
                label: Text(first.partOfSpeech),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            const SizedBox(height: AppSpacing.xs),
            Text(first.definition, style: text.bodyMedium),
          ],

          // ── Contoh kalimat ──
          if (example != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkBorder
                    : AppColors.primarySoft.withOpacity(0.5),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.15),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.format_quote,
                      size: 16, color: AppColors.primary),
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

          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onDetail,
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: const Text('Lihat detail'),
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: 0)),
            ),
          ),
        ],
      ),
    );
  }
}
