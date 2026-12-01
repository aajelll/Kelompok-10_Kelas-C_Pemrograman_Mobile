import 'package:flutter/foundation.dart';

import '../../../core/constants/seed_words.dart';
import '../../../shared/models/result.dart';
import '../../../shared/models/vocabulary_entry.dart';
import '../../../shared/services/contracts.dart';

enum LoadStatus { idle, loading, success, error }

/// Mengelola data kosakata untuk layar Beranda, Cari, dan Detail.
class VocabularyProvider extends ChangeNotifier {
  VocabularyProvider(this._source, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final VocabularySource _source;
  final DateTime Function() _now;
  final Map<String, VocabularyEntry> _cache = {};

  // ===== Pencarian =====
  LoadStatus _searchStatus = LoadStatus.idle;
  VocabularyEntry? _searchResult;
  List<VocabularyEntry> _searchResults = const [];
  String? _searchError;
  String _query = '';
  int _searchToken = 0;

  LoadStatus get searchStatus => _searchStatus;
  VocabularyEntry? get searchResult => _searchResult;
  List<VocabularyEntry> get searchResults => _searchResults;
  String? get searchError => _searchError;
  String get query => _query;

  /// Cari kata secara live (saat user mengetik huruf demi huruf).
  /// Jika query cocok sebagai awalan di seedWords → tampilkan arti query itu
  /// sendiri (jika ada) beserta kata-kata yang berawalan query tersebut.
  Future<void> search(String input) async {
    final query = input.trim().toLowerCase();
    if (query.isEmpty) {
      clearSearch();
      return;
    }

    _query = query;
    final token = ++_searchToken;

    final prefixMatches = kSeedWords
        .where((w) => w.toLowerCase().startsWith(query))
        .toList()
      ..sort();

    if (prefixMatches.isNotEmpty) {
      _searchStatus = LoadStatus.loading;
      _searchResult = null;
      _searchResults = const [];
      _searchError = null;
      notifyListeners();

      final fetched = <VocabularyEntry>[];

      // 1. Ambil arti dari kata/huruf yang diketik itu sendiri (misal "s")
      final exact = _cache[query];
      if (exact != null) {
        fetched.add(exact);
      } else {
        final exactRes = await _fetch(query);
        if (token != _searchToken) return;
        if (exactRes is Success<VocabularyEntry>) {
          fetched.add(exactRes.data);
        }
      }

      // 2. Ambil kata-kata yang berawalan query
      for (final word in prefixMatches
          .where((w) => w.toLowerCase() != query)
          .take(10)) {
        final cached = _cache[word];
        if (cached != null) {
          fetched.add(cached);
        } else {
          final res = await _fetch(word);
          if (token != _searchToken) return;
          if (res is Success<VocabularyEntry>) {
            fetched.add(res.data);
          }
        }
      }

      if (token != _searchToken) return;
      _searchResults = fetched;
      _searchResult = fetched.isNotEmpty ? fetched.first : null;
      _searchStatus =
          fetched.isNotEmpty ? LoadStatus.success : LoadStatus.error;
      _searchError =
          fetched.isEmpty ? 'Tidak ada kata yang diawali "$query".' : null;
      notifyListeners();
      return;
    }

    // === Mode detail: fetch dari API ===
    _searchStatus = LoadStatus.loading;
    _searchResult = null;
    _searchResults = const [];
    _searchError = null;
    notifyListeners();

    final result = await _fetch(query);
    if (token != _searchToken) return;

    switch (result) {
      case Success<VocabularyEntry>(:final data):
        _searchStatus = LoadStatus.success;
        _searchResult = data;
        _searchResults = [data];
      case Failure<VocabularyEntry>(:final message):
        _searchStatus = LoadStatus.error;
        _searchError = message;
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchToken++;
    _query = '';
    _searchStatus = LoadStatus.idle;
    _searchResult = null;
    _searchResults = const [];
    _searchError = null;
    notifyListeners();
  }

  // ===== Detail =====
  LoadStatus _detailStatus = LoadStatus.idle;
  VocabularyEntry? _detailEntry;
  String? _detailError;
  int _detailToken = 0;

  LoadStatus get detailStatus => _detailStatus;
  VocabularyEntry? get detailEntry => _detailEntry;
  String? get detailError => _detailError;

  Future<Result<VocabularyEntry>> fetchDetail(String word) => _fetch(word);

  Future<void> loadDetail(String word) async {
    final token = ++_detailToken;
    _detailStatus = LoadStatus.loading;
    _detailEntry = null;
    _detailError = null;
    notifyListeners();

    final result = await _fetch(word);
    if (token != _detailToken) return;

    switch (result) {
      case Success<VocabularyEntry>(:final data):
        _detailStatus = LoadStatus.success;
        _detailEntry = data;
      case Failure<VocabularyEntry>(:final message):
        _detailStatus = LoadStatus.error;
        _detailError = message;
    }
    notifyListeners();
  }

  // ===== Daily Vocabulary =====
  LoadStatus _dailyStatus = LoadStatus.idle;
  VocabularyEntry? _dailyEntry;
  String? _dailyError;
  String _dailyWord = '';

  LoadStatus get dailyStatus => _dailyStatus;
  VocabularyEntry? get dailyEntry => _dailyEntry;
  String? get dailyError => _dailyError;
  String get dailyWord => _dailyWord;

  Future<void> loadDaily({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        (_dailyStatus == LoadStatus.loading ||
            _dailyStatus == LoadStatus.success)) {
      return;
    }

    _dailyWord = forceRefresh ? _pickRandomWord() : _pickDailyWord();
    _dailyStatus = LoadStatus.loading;
    _dailyEntry = null;
    _dailyError = null;
    notifyListeners();

    final result = await _fetch(_dailyWord);

    switch (result) {
      case Success<VocabularyEntry>(:final data):
        _dailyStatus = LoadStatus.success;
        _dailyEntry = data;
      case Failure<VocabularyEntry>(:final message):
        _dailyStatus = LoadStatus.error;
        _dailyError = message;
    }
    notifyListeners();
  }

  /// Refresh ke kata acak lain (berbeda dari yang sekarang).
  Future<void> refreshDaily() => loadDaily(forceRefresh: true);

  String _pickDailyWord() {
    final now = _now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final dayNumber = today.difference(DateTime.utc(2026)).inDays;
    return kSeedWords[dayNumber % kSeedWords.length];
  }

  String _pickRandomWord() {
    final now = _now();
    // Gunakan millisecond sebagai seed acak sehingga selalu berbeda
    final idx = (now.millisecondsSinceEpoch ~/ 1000) % kSeedWords.length;
    // Pastikan berbeda dari yang sekarang
    var word = kSeedWords[idx];
    if (word == _dailyWord && kSeedWords.length > 1) {
      word = kSeedWords[(idx + 1) % kSeedWords.length];
    }
    return word;
  }

  // ===== Umum =====
  Future<Result<VocabularyEntry>> _fetch(String word) async {
    final key = word.trim().toLowerCase();
    final cached = _cache[key];
    if (cached != null) return Success<VocabularyEntry>(cached);

    final result = await _source.fetchWord(key);
    if (result is Success<VocabularyEntry>) {
      _cache[key] = result.data;
    }
    return result;
  }
}
