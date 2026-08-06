import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.accent,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.wood,
        surface: AppColors.cardBackground,
        background: AppColors.background,
        onPrimary: AppColors.text,
        onSecondary: AppColors.parchment,
        onSurface: AppColors.parchment,
        onBackground: AppColors.parchment,
      ),
      textTheme: GoogleFonts.nunitoTextTheme(
        const TextTheme(
          displayLarge: TextStyle(
            fontFamily: 'CormorantGaramond',
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: AppColors.parchment,
          ),
          displayMedium: TextStyle(
            fontFamily: 'CormorantGaramond',
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.parchment,
          ),
          displaySmall: TextStyle(
            fontFamily: 'CormorantGaramond',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.parchment,
          ),
          headlineLarge: TextStyle(
            fontFamily: 'CormorantGaramond',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.parchment,
          ),
          headlineMedium: TextStyle(
            fontFamily: 'CormorantGaramond',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.parchment,
          ),
          headlineSmall: TextStyle(
            fontFamily: 'CormorantGaramond',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.parchment,
          ),
          titleLarge: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.parchment,
          ),
          titleMedium: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.parchment,
          ),
          bodyLarge: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 16,
            color: AppColors.parchment,
          ),
          bodyMedium: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 14,
            color: AppColors.parchment,
          ),
          bodySmall: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 12,
            color: AppColors.parchment,
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.parchment,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.parchment,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.cardBackground,
        elevation: 4,
        shadowColor: AppColors.accent.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: AppColors.accent.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.text,
          elevation: 4,
          shadowColor: AppColors.accent.withOpacity(0.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.accent),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.accent.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
        labelStyle: const TextStyle(
          fontFamily: 'Nunito',
          color: AppColors.parchment,
        ),
        hintStyle: const TextStyle(
          fontFamily: 'Nunito',
          color: AppColors.parchment,
        ),
      ),
      iconTheme: const IconThemeData(
        color: AppColors.accent,
        size: 24,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.wood,
        thickness: 1,
      ),
    );
  }
}
