import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voca/shared/models/quiz_result.dart';

void main() {
  test('toMap dan fromMap menyimpan rincian per soal', () {
    final result = QuizResult(
      score: 1,
      totalQuestions: 2,
      completedAt: DateTime(2026, 11, 26, 10, 13),
      answers: const [
        QuizAnswerDetail(
          word: 'candid',
          options: ['a', 'b', 'c', 'd'],
          optionWords: ['resilient', 'diligent', 'candid', 'curious'],
          optionPhonetics: ['/r/', null, '/k/', null],
          correctIndex: 2,
          selectedIndex: 0,
        ),
      ],
    );

    final restored = QuizResult.fromMap(result.toMap());

    expect(restored.score, 1);
    expect(restored.completedAt, DateTime(2026, 11, 26, 10, 13));
    final a = restored.answers.single;
    expect(a.word, 'candid');
    expect(a.options, ['a', 'b', 'c', 'd']);
    expect(a.optionWords[0], 'resilient');
    expect(a.optionPhonetics, ['/r/', null, '/k/', null]);
    expect(a.correctIndex, 2);
    expect(a.selectedIndex, 0);
    expect(a.isCorrect, isFalse);
  });

  test('kuis lama tanpa field answers: daftar rincian kosong', () {
    final restored = QuizResult.fromMap({
      'score': 3,
      'totalQuestions': 5,
      'completedAt': Timestamp.fromDate(DateTime(2026, 11, 26)),
    });

    expect(restored.score, 3);
    expect(restored.answers, isEmpty);
  });
}