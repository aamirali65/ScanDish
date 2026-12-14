import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/config/app_theme.dart';
import 'package:scandish/core/services/scan_quota_service.dart';
import 'package:scandish/features/premium/scan_limit_view.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(body: child),
  );
}

void main() {
  final quota = ScanQuota(
    used: 3,
    limit: 3,
    resetsAt: DateTime.utc(2026, 12, 15),
  );

  testWidgets('explains the cap and offers the upgrade', (tester) async {
    var upgraded = false;
    await tester.pumpWidget(_wrap(ScanLimitView(
      quota: quota,
      onUpgrade: () => upgraded = true,
    )));

    expect(find.text('You used all 3 free scans today'), findsOneWidget);
    expect(find.textContaining('midnight UTC'), findsOneWidget);

    await tester.tap(find.text('Go unlimited with Pro'));
    expect(upgraded, isTrue);
  });

  testWidgets('shows restore only when a callback is provided', (tester) async {
    await tester.pumpWidget(_wrap(ScanLimitView(
      quota: quota,
      onUpgrade: () {},
    )));
    expect(find.text('Restore purchases'), findsNothing);

    await tester.pumpWidget(_wrap(ScanLimitView(
      quota: quota,
      onUpgrade: () {},
      onRestore: () async {},
    )));
    expect(find.text('Restore purchases'), findsOneWidget);
  });
}
