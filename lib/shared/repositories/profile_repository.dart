import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../../features/profile/domain/models/user_profile.dart';
import '../../core/constants/app_constants.dart';

/// Repository for profile-related database operations
class ProfileRepository {
  final SupabaseClient _client = SupabaseService.client;

  /// Get current user's profile
  Future<UserProfile?> getCurrentProfile() async {
    final user = SupabaseService.currentUser;
    if (user == null) return null;

    return getProfileById(user.id);
  }

  /// Get profile by ID
  Future<UserProfile?> getProfileById(String oderId) async {
    final response = await _client
        .from(SupabaseService.profilesTable)
        .select()
        .eq('id', oderId)
        .maybeSingle();

    if (response == null) return null;
    return UserProfile.fromJson(response);
  }

  /// Get profile by username
  Future<UserProfile?> getProfileByUsername(String username) async {
    final response = await _client
        .from(SupabaseService.profilesTable)
        .select()
        .eq('username', username)
        .maybeSingle();

    if (response == null) return null;
    return UserProfile.fromJson(response);
  }

  /// Create a new profile
  Future<UserProfile> createProfile({
    required String oderId,
    required String username,
    String? avatarUrl,
    PlayerPosition position = PlayerPosition.any,
    SkillLevel skillLevel = SkillLevel.casual,
  }) async {
    final now = DateTime.now();
    final profile = UserProfile(
      id: oderId,
      username: username,
      avatarUrl: avatarUrl,
      position: position,
      skillLevel: skillLevel,
      createdAt: now,
      updatedAt: now,
    );

    final response = await _client
        .from(SupabaseService.profilesTable)
        .insert(profile.toJson())
        .select()
        .single();

    return UserProfile.fromJson(response);
  }

  /// Update profile
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final updatedProfile = profile.copyWith(
      updatedAt: DateTime.now(),
    );

    final response = await _client
        .from(SupabaseService.profilesTable)
        .update(updatedProfile.toJson())
        .eq('id', profile.id)
        .select()
        .single();

    return UserProfile.fromJson(response);
  }

  /// Update profile avatar
  Future<String> uploadAvatar({
    required String oderId,
    required String filePath,
    required List<int> fileBytes,
  }) async {
    final fileExtension = filePath.split('.').last;
    final storagePath = '$oderId/avatar.$fileExtension';

    await _client.storage
        .from('avatars')
        .uploadBinary(storagePath, fileBytes as dynamic);

    final publicUrl = _client.storage
        .from('avatars')
        .getPublicUrl(storagePath);

    await _client
        .from(SupabaseService.profilesTable)
        .update({'avatar_url': publicUrl})
        .eq('id', oderId);

    return publicUrl;
  }

  /// Update reliability points
  Future<void> updateReliabilityPoints({
    required String oderId,
    required int pointsDelta,
  }) async {
    // Use RPC for atomic update
    await _client.rpc(
      'update_reliability_points',
      params: {
        'user_id': oderId,
        'points_delta': pointsDelta,
      },
    );
  }

  /// Increment matches played counter
  Future<void> incrementMatchesPlayed(String oderId) async {
    await _client.rpc(
      'increment_matches_played',
      params: {'user_id': oderId},
    );
  }

  /// Increment matches organized counter
  Future<void> incrementMatchesOrganized(String oderId) async {
    await _client.rpc(
      'increment_matches_organized',
      params: {'user_id': oderId},
    );
  }

  /// Increment no-shows counter
  Future<void> incrementNoShows(String oderId) async {
    await _client.rpc(
      'increment_no_shows',
      params: {'user_id': oderId},
    );
  }

  /// Update average rating
  Future<void> updateAverageRating({
    required String oderId,
    required int newRating,
  }) async {
    await _client.rpc(
      'update_average_rating',
      params: {
        'user_id': oderId,
        'new_rating': newRating,
      },
    );
  }

  /// Search profiles by username
  Future<List<UserProfile>> searchProfiles(String query) async {
    final response = await _client
        .from(SupabaseService.profilesTable)
        .select()
        .ilike('username', '%$query%')
        .limit(20);

    return (response as List)
        .map((json) => UserProfile.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Stream current user's profile
  Stream<UserProfile?> streamCurrentProfile() {
    final user = SupabaseService.currentUser;
    if (user == null) return Stream.value(null);

    return _client
        .from(SupabaseService.profilesTable)
        .stream(primaryKey: ['id'])
        .eq('id', user.id)
        .map((event) => event.isEmpty ? null : UserProfile.fromJson(event.first));
  }

  /// Check if username is available
  Future<bool> isUsernameAvailable(String username) async {
    final response = await _client
        .from(SupabaseService.profilesTable)
        .select('id')
        .eq('username', username)
        .maybeSingle();

    return response == null;
  }
}
