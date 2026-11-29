import 'package:cloud_firestore/cloud_firestore.dart';

/// Rincian satu soal dalam kuis, dipakai untuk meninjau kuis dari riwayat.
class QuizAnswerDetail {
  const QuizAnswerDetail({
    required this.word,
    required this.options,
    required this.optionWords,
    required this.optionPhonetics,
    required this.correctIndex,
    required this.selectedIndex,
  });

  /// Kata yang ditanyakan.
  final String word;

  /// Definisi tiap pilihan, dan kata asal tiap definisi (sejajar dengan options).
  final List<String> options;
  final List<String> optionWords;
  final List<String?> optionPhonetics;

  final int correctIndex;

  /// Pilihan pengguna; -1 jika tidak ada.
  final int selectedIndex;

  bool get isCorrect => selectedIndex == correctIndex;

  Map<String, dynamic> toMap() => {
        'word': word,
        'options': options,
        'optionWords': optionWords,
        // Firestore: null disimpan sebagai string kosong.
        'optionPhonetics': [for (final p in optionPhonetics) p ?? ''],
        'correctIndex': correctIndex,
        'selectedIndex': selectedIndex,
      };

  factory QuizAnswerDetail.fromMap(Map<String, dynamic> m) {
    List<String> strings(Object? v) =>
        v is List ? v.map((e) => e?.toString() ?? '').toList() : const [];

    return QuizAnswerDetail(
      word: m['word'] as String? ?? '',
      options: strings(m['options']),
      optionWords: strings(m['optionWords']),
      optionPhonetics: [
        for (final p in strings(m['optionPhonetics'])) p.isEmpty ? null : p,
      ],
      correctIndex: (m['correctIndex'] as num?)?.toInt() ?? 0,
      selectedIndex: (m['selectedIndex'] as num?)?.toInt() ?? -1,
    );
  }
}

class QuizResult {
  final int score;
  final int totalQuestions;
  final DateTime completedAt;

  /// Rincian per soal. Kosong pada kuis lama yang disimpan sebelum ada rincian.
  final List<QuizAnswerDetail> answers;

  const QuizResult({
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
    this.answers = const [],
  });

  Map<String, dynamic> toMap() => {
        'score': score,
        'totalQuestions': totalQuestions,
        'completedAt': Timestamp.fromDate(completedAt),
        'answers': answers.map((a) => a.toMap()).toList(),
      };

  factory QuizResult.fromMap(Map<String, dynamic> m) => QuizResult(
        score: m['score'] as int,
        totalQuestions: m['totalQuestions'] as int,
        completedAt: (m['completedAt'] as Timestamp).toDate(),
        answers: [
          for (final a in (m['answers'] as List?) ?? const [])
            if (a is Map) QuizAnswerDetail.fromMap(Map<String, dynamic>.from(a)),
        ],
      );
}