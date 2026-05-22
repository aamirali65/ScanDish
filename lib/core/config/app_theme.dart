import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // Curated Japandi Color Palette from Stitch Design System
  static const Color primaryTeal = Color(0xFF006971);
  static const Color primaryTealContainer = Color(0xFF00A9B6);
  static const Color onPrimary = Color(0xFFFFFFFF);
  
  static const Color backgroundLight = Color(0xFFFCF9F8);
  static const Color surfaceLight = Color(0xFFFCF9F8);
  static const Color surfaceContainerLow = Color(0xFFF6F3F2);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerHigh = Color(0xFFEBE7E7);
  
  static const Color textPrimary = Color(0xFF111111);
  static const Color textSecondary = Color(0xFF666666);
  static const Color outline = Color(0xFF6D797B);
  static const Color outlineVariant = Color(0xFFBCC9CB);
  
  static const Color accentOrange = Color(0xFFFFB84D); // Warm Orange for active timers, insight borders
  static const Color softRed = Color(0xFFFF6B6B); // Alert, favorite interaction
  
  // Custom Shapes & Radius
  static const double buttonRadius = 18.0;
  static const double cardRadius = 28.0;
  static const double dialogRadius = 32.0;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryTeal,
      colorScheme: const ColorScheme.light(
        primary: primaryTeal,
        onPrimary: onPrimary,
        primaryContainer: primaryTealContainer,
        secondary: textSecondary,
        background: backgroundLight,
        surface: surfaceLight,
        surfaceVariant: surfaceContainerLow,
        onBackground: textPrimary,
        onSurface: textPrimary,
        onSurfaceVariant: textSecondary,
        error: softRed,
        outline: outline,
        outlineVariant: outlineVariant,
      ),
      scaffoldBackgroundColor: backgroundLight,
      textTheme: GoogleFonts.nunitoTextTheme().copyWith(
        displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 40.0,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.02,
          color: textPrimary,
          height: 1.2,
        ),
        headlineLarge: GoogleFonts.playfairDisplay(
          fontSize: 32.0,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.01,
          color: textPrimary,
          height: 1.25,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          fontSize: 24.0,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          height: 1.33,
        ),
        titleLarge: GoogleFonts.playfairDisplay(
          fontSize: 20.0,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: GoogleFonts.nunito(
          fontSize: 18.0,
          fontWeight: FontWeight.w400,
          color: textPrimary,
          height: 1.55,
        ),
        bodyMedium: GoogleFonts.nunito(
          fontSize: 16.0,
          fontWeight: FontWeight.w400,
          color: textPrimary,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.nunito(
          fontSize: 14.0,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.01,
          color: textPrimary,
          height: 1.43,
        ),
        labelSmall: GoogleFonts.nunito(
          fontSize: 12.0,
          fontWeight: FontWeight.w500,
          color: textSecondary,
          height: 1.33,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceLight,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryTeal),
        titleTextStyle: TextStyle(
          color: primaryTeal,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryTeal,
          foregroundColor: onPrimary,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: GoogleFonts.nunito(
            fontSize: 14.0,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.01,
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textSecondary,
          side: const BorderSide(color: outlineVariant, width: 1),
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: GoogleFonts.nunito(
            fontSize: 14.0,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.01,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: const BorderSide(color: primaryTeal, width: 2),
        ),
        hintStyle: GoogleFonts.nunito(
          color: textSecondary,
          fontSize: 16,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
    );
  }
}
