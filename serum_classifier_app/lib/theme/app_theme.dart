/// app_theme.dart – Clean Clinical Sapphire Blue & Slate design tokens.
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Brand accents (Clinical Sapphire Blue + Sky Blue)
  static const Color primaryTeal = Color(0xFF1D4ED8);
  static const Color primaryTealDark = Color(0xFF1E40AF);
  static const Color secondaryBlue = Color(0xFF0284C7);
  static const Color secondaryBlueLight = Color(0xFF38BDF8);

  // Light mode surfaces & text
  static const Color background = Color(0xFFF3F6FB);
  static const Color backgroundBottom = Color(0xFFFAFCFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardGradientStart = Color(0xFFFFFFFF);
  static const Color cardGradientEnd = Color(0xFFF4F7FC);
  static const Color cardGradientBlueEnd = Color(0xFFEEF4FF);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color surfaceSubtle = Color(0xFFF8FAFC);

  // Dark mode surfaces & text
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkBackgroundBottom = Color(0xFF111827);
  static const Color darkCard = Color(0xFF172033);
  static const Color darkCardGradientStart = Color(0xFF1C263B);
  static const Color darkCardGradientEnd = Color(0xFF131B2B);
  static const Color darkCardGradientBlueEnd = Color(0xFF162238);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF26334D);
  static const Color darkSurfaceSubtle = Color(0xFF0F172A);

  // Status colors (light)
  static const Color warningText = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color successText = Color(0xFF047857);
  static const Color successBg = Color(0xFFD1FAE5);
  static const Color errorText = Color(0xFFB91C1C);
  static const Color errorBg = Color(0xFFFEE2E2);

  // Status colors (dark)
  static const Color darkWarningText = Color(0xFFFBBF24);
  static const Color darkWarningBg = Color(0xFF3B2A12);
  static const Color darkSuccessText = Color(0xFF34D399);
  static const Color darkSuccessBg = Color(0xFF0F3529);
  static const Color darkErrorText = Color(0xFFF87171);
  static const Color darkErrorBg = Color(0xFF3B151B);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
}

class AppSpacing {
  static const double horizontal = 20.0;
  static const double cardPadding = 18.0;
  static const double sectionGap = 20.0;
  static const double cardRadius = 20.0;
  static const double buttonHeight = 56.0;
}

class AppShadows {
  static List<BoxShadow> soft(BuildContext context, {Color? tint}) {
    final isDark = AppColors.isDark(context);
    final shadowColor = tint ?? (isDark ? Colors.black : const Color(0xFF0F172A));
    return [
      BoxShadow(
        color: shadowColor.withValues(alpha: isDark ? 0.36 : 0.06),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
      BoxShadow(
        color: shadowColor.withValues(alpha: isDark ? 0.20 : 0.03),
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
        color: shadowColor.withValues(alpha: isDark ? 0.28 : 0.05),
        blurRadius: 10,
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
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryTeal,
        primary: AppColors.primaryTeal,
        secondary: AppColors.secondaryBlueLight,
        surface: AppColors.darkCard,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
    );

    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
