import 'package:hive_flutter/hive_flutter.dart';

/// Small key/value wrapper around Hive.
///
/// Only primitive values, string lists and JSON strings are stored, so no
/// generated adapters are needed. When Hive cannot start (for example in a unit
/// test), [HiveStore.memory] keeps the app working with session-only values.
class HiveStore {
  HiveStore._(this._settings, this._data);

  static const String settingsBox = 'settings';
  static const String dataBox = 'data';

  final Box<dynamic> _settings;
  final Box<dynamic> _data;

  /// Opens both boxes. Throws if Hive cannot start; callers fall back to
  /// [HiveStore.memory] so a storage failure never blocks start-up.
  static Future<HiveStore> open() async {
    await Hive.initFlutter();
    final settings = await Hive.openBox<dynamic>(settingsBox);
    final data = await Hive.openBox<dynamic>(dataBox);
    return HiveStore._(settings, data);
  }

  /// Non-persistent store used by tests and as a safe fallback.
  factory HiveStore.memory() => HiveStore._(_MemoryBox(), _MemoryBox());

  String? getString(String key) => _settings.get(key) as String?;

  Future<void> setString(String key, String value) => _settings.put(key, value);

  bool getBool(String key, {bool fallback = false}) {
    final value = _settings.get(key);
    return value is bool ? value : fallback;
  }

  Future<void> setBool(String key, bool value) => _settings.put(key, value);

  int? getInt(String key) {
    final value = _settings.get(key);
    return value is int ? value : null;
  }

  Future<void> setInt(String key, int value) => _settings.put(key, value);

  List<String> getStringList(String key) {
    final value = _data.get(key);
    if (value is List) return value.whereType<String>().toList();
    return <String>[];
  }

  Future<void> setStringList(String key, List<String> value) =>
      _data.put(key, List<String>.from(value));
}

class _MemoryBox implements Box<dynamic> {
  final Map<dynamic, dynamic> _values = {};

  @override
  dynamic get(dynamic key, {dynamic defaultValue}) =>
      _values[key] ?? defaultValue;

  @override
  Future<void> put(dynamic key, dynamic value) async {
    _values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
