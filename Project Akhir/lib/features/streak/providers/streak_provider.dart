import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mengelola streak harian.
/// Streak bertambah saat pengguna menyelesaikan kuis (maks 1x per hari).
/// Jika hari terlewat, streak direset ke 0.
class StreakProvider extends ChangeNotifier {
  static const _keyStreak = 'streak_count';
  static const _keyLastDate = 'streak_last_date';

  StreakProvider() {
    _load();
  }

  int _count = 0;
  DateTime? _lastDate;
  bool _loadedToday = false;

  int get count => _count;
  bool get isAlive => _count > 0;
  bool get earnedToday => _loadedToday;

  /// Warna api sesuai level streak (20-30 hari per level).
  StreakLevel get level {
    if (_count >= 80) return StreakLevel.purple;
    if (_count >= 50) return StreakLevel.red;
    if (_count >= 20) return StreakLevel.orange;
    return StreakLevel.yellow;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _count = prefs.getInt(_keyStreak) ?? 0;
    final raw = prefs.getString(_keyLastDate);
    _lastDate = raw != null ? DateTime.tryParse(raw) : null;
    _syncExpiry();
    notifyListeners();
  }

  /// Dipanggil setelah kuis selesai.
  Future<void> onQuizCompleted() async {
    final today = _today();

    // Sudah dihitung hari ini → tidak bertambah
    if (_lastDate != null && _isSameDay(_lastDate!, today)) {
      _loadedToday = true;
      return;
    }

    // Hari kemarin → streak lanjut
    if (_lastDate != null && _isYesterday(_lastDate!, today)) {
      _count++;
    }
    // Hari ini pertama kali / tidak ada riwayat
    else if (_lastDate == null) {
      _count = 1;
    }
    // Terlewat ≥ 1 hari → reset
    else {
      _count = 1;
    }

    _lastDate = today;
    _loadedToday = true;
    notifyListeners();
    await _save();
  }

  void _syncExpiry() {
    if (_lastDate == null) return;
    final today = _today();
    if (!_isSameDay(_lastDate!, today) && !_isYesterday(_lastDate!, today)) {
      // Streak mati karena ada hari yang terlewat
      _count = 0;
    }
    _loadedToday = _lastDate != null && _isSameDay(_lastDate!, today);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyStreak, _count);
    await prefs.setString(_keyLastDate, _lastDate!.toIso8601String());
  }

  DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isYesterday(DateTime a, DateTime b) {
    final yesterday = b.subtract(const Duration(days: 1));
    return _isSameDay(a, yesterday);
  }
}

enum StreakLevel { yellow, orange, red, purple }

extension StreakLevelX on StreakLevel {
  String get label {
    switch (this) {
      case StreakLevel.yellow: return 'Pemula';
      case StreakLevel.orange: return 'Berkembang';
      case StreakLevel.red: return 'Pejuang';
      case StreakLevel.purple: return 'Legenda';
    }
  }

  String get description {
    switch (this) {
      case StreakLevel.yellow: return '1–19 hari';
      case StreakLevel.orange: return '20–49 hari';
      case StreakLevel.red: return '50–79 hari';
      case StreakLevel.purple: return '80+ hari';
    }
  }
}
