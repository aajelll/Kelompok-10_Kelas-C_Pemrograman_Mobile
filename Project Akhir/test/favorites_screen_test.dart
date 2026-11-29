import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:voca/core/theme/app_theme.dart';
import 'package:voca/features/vocabulary/providers/favorites_provider.dart';
import 'package:voca/features/vocabulary/providers/vocabulary_provider.dart';
import 'package:voca/features/vocabulary/screens/favorites_screen.dart';
import 'package:voca/features/vocabulary/screens/word_detail_screen.dart';
import 'package:voca/features/vocabulary/services/favorites_store.dart';
import 'package:voca/shared/models/result.dart';
import 'package:voca/shared/models/vocabulary_entry.dart';
import 'package:voca/shared/services/contracts.dart';

class _FakeStore implements FavoritesStore {
  final controller = StreamController<List<VocabularyEntry>>.broadcast();
  final List<String> removed = [];

  @override
  Stream<List<VocabularyEntry>> watchAll() => controller.stream;

  @override
  Future<void> add(VocabularyEntry entry) async {}

  @override
  Future<void> remove(String word) async => removed.add(word);
}

class _DetailSource implements VocabularySource {
  @override
  Future<Result<VocabularyEntry>> fetchWord(String word) async =>
      Success<VocabularyEntry>(_entry(word));
}

VocabularyEntry _entry(String word) => VocabularyEntry(
      word: word,
      phonetic: '/x/',
      meanings: [
        WordMeaning(partOfSpeech: 'noun', definition: 'definisi $word'),
      ],
      examples: ['Contoh untuk $word.'],
    );

Future<_FakeStore> _pump(WidgetTester tester, {bool login = true}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final store = _FakeStore();
  final favorites = FavoritesProvider(storeFactory: (_) => store);
  if (login) favorites.updateUser('u1');
  addTearDown(favorites.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: favorites),
        ChangeNotifierProvider(
          create: (_) => VocabularyProvider(_DetailSource()),
        ),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const FavoritesScreen()),
    ),
  );
  return store;
}

void main() {
  testWidgets('belum login: pesan masuk dulu', (tester) async {
    await _pump(tester, login: false);
    await tester.pump();

    expect(find.text('Masuk untuk melihat kata favorit'), findsOneWidget);
  });

  testWidgets('memuat: tampil indikator loading', (tester) async {
    await _pump(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('daftar kosong: pesan belum ada favorit', (tester) async {
    final store = await _pump(tester);
    store.controller.add([]);
    await tester.pumpAndSettle();

    expect(find.text('Belum ada kata favorit'), findsOneWidget);
  });

  testWidgets('daftar: kartu ringkas tanpa Example, diurutkan abjad',
      (tester) async {
    final store = await _pump(tester);
    store.controller.add([_entry('candid'), _entry('book')]);
    await tester.pumpAndSettle();

    expect(find.text('Kata Favorit'), findsOneWidget); // judul halaman
    expect(find.text('Book'), findsOneWidget);
    expect(find.text('Candid'), findsOneWidget);
    expect(find.text('definisi book'), findsOneWidget);
    expect(find.text('Example'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Book')).dy <
          tester.getTopLeft(find.text('Candid')).dy,
      isTrue,
    );
  });

  testWidgets('mengetuk kartu membuka dan menutup Example', (tester) async {
    final store = await _pump(tester);
    store.controller.add([_entry('candid'), _entry('book')]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book'));
    await tester.pumpAndSettle();
    expect(find.text('Example'), findsOneWidget);
    expect(find.textContaining('Contoh untuk book.'), findsOneWidget);

    await tester.tap(find.text('Book'));
    await tester.pumpAndSettle();
    expect(find.text('Example'), findsNothing);
  });

  testWidgets('bintang menghapus kata dari favorit', (tester) async {
    final store = await _pump(tester);
    store.controller.add([_entry('candid'), _entry('book')]);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.star_rounded).first);
    await tester.pump();

    expect(store.removed, ['book']);
  });

  testWidgets('panah kecil membuka Detail Kata', (tester) async {
    final store = await _pump(tester);
    store.controller.add([_entry('book')]);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(WordDetailScreen), findsOneWidget);
  });

  testWidgets('gagal memuat: pesan error dan tombol coba lagi', (tester) async {
    final store = await _pump(tester);
    store.controller.addError(Exception('permission-denied'));
    await tester.pumpAndSettle();

    expect(find.text('Coba lagi'), findsOneWidget);
  });
}