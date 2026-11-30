import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/state_message.dart';
import '../providers/quiz_provider.dart';

class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final result = quiz.result;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hasil Kuis')),
        body: const StateMessage(
          icon: Icons.info_outline,
          title: 'Belum ada hasil kuis',
        ),
      );
    }

    final pct = result.percent;
    final headline = pct >= 80
        ? '🎉 Luar Biasa!'
        : pct >= 50
            ? '👍 Bagus!'
            : '💪 Terus Berlatih!';
    final color = pct >= 80
        ? AppColors.success
        : pct >= 50
            ? AppColors.warning
            : AppColors.error;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.gradientPrimary,
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: AppSpacing.lg),
                      Text(headline,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Bubble(
                              label: '${result.score}/${result.totalQuestions}',
                              sub: 'Benar',
                              icon: Icons.check_circle_rounded,
                              iconColor: AppColors.success),
                          const SizedBox(width: AppSpacing.lg),
                          _Bubble(
                              label: '$pct%',
                              sub: 'Akurasi',
                              icon: Icons.percent_rounded,
                              iconColor: color),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            backgroundColor: AppColors.primary,
          ),

          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: LinearProgressIndicator(
                    value: pct / 100,
                    minHeight: 12,
                    backgroundColor: AppColors.border,
                    color: color,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Status simpan
                _SaveStatusView(quiz: quiz),
                const SizedBox(height: AppSpacing.lg),

                // Tombol aksi
                ElevatedButton.icon(
                  onPressed: () => quiz.start(),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Ulangi Kuis'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52)),
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Kembali ke Beranda'),
                ),
                const SizedBox(height: AppSpacing.xl),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.label,
    required this.sub,
    required this.icon,
    required this.iconColor,
  });
  final String label;
  final String sub;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(height: 2),
              Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(sub,
            style: TextStyle(
                color: Colors.white.withOpacity(0.8), fontSize: 12)),
      ],
    );
  }
}

class _SaveStatusView extends StatelessWidget {
  const _SaveStatusView({required this.quiz});
  final QuizProvider quiz;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    switch (quiz.saveStatus) {
      case SaveStatus.idle:
      case SaveStatus.saving:
        return AppCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(width: AppSpacing.sm),
              Text('Menyimpan hasil...', style: text.bodySmall),
            ],
          ),
        );
      case SaveStatus.saved:
        return AppCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.success, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text('Hasil tersimpan ✓', style: text.bodySmall),
            ],
          ),
        );
      case SaveStatus.error:
        return AppCard(
          child: Column(
            children: [
              Text(
                quiz.saveError ?? 'Hasil belum tersimpan.',
                style: text.bodySmall?.copyWith(color: AppColors.error),
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: () => quiz.retrySave(),
                child: const Text('Coba simpan lagi'),
              ),
            ],
          ),
        );
    }
  }
}
