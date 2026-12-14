import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/services/device_id_source.dart';
import 'package:scandish/core/services/entitlement_service.dart';
import 'package:scandish/core/services/session_service.dart';
import 'package:scandish/core/storage/hive_keys.dart';
import 'package:scandish/core/storage/hive_store.dart';

void main() {
  group('StoredEntitlementSource', () {
    test('persists the premium flag in the store', () async {
      final store = HiveStore.memory();
      final source = StoredEntitlementSource(store);

      expect(source.isPremium, isFalse);
      await source.setPremium(true);

      expect(source.isPremium, isTrue);
      expect(store.getBool(HiveKeys.premiumActive), isTrue);
    });
  });

  group('MockEntitlementService', () {
    late HiveStore store;
    late StoredEntitlementSource source;
    late SessionService session;
    late MockEntitlementService entitlement;

    setUp(() async {
      store = HiveStore.memory();
      source = StoredEntitlementSource(store);
      session = SessionService(
        deviceIds: MemoryDeviceIdSource(fixedId: 'entitlement-device-1'),
        entitlement: source,
      );
      await session.startAnonymousSession();
      entitlement = MockEntitlementService(
        session: session,
        source: source,
        latency: Duration.zero,
      );
    });

    tearDown(() => session.dispose());

    test('starts free', () {
      expect(entitlement.isPremium, isFalse);
      expect(session.currentUser!.isPremium, isFalse);
    });

    test('a purchase activates Pro, the session and the store', () async {
      final result = await entitlement.purchase(ProPlan.annual);

      expect(result, PurchaseResult.success);
      expect(entitlement.isPremium, isTrue);
      expect(session.currentUser!.isPremium, isTrue);
      expect(store.getBool(HiveKeys.premiumActive), isTrue);
    });

    test('a second purchase reports alreadyActive', () async {
      await entitlement.purchase(ProPlan.monthly);

      expect(
        await entitlement.purchase(ProPlan.monthly),
        PurchaseResult.alreadyActive,
      );
    });

    test('restore with no stored purchase reports nothingToRestore', () async {
      expect(await entitlement.restore(), PurchaseResult.nothingToRestore);
      expect(entitlement.isPremium, isFalse);
    });

    test('restore picks up a purchase stored by an earlier install', () async {
      // A previous session wrote the flag; this session started before it.
      await source.setPremium(true);
      expect(entitlement.isPremium, isFalse);

      final result = await entitlement.restore();

      expect(result, PurchaseResult.success);
      expect(entitlement.isPremium, isTrue);
    });

    test('a new session starts as Pro when the flag is stored', () async {
      await source.setPremium(true);
      final returningSession = SessionService(
        deviceIds: MemoryDeviceIdSource(fixedId: 'entitlement-device-1'),
        entitlement: source,
      );
      addTearDown(returningSession.dispose);

      final user = await returningSession.startAnonymousSession();

      expect(user.isPremium, isTrue);
    });

    test('the changes stream emits the new entitlement', () async {
      final events = <bool>[];
      final sub = entitlement.changes.listen(events.add);
      addTearDown(sub.cancel);

      await entitlement.purchase(ProPlan.annual);
      await Future<void>.delayed(Duration.zero);

      expect(events.last, isTrue);
    });
  });
}
