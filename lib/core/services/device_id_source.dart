import 'dart:math';

import '../storage/hive_keys.dart';
import '../storage/hive_store.dart';

/// Provides a stable anonymous identifier for this installation.
///
/// Scan quotas and billing identities are keyed on this value in v1 because the
/// product has no accounts (see ADR-015). The in-memory implementation below is
/// replaced by a Hive-backed source in Phase 3; callers must not assume the value
/// survives a restart until then.
abstract class DeviceIdSource {
  Future<String> deviceId();
}

/// Persisted implementation: the id is generated once and reused after restarts
/// so scan quotas and billing identity stay stable for this install (ADR-015).
class StoredDeviceIdSource implements DeviceIdSource {
  StoredDeviceIdSource(this._store);

  final HiveStore _store;

  @override
  Future<String> deviceId() async {
    final stored = _store.getString(HiveKeys.deviceId);
    if (stored != null && stored.isNotEmpty) return stored;
    final generated = MemoryDeviceIdSource.generateUuid();
    await _store.setString(HiveKeys.deviceId, generated);
    return generated;
  }
}

/// Non-persistent implementation used by tests and as a fallback.
class MemoryDeviceIdSource implements DeviceIdSource {
  MemoryDeviceIdSource({String? fixedId}) : _id = fixedId;

  String? _id;

  @override
  Future<String> deviceId() async => _id ??= generateUuid();

  static String generateUuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    // Set the version (4) and variant bits so the shape matches a real UUID.
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    String hex(int start, int end) => bytes
        .sublist(start, end)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();

    return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
  }
}
