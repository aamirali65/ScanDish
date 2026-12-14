import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/services/device_id_source.dart';
import 'package:scandish/core/services/session_service.dart';

void main() {
  group('SessionService', () {
    test('starts an anonymous session keyed by the device id', () async {
      final service = SessionService(
        deviceIds: MemoryDeviceIdSource(fixedId: 'test-device-0001'),
      );
      addTearDown(service.dispose);

      final user = await service.startAnonymousSession();

      expect(user.id, 'test-device-0001');
      expect(user.displayName, 'Chef');
      expect(user.isPremium, isFalse);
      expect(service.currentUser, same(user));
      expect(service.isPremium, isFalse);
    });

    test(
      'startAnonymousSession is idempotent and emits on the stream',
      () async {
        final service = SessionService(
          deviceIds: MemoryDeviceIdSource(fixedId: 'test-device-0002'),
        );
        addTearDown(service.dispose);

        final emitted = <UserProfile?>[];
        final sub = service.sessionChanges.listen(emitted.add);
        addTearDown(sub.cancel);

        final first = await service.startAnonymousSession();
        final second = await service.startAnonymousSession();

        expect(second, same(first));
        expect(emitted, hasLength(1));
        expect(emitted.single, same(first));
      },
    );

    test('setPremium updates the profile and entitlement', () async {
      final entitlement = MockEntitlementSource();
      final service = SessionService(
        deviceIds: MemoryDeviceIdSource(fixedId: 'test-device-0003'),
        entitlement: entitlement,
      );
      addTearDown(service.dispose);
      await service.startAnonymousSession();

      await service.setPremium(true);

      expect(service.isPremium, isTrue);
      expect(entitlement.isPremium, isTrue);
      expect(service.currentUser!.isPremium, isTrue);
    });

    test('MemoryDeviceIdSource generates a stable random uuid', () async {
      final source = MemoryDeviceIdSource();
      final id = await source.deviceId();

      expect(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ).hasMatch(id),
        isTrue,
      );
      expect(await source.deviceId(), id);
    });
  });
}
