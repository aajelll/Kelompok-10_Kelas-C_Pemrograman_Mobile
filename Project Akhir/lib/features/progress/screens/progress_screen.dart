import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/streak_flame_icon.dart';
import '../../auth/providers/auth_provider.dart';
import '../../notification/providers/reminder_provider.dart';
import '../../streak/providers/streak_provider.dart';
import '../../vocabulary/providers/favorites_provider.dart';
import '../../vocabulary/providers/vocabulary_provider.dart' show LoadStatus;
import '../providers/progress_provider.dart';
import '../../../core/providers/theme_provider.dart';
import 'quiz_history_screen.dart';
import 'edit_profile_screen.dart';
import 'favorites_progress_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final progress = context.watch<ProgressProvider>();
    final streak = context.watch<StreakProvider>();
    final reminder = context.watch<ReminderProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final text = Theme.of(context).textTheme;

    final name = auth.displayName;
    final email = auth.email;
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    final favCount = favorites.status == LoadStatus.success ? favorites.count : 0;
    final quizCount = progress.status == LoadStatus.success ? progress.completedCount : 0;
    final lastResult = progress.lastResult;
    final lastScore = lastResult == null
        ? '-'
        : '${lastResult.score}/${lastResult.totalQuestions}';

    // Level berdasarkan jumlah kuis
    final level = _levelInfo(quizCount);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Header ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(AppRadius.xl)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
                  child: Column(
                    children: [
                      // ── Profil ──
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const EditProfileScreen())),
                        child: Row(
                          children: [
                            // Avatar
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.25),
                                border: Border.all(
                                    color: Colors.white, width: 2),
                              ),
                              child: auth.photoBytes != null
                                  ? ClipOval(
                                      child: Image.memory(
                                        auth.photoBytes!,
                                        width: 64,
                                        height: 64,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Center(
                                      child: Text(
                                        initial,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name.isEmpty ? 'Pengguna' : name,
                                      style: text.titleLarge?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700)),
                                  Text(email,
                                      style: text.bodySmall?.copyWith(
                                          color: Colors.white.withValues(alpha: 0.8))),
                                  const SizedBox(height: AppSpacing.xs),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(
                                          AppRadius.full),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          level.icon,
                                          color: level.color,
                                          size: 15,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(level.label,
                                            style: text.bodySmall?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right,
                                color: Colors.white, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      // ── Stat Row ──
                      Row(
                        children: [
                          _HeaderStat(
                              value: '$favCount', label: 'Favorit',
                              icon: Icons.favorite_rounded),
                          _HeaderStat(
                              value: '$quizCount', label: 'Kuis',
                              icon: Icons.fact_check_rounded),
                          _HeaderStat(
                              value: '${streak.count}', label: 'Streak',
                              icon: Icons.local_fire_department_rounded),
                          _HeaderStat(
                              value: lastScore, label: 'Skor Terakhir',
                              icon: Icons.emoji_events_rounded),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Menu Cards ──────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Kata Favorit
                _MenuCard(
                  icon: Icons.favorite_rounded,
                  iconColor: const Color(0xFFFF6584),
                  title: 'Kata Favorit',
                  subtitle: '$favCount kata tersimpan',
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const FavoritesProgressScreen())),
                ),
                const SizedBox(height: AppSpacing.sm),

                // Kuis Selesai
                _MenuCard(
                  icon: Icons.fact_check_rounded,
                  iconColor: AppColors.primary,
                  title: 'Kuis Selesai',
                  subtitle: '$quizCount kuis diselesaikan',
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const QuizHistoryScreen())),
                ),
                const SizedBox(height: AppSpacing.sm),

                // Pengingat
                _ReminderCard(reminder: reminder),
                const SizedBox(height: AppSpacing.sm),

                // Dark Mode
                _DarkModeCard(themeProvider: themeProvider),
                const SizedBox(height: AppSpacing.sm),

                // Streak detail
                _MenuCard(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: StreakFlameIcon.colorFor(streak.level,
                      alive: streak.isAlive),
                  leading: StreakFlameIcon(
                    alive: streak.isAlive,
                    level: streak.level,
                    size: 28,
                  ),
                  title: 'Streak Belajar',
                  subtitle: '${streak.count} hari beruntun • ${streak.level.label}',
                  onTap: () => _showStreakSheet(context, streak),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Logout
                OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context, auth),
                  icon: const Icon(Icons.logout_rounded,
                      color: AppColors.error),
                  label: const Text('Keluar',
                      style: TextStyle(color: AppColors.error)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    side: const BorderSide(color: AppColors.error),
                    foregroundColor: AppColors.error,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  ({String label, IconData icon, Color color}) _levelInfo(int quizCount) {
    if (quizCount >= 50) {
      return (
        label: 'Expert',
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFFFFD700),
      );
    }
    if (quizCount >= 20) {
      return (
        label: 'Advanced',
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFFFFD700),
      );
    }
    if (quizCount >= 10) {
      return (
        label: 'Intermediate',
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFF93C5FD),
      );
    }
    if (quizCount >= 3) {
      return (
        label: 'Elementary',
        icon: Icons.directions_run_rounded,
        color: const Color(0xFF93C5FD),
      );
    }
    return (
      label: 'Beginner',
      icon: Icons.directions_run_rounded,
      color: const Color(0xFFFFD700),
    );
  }

  void _showStreakSheet(BuildContext context, StreakProvider streak) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      builder: (_) => _StreakSheet(streak: streak),
    );
  }

  Future<void> _confirmLogout(
      BuildContext context, AuthProvider auth) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text('Kamu yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Keluar',
                  style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (ok == true) await auth.logout();
  }
}

