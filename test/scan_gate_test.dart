import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/config/app_theme.dart';
import 'package:scandish/core/services/providers.dart';
import 'package:scandish/core/storage/hive_keys.dart';
import 'package:scandish/core/storage/hive_store.dart';
import 'package:scandish/features/scanner/scan_result_screen.dart';

String _utcTodayKey() {
  final now = DateTime.now().toUtc();
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}

Future<HiveStore> _storeWithScans(int count) async {
  final store = HiveStore.memory();
  await store.setString(HiveKeys.scanQuotaDay, _utcTodayKey());
  await store.setInt(HiveKeys.scanQuotaCount, count);
  return store;
}

Widget _screen(HiveStore store, {bool premium = false}) {
  return ProviderScope(
    overrides: [
      hiveStoreProvider.overrideWithValue(store),
      if (premium) isPremiumProvider.overrideWithValue(true),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const ScanResultScreen(),
    ),
  );
}

void main() {
  testWidgets('a free user at the cap sees the limit view instead of results', (
    tester,
  ) async {
    final store = await _storeWithScans(3);

    await tester.pumpWidget(_screen(store));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('You used all 3 free scans today'), findsOneWidget);
    expect(find.text('Detected Ingredients'), findsNothing);

    // Gated scans must not consume anything, so the fingerprint stays put.
    expect(store.getInt(HiveKeys.scanQuotaCount), 3);
  });

  testWidgets('a successful free scan spends one call', (tester) async {
    final store = await _storeWithScans(0);

    await tester.pumpWidget(_screen(store));
    await tester.pump(const Duration(seconds: 4));

    expect(find.text('Detected Ingredients'), findsOneWidget);
    expect(store.getInt(HiveKeys.scanQuotaCount), 1);
    expect(find.text('2 of 3 free scans left today'), findsOneWidget);
  });

  testWidgets('a premium user is never gated', (tester) async {
    final store = await _storeWithScans(3);

    await tester.pumpWidget(_screen(store, premium: true));
    await tester.pump(const Duration(seconds: 4));

    expect(find.text('Detected Ingredients'), findsOneWidget);
    expect(find.text('Go Pro'), findsNothing);
    expect(store.getInt(HiveKeys.scanQuotaCount), 3);
  });
}
