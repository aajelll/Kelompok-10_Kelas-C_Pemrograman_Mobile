import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../shared/models/quiz_result.dart';

class QuizDetailScreen extends StatelessWidget {
  const QuizDetailScreen({super.key, required this.result});
  final QuizResult result;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pct = result.percent;
    final headline = pct >= 80
        ? '🎉 Luar Biasa!'
        : pct >= 50
            ? '👍 Bagus Sekali!'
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
            expandedHeight: 200,
            pinned: true,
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
                              fontSize: 22,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _ScoreBubble(
                              label: '${result.score}/${result.totalQuestions}',
                              subtitle: 'Jawaban Benar'),
                          const SizedBox(width: AppSpacing.lg),
                          _ScoreBubble(
                              label: '$pct%',
                              subtitle: 'Akurasi'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),

          // ── Progress bar ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Akurasi', style: text.bodySmall),
                      Text('$pct%',
                          style: text.bodySmall?.copyWith(
                              color: color, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AppRadius.full),
                    child: LinearProgressIndicator(
                      value: pct / 100,
                      minHeight: 10,
                      backgroundColor: AppColors.border,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Rekapan Soal ──
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
            sliver: result.questions.isEmpty
                ? const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        'Detail jawaban tidak tersedia untuk kuis lama.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _QuestionCard(
                          index: i + 1,
                          word: result.questions.length > i
                              ? result.questions[i]
                              : '?',
                          options: result.options.length > i
                              ? result.options[i]
                              : const [],
                          selectedIndex: result.answers.length > i
                              ? result.answers[i]
                              : null,
                          correctIndex: result.correctIndices.length > i
                              ? result.correctIndices[i]
                              : 0,
                        ),
                      ),
                      childCount: result.questions.length,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ScoreBubble extends StatelessWidget {
  const _ScoreBubble({required this.label, required this.subtitle});
  final String label;
  final String subtitle;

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
          child: Text(
            label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(subtitle,
            style: TextStyle(
                color: Colors.white.withOpacity(0.8), fontSize: 12)),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.word,
    required this.options,
    required this.selectedIndex,
    required this.correctIndex,
  });
  final int index;
  final String word;
  final List<String> options;
  final int? selectedIndex;
  final int correctIndex;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isCorrect = selectedIndex == correctIndex;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm, vertical: 2),
                decoration: BoxDecoration(
                  color:
                      isCorrect ? AppColors.success : AppColors.error,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  'Soal $index',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                isCorrect
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                color: isCorrect ? AppColors.success : AppColors.error,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Kata: "$word"',
              style: text.titleSmall?.copyWith(
                  fontStyle: FontStyle.italic)),
          const SizedBox(height: AppSpacing.sm),
          if (options.isNotEmpty)
            ...options.asMap().entries.map((e) {
              final i = e.key;
              final opt = e.value;
              final isSelected = i == selectedIndex;
              final isCorrectOpt = i == correctIndex;

              Color bg = Colors.transparent;
              Color border = AppColors.border;
              Color textColor =
                  Theme.of(context).textTheme.bodyMedium?.color ??
                      AppColors.textPrimary;
              IconData? icon;

              if (isCorrectOpt) {
                bg = AppColors.success.withOpacity(0.1);
                border = AppColors.success;
                textColor = AppColors.success;
                icon = Icons.check_circle_outline_rounded;
              } else if (isSelected && !isCorrectOpt) {
                bg = AppColors.error.withOpacity(0.1);
                border = AppColors.error;
                textColor = AppColors.error;
                icon = Icons.cancel_outlined;
              }

              return Container(
                margin:
                    const EdgeInsets.only(bottom: AppSpacing.xs),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: bg,
                  border: Border.all(color: border),
                  borderRadius:
                      BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Text(
                      String.fromCharCode(65 + i),
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: textColor),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(opt,
                          style: TextStyle(
                              color: textColor, fontSize: 13)),
                    ),
                    if (icon != null)
                      Icon(icon, color: textColor, size: 16),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