// ── Header Stat ──────────────────────────────────────────────────────────────
class _HeaderStat extends StatelessWidget {
  const _HeaderStat(
      {required this.value, required this.label, required this.icon});
  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.85), size: 20),
          const SizedBox(height: AppSpacing.xs),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 18)),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.75), fontSize: 10),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ── Menu Card ────────────────────────────────────────────────────────────────
class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.leading,
  });
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Center(
              child: leading ?? Icon(icon, color: iconColor, size: 24),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleSmall),
                Text(subtitle, style: text.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

// ── Reminder Card ────────────────────────────────────────────────────────────
class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.reminder});
  final ReminderProvider reminder;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final s = reminder.settings;
    const iconColor = Color(0xFFFF9F43);

    return AppCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(Icons.alarm_rounded,
                color: iconColor, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pengingat Belajar', style: text.titleSmall),
                Text(
                  s.enabled
                      ? 'Aktif setiap hari pukul ${s.timeLabel}'
                      : 'Nonaktif',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          Switch(
            value: s.enabled,
            onChanged: reminder.busy
                ? null
                : (val) async {
                    if (val) {
                      // Tampilkan popup pilih jam
                      await _pickTime(context, reminder);
                    } else {
                      await reminder.setEnabled(false);
                    }
                  },
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime(
      BuildContext context, ReminderProvider reminder) async {
    final s = reminder.settings;
    // Tampilkan dialog pilih jam dengan format AM/PM
    await showDialog<void>(
      context: context,
      builder: (ctx) => _TimePickerDialog(
        initialHour: s.hour,
        initialMinute: s.minute,
        onConfirm: (h, m) async {
          await reminder.setEnabled(true);
          await reminder.setTime(h, m);
        },
      ),
    );
  }
}

class _TimePickerDialog extends StatefulWidget {
  const _TimePickerDialog({
    required this.initialHour,
    required this.initialMinute,
    required this.onConfirm,
  });
  final int initialHour;
  final int initialMinute;
  final Future<void> Function(int hour, int minute) onConfirm;

  @override
  State<_TimePickerDialog> createState() => _TimePickerDialogState();
}

class _TimePickerDialogState extends State<_TimePickerDialog> {
  late int _hour;
  late int _minute;
  late bool _isAm;

  @override
  void initState() {
    super.initState();
    _hour = widget.initialHour;
    _minute = widget.initialMinute;
    _isAm = _hour < 12;
  }

  int get _hour12 => _hour == 0 ? 12 : (_hour > 12 ? _hour - 12 : _hour);
  int get _hour24 => _isAm ? (_hour12 == 12 ? 0 : _hour12) : (_hour12 == 12 ? 12 : _hour12 + 12);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('Atur Waktu Pengingat'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Jam
              _TimeSpinner(
                value: _hour12,
                min: 1,
                max: 12,
                onChanged: (v) => setState(() => _hour = v),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Text(':', style: text.headlineMedium),
              ),
              // Menit
              _TimeSpinner(
                value: _minute,
                min: 0,
                max: 59,
                onChanged: (v) => setState(() => _minute = v),
                padded: true,
              ),
              const SizedBox(width: AppSpacing.md),
              // AM/PM
              Column(
                children: [
                  _AmPmButton(label: 'AM', selected: _isAm,
                      onTap: () => setState(() => _isAm = true)),
                  const SizedBox(height: AppSpacing.xs),
                  _AmPmButton(label: 'PM', selected: !_isAm,
                      onTap: () => setState(() => _isAm = false)),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Pengingat akan aktif setiap hari pukul ${_hour12.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')} ${_isAm ? 'AM' : 'PM'}',
            style: text.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal')),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            await widget.onConfirm(_hour24, _minute);
          },
          child: const Text('Atur'),
        ),
      ],
    );
  }
}

class _TimeSpinner extends StatelessWidget {
  const _TimeSpinner({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.padded = false,
  });
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        IconButton(
          icon: const Icon(Icons.keyboard_arrow_up_rounded),
          onPressed: () => onChanged(value >= max ? min : value + 1),
        ),
        Text(
          padded
              ? value.toString().padLeft(2, '0')
              : value.toString(),
          style: text.headlineMedium?.copyWith(
              color: AppColors.primary, fontWeight: FontWeight.w700),
        ),
        IconButton(
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          onPressed: () => onChanged(value <= min ? max : value - 1),
        ),
      ],
    );
  }
}

