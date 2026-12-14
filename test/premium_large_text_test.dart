import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scandish/core/config/app_theme.dart';
import 'package:scandish/core/services/providers.dart';
import 'package:scandish/core/services/scan_quota_service.dart';
import 'package:scandish/core/storage/hive_store.dart';
import 'package:scandish/features/premium/premium_screen.dart';
import 'package:scandish/features/premium/scan_limit_view.dart';
import 'package:scandish/core/ui/ad_banner_slot.dart';

Widget _wrap(Widget child) {
  return ProviderScope(
    overrides: [hiveStoreProvider.overrideWithValue(HiveStore.memory())],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('paywall survives 2x text', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap(const PremiumScreen()));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('scan limit survives 2x text', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _wrap(
        ScanLimitView(
          quota: ScanQuota(
            used: 3,
            limit: 3,
            resetsAt: DateTime.utc(2026, 12, 15),
          ),
          onUpgrade: () {},
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('ad slot survives 2x text', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap(const AdBannerSlot()));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pumpAndSettle();
  });
}
