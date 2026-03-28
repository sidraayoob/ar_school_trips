import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  // Primary teal palette (from Figma)
  static const Color primary        = Color(0xFF2A7A6F);
  static const Color primaryLight   = Color(0xFF3D9E8E);
  static const Color primaryDark    = Color(0xFF1B5C52);
  static const Color primarySurface = Color(0xFFE6F4F1);
  static const Color primaryMid     = Color(0xFFB2D9D3);

  // Accent gold for achievements/badges
  static const Color accent         = Color(0xFFF5A623);
  static const Color accentLight    = Color(0xFFFBC55A);
  static const Color accentSurface  = Color(0xFFFFF8E7);

  // Backgrounds
  static const Color background     = Color(0xFFF5F7F6);
  static const Color surface        = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0F4F2);
  static const Color cardBg         = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary    = Color(0xFF1A2926);
  static const Color textSecondary  = Color(0xFF4A6560);
  static const Color textHint       = Color(0xFF9EB5B0);
  static const Color textOnPrimary  = Color(0xFFFFFFFF);

  // Semantic
  static const Color success        = Color(0xFF3AAF72);
  static const Color successSurface = Color(0xFFEAF7EE);
  static const Color error          = Color(0xFFE53935);
  static const Color errorSurface   = Color(0xFFFDECEB);
  static const Color warning        = Color(0xFFFF9800);
  static const Color warningSurface = Color(0xFFFFF4E5);
  static const Color info           = Color(0xFF2196F3);

  // Border
  static const Color border         = Color(0xFFDDE8E5);
  static const Color divider        = Color(0xFFECF2F0);

  // Subject tag colors
  static const List<Color> subjectColors = [
    Color(0xFF4CAF82), // History - green
    Color(0xFF5B8FFF), // Science - blue
    Color(0xFFFF7043), // Geography - orange
    Color(0xFF9C27B0), // Art - purple
    Color(0xFFFF9800), // Mathematics - amber
    Color(0xFF00BCD4), // Biology - cyan
    Color(0xFFE91E63), // Technology - pink
  ];

  // Badge tier colors
  static const Color bronze         = Color(0xFFCD7F32);
  static const Color silver         = Color(0xFF9E9E9E);
  static const Color gold           = Color(0xFFFFD700);

  // Gradient colors
  static const List<Color> heroGradient = [Color(0xFF2A7A6F), Color(0xFF1B5C52)];
  static const List<Color> cardGradient = [Color(0xFF3D9E8E), Color(0xFF2A7A6F)];
}

class AppTheme {
  AppTheme._();

  static ThemeData get theme {
    final base = ThemeData(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        background: AppColors.background,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimary,
        onBackground: AppColors.textPrimary,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: _buildTextTheme(),
      appBarTheme: _appBarTheme(),
      bottomNavigationBarTheme: _bottomNavTheme(),
      elevatedButtonTheme: _elevatedButtonTheme(),
      outlinedButtonTheme: _outlinedButtonTheme(),
      textButtonTheme: _textButtonTheme(),
      inputDecorationTheme: _inputTheme(),
      cardTheme: _cardTheme(),
      chipTheme: _chipTheme(),
      dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: _dialogTheme(),
    );
  }

  static TextTheme _buildTextTheme() {
    return TextTheme(
      // Display — Playfair Display (headings per Figma)
      displayLarge: GoogleFonts.playfairDisplay(fontSize: 36, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.15),
      displayMedium: GoogleFonts.playfairDisplay(fontSize: 30, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.2),
      displaySmall: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.25),
      headlineLarge: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      headlineMedium: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      headlineSmall: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      // Body & Labels — Inter (body text per Figma)
      titleLarge: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      titleMedium: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      titleSmall: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
      bodyLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textPrimary, height: 1.55),
      bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textPrimary, height: 1.5),
      bodySmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.45),
      labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary, letterSpacing: 0.1),
      labelMedium: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
      labelSmall: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textHint, letterSpacing: 0.4),
    );
  }

  static AppBarTheme _appBarTheme() => AppBarTheme(
    backgroundColor: AppColors.surface,
    foregroundColor: AppColors.textPrimary,
    elevation: 0,
    scrolledUnderElevation: 1,
    shadowColor: Colors.black.withOpacity(0.08),
    centerTitle: true,
    titleTextStyle: GoogleFonts.playfairDisplay(
      fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
    ),
    iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 22),
    surfaceTintColor: Colors.transparent,
  );

  static BottomNavigationBarThemeData _bottomNavTheme() =>
      const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w400),
      );

  static ElevatedButtonThemeData _elevatedButtonTheme() =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.2),
        ),
      );

  static OutlinedButtonThemeData _outlinedButtonTheme() =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      );

  static TextButtonThemeData _textButtonTheme() =>
      TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        ),
      );

  static InputDecorationTheme _inputTheme() => InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surfaceVariant,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error, width: 1),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error, width: 1.5),
    ),
    hintStyle: GoogleFonts.inter(color: AppColors.textHint, fontSize: 14),
    labelStyle: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14),
    errorStyle: GoogleFonts.inter(color: AppColors.error, fontSize: 12),
    prefixIconColor: AppColors.textHint,
    suffixIconColor: AppColors.textHint,
  );

  static CardThemeData _cardTheme() => const CardThemeData(
    color: AppColors.surface,
    elevation: 0,
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
  );

  static DialogThemeData _dialogTheme() => DialogThemeData(
    backgroundColor: AppColors.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    titleTextStyle: GoogleFonts.playfairDisplay(
      fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
    ),
  );

  static ChipThemeData _chipTheme() => ChipThemeData(
    backgroundColor: AppColors.surfaceVariant,
    selectedColor: AppColors.primarySurface,
    labelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
    secondaryLabelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
    side: BorderSide.none,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    checkmarkColor: AppColors.primary,
  );
}

// Convenience extension
extension AppTextStyles on BuildContext {
  TextTheme get txt => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
}