class _AmPmButton extends StatelessWidget {
  const _AmPmButton(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.primarySoft,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Text(label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.primary,
              fontWeight: FontWeight.w700,
            )),
      ),
    );
  }
}

// ── Dark Mode Card ───────────────────────────────────────────────────────────
class _DarkModeCard extends StatelessWidget {
  const _DarkModeCard({required this.themeProvider});
  final ThemeProvider themeProvider;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const iconColor = AppColors.primary;

    return AppCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              themeProvider.isDark
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
              color: iconColor,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mode Tampilan', style: text.titleSmall),
                Text(
                  themeProvider.isDark ? 'Mode Gelap' : 'Mode Terang',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          Switch(
            value: themeProvider.isDark,
            onChanged: (_) => themeProvider.toggle(),
          ),
        ],
      ),
    );
  }
}

// ── Streak Sheet ─────────────────────────────────────────────────────────────
class _StreakSheet extends StatelessWidget {
  const _StreakSheet({required this.streak});
  final StreakProvider streak;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final levels = StreakLevel.values;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          StreakFlameIcon(
            alive: streak.isAlive,
            level: streak.level,
            size: 80,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Streak Belajar', style: text.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            streak.isAlive
                ? '${streak.count} hari beruntun!'
                : 'Streakmu sedang mati',
            style: text.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Level Tersedia', style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ...levels.map((l) {
            final isActive = l.index <= streak.level.index && streak.isAlive;
            return ListTile(
              leading: StreakFlameIcon(
                alive: true,
                level: l,
                size: 32,
              ),
              title: Text(l.label),
              subtitle: Text(l.description),
              trailing: isActive
                  ? const Icon(Icons.check_circle_rounded,
                      color: AppColors.success)
                  : null,
            );
          }),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
