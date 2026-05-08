import 'package:supabase_flutter/supabase_flutter.dart';

/// Service responsible for all Authentication interactions.
///
/// This service abstracts the Supabase Auth implementation.
/// It enforces the Singleton pattern via the Supabase instance to ensure 
/// consistent session state across the application.
class AuthService {
  // Access the singleton client provided by Supabase.initialize() in main.dart
  final _supabase = Supabase.instance.client;

  /// Returns the current authenticated user, or null if not logged in.
  User? get currentUser => _supabase.auth.currentUser;

  /// Returns the active session info (tokens, expiration).
  Session? get currentSession => _supabase.auth.currentSession;

  /// Stream to listen for auth state changes (SignIn, SignOut, TokenRefreshed).
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  /// Signs in a user with email and password.
  /// 
  /// Throws [AuthException] on failure (e.g., invalid creds).
  Future<AuthResponse> signIn(String email, String password) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Registers a new user.
  /// 
  /// Depending on Supabase settings, this may require email confirmation.
  Future<AuthResponse> signUp(String email, String password) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
    );
  }

  /// Ends the current session and clears local storage tokens.
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
