import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/services/ai_service.dart';
import 'package:scandish/core/services/device_id_source.dart';
import 'package:scandish/core/storage/hive_keys.dart';
import 'package:scandish/core/storage/hive_store.dart';

void main() {
  test('memory store keeps every value type', () async {
    final store = HiveStore.memory();

    expect(store.getBool(HiveKeys.pushNotifications, fallback: true), isTrue);
    expect(store.getInt(HiveKeys.themeMode), isNull);
    expect(store.getStringList(HiveKeys.favorites), isEmpty);

    await store.setBool(HiveKeys.pushNotifications, false);
    await store.setInt(HiveKeys.themeMode, 2);
    await store.setString(HiveKeys.dietPreference, 'Vegan');
    await store.setStringList(HiveKeys.favorites, ['shoyu-ramen']);

    expect(store.getBool(HiveKeys.pushNotifications), isFalse);
    expect(store.getInt(HiveKeys.themeMode), 2);
    expect(store.getString(HiveKeys.dietPreference), 'Vegan');
    expect(store.getStringList(HiveKeys.favorites), ['shoyu-ramen']);
  });

  test('stored device id is generated once and reused', () async {
    final store = HiveStore.memory();
    final source = StoredDeviceIdSource(store);

    final first = await source.deviceId();
    final second = await source.deviceId();

    expect(first, second);
    expect(first.length, 36);
    expect(store.getString(HiveKeys.deviceId), first);
    expect(await StoredDeviceIdSource(store).deviceId(), first);
  });

  test('chat messages survive a JSON round trip', () {
    final message = ChatMessage(
      text: 'How do I poach an egg?',
      isUser: true,
      timestamp: DateTime.parse('2026-12-09T10:15:00.000Z'),
    );

    final restored = ChatMessage.fromJson(message.toJson());

    expect(restored.text, message.text);
    expect(restored.isUser, isTrue);
    expect(restored.timestamp, message.timestamp);
  });
}
