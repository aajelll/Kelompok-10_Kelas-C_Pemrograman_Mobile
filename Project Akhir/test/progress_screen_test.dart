import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voca/core/providers/theme_provider.dart';
import 'package:voca/core/theme/app_theme.dart';
import 'package:voca/features/auth/providers/auth_provider.dart';
import 'package:voca/features/notification/providers/reminder_provider.dart';
import 'package:voca/features/notification/services/reminder_scheduler.dart';
import 'package:voca/features/notification/services/reminder_store.dart';
import 'package:voca/features/progress/providers/progress_provider.dart';
import 'package:voca/features/progress/screens/progress_screen.dart';
import 'package:voca/features/quiz/services/quiz_result_repository.dart';
import 'package:voca/features/streak/providers/streak_provider.dart';
import 'package:voca/features/vocabulary/providers/favorites_provider.dart';
import 'package:voca/features/vocabulary/services/favorites_store.dart';
import 'package:voca/shared/models/quiz_result.dart';
import 'package:voca/shared/models/vocabulary_entry.dart';

/// AuthProvider palsu: ProfileCard hanya membaca nama dan email.
class _FakeAuth extends ChangeNotifier implements AuthProvider {
  @override
  String get displayName => 'Budi';

  @override
  String get email => 'budi@contoh.com';

  @override
  Uint8List? get photoBytes => null;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

class _FakeFavoritesStore implements FavoritesStore {
  final controller = StreamController<List<VocabularyEntry>>.broadcast();

  @override
  Stream<List<VocabularyEntry>> watchAll() => controller.stream;

  @override
  Future<void> add(VocabularyEntry entry) async {}

  @override
  Future<void> remove(String word) async {}
}

class _FakeQuizRepo implements QuizResultRepository {
  final controller = StreamController<List<QuizResult>>.broadcast();

  @override
  Stream<List<QuizResult>> watchAll() => controller.stream;

  @override
  Future<void> save(QuizResult result) async {}
}

/// Penjadwal pengingat palsu: tidak menyentuh plugin notifikasi.
class _FakeReminderScheduler implements ReminderScheduler {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> schedule(int hour, int minute) async {}

  @override
  Future<void> cancel() async {}
}

/// Penyimpanan pengingat palsu: tidak menyentuh Firestore.
class _FakeReminderStore implements ReminderStore {
  @override
  Future<ReminderSettings> load(String uid) async => const ReminderSettings();

  @override
  Future<void> save(String uid, ReminderSettings settings) async {}
}

VocabularyEntry _entry(String word) => VocabularyEntry(
      word: word,
      meanings: [
        WordMeaning(partOfSpeech: 'noun', definition: 'definisi $word'),
      ],
    );

QuizResult _result(int score, DateTime at) =>
    QuizResult(score: score, totalQuestions: 5, completedAt: at);

Future<void> _pump(
  WidgetTester tester, {
  required _FakeFavoritesStore favorites,
  required QuizResultRepository Function(String uid) quizFactory,
}) async {
  // Layar besar agar seluruh isi daftar terbangun tanpa menggulir.
  tester.view.physicalSize = const Size(1000, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});

  final favoritesProvider = FavoritesProvider(storeFactory: (_) => favorites)
    ..updateUser('u1');
  final progressProvider = ProgressProvider(repositoryFactory: quizFactory)
    ..updateUser('u1');
  final reminderProvider =
      ReminderProvider(_FakeReminderScheduler(), _FakeReminderStore());
  final streakProvider = StreakProvider();
  final themeProvider = ThemeProvider();
  addTearDown(favoritesProvider.dispose);
  addTearDown(progressProvider.dispose);
  addTearDown(reminderProvider.dispose);
  addTearDown(streakProvider.dispose);
  addTearDown(themeProvider.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _FakeAuth()),
        ChangeNotifierProvider.value(value: favoritesProvider),
        ChangeNotifierProvider.value(value: progressProvider),
        ChangeNotifierProvider.value(value: reminderProvider),
        ChangeNotifierProvider.value(value: streakProvider),
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const ProgressScreen()),
    ),
  );
}

void main() {
  testWidgets('belum ada data: angka nol dan pesan riwayat kosong',
      (tester) async {
    final favorites = _FakeFavoritesStore();
    final quiz = _FakeQuizRepo();
    await _pump(tester, favorites: favorites, quizFactory: (_) => quiz);

    favorites.controller.add([]);
    quiz.controller.add([]);
    await tester.pumpAndSettle();

    expect(find.text('Budi'), findsOneWidget);
    expect(find.text('budi@contoh.com'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(3)); // favorit, kuis, dan streak
    expect(find.text('-'), findsOneWidget); // skor terakhir
    expect(find.text('0 kuis diselesaikan'), findsOneWidget);

    await tester.tap(find.text('Kuis Selesai'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada kuis yang diselesaikan'), findsOneWidget);
  });

  testWidgets('menampilkan jumlah favorit, kuis selesai, skor terakhir, riwayat',
      (tester) async {
    final favorites = _FakeFavoritesStore();
    final quiz = _FakeQuizRepo();
    await _pump(tester, favorites: favorites, quizFactory: (_) => quiz);

    favorites.controller.add([_entry('a'), _entry('b'), _entry('c')]);
    quiz.controller.add([
      _result(2, DateTime(2026, 1, 1, 9)),
      _result(4, DateTime(2026, 1, 2, 9)),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget); // kata favorit
    expect(find.text('2'), findsOneWidget); // kuis selesai
    expect(find.text('4/5'), findsOneWidget); // skor terakhir

    await tester.tap(find.text('Kuis Selesai'));
    await tester.pumpAndSettle();
    expect(find.text('4 / 5 Benar'), findsOneWidget); // riwayat terbaru
    expect(find.text('2 / 5 Benar'), findsOneWidget);
    expect(find.text('80%'), findsAtLeastNWidgets(1));
    expect(find.text('40%'), findsOneWidget);
  });

  testWidgets('riwayat gagal dimuat: pesan error, coba lagi memuat ulang',
      (tester) async {
    final favorites = _FakeFavoritesStore();
    final quiz = _FakeQuizRepo();
    var calls = 0;
    await _pump(
      tester,
      favorites: favorites,
      quizFactory: (_) {
        calls++;
        return quiz;
      },
    );
    expect(calls, 1);

    quiz.controller.addError(Exception('permission-denied'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kuis Selesai'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal memuat riwayat'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();

    expect(calls, 2);
  });
}