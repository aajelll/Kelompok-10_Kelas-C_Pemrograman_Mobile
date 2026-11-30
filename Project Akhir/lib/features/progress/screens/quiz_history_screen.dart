import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/extensions/datetime_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../shared/models/quiz_result.dart';
import '../../vocabulary/providers/vocabulary_provider.dart' show LoadStatus;
import '../providers/progress_provider.dart';
import 'quiz_detail_screen.dart';

class QuizHistoryScreen extends StatelessWidget {
  const QuizHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final text = Theme.of(context).textTheme;
    final lastResult = progress.lastResult;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Riwayat Kuis',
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

          // ── Summary banner ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        children: [
                          const Icon(Icons.quiz_rounded,
                              color: AppColors.primary, size: 28),
                          const SizedBox(height: AppSpacing.xs),
                          Text('${progress.completedCount}',
                              style: text.headlineMedium?.copyWith(
                                  color: AppColors.primary)),
                          Text('Total Kuis', style: text.bodySmall),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        children: [
                          const Icon(Icons.emoji_events_rounded,
                              color: Color(0xFFFFD93D), size: 28),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            lastResult == null
                                ? '-'
                                : '${lastResult.score}/${lastResult.totalQuestions}',
                            style: text.headlineMedium?.copyWith(
                                color: AppColors.primary),
                          ),
                          Text('Skor Terakhir', style: text.bodySmall),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        children: [
                          const Icon(Icons.percent_rounded,
                              color: AppColors.success, size: 28),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            lastResult == null
                                ? '-'
                                : '${lastResult.percent}%',
                            style: text.headlineMedium?.copyWith(
                                color: AppColors.primary),
                          ),
                          Text('Akurasi Terakhir',
                              style: text.bodySmall,
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── List ──
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
            sliver: _buildList(progress),
          ),
        ],
      ),
    );
  }

  Widget _buildList(ProgressProvider progress) {
    switch (progress.status) {
      case LoadStatus.idle:
        return const SliverToBoxAdapter(
          child: StateMessage(
            icon: Icons.lock_outline,
            title: 'Masuk untuk melihat riwayat',
          ),
        );
      case LoadStatus.loading:
        return const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      case LoadStatus.error:
        return SliverToBoxAdapter(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StateMessage(
                  icon: Icons.error_outline,
                  color: AppColors.error,
                  title: progress.error ?? 'Terjadi kesalahan.',
                ),
                OutlinedButton.icon(
                  onPressed: progress.retry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
      case LoadStatus.success:
        final items = progress.recent;
        if (items.isEmpty) {
          return const SliverToBoxAdapter(
            child: StateMessage(
              icon: Icons.history,
              title: 'Belum ada kuis yang diselesaikan',
              subtitle: 'Kerjakan kuis pertamamu!',
            ),
          );
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _QuizHistoryCard(result: items[i], index: i + 1),
            ),
            childCount: items.length,
          ),
        );
    }
  }
}

class _QuizHistoryCard extends StatelessWidget {
  const _QuizHistoryCard({required this.result, required this.index});
  final QuizResult result;
  final int index;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pct = result.percent;
    final color = pct >= 80
        ? AppColors.success
        : pct >= 50
            ? AppColors.warning
            : AppColors.error;

    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => QuizDetailScreen(result: result)),
      ),
      child: Row(
        children: [
          // Index bubble
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppColors.gradientPrimary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$index',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${result.score} / ${result.totalQuestions} Benar',
                  style: text.titleSmall,
                ),
                Text(result.completedAt.displayDate,
                    style: text.bodySmall),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$pct%',
                style: text.titleMedium?.copyWith(
                    color: color, fontWeight: FontWeight.w700),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary, size: 16),
            ],
          ),
        ],
      ),
    );
  }
}
