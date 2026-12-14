import 'dart:async';

import '../storage/hive_keys.dart';
import '../storage/hive_store.dart';
import 'session_service.dart';

/// Plans offered on the paywall.
///
/// Prices are placeholders until the Play Console price points exist (Phase 8,
/// PRODUCT.md FR-P6). RevenueCat returns the real localized price then.
enum ProPlan {
  monthly('monthly', r'$4.99 / month'),
  annual('annual', r'$35.99 / year');

  const ProPlan(this.id, this.priceLabel);

  final String id;
  final String priceLabel;
}

/// Outcome of a purchase or restore attempt.
enum PurchaseResult {
  success,
  alreadyActive,
  nothingToRestore,
  cancelled,
  failed,
}

/// Entitlement contract.
///
/// Phase 6 ships [MockEntitlementService], which persists a local Pro flag so the
/// paywall is demoable without an account. Phase 8 replaces it with RevenueCat
/// behind this same interface (ADR-016).
abstract class EntitlementService {
  bool get isPremium;

  /// Emits on every entitlement change. The UI usually listens through
  /// `currentUserProvider`; this stream is for services.
  Stream<bool> get changes;

  Future<PurchaseResult> purchase(ProPlan plan);

  Future<PurchaseResult> restore();
}

/// Persists the mock entitlement in Hive so a purchase survives restarts.
class StoredEntitlementSource implements EntitlementSource {
  StoredEntitlementSource(this._store);

  final HiveStore _store;

  @override
  bool get isPremium => _store.getBool(HiveKeys.premiumActive);

  @override
  Future<void> setPremium(bool value) =>
      _store.setBool(HiveKeys.premiumActive, value);
}

/// Local stand-in for RevenueCat + Google Play Billing.
///
/// It models the real latency and result codes, then flips the same
/// [SessionService] premium flag a real purchase would. No money moves and no
/// network is used.
class MockEntitlementService implements EntitlementService {
  MockEntitlementService({
    required SessionService session,
    required EntitlementSource source,
    Duration latency = const Duration(milliseconds: 900),
  }) : _session = session,
       _source = source,
       _latency = latency;

  final SessionService _session;
  final EntitlementSource _source;
  final Duration _latency;

  @override
  bool get isPremium => _session.isPremium;

  @override
  Stream<bool> get changes => _session.sessionChanges
      .map((user) => user?.isPremium ?? false)
      .distinct();

  @override
  Future<PurchaseResult> purchase(ProPlan plan) async {
    if (_session.isPremium) return PurchaseResult.alreadyActive;
    await Future<void>.delayed(_latency);
    await _session.setPremium(true);
    return PurchaseResult.success;
  }

  @override
  Future<PurchaseResult> restore() async {
    if (_session.isPremium) return PurchaseResult.alreadyActive;
    if (!_source.isPremium) {
      await Future<void>.delayed(_latency ~/ 2);
      return PurchaseResult.nothingToRestore;
    }
    await _session.setPremium(true);
    return PurchaseResult.success;
  }
}
