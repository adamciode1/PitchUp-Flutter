import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase service for database and auth operations
class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  /// Initialize Supabase client
  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
      realtimeClientOptions: const RealtimeClientOptions(
        logLevel: RealtimeLogLevel.info,
      ),
    );
  }

  /// Get current authenticated user
  static User? get currentUser => client.auth.currentUser;

  /// Get current session
  static Session? get currentSession => client.auth.currentSession;

  /// Check if user is authenticated
  static bool get isAuthenticated => currentUser != null;

  /// Stream of auth state changes
  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  /// Tables
  static const String profilesTable = 'profiles';
  static const String matchesTable = 'matches';
  static const String participantsTable = 'participants';
  static const String ratingsTable = 'ratings';

  /// RPC Functions
  static const String nearbyMatchesRpc = 'get_nearby_matches';
  static const String autoBalanceTeamsRpc = 'auto_balance_teams';
  static const String processNoShowsRpc = 'process_no_shows';
}

/// Auth methods extension
extension SupabaseAuthMethods on SupabaseService {
  /// Sign up with email and password
  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? username,
  }) async {
    return await SupabaseService.client.auth.signUp(
      email: email,
      password: password,
      data: username != null ? {'username': username} : null,
    );
  }

  /// Sign in with email and password
  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await SupabaseService.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign in with magic link
  static Future<void> signInWithMagicLink({
    required String email,
  }) async {
    await SupabaseService.client.auth.signInWithOtp(
      email: email,
      emailRedirectTo: 'io.pitchup://login-callback',
    );
  }

  /// Sign in with OAuth provider
  static Future<bool> signInWithOAuth(OAuthProvider provider) async {
    return await SupabaseService.client.auth.signInWithOAuth(
      provider,
      redirectTo: 'io.pitchup://login-callback',
    );
  }

  /// Sign out
  static Future<void> signOut() async {
    await SupabaseService.client.auth.signOut();
  }

  /// Reset password
  static Future<void> resetPassword({required String email}) async {
    await SupabaseService.client.auth.resetPasswordForEmail(
      email,
      redirectTo: 'io.pitchup://reset-password',
    );
  }

  /// Update password
  static Future<UserResponse> updatePassword({
    required String newPassword,
  }) async {
    return await SupabaseService.client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }
}
