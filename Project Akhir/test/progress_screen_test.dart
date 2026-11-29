import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:voca/core/theme/app_theme.dart';
import 'package:voca/features/auth/providers/auth_provider.dart';
import 'package:voca/features/auth/widgets/logout_button.dart';
import 'package:voca/features/notification/providers/reminder_provider.dart';
import 'package:voca/features/progress/providers/progress_provider.dart';
import 'package:voca/features/progress/screens/progress_screen.dart';
import 'package:voca/features/progress/screens/quiz_history_screen.dart';
import 'package:voca/features/quiz/services/quiz_result_repository.dart';
import 'package:voca/features/vocabulary/providers/favorites_provider.dart';
import 'package:voca/features/vocabulary/screens/favorites_screen.dart';
import 'package:voca/features/vocabulary/services/favorites_store.dart';
import 'package:voca/shared/models/quiz_result.dart';
import 'package:voca/shared/models/vocabulary_entry.dart';

import 'helpers/fake_auth.dart';
import 'helpers/notification_fakes.dart';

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

VocabularyEntry _entry(String word) => VocabularyEntry(
      word: word,
      meanings: [
        WordMeaning(partOfSpeech: 'noun', definition: 'definisi $word'),
      ],
    );

QuizResult _result(int score, int day) => QuizResult(
      score: score,
      totalQuestions: 5,
      completedAt: DateTime(2026, 1, day, 9),
    );

Future<(_FakeFavoritesStore, _FakeQuizRepo)> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final favoritesStore = _FakeFavoritesStore();
  final quizRepo = _FakeQuizRepo();
  final favorites = FavoritesProvider(storeFactory: (_) => favoritesStore)
    ..updateUser('u1');
  final progress = ProgressProvider(repositoryFactory: (_) => quizRepo)
    ..updateUser('u1');
  final reminder = ReminderProvider(
    FakeReminderScheduler(),
    InMemoryReminderStore(),
  );
  addTearDown(favorites.dispose);
  addTearDown(progress.dispose);
  addTearDown(reminder.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: FakeAuthProvider()),
        ChangeNotifierProvider.value(value: favorites),
        ChangeNotifierProvider.value(value: progress),
        ChangeNotifierProvider.value(value: reminder),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const ProgressScreen()),
    ),
  );
  return (favoritesStore, quizRepo);
}

void main() {
  testWidgets('profil: nama, email, dan huruf awal avatar', (tester) async {
    await _pump(tester);

    expect(find.text('Budi'), findsOneWidget);
    expect(find.text('budi@contoh.com'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
  });

  testWidgets('sebelum data termuat: level tersembunyi, angka tanda minus',
      (tester) async {
    await _pump(tester);

    expect(find.text('Beginner'), findsNothing);
    expect(find.text('-'), findsNWidgets(2));
  });

  testWidgets('menampilkan level, jumlah favorit, dan kuis selesai',
      (tester) async {
    final (favorites, quiz) = await _pump(tester);

    favorites.controller.add([_entry('a'), _entry('b'), _entry('c')]);
    quiz.controller.add([_result(2, 1), _result(4, 2)]);
    await tester.pumpAndSettle();

    expect(find.text('Beginner'), findsOneWidget); // 6 jawaban benar
    expect(find.text('3'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Kata Favorit'), findsOneWidget);
    expect(find.text('Kuis Selesai'), findsOneWidget);
  });

  testWidgets('level naik ke Elementary setelah 20 jawaban benar',
      (tester) async {
    final (favorites, quiz) = await _pump(tester);

    favorites.controller.add([]);
    quiz.controller.add([for (var i = 1; i <= 4; i++) _result(5, i)]);
    await tester.pumpAndSettle();

    expect(find.text('Elementary'), findsOneWidget);
  });

  testWidgets('kartu Kata Favorit membuka halaman Kata Favorit',
      (tester) async {
    final (favorites, quiz) = await _pump(tester);
    favorites.controller.add([_entry('book')]);
    quiz.controller.add([]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kata Favorit'));
    await tester.pumpAndSettle();

    expect(find.byType(FavoritesScreen), findsOneWidget);
    expect(find.text('Book'), findsOneWidget);
  });

  testWidgets('kartu Kuis Selesai membuka halaman Kuis Selesai',
      (tester) async {
    final (favorites, quiz) = await _pump(tester);
    favorites.controller.add([]);
    quiz.controller.add([]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kuis Selesai'));
    await tester.pumpAndSettle();

    expect(find.byType(QuizHistoryScreen), findsOneWidget);
    expect(find.text('Belum ada riwayat'), findsOneWidget);
  });

  testWidgets('bagian pengingat dan tombol logout sementara masih ada',
      (tester) async {
    await _pump(tester);

    expect(find.text('Pengingat Belajar'), findsOneWidget);
    expect(find.text('Ingatkan saya belajar'), findsOneWidget);
    expect(find.byType(LogoutButton), findsOneWidget);
  });
}