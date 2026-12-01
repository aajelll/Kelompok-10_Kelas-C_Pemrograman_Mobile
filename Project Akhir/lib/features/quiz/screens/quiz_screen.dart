import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/state_message.dart';
import '../providers/quiz_provider.dart';
import 'quiz_result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _started = true);
      context.read<QuizProvider>().start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();

    if (_started && quiz.phase == QuizPhase.finished) {
      return const QuizResultScreen();
    }

    final Widget body;
    if (!_started) {
      body = const _LoadingView();
    } else {
      switch (quiz.phase) {
        case QuizPhase.inProgress:
          body = _QuestionView(quiz: quiz);
        case QuizPhase.error:
          body = _ErrorView(message: quiz.error, onRetry: quiz.start);
        case QuizPhase.idle:
        case QuizPhase.loading:
        case QuizPhase.finished:
          body = const _LoadingView();
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kuis Kosakata'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        elevation: 0,
      ),
      body: SafeArea(child: body),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: AppSpacing.md),
          Text('Menyiapkan soal…',
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: StateMessage(
            icon: Icons.error_outline,
            title: 'Kuis belum bisa dimuat',
            subtitle: message,
            color: AppColors.error,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba lagi'),
          ),
        ),
      ],
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({required this.quiz});
  final QuizProvider quiz;

  @override
  Widget build(BuildContext context) {
    final question = quiz.currentQuestion;
    if (question == null) return const _LoadingView();

    final text = Theme.of(context).textTheme;
    final selected = quiz.selectedIndex;
    final answered = quiz.isAnswered;
    final number = quiz.currentIndex + 1;
    final total = quiz.totalQuestions;
    final isCorrect = answered && selected == question.correctIndex;

    return Column(
      children: [
        // ── Progress header ──
        Container(
          color: AppColors.primary,
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Soal $number dari $total',
                      style: text.bodySmall
                          ?.copyWith(color: Colors.white.withOpacity(0.85))),
                  Text('${quiz.score} Benar',
                      style: text.bodySmall?.copyWith(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.full),
                child: LinearProgressIndicator(
                  value: number / total,
                  minHeight: 8,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),

        // ── Soal ──
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Apa arti kata berikut?', style: text.bodySmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(question.word,
                        style: text.headlineMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < question.options.length; i++) ...[
                _OptionTile(
                  letter: String.fromCharCode(65 + i),
                  label: question.options[i],
                  state: _stateFor(i, question.correctIndex, selected),
                  onTap: answered ? null : () => quiz.select(i),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (answered)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: isCorrect ? AppColors.success : AppColors.error,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: isCorrect ? AppColors.success : AppColors.error,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          isCorrect
                              ? 'Pilihan Tepat! Bagus sekali!'
                              : 'Pilihan Kurang tepat. Jawaban benar ditandai hijau.',
                          style: text.bodyMedium?.copyWith(
                            color: isCorrect ? AppColors.success : AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // ── Tombol lanjut ──
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: ElevatedButton(
            onPressed: answered ? () => quiz.next() : null,
            child: Text(
              quiz.isLastQuestion ? 'Lihat Hasil' : 'Lanjut →',
            ),
          ),
        ),
      ],
    );
  }

  _OptionState _stateFor(int index, int correctIndex, int? selected) {
    if (selected == null) return _OptionState.idle;
    if (index == correctIndex) return _OptionState.correct;
    if (index == selected) return _OptionState.wrong;
    return _OptionState.dimmed;
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String label;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    var border = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    var fill = isDark ? AppColors.darkCard : AppColors.surface;
    var accent = AppColors.primary;
    IconData? icon;
    var borderWidth = 1.0;

    if (state == _OptionState.correct) {
      border = AppColors.success;
      fill = const Color(0xFFDCFCE7);
      accent = AppColors.success;
      icon = Icons.check_circle_rounded;
      borderWidth = 2;
    } else if (state == _OptionState.wrong) {
      border = AppColors.error;
      fill = const Color(0xFFFEE2E2);
      accent = AppColors.error;
      icon = Icons.cancel_rounded;
      borderWidth = 2;
    } else if (state == _OptionState.dimmed) {
      accent = AppColors.textSecondary;
    }

    final dimmed = state == _OptionState.dimmed;

    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        splashColor: AppColors.primary.withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: border, width: borderWidth),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Text(letter,
                    style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    label,
                    style: text.bodyMedium?.copyWith(
                      color: dimmed ? AppColors.textSecondary : null,
                    ),
                  ),
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(icon, color: accent, size: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
