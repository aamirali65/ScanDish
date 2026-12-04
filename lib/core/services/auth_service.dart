import 'dart:async';

class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final bool isPremium;

  UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.isPremium = false,
  });

  UserProfile copyWith({
    String? displayName,
    String? photoUrl,
    bool? isPremium,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      isPremium: isPremium ?? this.isPremium,
    );
  }
}

class AuthService {
  UserProfile? _currentUser;
  
  UserProfile? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  final _controller = StreamController<UserProfile?>.broadcast();
  Stream<UserProfile?> get authStateChanges => _controller.stream;

  AuthService() {
    // Start as guest or logged out.
    _currentUser = null;
  }

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 1500)); // Simulate network latency
    
    if (email.contains('@') && password.length >= 6) {
      _currentUser = UserProfile(
        uid: 'user_123',
        email: email,
        displayName: 'Chef ' + email.split('@')[0].toUpperCase(),
        photoUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDolPjIaUtDi2WQ-Q40Xdj8U7WWhqT_xqmJuQ_Ls8FDcrgJcssIqS-i0BBKE3pabSzVfIUcT51oNfpNN1h8v0TR-sV5ETINGv_KRpnBxroFFHFzT70wDrpN0vWGuQFesAAWLrwnNZcYjH5lYg5Obk9oFWhQWI_DO-8kEd02G7jjOp7mnpm7321kCO-LCA7Lueq-HBwmLMznVEs0qIirYl9Lu88DwGSX_EyEweMGhvxHLFuLsV0Bvy_dhAFpHCurzStb75cpJ44zrQIX',
        isPremium: false,
      );
      _controller.add(_currentUser);
      return true;
    }
    throw Exception('Invalid email or password (min 6 characters).');
  }

  Future<bool> register(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    
    if (name.isNotEmpty && email.contains('@') && password.length >= 6) {
      _currentUser = UserProfile(
        uid: 'user_123',
        email: email,
        displayName: name,
        photoUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDolPjIaUtDi2WQ-Q40Xdj8U7WWhqT_xqmJuQ_Ls8FDcrgJcssIqS-i0BBKE3pabSzVfIUcT51oNfpNN1h8v0TR-sV5ETINGv_KRpnBxroFFHFzT70wDrpN0vWGuQFesAAWLrwnNZcYjH5lYg5Obk9oFWhQWI_DO-8kEd02G7jjOp7mnpm7321kCO-LCA7Lueq-HBwmLMznVEs0qIirYl9Lu88DwGSX_EyEweMGhvxHLFuLsV0Bvy_dhAFpHCurzStb75cpJ44zrQIX',
        isPremium: false,
      );
      _controller.add(_currentUser);
      return true;
    }
    throw Exception('Please fill all fields correctly (password min 6 chars).');
  }

  Future<bool> loginWithGoogle() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    _currentUser = UserProfile(
      uid: 'google_user_789',
      email: 'chef.google@gmail.com',
      displayName: 'Google Chef',
      photoUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDolPjIaUtDi2WQ-Q40Xdj8U7WWhqT_xqmJuQ_Ls8FDcrgJcssIqS-i0BBKE3pabSzVfIUcT51oNfpNN1h8v0TR-sV5ETINGv_KRpnBxroFFHFzT70wDrpN0vWGuQFesAAWLrwnNZcYjH5lYg5Obk9oFWhQWI_DO-8kEd02G7jjOp7mnpm7321kCO-LCA7Lueq-HBwmLMznVEs0qIirYl9Lu88DwGSX_EyEweMGhvxHLFuLsV0Bvy_dhAFpHCurzStb75cpJ44zrQIX',
      isPremium: true, // Google mock has Premium enabled
    );
    _controller.add(_currentUser);
    return true;
  }

  void loginAsGuest() {
    _currentUser = UserProfile(
      uid: 'guest_456',
      email: 'guest@scandish.app',
      displayName: 'Guest Chef',
      photoUrl: null,
      isPremium: false,
    );
    _controller.add(_currentUser);
  }

  Future<void> logout() async {
    _currentUser = null;
    _controller.add(null);
  }

  void setPremium(bool isPremium) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(isPremium: isPremium);
      _controller.add(_currentUser);
    }
  }

  void dispose() {
    _controller.close();
  }
}
