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
        // Firestore tidak mendukung nested array (List<List>), jadi dibungkus Map.
        'options': options.map((o) => {'choices': o}).toList(),
      };

  factory QuizResult.fromMap(Map<String, dynamic> m) {
    List<List<String>> parseOptions(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map<List<String>>((o) {
        if (o is List) return o.map((e) => e.toString()).toList();
        if (o is Map && o['choices'] is List) {
          return (o['choices'] as List).map((e) => e.toString()).toList();
        }
        return const [];
      }).toList();
    }

    return QuizResult(
      score: (m['score'] as num).toInt(),
      totalQuestions: (m['totalQuestions'] as num).toInt(),
      completedAt: (m['completedAt'] as Timestamp).toDate(),
      answers: ((m['answers'] as List?) ?? [])
          .map((e) => (e as num?)?.toInt())
          .toList(),
      questions: ((m['questions'] as List?) ?? [])
          .map((e) => e.toString())
          .toList(),
      correctIndices: ((m['correctIndices'] as List?) ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      options: parseOptions(m['options']),
    );
  }
}
