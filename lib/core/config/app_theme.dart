import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Theme-aware design tokens. Read these through `context.appColors` so every
/// widget follows the active light/dark theme instead of a hardcoded palette.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color primaryTeal;
  final Color primaryTealContainer;
  final Color onPrimary;
  final Color background;
  final Color surface;
  final Color surfaceContainerLow;
  final Color surfaceContainerLowest;
  final Color surfaceContainerHigh;
  final Color textPrimary;
  final Color textSecondary;
  final Color outline;
  final Color outlineVariant;
  final Color accentOrange;
  final Color softRed;

  const AppColors({
    required this.primaryTeal,
    required this.primaryTealContainer,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.surfaceContainerLow,
    required this.surfaceContainerLowest,
    required this.surfaceContainerHigh,
    required this.textPrimary,
    required this.textSecondary,
    required this.outline,
    required this.outlineVariant,
    required this.accentOrange,
    required this.softRed,
  });

  /// Warm Japandi light palette (approved design).
  static const AppColors light = AppColors(
    primaryTeal: AppTheme.primaryTeal,
    primaryTealContainer: AppTheme.primaryTealContainer,
    onPrimary: AppTheme.onPrimary,
    background: AppTheme.backgroundLight,
    surface: AppTheme.surfaceLight,
    surfaceContainerLow: AppTheme.surfaceContainerLow,
    surfaceContainerLowest: AppTheme.surfaceContainerLowest,
    surfaceContainerHigh: AppTheme.surfaceContainerHigh,
    textPrimary: AppTheme.textPrimary,
    textSecondary: AppTheme.textSecondary,
    outline: AppTheme.outline,
    outlineVariant: AppTheme.outlineVariant,
    accentOrange: AppTheme.accentOrange,
    softRed: AppTheme.softRed,
  );

  /// Warm charcoal dark palette. Same hue relationships as light, not an
  /// inverted copy: surfaces get lighter as they rise, teal gets lighter so it
  /// keeps contrast on dark, and body text stays warm off-white.
  static const AppColors dark = AppColors(
    primaryTeal: Color(0xFF7ADCE2),
    primaryTealContainer: Color(0xFF2FC2CE),
    onPrimary: Color(0xFF00363A),
    background: Color(0xFF151110),
    surface: Color(0xFF151110),
    surfaceContainerLow: Color(0xFF211C1B),
    surfaceContainerLowest: Color(0xFF292322),
    surfaceContainerHigh: Color(0xFF352E2D),
    textPrimary: Color(0xFFF4EFEA),
    textSecondary: Color(0xFFB5ACA6),
    outline: Color(0xFF8C9698),
    outlineVariant: Color(0xFF4B5354),
    accentOrange: Color(0xFFFFC46B),
    softRed: Color(0xFFFF8F8F),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ?? light;
  }

  @override
  AppColors copyWith({
    Color? primaryTeal,
    Color? primaryTealContainer,
    Color? onPrimary,
    Color? background,
    Color? surface,
    Color? surfaceContainerLow,
    Color? surfaceContainerLowest,
    Color? surfaceContainerHigh,
    Color? textPrimary,
    Color? textSecondary,
    Color? outline,
    Color? outlineVariant,
    Color? accentOrange,
    Color? softRed,
  }) {
    return AppColors(
      primaryTeal: primaryTeal ?? this.primaryTeal,
      primaryTealContainer: primaryTealContainer ?? this.primaryTealContainer,
      onPrimary: onPrimary ?? this.onPrimary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      surfaceContainerLowest:
          surfaceContainerLowest ?? this.surfaceContainerLowest,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      accentOrange: accentOrange ?? this.accentOrange,
      softRed: softRed ?? this.softRed,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primaryTeal: Color.lerp(primaryTeal, other.primaryTeal, t)!,
      primaryTealContainer: Color.lerp(
        primaryTealContainer,
        other.primaryTealContainer,
        t,
      )!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceContainerLow: Color.lerp(
        surfaceContainerLow,
        other.surfaceContainerLow,
        t,
      )!,
      surfaceContainerLowest: Color.lerp(
        surfaceContainerLowest,
        other.surfaceContainerLowest,
        t,
      )!,
      surfaceContainerHigh: Color.lerp(
        surfaceContainerHigh,
        other.surfaceContainerHigh,
        t,
      )!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      accentOrange: Color.lerp(accentOrange, other.accentOrange, t)!,
      softRed: Color.lerp(softRed, other.softRed, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => AppColors.of(this);
}

class AppTheme {
  AppTheme._();

  // Curated Japandi Color Palette from Stitch Design System (light values).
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

  static const Color accentOrange = Color(
    0xFFFFB84D,
  ); // Warm Orange for active timers, insight borders
  static const Color softRed = Color(0xFFFF6B6B); // Alert, favorite interaction

  // Custom Shapes & Radius
  static const double buttonRadius = 18.0;
  static const double cardRadius = 28.0;
  static const double dialogRadius = 32.0;

  static ThemeData get lightTheme {
    return _build(brightness: Brightness.light, colors: AppColors.light);
  }

  static ThemeData get darkTheme {
    return _build(brightness: Brightness.dark, colors: AppColors.dark);
  }

  static ThemeData _build({
    required Brightness brightness,
    required AppColors colors,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: colors.primaryTeal,
      extensions: [colors],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primaryTeal,
        onPrimary: colors.onPrimary,
        primaryContainer: colors.primaryTealContainer,
        onPrimaryContainer: colors.onPrimary,
        secondary: colors.primaryTeal,
        onSecondary: colors.onPrimary,
        secondaryContainer: colors.primaryTeal.withValues(alpha: 0.12),
        onSecondaryContainer: colors.textPrimary,
        surface: colors.surface,
        onSurface: colors.textPrimary,
        onSurfaceVariant: colors.textSecondary,
        error: colors.softRed,
        onError: colors.onPrimary,
        outline: colors.outline,
        outlineVariant: colors.outlineVariant,
        surfaceContainerHighest: colors.surfaceContainerHigh,
        surfaceContainerHigh: colors.surfaceContainerHigh,
        surfaceContainerLow: colors.surfaceContainerLow,
        surfaceContainerLowest: colors.surfaceContainerLowest,
      ),
      scaffoldBackgroundColor: colors.background,
      textTheme: _textTheme(colors),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: colors.primaryTeal),
        titleTextStyle: TextStyle(
          color: colors.primaryTeal,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primaryTeal,
          foregroundColor: colors.onPrimary,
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
          foregroundColor: colors.textSecondary,
          side: BorderSide(color: colors.outlineVariant, width: 1),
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
        fillColor: colors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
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
          borderSide: BorderSide(color: colors.primaryTeal, width: 2),
        ),
        hintStyle: GoogleFonts.nunito(
          color: colors.textSecondary,
          fontSize: 16,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
      ),
    );
  }

  static TextTheme _textTheme(AppColors colors) {
    return GoogleFonts.nunitoTextTheme().copyWith(
      displayLarge: GoogleFonts.playfairDisplay(
        fontSize: 40.0,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.02,
        color: colors.textPrimary,
        height: 1.2,
      ),
      headlineLarge: GoogleFonts.playfairDisplay(
        fontSize: 32.0,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.01,
        color: colors.textPrimary,
        height: 1.25,
      ),
      headlineMedium: GoogleFonts.playfairDisplay(
        fontSize: 24.0,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
        height: 1.33,
      ),
      titleLarge: GoogleFonts.playfairDisplay(
        fontSize: 20.0,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      bodyLarge: GoogleFonts.nunito(
        fontSize: 18.0,
        fontWeight: FontWeight.w400,
        color: colors.textPrimary,
        height: 1.55,
      ),
      bodyMedium: GoogleFonts.nunito(
        fontSize: 16.0,
        fontWeight: FontWeight.w400,
        color: colors.textPrimary,
        height: 1.5,
      ),
      labelLarge: GoogleFonts.nunito(
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.01,
        color: colors.textPrimary,
        height: 1.43,
      ),
      labelSmall: GoogleFonts.nunito(
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        color: colors.textSecondary,
        height: 1.33,
      ),
    );
  }
}
