import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ── Light ──────────────────────────────────────────────────────────────────
  static const primary = Color(0xFF6C63FF);       // violet utama
  static const primaryDark = Color(0xFF5A52E0);
  static const primarySoft = Color(0xFFEEEDFF);
  static const secondary = Color(0xFFFF6584);     // pink aksen
  static const accent = Color(0xFF43CBFF);        // cyan aksen
  static const background = Color(0xFFF4F6FB);
  static const surface = Colors.white;
  static const border = Color(0xFFE4E9F2);
  static const textPrimary = Color(0xFF1A1D3B);
  static const textSecondary = Color(0xFF6B7280);
  static const success = Color(0xFF10B981);
  static const error = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);

  // ── Dark ───────────────────────────────────────────────────────────────────
  static const darkBackground = Color(0xFF0F1123);
  static const darkSurface = Color(0xFF1A1D35);
  static const darkCard = Color(0xFF222541);
  static const darkBorder = Color(0xFF2E3156);
  static const darkTextPrimary = Color(0xFFF1F3FF);
  static const darkTextSecondary = Color(0xFF8A8FB5);

  // ── Gradients ──────────────────────────────────────────────────────────────
  static const gradientPrimary = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF9B59B6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradientHome = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF43CBFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradientStreak1 = LinearGradient(   // awal: kuning-oranye
    colors: [Color(0xFFFFD93D), Color(0xFFFF6B35)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  static const gradientStreak2 = LinearGradient(   // tengah: oranye-merah
    colors: [Color(0xFFFF6B35), Color(0xFFE63946)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  static const gradientStreak3 = LinearGradient(   // tinggi: merah-ungu
    colors: [Color(0xFFE63946), Color(0xFF9B59B6)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppSpacing {
  static const xs = 4.0, sm = 8.0, md = 16.0, lg = 24.0, xl = 32.0, xxl = 48.0;
}

class AppRadius {
  static const sm = 10.0, md = 14.0, lg = 20.0, xl = 28.0, full = 999.0;
}

class AppTheme {
  static ThemeData get light => _build(false);
  static ThemeData get dark => _build(true);

  static ThemeData _build(bool isDark) {
    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    final surf = isDark ? AppColors.darkCard : AppColors.surface;
    final textPri = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final bord = isDark ? AppColors.darkBorder : AppColors.border;

    final base = GoogleFonts.poppinsTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: isDark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.secondary,
        surface: surf,
        error: AppColors.error,
        primaryContainer: AppColors.primarySoft,
      ),
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: textPri,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textPri,
        ),
      ),
      textTheme: base.copyWith(
        displayLarge: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w800, color: textPri),
        headlineMedium: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: textPri, letterSpacing: -0.3),
        titleLarge: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: textPri),
        titleMedium: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: textPri),
        titleSmall: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: textPri),
        bodyLarge: GoogleFonts.poppins(fontSize: 16, height: 1.5, color: textPri),
        bodyMedium: GoogleFonts.poppins(fontSize: 14, height: 1.5, color: textPri),
        bodySmall: GoogleFonts.poppins(fontSize: 12, height: 1.4, color: textSec),
        labelLarge: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: textPri),
      ),
      cardColor: surf,
      dividerColor: bord,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: bord,
          disabledForegroundColor: textSec,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(64, 52),
          side: const BorderSide(color: AppColors.primary),
          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surf,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        hintStyle: GoogleFonts.poppins(color: textSec, fontSize: 14),
        labelStyle: GoogleFonts.poppins(color: textSec, fontSize: 14),
        prefixIconColor: textSec,
        suffixIconColor: textSec,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: bord),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: bord),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surf,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primarySoft,
        elevation: 12,
        shadowColor: const Color(0x2A6C63FF),
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.primary : textSec,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? AppColors.primary : textSec,
          );
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? AppColors.primary : const Color(0xFFCBD5E1)),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.primarySoft,
      ),
      dividerTheme: DividerThemeData(color: bord, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.darkCard : AppColors.textPrimary,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.primarySoft,
        labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.full)),
        side: BorderSide.none,
      ),
    );
  }
}
