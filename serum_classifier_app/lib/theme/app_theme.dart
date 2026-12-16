/// app_theme.dart – Style 1: Bovine Organic design tokens (warm alabaster &
/// organic emerald in light mode, deep forest-obsidian in dark mode), plus
/// Bio-Clinical Minimal blue accents for the Capture Guide.
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary brand accents (Bovine Organic Emerald)
  static const Color primaryTeal = Color(0xFF059669); // emerald-600
  static const Color primaryTealDark = Color(0xFF047857); // emerald-700
  static const Color emeraldLight = Color(0xFF10B981); // emerald-500
  static const Color emeraldSoft = Color(0xFFECFDF5); // emerald-50
  static const Color emeraldMint = Color(0xFFD1FAE5); // emerald-100

  // Bio-Clinical Minimal blue accents (used on Guide screen)
  static const Color secondaryBlue = Color(0xFF2563EB); // blue-600
  static const Color secondaryBlueLight = Color(0xFF38BDF8); // sky-400

  // Biomarker accents (Results screen)
  static const Color hbRose = Color(0xFFE11D48); // rose-600
  static const Color hbRoseDark = Color(0xFFFB7185); // rose-400
  static const Color hbRoseBg = Color(0xFFFFF1F2); // rose-50
  static const Color biliAmber = Color(0xFFD97706); // amber-600
  static const Color biliAmberDark = Color(0xFFFBBF24); // amber-400
  static const Color biliAmberBg = Color(0xFFFFFBEB); // amber-50

  // Light mode surfaces & text (Bovine Organic warm alabaster)
  static const Color background = Color(0xFFF7F6F2);
  static const Color backgroundBottom = Color(0xFFF3F1EA);
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardGradientStart = Color(0xFFFFFFFF);
  static const Color cardGradientEnd = Color(0xFFFAFAF9);
  static const Color cardGradientBlueEnd = Color(0xFFF0FDF4);
  static const Color textPrimary = Color(0xFF0F172A); // slate-900
  static const Color textSecondary = Color(0xFF64748B); // slate-500
  static const Color border = Color(0xFFE7E5E4); // stone-200
  static const Color surfaceSubtle = Color(0xFFFAFAF9); // stone-50
  static const Color surfaceDropzone = Color(0xFFF4FAF7);

  // Dark mode surfaces & text (Bovine Organic obsidian forest)
  static const Color darkBackground = Color(0xFF0B1110);
  static const Color darkBackgroundBottom = Color(0xFF0E1514);
  static const Color darkCard = Color(0xFF131C1A);
  static const Color darkCardGradientStart = Color(0xFF16221F);
  static const Color darkCardGradientEnd = Color(0xFF101917);
  static const Color darkCardGradientBlueEnd = Color(0xFF11211C);
  static const Color darkTextPrimary = Color(0xFFF1F5F9); // slate-100
  static const Color darkTextSecondary = Color(0xFF94A3B8); // slate-400
  static const Color darkBorder = Color(0xFF1F2E2A);
  static const Color darkSurfaceSubtle = Color(0xFF0C1311);
  static const Color darkSurfaceDeep = Color(0xFF0B0F0E);

  // Status colors (light)
  static const Color warningText = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color successText = Color(0xFF047857);
  static const Color successBg = Color(0xFFD1FAE5);
  static const Color errorText = Color(0xFFBE123C);
  static const Color errorBg = Color(0xFFFFE4E6);

  // Status colors (dark)
  static const Color darkWarningText = Color(0xFFFBBF24);
  static const Color darkWarningBg = Color(0xFF3B2A12);
  static const Color darkSuccessText = Color(0xFF34D399);
  static const Color darkSuccessBg = Color(0xFF0F3529);
  static const Color darkErrorText = Color(0xFFFB7185);
  static const Color darkErrorBg = Color(0xFF3B151B);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
}

class AppSpacing {
  static const double horizontal = 18.0;
  static const double cardPadding = 16.0;
  static const double sectionGap = 14.0;
  static const double cardRadius = 28.0;
  static const double buttonHeight = 54.0;
}

class AppShadows {
  static List<BoxShadow> soft(BuildContext context, {Color? tint}) {
    final isDark = AppColors.isDark(context);
    final shadowColor = tint ?? (isDark ? Colors.black : const Color(0xFF0F172A));
    return [
      BoxShadow(
        color: shadowColor.withValues(alpha: isDark ? 0.42 : 0.06),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
      BoxShadow(
        color: shadowColor.withValues(alpha: isDark ? 0.22 : 0.03),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ];
  }

  static List<BoxShadow> subtle(BuildContext context, {Color? tint}) {
    final isDark = AppColors.isDark(context);
    final shadowColor = tint ?? (isDark ? Colors.black : const Color(0xFF0F172A));
    return [
      BoxShadow(
        color: shadowColor.withValues(alpha: isDark ? 0.30 : 0.05),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ];
  }
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryTeal,
        primary: AppColors.primaryTeal,
        secondary: AppColors.secondaryBlue,
        surface: AppColors.card,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryTeal,
        primary: AppColors.emeraldLight,
        secondary: AppColors.secondaryBlueLight,
        surface: AppColors.darkCard,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
    );

    return base.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: AppColors.darkTextPrimary,
        displayColor: AppColors.darkTextPrimary,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.darkCard,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkCard,
        contentTextStyle: const TextStyle(color: AppColors.darkTextPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
