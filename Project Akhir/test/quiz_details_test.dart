import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:voca/features/quiz/models/quiz_question.dart';
import 'package:voca/features/quiz/providers/quiz_provider.dart';
import 'package:voca/features/quiz/services/quiz_result_repository.dart';
import 'package:voca/shared/models/quiz_result.dart';
import 'package:voca/shared/models/result.dart';
import 'package:voca/shared/models/vocabulary_entry.dart';
import 'package:voca/shared/services/contracts.dart';

class _Source implements VocabularySource {
  @override
  Future<Result<VocabularyEntry>> fetchWord(String word) async =>
      Success<VocabularyEntry>(_entry(word));
}

class _Repo implements QuizResultRepository {
  final saved = <QuizResult>[];

  @override
  Stream<List<QuizResult>> watchAll() => const Stream.empty();

  @override
  Future<void> save(QuizResult result) async => saved.add(result);
}

VocabularyEntry _entry(String w) => VocabularyEntry(
      word: w,
      phonetic: '/$w/',
      meanings: [WordMeaning(partOfSpeech: 'noun', definition: 'definisi $w')],
      examples: ['Contoh $w.'],
      synonyms: ['sin-$w'],
    );

void main() {
  test('soal menyimpan kata asal, fonetik, dan data kata yang benar', () {
    final entries = [for (final w in ['a', 'b', 'c', 'd', 'e']) _entry(w)];

    final questions =
        buildQuizQuestions(entries, count: 5, random: Random(1));

    expect(questions, isNotEmpty);
    for (final q in questions) {
      expect(q.optionWords.length, q.options.length);
      expect(q.optionPhonetics.length, q.options.length);
      for (var i = 0; i < q.options.length; i++) {
        expect(q.options[i], 'definisi ${q.optionWords[i]}');
        expect(q.optionPhonetics[i], '/${q.optionWords[i]}/');
      }
      expect(q.optionWords[q.correctIndex], q.word);
      expect(q.entry?.word, q.word);
    }
  });

  test('hasil kuis yang disimpan memuat rincian per soal', () async {
    final repo = _Repo();
    final provider = QuizProvider(
      _Source(),
      storeFactory: (_) => repo,
      random: Random(1),
      now: () => DateTime(2026, 1, 1, 10),
    )..updateUser('u1');
    await provider.start();

    var number = 0;
    while (provider.phase == QuizPhase.inProgress) {
      final q = provider.currentQuestion!;
      // Soal pertama dijawab salah, sisanya benar.
      provider.select(number == 0
          ? (q.correctIndex + 1) % q.options.length
          : q.correctIndex);
      number++;
      await provider.next();
    }

    final saved = repo.saved.single;
    expect(saved.score, 4);
    expect(saved.answers.length, 5);
    expect(saved.answers.first.isCorrect, isFalse);
    expect(saved.answers.skip(1).every((a) => a.isCorrect), isTrue);
    expect(saved.answers.every((a) => a.selectedIndex >= 0), isTrue);
  });
}