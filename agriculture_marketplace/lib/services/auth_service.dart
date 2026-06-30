import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import '../models/user_model.dart';

/// Authentication service using Supabase Auth
class AuthService {
  final _supabase = SupabaseService.client;

  /// Sign up a new user
  /// Returns null on success, error message on failure
  Future<String?> signup({
    required String name,
    required String email,
    required String password,
    required String role, // 'Farmer' or 'Customer'
  }) async {
    try {
      // Sign up with Supabase Auth
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'name': name, 'role': role},
      );

      if (response.user == null) {
        return 'Failed to create account';
      }

      debugPrint('🔵 Signup response - User ID: ${response.user!.id}');
      debugPrint(
        '🔵 Signup response - Session: ${response.session != null ? "EXISTS" : "NULL"}',
      );
      debugPrint(
        '🔵 Signup response - Email confirmed: ${response.user!.emailConfirmedAt != null}',
      );

      // Create user profile in public.users table
      // Note: If email confirmation is required, we might not have a session yet
      // So we'll try to create the profile, but it might fail due to RLS
      // In that case, the profile will be created when user confirms email
      try {
        await _supabase.from('user_profiles').insert({
          'id': response.user!.id,
          'name': name,
          'email': email,
          'role': role,
          'created_at': DateTime.now().toIso8601String(),
        });
        debugPrint('✅ User profile created successfully');
      } catch (e) {
        debugPrint('⚠️ Could not create user profile: $e');
        debugPrint(
          '⚠️ This is okay - profile will be created when email is confirmed or RLS is fixed',
        );
        // Profile creation might fail due to RLS if email confirmation is required
        // We'll handle this gracefully - the user can still sign up
      }

      // If session is null (email confirmation required), we still return success
      // The user will need to confirm email, but the account is created
      if (response.session == null) {
        debugPrint('⚠️ No session - email confirmation may be required');
        // Try to sign in immediately if email confirmation is disabled
        try {
          final loginResponse = await _supabase.auth.signInWithPassword(
            email: email,
            password: password,
          );
          if (loginResponse.session != null) {
            debugPrint('✅ Auto-login successful after signup');
          }
        } catch (e) {
          debugPrint('⚠️ Auto-login failed: $e');
        }
      }

      return null;
    } on AuthException catch (e) {
      debugPrint('❌ Auth error during signup: ${e.message}');
      return e.message;
    } catch (e) {
      debugPrint('❌ Error during signup: $e');
      return 'An error occurred: ${e.toString()}';
    }
  }

  /// Sign in an existing user
  /// Returns null on success, error message on failure
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        return 'Invalid credentials';
      }

      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An error occurred: ${e.toString()}';
    }
  }

  /// Sign out the current user
  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  /// Get current user data
  Future<UserModel?> getCurrentUser() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      // Try to get profile from user_profiles table
      Map<String, dynamic>? profile;
      try {
        final profileData = await _supabase
            .from('user_profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle();
        profile = profileData;
      } catch (e) {
        // Profile doesn't exist or table doesn't exist, that's okay
        profile = null;
      }

      final metadata = user.userMetadata ?? {};

      // If we have profile data, use it
      if (profile != null) {
        return UserModel.fromJson({
          'id': user.id,
          'email': user.email ?? '',
          'name': profile['name'] ?? metadata['name'] ?? '',
          'role': profile['role'] ?? metadata['role'] ?? 'Customer',
          'profileImage': profile['profile_image_url'],
        });
      }

      // Fallback to auth metadata (from signup)
      return UserModel.fromJson({
        'id': user.id,
        'email': user.email ?? '',
        'name': metadata['name'] ?? '',
        'role': metadata['role'] ?? 'Customer',
        'profileImage': null,
      });
    } catch (e) {
      // Last resort: return basic user with defaults
      final metadata = user.userMetadata ?? {};
      return UserModel.fromJson({
        'id': user.id,
        'email': user.email ?? '',
        'name': metadata['name'] ?? '',
        'role': metadata['role'] ?? 'Customer',
        'profileImage': null,
      });
    }
  }

  /// Update user profile
  Future<String?> updateProfile({
    String? name,
    String? email,
    String? profileImageUrl,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return 'Not authenticated';

      // Update auth metadata
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;

      await _supabase.auth.updateUser(
        UserAttributes(data: updates, email: email),
      );

      // Update profile table if it exists
      try {
        final profileUpdates = <String, dynamic>{};
        if (name != null) profileUpdates['name'] = name;
        if (email != null) profileUpdates['email'] = email;
        if (profileImageUrl != null) {
          profileUpdates['profile_image_url'] = profileImageUrl;
        }

        await _supabase
            .from('user_profiles')
            .update(profileUpdates)
            .eq('id', user.id);
      } catch (e) {
        // Profile table might not exist
      }

      return null;
    } catch (e) {
      return 'Failed to update profile: ${e.toString()}';
    }
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _supabase.auth.currentUser != null;

  /// Get current user role
  String? get currentRole {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    final metadata = user.userMetadata ?? {};
    return metadata['role'] as String?;
  }

  /// Reset password via email
  /// Returns null on success, error message on failure
  Future<String?> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Failed to send reset email: ${e.toString()}';
    }
  }

  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}
