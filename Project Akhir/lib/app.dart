import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/providers/theme_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/home_shell.dart';
import 'features/notification/providers/notification_provider.dart';
import 'features/notification/providers/reminder_provider.dart';
import 'features/notification/services/notification_service.dart';
import 'features/notification/services/reminder_scheduler.dart';
import 'features/notification/services/reminder_store.dart';
import 'features/progress/providers/progress_provider.dart';
import 'features/quiz/providers/quiz_provider.dart';
import 'features/quiz/screens/quiz_screen.dart';
import 'features/quiz/services/quiz_result_repository.dart';
import 'features/streak/providers/streak_provider.dart';
import 'features/vocabulary/providers/favorites_provider.dart';
import 'features/vocabulary/providers/vocabulary_provider.dart';
import 'features/vocabulary/services/dictionary_api_service.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void _openFromNotification(String target) {
  if (target != kQuizTarget) return;
  appNavigatorKey.currentState?.push(
    MaterialPageRoute(builder: (_) => const QuizScreen()),
  );
}

class VocaApp extends StatelessWidget {
  const VocaApp({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => StreakProvider()),
          ChangeNotifierProvider(
            create: (_) => VocabularyProvider(DictionaryApiService()),
          ),
          ChangeNotifierProxyProvider<AuthProvider, FavoritesProvider>(
            create: (_) => FavoritesProvider(),
            update: (_, auth, favorites) => favorites!..updateUser(auth.uid),
          ),
          ChangeNotifierProxyProvider2<AuthProvider, StreakProvider,
              QuizProvider>(
            create: (_) => QuizProvider(
              DictionaryApiService(),
              storeFactory: FirestoreQuizResultRepository.new,
            ),
            update: (_, auth, streak, quiz) {
              quiz!..updateUser(auth.uid);
              // Inject streak callback
              return QuizProvider(
                DictionaryApiService(),
                storeFactory: FirestoreQuizResultRepository.new,
                onQuizFinished: streak.onQuizCompleted,
              )..updateUser(auth.uid);
            },
          ),
          ChangeNotifierProxyProvider<AuthProvider, ProgressProvider>(
            create: (_) => ProgressProvider(),
            update: (_, auth, progress) => progress!..updateUser(auth.uid),
          ),
          ChangeNotifierProxyProvider<AuthProvider, NotificationProvider>(
            lazy: false,
            create: (_) => NotificationProvider(
              FcmNotificationService(),
              onNavigate: _openFromNotification,
            ),
            update: (_, auth, notifications) =>
                notifications!..updateUser(auth.uid),
          ),
          ChangeNotifierProxyProvider<AuthProvider, ReminderProvider>(
            lazy: false,
            create: (_) => ReminderProvider(
              LocalReminderScheduler(),
              FirestoreReminderStore(),
            ),
            update: (_, auth, reminder) => reminder!..updateUser(auth.uid),
          ),
        ],
        child: Consumer<ThemeProvider>(
          builder: (_, themeProvider, __) => MaterialApp(
            title: 'Voca',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeProvider.themeMode,
            navigatorKey: appNavigatorKey,
            home: const _AuthGate(),
          ),
        ),
      );
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.initialized) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }
    return auth.isLoggedIn ? const HomeShell() : const LoginScreen();
  }
}
