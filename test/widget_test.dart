import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scandish/core/config/app_router.dart';
import 'package:scandish/features/onboarding/splash_screen.dart';
import 'package:scandish/main.dart';

void main() {
  testWidgets('app boots into the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ScanDishApp(),
      ),
    );

    expect(find.byType(ScanDishApp), findsOneWidget);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('ScanDish'), findsOneWidget);

    // Remove the tree before the splash navigation timer fires. Disposing the
    // screen must cancel the timer, otherwise the test fails with
    // "A Timer is still pending even after the widget tree was disposed".
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('splash navigation timer is cancelled on dispose',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ScanDishApp(),
      ),
    );
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());

    // Advance past the splash delay: nothing should navigate or throw.
    await tester.pump(const Duration(seconds: 4));
    expect(find.byType(SplashScreen), findsNothing);
  });

  test('router exposes every declared route', () {
    final paths = AppRouter.router.configuration.routes
        .whereType<GoRoute>()
        .map((route) => route.path)
        .toSet();

    expect(
      paths,
      containsAll(<String>[
        AppRouter.splash,
        AppRouter.onboarding,
        AppRouter.login,
        AppRouter.register,
        AppRouter.forgotPassword,
        AppRouter.home,
        AppRouter.scanner,
        AppRouter.scanResult,
        AppRouter.recipeDetails,
        AppRouter.uploadRecipe,
        AppRouter.aiChat,
        AppRouter.premium,
        AppRouter.settings,
        AppRouter.notifications,
      ]),
    );
  });
}
