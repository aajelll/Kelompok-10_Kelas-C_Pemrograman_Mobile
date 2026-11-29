/// Tingkat kemampuan pengguna, dihitung dari total jawaban benar di semua kuis.
enum LearnerLevel {
  beginner('Beginner', 0),
  elementary('Elementary', 20),
  intermediate('Intermediate', 50),
  advanced('Advanced', 100),
  expert('Expert', 200);

  const LearnerLevel(this.label, this.minCorrect);

  final String label;

  /// Jumlah jawaban benar minimal untuk mencapai tingkat ini.
  final int minCorrect;

  static LearnerLevel fromTotalCorrect(int total) {
    var result = LearnerLevel.beginner;
    for (final level in LearnerLevel.values) {
      if (total >= level.minCorrect) result = level;
    }
    return result;
  }
}