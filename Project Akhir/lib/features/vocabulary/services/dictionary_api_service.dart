import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../shared/models/result.dart';
import '../../../shared/models/vocabulary_entry.dart';
import '../../../shared/services/contracts.dart';

class DictionaryApiService implements VocabularySource {
  DictionaryApiService({http.Client? client})
      : _client = client ?? http.Client();

  static const _baseUrl = 'https://api.dictionaryapi.dev/api/v2/entries/en';
  static const _timeout = Duration(seconds: 10);
  static const _maxDefinitionsPerMeaning = 3;

  final http.Client _client;

  @override
  Future<Result<VocabularyEntry>> fetchWord(String word) async {
    final query = word.trim().toLowerCase();
    if (query.isEmpty) {
      return Failure<VocabularyEntry>('Kata tidak boleh kosong.');
    }

    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/${Uri.encodeComponent(query)}'))
          .timeout(_timeout);

      if (response.statusCode == 404) {
        return Failure<VocabularyEntry>('Kata "$query" tidak ditemukan.');
      }
      if (response.statusCode != 200) {
        return Failure<VocabularyEntry>(
          'Server kamus bermasalah (kode ${response.statusCode}). '
          'Coba lagi nanti.',
        );
      }

      final json = jsonDecode(utf8.decode(response.bodyBytes));
      final entry = _parse(query, json);
      if (entry == null) {
        return Failure<VocabularyEntry>(
          'Data untuk kata "$query" tidak lengkap.',
        );
      }
      return Success<VocabularyEntry>(entry);
    } on TimeoutException {
      return Failure<VocabularyEntry>(
        'Koneksi terlalu lama. Periksa internet lalu coba lagi.',
      );
    } on SocketException {
      return Failure<VocabularyEntry>(
        'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.',
      );
    } on http.ClientException {
      return Failure<VocabularyEntry>(
        'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.',
      );
    } on FormatException {
      return Failure<VocabularyEntry>('Format data dari server tidak valid.');
    } catch (_) {
      return Failure<VocabularyEntry>('Terjadi kesalahan tak terduga.');
    }
  }

  VocabularyEntry? _parse(String query, dynamic json) {
    if (json is! List || json.isEmpty) return null;

    String? word;
    String? phonetic;
    final meanings = <WordMeaning>[];

    for (final item in json) {
      if (item is! Map<String, dynamic>) continue;

      word ??= _text(item['word']);
      phonetic ??= _readPhonetic(item);

      final rawMeanings = item['meanings'];
      if (rawMeanings is! List) continue;

      for (final m in rawMeanings) {
        if (m is! Map<String, dynamic>) continue;
        final partOfSpeech = _text(m['partOfSpeech']) ?? '';

        // Sinonim dari level meaning
        final synonyms = <String>[];
        final rawSynonyms = m['synonyms'];
        if (rawSynonyms is List) {
          synonyms.addAll(rawSynonyms.whereType<String>().take(8));
        }

        final definitions = m['definitions'];
        if (definitions is! List) continue;

        for (final d in definitions.take(_maxDefinitionsPerMeaning)) {
          if (d is! Map<String, dynamic>) continue;
          final definition = _text(d['definition']);
          if (definition == null) continue;

          // Sinonim dari level definisi
          final defSynonyms = <String>[];
          final rawDefSyn = d['synonyms'];
          if (rawDefSyn is List) {
            defSynonyms.addAll(rawDefSyn.whereType<String>().take(5));
          }

          meanings.add(WordMeaning(
            partOfSpeech: partOfSpeech,
            definition: definition,
            example: _text(d['example']),
            synonyms: [...synonyms, ...defSynonyms],
          ));
        }
      }
    }

    if (meanings.isEmpty) return null;
    return VocabularyEntry(
      word: word ?? query,
      phonetic: phonetic,
      meanings: meanings,
    );
  }

  String? _readPhonetic(Map<String, dynamic> item) {
    final direct = _text(item['phonetic']);
    if (direct != null) return direct;

    final list = item['phonetics'];
    if (list is List) {
      for (final p in list) {
        if (p is Map<String, dynamic>) {
          final text = _text(p['text']);
          if (text != null) return text;
        }
      }
    }
    return null;
  }

  String? _text(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
