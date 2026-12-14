import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/config/app_theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  const dark = AppColors.dark;

  group('dark palette contrast', () {
    test('body text passes 4.5:1 on every dark surface', () {
      for (final surface in [
        dark.background,
        dark.surface,
        dark.surfaceContainerLow,
        dark.surfaceContainerLowest,
        dark.surfaceContainerHigh,
      ]) {
        expect(_contrast(dark.textPrimary, surface), greaterThanOrEqualTo(7.0));
        expect(
          _contrast(dark.textSecondary, surface),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('brand teal and filled buttons pass 4.5:1', () {
      expect(
        _contrast(dark.primaryTeal, dark.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(dark.onPrimary, dark.primaryTeal),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('semantic accents stay readable on dark surfaces', () {
      expect(
        _contrast(dark.accentOrange, dark.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(dark.softRed, dark.background),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  group('themes expose tokens', () {
    testWidgets('light and dark themes register AppColors', (tester) async {
      expect(AppTheme.lightTheme.brightness, Brightness.light);
      expect(AppTheme.darkTheme.brightness, Brightness.dark);
      expect(AppTheme.lightTheme.extension<AppColors>(), AppColors.light);
      expect(AppTheme.darkTheme.extension<AppColors>(), AppColors.dark);
    });

    test('light body text still passes 4.5:1', () {
      const light = AppColors.light;
      expect(
        _contrast(light.textPrimary, light.background),
        greaterThanOrEqualTo(7.0),
      );
      expect(
        _contrast(light.textSecondary, light.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(light.primaryTeal, light.background),
        greaterThanOrEqualTo(4.5),
      );
    });
  });
}
