import 'package:equatable/equatable.dart';
import '../../../../core/constants/app_constants.dart';

/// User profile model matching Supabase 'profiles' table
class UserProfile extends Equatable {
  final String id;
  final String username;
  final String? avatarUrl;
  final PlayerPosition position;
  final SkillLevel skillLevel;
  final int reliabilityPoints;
  final int matchesPlayed;
  final int matchesOrganized;
  final int noShows;
  final double averageRating;
  final int totalRatings;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    required this.username,
    this.avatarUrl,
    this.position = PlayerPosition.any,
    this.skillLevel = SkillLevel.casual,
    this.reliabilityPoints = 50,
    this.matchesPlayed = 0,
    this.matchesOrganized = 0,
    this.noShows = 0,
    this.averageRating = 0.0,
    this.totalRatings = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Calculate reliability score as percentage (0-100)
  double get reliabilityScore =>
      (reliabilityPoints / AppConstants.maxReliabilityPoints).clamp(0.0, 1.0);

  /// Get reliability tier based on points
  String get reliabilityTier {
    if (reliabilityPoints >= 90) return 'Elite';
    if (reliabilityPoints >= 75) return 'Trusted';
    if (reliabilityPoints >= 50) return 'Regular';
    if (reliabilityPoints >= 25) return 'New';
    return 'At Risk';
  }

  /// Calculate attendance rate
  double get attendanceRate {
    if (matchesPlayed == 0) return 1.0;
    return ((matchesPlayed - noShows) / matchesPlayed).clamp(0.0, 1.0);
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      username: json['username'] as String,
      avatarUrl: json['avatar_url'] as String?,
      position: PlayerPosition.values.firstWhere(
        (p) => p.name == json['position'],
        orElse: () => PlayerPosition.any,
      ),
      skillLevel: SkillLevel.values.firstWhere(
        (s) => s.name == json['skill_level'],
        orElse: () => SkillLevel.casual,
      ),
      reliabilityPoints: json['reliability_points'] as int? ?? 50,
      matchesPlayed: json['matches_played'] as int? ?? 0,
      matchesOrganized: json['matches_organized'] as int? ?? 0,
      noShows: json['no_shows'] as int? ?? 0,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: json['total_ratings'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'avatar_url': avatarUrl,
      'position': position.name,
      'skill_level': skillLevel.name,
      'reliability_points': reliabilityPoints,
      'matches_played': matchesPlayed,
      'matches_organized': matchesOrganized,
      'no_shows': noShows,
      'average_rating': averageRating,
      'total_ratings': totalRatings,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? id,
    String? username,
    String? avatarUrl,
    PlayerPosition? position,
    SkillLevel? skillLevel,
    int? reliabilityPoints,
    int? matchesPlayed,
    int? matchesOrganized,
    int? noShows,
    double? averageRating,
    int? totalRatings,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      position: position ?? this.position,
      skillLevel: skillLevel ?? this.skillLevel,
      reliabilityPoints: reliabilityPoints ?? this.reliabilityPoints,
      matchesPlayed: matchesPlayed ?? this.matchesPlayed,
      matchesOrganized: matchesOrganized ?? this.matchesOrganized,
      noShows: noShows ?? this.noShows,
      averageRating: averageRating ?? this.averageRating,
      totalRatings: totalRatings ?? this.totalRatings,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        avatarUrl,
        position,
        skillLevel,
        reliabilityPoints,
        matchesPlayed,
        matchesOrganized,
        noShows,
        averageRating,
        totalRatings,
        createdAt,
        updatedAt,
      ];
}
