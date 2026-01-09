import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../shared/services/supabase_service.dart';
import '../../../../shared/repositories/profile_repository.dart';
import '../../../profile/domain/models/user_profile.dart';

/// Auth state representing current authentication status
enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthState {
  final AuthStatus status;
  final User? user;
  final UserProfile? profile;
  final String? error;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.profile,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    UserProfile? profile,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      profile: profile ?? this.profile,
      error: error,
    );
  }

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;
}

/// Auth state notifier for managing authentication
class AuthNotifier extends StateNotifier<AuthState> {
  final ProfileRepository _profileRepository;

  AuthNotifier(this._profileRepository) : super(const AuthState()) {
    _init();
  }

  void _init() {
    // Listen to auth state changes
    SupabaseService.authStateChanges.listen((data) async {
      final event = data.event;
      final session = data.session;

      if (event == AuthChangeEvent.signedIn && session != null) {
        await _loadUserProfile(session.user);
      } else if (event == AuthChangeEvent.signedOut) {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    });

    // Check initial session
    _checkInitialSession();
  }

  Future<void> _checkInitialSession() async {
    final session = SupabaseService.currentSession;
    if (session != null) {
      await _loadUserProfile(session.user);
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> _loadUserProfile(User user) async {
    state = state.copyWith(status: AuthStatus.loading, user: user);

    try {
      final profile = await _profileRepository.getProfileById(user.id);
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
        profile: profile,
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
        error: 'Failed to load profile',
      );
    }
  }

  /// Sign in with email and password
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      final response = await SupabaseAuthMethods.signInWithEmail(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await _loadUserProfile(response.user!);
      }
    } on AuthException catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: e.message,
      );
    }
  }

  /// Sign up with email and password
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String username,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      final response = await SupabaseAuthMethods.signUpWithEmail(
        email: email,
        password: password,
        username: username,
      );

      if (response.user != null) {
        // Create profile for new user
        final profile = await _profileRepository.createProfile(
          oderId: response.user!.id,
          username: username,
        );

        state = AuthState(
          status: AuthStatus.authenticated,
          user: response.user,
          profile: profile,
        );
      }
    } on AuthException catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: e.message,
      );
    }
  }

  /// Sign in with magic link
  Future<void> signInWithMagicLink({required String email}) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      await SupabaseAuthMethods.signInWithMagicLink(email: email);
      // User will be signed in when they click the link
      state = state.copyWith(status: AuthStatus.unauthenticated);
    } on AuthException catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: e.message,
      );
    }
  }

  /// Sign in with OAuth
  Future<void> signInWithOAuth(OAuthProvider provider) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      await SupabaseAuthMethods.signInWithOAuth(provider);
    } on AuthException catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: e.message,
      );
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await SupabaseAuthMethods.signOut();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Update user profile
  Future<void> updateProfile(UserProfile profile) async {
    try {
      final updatedProfile = await _profileRepository.updateProfile(profile);
      state = state.copyWith(profile: updatedProfile);
    } catch (e) {
      state = state.copyWith(error: 'Failed to update profile');
    }
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Profile repository provider
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

/// Auth state provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(profileRepositoryProvider));
});

/// Current user provider
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

/// Current profile provider
final currentProfileProvider = Provider<UserProfile?>((ref) {
  return ref.watch(authProvider).profile;
});

/// Is authenticated provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});
