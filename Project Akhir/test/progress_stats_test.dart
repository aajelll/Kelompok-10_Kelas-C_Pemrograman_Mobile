import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:voca/features/progress/models/learner_level.dart';
import 'package:voca/features/progress/providers/progress_provider.dart';
import 'package:voca/features/quiz/services/quiz_result_repository.dart';
import 'package:voca/shared/models/quiz_result.dart';

class _FakeRepo implements QuizResultRepository {
  final controller = StreamController<List<QuizResult>>.broadcast();

  @override
  Stream<List<QuizResult>> watchAll() => controller.stream;

  @override
  Future<void> save(QuizResult result) async {}
}

QuizResult _result(int score, int day) =>
    QuizResult(score: score, totalQuestions: 5, completedAt: DateTime(2026, 1, day));

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late _FakeRepo repo;
  late ProgressProvider provider;

  setUp(() {
    repo = _FakeRepo();
    provider = ProgressProvider(repositoryFactory: (_) => repo)..updateUser('u1');
  });

  tearDown(() => provider.dispose());

  test('belum ada kuis: total 0 dan level Beginner', () async {
    repo.controller.add([]);
    await _settle();

    expect(provider.totalCorrect, 0);
    expect(provider.level, LearnerLevel.beginner);
    expect(provider.history, isEmpty);
  });

  test('total jawaban benar dan level dihitung dari semua kuis', () async {
    repo.controller.add([_result(5, 1), _result(5, 2), _result(5, 3), _result(5, 4)]);
    await _settle();

    expect(provider.totalCorrect, 20);
    expect(provider.level, LearnerLevel.elementary);
  });

  test('riwayat memuat semua kuis, recent dibatasi 10', () async {
    repo.controller.add([for (var i = 1; i <= 12; i++) _result(3, i)]);
    await _settle();

    expect(provider.history.length, 12);
    expect(provider.recent.length, 10);
    expect(provider.history.first.completedAt, DateTime(2026, 1, 12));
  });
}