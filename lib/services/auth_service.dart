import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../config/constants.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get current user
  UserModel? getCurrentUser() {
    final session = _supabase.auth.currentSession;
    if (session == null) return null;

    return UserModel(
      id: session.user.id,
      email: session.user.email ?? '',
      fullName: session.user.userMetadata?['full_name'],
      createdAt: DateTime.parse(session.user.createdAt),
    );
  }

  /// Sign up with email and password
  Future<UserModel> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName ?? '',
        },
      );

      if (response.user == null) {
        throw Exception('Sign up failed: User is null');
      }

      await _saveUserSession(email);

      return UserModel(
        id: response.user!.id,
        email: response.user!.email ?? '',
        fullName: fullName,
        createdAt: DateTime.parse(response.user!.createdAt),
      );
    } on AuthException catch (e) {
      throw Exception('Sign up error: ${e.message}');
    } catch (e) {
      throw Exception('Sign up error: $e');
    }
  }

  /// Login with email and password
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Login failed: User is null');
      }

      await _saveUserSession(email);

      return UserModel(
        id: response.user!.id,
        email: response.user!.email ?? '',
        fullName: response.user!.userMetadata?['full_name'],
        createdAt: DateTime.parse(response.user!.createdAt),
      );
    } on AuthException catch (e) {
      throw Exception('Login error: ${e.message}');
    } catch (e) {
      throw Exception('Login error: $e');
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.userSessionKey);
      await prefs.remove(AppConstants.userEmailKey);
    } catch (e) {
      throw Exception('Logout error: $e');
    }
  }

  /// Save user session to SharedPreferences
  Future<void> _saveUserSession(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.userSessionKey, true);
    await prefs.setString(AppConstants.userEmailKey, email);
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final session = _supabase.auth.currentSession;
    return session != null;
  }

  /// Get user email from SharedPreferences
  Future<String?> getSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.userEmailKey);
  }

  /// Verify email (if needed)
  Future<void> verifyEmail(String token) async {
    try {
      await _supabase.auth.verifyOTP(
        token: token,
        type: OtpType.email,
      );
    } catch (e) {
      throw Exception('Email verification error: $e');
    }
  }
}