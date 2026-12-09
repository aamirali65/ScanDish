import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/app_theme.dart';
import 'core/config/app_router.dart';
import 'core/logging/app_logger.dart';
import 'core/logging/crash_reporter.dart';
import 'core/services/providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  CrashReporting.instance.installGlobalHandlers();

  // Global error widget: any unhandled build error renders a neutral fallback
  // instead of the red-and-yellow debug box.
  ErrorWidget.builder = (errorDetails) {
    AppLogger.e('render', 'Widget build failed', errorDetails.exception, errorDetails.stack);
    return const Center(
      child: Text(
        'Something went wrong on this screen. Please try again.',
        textAlign: TextAlign.center,
      ),
    );
  };

  AppLogger.i('app', 'ScanDish starting');
  runApp(
    const ProviderScope(
      child: ScanDishApp(),
    ),
  );
}

class ScanDishApp extends ConsumerWidget {
  const ScanDishApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'ScanDish',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: AppRouter.router,
    );
  }
}
