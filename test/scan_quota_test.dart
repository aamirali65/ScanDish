import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/services/scan_quota_service.dart';
import 'package:scandish/core/storage/hive_keys.dart';
import 'package:scandish/core/storage/hive_store.dart';

void main() {
  group('ScanQuotaService', () {
    late HiveStore store;
    late DateTime now;

    ScanQuotaService service({int limit = 3}) =>
        ScanQuotaService(store, freeDailyLimit: limit, clock: () => now);

    setUp(() {
      store = HiveStore.memory();
      now = DateTime.utc(2026, 12, 14, 10);
    });

    test('a fresh install has the full allowance', () {
      final quota = service().read();

      expect(quota.used, 0);
      expect(quota.limit, 3);
      expect(quota.remaining, 3);
      expect(quota.isExhausted, isFalse);
    });

    test('a successful scan spends one call', () async {
      final updated = await service().consume();

      expect(updated.used, 1);
      expect(updated.remaining, 2);
      expect(service().read().used, 1);
    });

    test(
      'three scans exhaust the day and later scans stay at zero remaining',
      () async {
        final quotaService = service();
        await quotaService.consume();
        await quotaService.consume();
        await quotaService.consume();

        final exhausted = quotaService.read();
        expect(exhausted.isExhausted, isTrue);
        expect(exhausted.remaining, 0);

        final over = await quotaService.consume();
        expect(over.remaining, 0);
      },
    );

    test(
      'the allowance resets at UTC midnight without a cleanup task',
      () async {
        final quotaService = service();
        await quotaService.consume();
        await quotaService.consume();
        expect(quotaService.read().used, 2);

        now = DateTime.utc(2026, 12, 15, 0, 0, 1);
        expect(quotaService.read().used, 0);
        expect(quotaService.read().remaining, 3);
      },
    );

    test('the day key is UTC, not local time', () async {
      now = DateTime.utc(2026, 12, 14, 23, 59);
      await service().consume();

      // One minute later in UTC is the next allowance.
      now = DateTime.utc(2026, 12, 15, 0, 0);
      expect(service().read().used, 0);
    });

    test('total scans keep counting across days', () async {
      final quotaService = service();
      await quotaService.consume();
      now = DateTime.utc(2026, 12, 15, 9);
      await quotaService.consume();

      expect(quotaService.totalScans, 2);
    });

    test('a corrupt negative count reads as zero used', () async {
      await store.setString(HiveKeys.scanQuotaDay, '2026-12-14');
      await store.setInt(HiveKeys.scanQuotaCount, -4);

      expect(service().read().used, 0);
    });

    test('resetsAt is the next UTC midnight', () {
      final quota = service().read();

      expect(quota.resetsAt, DateTime.utc(2026, 12, 15));
      expect(quota.resetsAt.isUtc, isTrue);
    });
  });
}
