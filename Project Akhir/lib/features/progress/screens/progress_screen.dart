import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/widgets/logout_button.dart';
import '../../notification/widgets/reminder_tile.dart';
import '../../vocabulary/providers/favorites_provider.dart';
import '../../vocabulary/providers/vocabulary_provider.dart' show LoadStatus;
import '../../vocabulary/screens/favorites_screen.dart';
import '../providers/progress_provider.dart';
import 'quiz_history_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final auth = context.watch<AuthProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final progress = context.watch<ProgressProvider>();
    final progressReady = progress.status == LoadStatus.success;

    // Tanda "-" selama data belum tersedia, supaya tidak tampil "0" palsu.
    final favoritesValue =
        favorites.status == LoadStatus.success ? '${favorites.count}' : '-';
    final completedValue = progressReady ? '${progress.completedCount}' : '-';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Center(child: UserAvatar(name: auth.displayName, size: 80)),
            const SizedBox(height: AppSpacing.md),
            Text(
              auth.displayName,
              style: text.headlineSmall,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            _LevelEmailRow(
              // Level baru ditampilkan setelah riwayat kuis termuat.
              level: progressReady ? progress.level.label : null,
              email: auth.email,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.star_rounded,
                    label: 'Kata Favorit',
                    value: favoritesValue,
                    onTap: () => _open(context, const FavoritesScreen()),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: StatCard(
                    icon: Icons.task_alt_rounded,
                    label: 'Kuis Selesai',
                    value: completedValue,
                    onTap: () => _open(context, const QuizHistoryScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Pengingat Belajar', style: text.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            const ReminderTile(),
            const SizedBox(height: AppSpacing.lg),
            // Sementara: dipindah ke halaman Detail Profil pada Tahap 4.
            const LogoutButton(),
          ],
        ),
      ),
    );
  }
}

/// Baris "Level │ email" di bawah nama.
class _LevelEmailRow extends StatelessWidget {
  const _LevelEmailRow({required this.level, required this.email});

  final String? level;
  final String email;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    final level = this.level;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (level != null) ...[
          Text(level, style: style),
          const SizedBox(width: AppSpacing.md),
          Container(width: 1, height: 16, color: AppColors.textPrimary),
          const SizedBox(width: AppSpacing.md),
        ],
        Flexible(
          child: Text(email, style: style, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}