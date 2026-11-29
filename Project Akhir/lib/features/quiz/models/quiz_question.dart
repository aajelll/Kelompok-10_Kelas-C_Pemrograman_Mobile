import 'dart:math';

import '../../../shared/models/quiz_result.dart';
import '../../../shared/models/vocabulary_entry.dart';

/// Jumlah pilihan jawaban per soal (1 benar + 3 pengecoh).
const int kQuizOptionCount = 4;

/// Satu soal: "apa arti kata [word]?" dengan [options] berisi definisi.
/// Memakai [VocabularyEntry] yang sudah ada, tanpa model kosakata baru.
class QuizQuestion {
  const QuizQuestion({
    required this.word,
    required this.options,
    required this.optionWords,
    required this.optionPhonetics,
    required this.correctIndex,
    this.entry,
  });

  final String word;

  /// Definisi tiap pilihan, dan kata asal serta fonetik tiap definisi
  /// (ketiganya sejajar).
  final List<String> options;
  final List<String> optionWords;
  final List<String?> optionPhonetics;

  final int correctIndex;

  /// Data lengkap kata yang benar (contoh, sinonim, dan seterusnya).
  final VocabularyEntry? entry;

  String get correctAnswer => options[correctIndex];

  /// Rincian untuk disimpan ke riwayat kuis.
  QuizAnswerDetail toDetail(int selectedIndex) => QuizAnswerDetail(
        word: word,
        options: options,
        optionWords: optionWords,
        optionPhonetics: optionPhonetics,
        correctIndex: correctIndex,
        selectedIndex: selectedIndex,
      );
}

typedef _Candidate = ({String word, String definition, VocabularyEntry entry});

/// Definisi utama sebuah kata: arti pertama yang tidak kosong.
String? _primaryDefinition(VocabularyEntry entry) {
  for (final m in entry.meanings) {
    final definition = m.definition.trim();
    if (definition.isNotEmpty) return definition;
  }
  return null;
}

/// Menyusun soal dari [entries].
///
/// Aturan agar tidak ambigu:
/// - kata tanpa definisi dibuang,
/// - kata kembar dibuang,
/// - kata yang definisinya sama dengan kata lain dibuang,
/// sehingga tiap soal punya tepat satu jawaban benar.
/// Mengembalikan daftar kosong jika data yang layak kurang dari
/// [kQuizOptionCount].
List<QuizQuestion> buildQuizQuestions(
  List<VocabularyEntry> entries, {
  required int count,
  required Random random,
}) {
  final seenWords = <String>{};
  final seenDefinitions = <String>{};
  final usable = <_Candidate>[];

  for (final entry in entries) {
    final definition = _primaryDefinition(entry);
    if (definition == null) continue;
    if (!seenWords.add(entry.word.toLowerCase())) continue;
    if (!seenDefinitions.add(definition.toLowerCase())) continue;
    usable.add((word: entry.word, definition: definition, entry: entry));
  }

  if (usable.length < kQuizOptionCount) return const [];

  usable.shuffle(random);
  final total = min(count, usable.length);
  final questions = <QuizQuestion>[];

  for (var i = 0; i < total; i++) {
    final target = usable[i];
    final distractors = usable.where((u) => u.word != target.word).toList()
      ..shuffle(random);
    final choices = <_Candidate>[
      target,
      ...distractors.take(kQuizOptionCount - 1),
    ]..shuffle(random);

    questions.add(QuizQuestion(
      word: target.word,
      options: [for (final c in choices) c.definition],
      optionWords: [for (final c in choices) c.word],
      optionPhonetics: [for (final c in choices) c.entry.phonetic],
      correctIndex: choices.indexWhere((c) => c.word == target.word),
      entry: target.entry,
    ));
  }
  return questions;
}