import 'dart:async';

import 'device_id_source.dart';

/// The anonymous profile used across the app in v1.
///
/// There are no accounts in v1 (ADR-015): the identity is this installation's
/// device id and nothing more.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    this.photoUrl,
    this.isPremium = false,
  });

  final String id;
  final String displayName;
  final String? photoUrl;
  final bool isPremium;

  /// Short, human-facing label for the anonymous install (replaces the email line).
  String get anonymousLabel {
    final short = id.length <= 8 ? id : id.substring(0, 8);
    return 'Anonymous • device $short';
  }

  UserProfile copyWith({
    String? displayName,
    String? photoUrl,
    bool? isPremium,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      isPremium: isPremium ?? this.isPremium,
    );
  }
}

/// Entitlement contract. Phase 6 implements this with RevenueCat + Play Billing;
/// the mock below keeps the paywall demoable without any account or credential.
abstract class EntitlementSource {
  bool get isPremium;
  Future<void> setPremium(bool value);
}

class MockEntitlementSource implements EntitlementSource {
  MockEntitlementSource({bool isPremium = false}) : _isPremium = isPremium;

  bool _isPremium;

  @override
  bool get isPremium => _isPremium;

  @override
  Future<void> setPremium(bool value) async {
    _isPremium = value;
  }
}

/// Owns the anonymous session state for the app.
///
/// Replaces the removed mock [AuthService]: no login, no tokens, no logout.
class SessionService {
  SessionService({
    required DeviceIdSource deviceIds,
    EntitlementSource entitlement = const _NoEntitlement(),
  }) : _deviceIds = deviceIds,
       _entitlement = entitlement;

  final DeviceIdSource _deviceIds;
  final EntitlementSource _entitlement;

  UserProfile? _current;
  UserProfile? get currentUser => _current;
  bool get isAuthenticated => _current != null;
  bool get isPremium => _current?.isPremium ?? false;

  final StreamController<UserProfile?> _controller =
      StreamController<UserProfile?>.broadcast();
  Stream<UserProfile?> get sessionChanges => _controller.stream;

  /// Creates (or returns) the anonymous session for this install.
  Future<UserProfile> startAnonymousSession() async {
    if (_current != null) return _current!;
    final id = await _deviceIds.deviceId();
    _current = UserProfile(
      id: id,
      displayName: 'Chef',
      photoUrl: null,
      isPremium: _entitlement.isPremium,
    );
    _controller.add(_current);
    return _current!;
  }

  /// Updates the premium flag after a purchase, restore, or mock upgrade.
  Future<void> setPremium(bool value) async {
    await _entitlement.setPremium(value);
    if (_current != null) {
      _current = _current!.copyWith(isPremium: value);
      _controller.add(_current);
    }
  }

  void dispose() {
    _controller.close();
  }
}

/// Default used until Phase 6 wires a real entitlement source.
class _NoEntitlement implements EntitlementSource {
  const _NoEntitlement();

  @override
  bool get isPremium => false;

  @override
  Future<void> setPremium(bool value) async {}
}
