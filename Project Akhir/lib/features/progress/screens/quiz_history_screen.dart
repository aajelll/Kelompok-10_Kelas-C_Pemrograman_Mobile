import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/extensions/datetime_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../shared/models/quiz_result.dart';
import '../../quiz/screens/quiz_screen.dart';
import '../../vocabulary/providers/vocabulary_provider.dart' show LoadStatus;
import '../providers/progress_provider.dart';

/// Halaman "Kuis Selesai": statistik dan riwayat semua kuis.
class QuizHistoryScreen extends StatelessWidget {
  const QuizHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final last = progress.lastResult;
    final ready = progress.status == LoadStatus.success;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const PageHeader(title: 'Kuis Selesai'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          icon: Icons.task_alt_rounded,
                          label: 'Kuis Selesai',
                          value: ready ? '${progress.completedCount}' : '-',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatCard(
                          icon: Icons.emoji_events_rounded,
                          label: 'Skor Terakhir',
                          value: last == null
                              ? '-'
                              : '${last.score} / ${last.totalQuestions}',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(child: _buildBody(progress)),
              ],
            ),
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.lg,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const QuizScreen()),
                ),
                child: const Text('Mulai Kuis'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ProgressProvider progress) {
    switch (progress.status) {
      case LoadStatus.idle:
        return const StateMessage(
          icon: Icons.lock_outline_rounded,
          title: 'Masuk untuk melihat riwayat kuis',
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
                title: progress.error ?? 'Terjadi kesalahan.',
              ),
              OutlinedButton.icon(
                onPressed: progress.retry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      case LoadStatus.success:
        final items = progress.history;
        if (items.isEmpty) {
          return const StateMessage(
            icon: Icons.history_rounded,
            title: 'Belum ada riwayat',
            subtitle: 'Selesaikan kuis sekarang untuk terus meningkatkan kemampuanmu!',
          );
        }
        return ListView.separated(
          // Ruang di bawah agar kartu terakhir tidak tertutup tombol melayang.
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            112,
          ),
          itemCount: items.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, i) => _HistoryCard(result: items[i]),
        );
    }
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.result});

  final QuizResult result;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final percent = result.totalQuestions == 0
        ? 0
        : (result.score * 100 / result.totalQuestions).round();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${result.score} / ${result.totalQuestions}',
                  style: text.headlineMedium,
                ),
              ),
              Text(
                '$percent%',
                style: text.titleMedium?.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(result.completedAt.displayDate, style: text.bodySmall),
        ],
      ),
    );
  }
}