import 'package:cloud_firestore/cloud_firestore.dart';

class QuizResult {
  final int score;
  final int totalQuestions;
  final DateTime completedAt;
  final List<int?> answers;
  final List<String> questions;
  final List<int> correctIndices;
  final List<List<String>> options;

  const QuizResult({
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
    this.answers = const [],
    this.questions = const [],
    this.correctIndices = const [],
    this.options = const [],
  });

  int get percent =>
      totalQuestions == 0 ? 0 : (score * 100 ~/ totalQuestions);

  Map<String, dynamic> toMap() => {
        'score': score,
        'totalQuestions': totalQuestions,
        'completedAt': Timestamp.fromDate(completedAt),
        'answers': answers,
        'questions': questions,
        'correctIndices': correctIndices,
        'options': options.map((o) => o).toList(),
      };

  factory QuizResult.fromMap(Map<String, dynamic> m) {
    List<List<String>> parseOptions(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map<List<String>>((o) {
        if (o is List) return o.map((e) => e.toString()).toList();
        return const [];
      }).toList();
    }

    return QuizResult(
      score: m['score'] as int,
      totalQuestions: m['totalQuestions'] as int,
      completedAt: (m['completedAt'] as Timestamp).toDate(),
      answers: ((m['answers'] as List?) ?? [])
          .map((e) => e as int?)
          .toList(),
      questions: ((m['questions'] as List?) ?? [])
          .map((e) => e.toString())
          .toList(),
      correctIndices: ((m['correctIndices'] as List?) ?? [])
          .map((e) => e as int)
          .toList(),
      options: parseOptions(m['options']),
    );
  }
}
