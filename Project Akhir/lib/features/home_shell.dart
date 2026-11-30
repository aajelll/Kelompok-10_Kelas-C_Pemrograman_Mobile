import 'package:flutter/material.dart';
import 'vocabulary/screens/home_screen.dart';
import 'vocabulary/screens/search_screen.dart';
import 'progress/screens/progress_screen.dart';
import '../core/theme/app_theme.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = [
    HomeScreen(),
    SearchScreen(),
    ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.08),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded,
                  color: isDark ? AppColors.darkTextPrimary : null),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: const Icon(Icons.search_rounded),
              selectedIcon: Icon(Icons.search_rounded,
                  color: isDark ? AppColors.darkTextPrimary : null),
              label: 'Cari',
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded,
                  color: isDark ? AppColors.darkTextPrimary : null),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
