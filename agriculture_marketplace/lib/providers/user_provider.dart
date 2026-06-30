import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

/// AuthProvider now wraps `AuthService` and uses Supabase as the source
/// of truth (no SharedPreferences).
class AuthProvider extends ChangeNotifier {
  final AuthService _auth = AuthService();
  UserModel? _user;

  bool get isLoggedIn => _user != null;
  String get role => _user?.role ?? 'Customer';
  String? get email => _user?.email;
  String? get name => _user?.name;
  String? get profileImage => _user?.profileImage;

  AuthProvider() {
    // Initialize current user if available
    _init();
    // Listen to auth state changes and refresh
    _auth.authStateChanges.listen((_) async {
      await _init();
    });
  }

  /// Public loader used by UI bootstrap (keeps previous API `loadUser()`)
  Future<void> loadUser() async {
    await _init();
  }

  Future<void> _init() async {
    final u = await _auth.getCurrentUser();
    _user = u;
    notifyListeners();
  }

  Future<String?> signup({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final res = await _auth.signup(
      name: name,
      email: email,
      password: password,
      role: role,
    );
    await _init();
    return res;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final res = await _auth.login(email: email, password: password);
    await _init();
    return res;
  }

  Future<void> logout() async {
    await _auth.logout();
    _user = null;
    notifyListeners();
  }

  Future<String?> updateProfile({
    String? name,
    String? email,
    String? profileImageUrl,
    String? profileImageBase64,
  }) async {
    // NOTE: `profileImageBase64` is accepted for compatibility with UI that
    // provides base64 image data. Uploading to storage is not implemented
    // here; if `profileImageUrl` is provided we use that, otherwise we
    // pass null to the underlying service.
    final res = await _auth.updateProfile(
      name: name,
      email: email,
      profileImageUrl: profileImageUrl,
    );
    await _init();
    return res;
  }

  Future<String?> resetPassword(String email) async {
    return await _auth.resetPassword(email);
  }
}
