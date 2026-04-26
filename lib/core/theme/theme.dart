import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

/// Tema ottimizzato per totem (touch targets grandi, font leggibili a distanza)
class CosolaTheme {
  CosolaTheme._();

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = GoogleFonts.interTextTheme(base.textTheme).copyWith(
      // Display per titoli grandi totem
      displayLarge: GoogleFonts.inter(
        fontSize: 64,
        fontWeight: FontWeight.w700,
        color: CosolaColors.textPrimary,
      ),
      displayMedium: GoogleFonts.inter(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        color: CosolaColors.textPrimary,
      ),
      headlineLarge: GoogleFonts.inter(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        color: CosolaColors.textPrimary,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: CosolaColors.textPrimary,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: CosolaColors.textPrimary,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 18,
        color: CosolaColors.textPrimary,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 16,
        color: CosolaColors.textSecondary,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );

    return base.copyWith(
      colorScheme: const ColorScheme.light(
        primary: CosolaColors.primary,
        onPrimary: CosolaColors.textOnPrimary,
        secondary: CosolaColors.accent,
        onSecondary: CosolaColors.textOnPrimary,
        surface: CosolaColors.surface,
        onSurface: CosolaColors.textPrimary,
        error: CosolaColors.error,
      ),
      scaffoldBackgroundColor: CosolaColors.background,
      textTheme: textTheme,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CosolaColors.accent,
          foregroundColor: CosolaColors.textOnPrimary,
          minimumSize: const Size(200, 72), // touch target grande
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardTheme(
        color: CosolaColors.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
