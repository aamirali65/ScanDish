import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/app_theme.dart';
import 'core/config/app_router.dart';
import 'core/logging/app_logger.dart';
import 'core/logging/crash_reporter.dart';
import 'core/services/providers.dart';
import 'core/storage/hive_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  CrashReporting.instance.installGlobalHandlers();

  // Persistence is optional: if Hive cannot open (for example a read-only
  // profile), the app still starts with session-only values.
  HiveStore store;
  try {
    store = await HiveStore.open();
  } catch (error, stack) {
    AppLogger.e(
      'storage',
      'Hive failed to open; using memory store',
      error,
      stack,
    );
    store = HiveStore.memory();
  }

  // Global error widget: any unhandled build error renders a neutral fallback
  // instead of the red-and-yellow debug box.
  ErrorWidget.builder = (errorDetails) {
    AppLogger.e(
      'render',
      'Widget build failed',
      errorDetails.exception,
      errorDetails.stack,
    );
    return const Center(
      child: Text(
        'Something went wrong on this screen. Please try again.',
        textAlign: TextAlign.center,
      ),
    );
  };

  AppLogger.i('app', 'ScanDish starting');
  runApp(
    ProviderScope(
      overrides: [hiveStoreProvider.overrideWithValue(store)],
      child: const ScanDishApp(),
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
