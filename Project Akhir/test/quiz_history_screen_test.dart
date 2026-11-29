import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:voca/core/theme/app_theme.dart';
import 'package:voca/features/progress/providers/progress_provider.dart';
import 'package:voca/features/progress/screens/quiz_history_screen.dart';
import 'package:voca/features/quiz/services/quiz_result_repository.dart';
import 'package:voca/shared/models/quiz_result.dart';

class _FakeRepo implements QuizResultRepository {
  final controller = StreamController<List<QuizResult>>.broadcast();

  @override
  Stream<List<QuizResult>> watchAll() => controller.stream;

  @override
  Future<void> save(QuizResult result) async {}
}

Future<_FakeRepo> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final repo = _FakeRepo();
  final progress = ProgressProvider(repositoryFactory: (_) => repo)
    ..updateUser('u1');
  addTearDown(progress.dispose);

  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: progress,
      child: MaterialApp(theme: AppTheme.light, home: const QuizHistoryScreen()),
    ),
  );
  return repo;
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('memuat: loading, angka dan skor tanda minus', (tester) async {
    await _pump(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Kuis Selesai'), findsNWidgets(2)); // judul + kartu
    expect(find.text('-'), findsNWidgets(2));
  });

  testWidgets('belum ada riwayat: pesan kosong, 0, dan tombol Mulai Kuis',
      (tester) async {
    final repo = await _pump(tester);
    repo.controller.add([]);
    await tester.pumpAndSettle();

    expect(find.text('Belum ada riwayat'), findsOneWidget);
    expect(
      find.text('Selesaikan kuis sekarang untuk terus meningkatkan kemampuanmu!'),
      findsOneWidget,
    );
    expect(find.text('0'), findsOneWidget);
    expect(find.text('-'), findsOneWidget); // skor terakhir
    expect(find.text('Mulai Kuis'), findsOneWidget);
  });

  testWidgets('ada riwayat: statistik, skor, tanggal Indonesia, persentase',
      (tester) async {
    final repo = await _pump(tester);
    repo.controller.add([
      QuizResult(
        score: 2,
        totalQuestions: 5,
        completedAt: DateTime(2026, 11, 25, 16, 39),
      ),
      QuizResult(
        score: 4,
        totalQuestions: 5,
        completedAt: DateTime(2026, 11, 26, 10, 13),
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('2'), findsOneWidget); // jumlah kuis selesai
    expect(find.text('4 / 5'), findsNWidgets(2)); // skor terakhir + kartu
    expect(find.text('2 / 5'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('26 November 2026, 10:13'), findsOneWidget);
    expect(find.text('25 November 2026, 16:39'), findsOneWidget);
    expect(find.text('Lihat lebih banyak'), findsNothing); // baru di Tahap 3
  });

  testWidgets('gagal memuat: pesan error dan tombol coba lagi', (tester) async {
    final repo = await _pump(tester);
    repo.controller.addError(Exception('permission-denied'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal memuat riwayat'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}