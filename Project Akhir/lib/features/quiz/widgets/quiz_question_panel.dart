import 'package:flutter/material.dart';

import '../../../core/extensions/string_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/highlighted_text.dart';
import '../../../core/widgets/inset_box.dart';
import '../../../shared/models/vocabulary_entry.dart';

/// Tampilan satu soal beserta pembahasannya. Dipakai di kuis yang berjalan
/// ([onSelect] diisi) dan di tinjauan riwayat ([onSelect] null).
class QuizQuestionPanel extends StatelessWidget {
  const QuizQuestionPanel({
    super.key,
    required this.word,
    required this.options,
    required this.optionWords,
    required this.optionPhonetics,
    required this.correctIndex,
    required this.selectedIndex,
    this.onSelect,
    this.entry,
    this.entryLoading = false,
    this.entryError,
    this.onRetryEntry,
  });

  final String word;
  final List<String> options;
  final List<String> optionWords;
  final List<String?> optionPhonetics;
  final int correctIndex;

  /// Null atau negatif berarti belum dijawab.
  final int? selectedIndex;

  final ValueChanged<int>? onSelect;

  /// Detail kata yang benar; ditampilkan setelah soal dijawab.
  final VocabularyEntry? entry;
  final bool entryLoading;
  final String? entryError;
  final VoidCallback? onRetryEntry;

  bool get _answered => selectedIndex != null && selectedIndex! >= 0;
  bool get _isCorrect => _answered && selectedIndex == correctIndex;

  _OptionState _stateOf(int i) {
    if (!_answered) return _OptionState.neutral;
    if (i == correctIndex) return _OptionState.correct;
    if (i == selectedIndex) return _OptionState.wrong;
    return _OptionState.dimmed;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final chosen = _answered ? selectedIndex! : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Apa arti kata ini?', style: text.bodyMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(word.capitalized, style: text.headlineSmall),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _OptionTile(
                    label: String.fromCharCode(65 + i), // A, B, C, D
                    text: options[i],
                    state: _stateOf(i),
                    onTap: (onSelect == null || _answered)
                        ? null
                        : () => onSelect!(i),
                  ),
                ),
              if (_answered) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _isCorrect ? 'Yay benar!' : 'Kurang tepat nih',
                  style: text.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _isCorrect ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (chosen != null && !_isCorrect && chosen < optionWords.length) ...[
          const SizedBox(height: AppSpacing.md),
          _WrongChoiceBox(
            definition: options[chosen],
            word: optionWords[chosen],
            phonetic: optionPhonetics[chosen],
          ),
        ],
        if (_answered) ...[
          const SizedBox(height: AppSpacing.lg),
          _WordDetail(
            entry: entry,
            loading: entryLoading,
            error: entryError,
            onRetry: onRetryEntry,
          ),
        ],
      ],
    );
  }
}

enum _OptionState { neutral, correct, wrong, dimmed }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String label;
  final String text;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _OptionState.correct => AppColors.success,
      _OptionState.wrong => AppColors.error,
      _ => null,
    };
    final background = switch (state) {
      _OptionState.correct => AppColors.successSoft,
      _OptionState.wrong => AppColors.errorSoft,
      _ => AppColors.primarySoft,
    };
    final radius = BorderRadius.circular(AppRadius.md);

    return Material(
      color: background,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: color ?? Colors.transparent,
              width: color == null ? 0 : 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color ?? AppColors.primary,
                    ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: state == _OptionState.dimmed
                            ? AppColors.textSecondary
                            : null,
                      ),
                ),
              ),
              if (state == _OptionState.correct)
                const Padding(
                  padding: EdgeInsets.only(left: AppSpacing.sm),
                  child: Icon(Icons.check_circle_rounded,
                      size: 20, color: AppColors.success),
                )
              else if (state == _OptionState.wrong)
                const Padding(
                  padding: EdgeInsets.only(left: AppSpacing.sm),
                  child: Icon(Icons.cancel_rounded,
                      size: 20, color: AppColors.error),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "(arti yang dipilih) adalah pengertian dari <kata lain>".
class _WrongChoiceBox extends StatelessWidget {
  const _WrongChoiceBox({
    required this.definition,
    required this.word,
    required this.phonetic,
  });

  final String definition;
  final String word;
  final String? phonetic;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppCard(
      color: AppColors.primarySoft,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$definition adalah pengertian dari', style: text.bodyMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(word.capitalized, style: text.headlineSmall),
            if (phonetic != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                phonetic!,
                style: text.bodyLarge?.copyWith(
                  fontSize: 18,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Detail kata yang benar: kata, fonetik, arti, Examples, dan Synonyms.
class _WordDetail extends StatelessWidget {
  const _WordDetail({
    required this.entry,
    required this.loading,
    required this.error,
    required this.onRetry,
  });

  final VocabularyEntry? entry;
  final bool loading;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final e = entry;

    if (e == null) {
      if (loading) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: CircularProgressIndicator(),
          ),
        );
      }
      if (error != null) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(error!, style: text.bodySmall?.copyWith(color: AppColors.error)),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        );
      }
      return const SizedBox.shrink();
    }

    final definition = e.meanings.isEmpty ? null : e.meanings.first.definition;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(e.word.capitalized, style: text.headlineSmall),
        if (e.phonetic != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            e.phonetic!,
            style: text.bodyLarge?.copyWith(
              fontSize: 18,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        if (definition != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(definition, style: text.bodyMedium),
        ],
        if (e.examples.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          InsetBox(
            label: 'Examples',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < e.examples.length; i++)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.md),
                    child: HighlightedText(text: e.examples[i], keyword: e.word),
                  ),
              ],
            ),
          ),
        ],
        if (e.synonyms.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          InsetBox(
            label: 'Synonyms',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < e.synonyms.length; i++)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.md),
                    child: Text(e.synonyms[i], style: text.bodyMedium),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}