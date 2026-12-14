import '../storage/hive_keys.dart';
import '../storage/hive_store.dart';

/// The free-tier scan allowance for the current UTC day.
class ScanQuota {
  const ScanQuota({
    required this.used,
    required this.limit,
    required this.resetsAt,
  });

  final int used;
  final int limit;
  final DateTime resetsAt;

  int get remaining {
    final left = limit - used;
    return left < 0 ? 0 : left;
  }

  bool get isExhausted => remaining == 0;
}

/// Counts free AI scans per UTC day and keeps a lifetime total.
///
/// The count is local and advisory: the Worker enforces the authoritative
/// per-device quota (ADR-022). Premium users bypass this check entirely, so the
/// service is only consulted for free users.
class ScanQuotaService {
  ScanQuotaService(
    this._store, {
    this.freeDailyLimit = 3,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final HiveStore _store;
  final int freeDailyLimit;
  final DateTime Function() _clock;

  String get _todayKey {
    final now = _clock().toUtc();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  DateTime get _nextResetUtc {
    final now = _clock().toUtc();
    return DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 1));
  }

  int get totalScans => _store.getInt(HiveKeys.totalScans) ?? 0;

  int get _usedToday {
    if (_store.getString(HiveKeys.scanQuotaDay) != _todayKey) return 0;
    final stored = _store.getInt(HiveKeys.scanQuotaCount) ?? 0;
    return stored < 0 ? 0 : stored;
  }

  /// Current allowance. A stale day key reads as zero used, so no cleanup job
  /// is needed at midnight.
  ScanQuota read() {
    return ScanQuota(
      used: _usedToday,
      limit: freeDailyLimit,
      resetsAt: _nextResetUtc,
    );
  }

  /// Counts one successful scan. Call only after the AI call succeeded.
  Future<ScanQuota> consume() async {
    final used = _usedToday + 1;
    await _store.setString(HiveKeys.scanQuotaDay, _todayKey);
    await _store.setInt(HiveKeys.scanQuotaCount, used);
    await _store.setInt(HiveKeys.totalScans, totalScans + 1);
    return ScanQuota(
      used: used,
      limit: freeDailyLimit,
      resetsAt: _nextResetUtc,
    );
  }
}
