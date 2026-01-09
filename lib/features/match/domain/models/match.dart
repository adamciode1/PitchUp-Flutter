import 'package:equatable/equatable.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../profile/domain/models/user_profile.dart';
import 'participant.dart';

/// Match model matching Supabase 'matches' table
class Match extends Equatable {
  final String id;
  final String organizerId;
  final String locationName;
  final String? locationAddress;
  final double latitude;
  final double longitude;
  final DateTime startTime;
  final int durationMinutes;
  final int priceCents;
  final int maxPlayers;
  final MatchStatus status;
  final String? description;
  final SkillLevel? recommendedSkillLevel;
  final bool isPrivate;
  final String? accessCode;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Joined relations (optional)
  final UserProfile? organizer;
  final List<Participant>? participants;

  const Match({
    required this.id,
    required this.organizerId,
    required this.locationName,
    this.locationAddress,
    required this.latitude,
    required this.longitude,
    required this.startTime,
    this.durationMinutes = 90,
    required this.priceCents,
    required this.maxPlayers,
    this.status = MatchStatus.open,
    this.description,
    this.recommendedSkillLevel,
    this.isPrivate = false,
    this.accessCode,
    required this.createdAt,
    required this.updatedAt,
    this.organizer,
    this.participants,
  });

  /// Get price formatted as currency
  String get formattedPrice => '\$${(priceCents / 100).toStringAsFixed(2)}';

  /// Calculate spots remaining
  int get spotsLeft {
    if (participants == null) return maxPlayers;
    final confirmedCount = participants!
        .where((p) => p.paymentStatus == PaymentStatus.confirmed)
        .length;
    return (maxPlayers - confirmedCount).clamp(0, maxPlayers);
  }

  /// Check if match is full
  bool get isFull => spotsLeft == 0;

  /// Calculate fill percentage for progress indicator
  double get fillPercentage {
    if (participants == null) return 0.0;
    final confirmedCount = participants!
        .where((p) => p.paymentStatus == PaymentStatus.confirmed)
        .length;
    return (confirmedCount / maxPlayers).clamp(0.0, 1.0);
  }

  /// Check if match is in the future
  bool get isUpcoming => startTime.isAfter(DateTime.now());

  /// Check if match has started
  bool get hasStarted => DateTime.now().isAfter(startTime);

  /// Check if match has ended
  bool get hasEnded =>
      DateTime.now().isAfter(startTime.add(Duration(minutes: durationMinutes)));

  /// Get time until match starts
  Duration get timeUntilStart => startTime.difference(DateTime.now());

  /// Check if check-in is available (within 30 minutes of start)
  bool get isCheckInAvailable {
    final now = DateTime.now();
    final checkInStart = startTime.subtract(const Duration(minutes: 30));
    final checkInEnd = startTime.add(const Duration(minutes: 15));
    return now.isAfter(checkInStart) && now.isBefore(checkInEnd);
  }

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id'] as String,
      organizerId: json['organizer_id'] as String,
      locationName: json['location_name'] as String,
      locationAddress: json['location_address'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      startTime: DateTime.parse(json['start_time'] as String),
      durationMinutes: json['duration_minutes'] as int? ?? 90,
      priceCents: json['price_cents'] as int,
      maxPlayers: json['max_players'] as int,
      status: MatchStatus.values.firstWhere(
        (s) => s.value == json['status'],
        orElse: () => MatchStatus.open,
      ),
      description: json['description'] as String?,
      recommendedSkillLevel: json['recommended_skill_level'] != null
          ? SkillLevel.values.firstWhere(
              (s) => s.name == json['recommended_skill_level'],
              orElse: () => SkillLevel.casual,
            )
          : null,
      isPrivate: json['is_private'] as bool? ?? false,
      accessCode: json['access_code'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      organizer: json['organizer'] != null
          ? UserProfile.fromJson(json['organizer'] as Map<String, dynamic>)
          : null,
      participants: json['participants'] != null
          ? (json['participants'] as List)
              .map((p) => Participant.fromJson(p as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'organizer_id': organizerId,
      'location_name': locationName,
      'location_address': locationAddress,
      'latitude': latitude,
      'longitude': longitude,
      'start_time': startTime.toIso8601String(),
      'duration_minutes': durationMinutes,
      'price_cents': priceCents,
      'max_players': maxPlayers,
      'status': status.value,
      'description': description,
      'recommended_skill_level': recommendedSkillLevel?.name,
      'is_private': isPrivate,
      'access_code': accessCode,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Match copyWith({
    String? id,
    String? organizerId,
    String? locationName,
    String? locationAddress,
    double? latitude,
    double? longitude,
    DateTime? startTime,
    int? durationMinutes,
    int? priceCents,
    int? maxPlayers,
    MatchStatus? status,
    String? description,
    SkillLevel? recommendedSkillLevel,
    bool? isPrivate,
    String? accessCode,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserProfile? organizer,
    List<Participant>? participants,
  }) {
    return Match(
      id: id ?? this.id,
      organizerId: organizerId ?? this.organizerId,
      locationName: locationName ?? this.locationName,
      locationAddress: locationAddress ?? this.locationAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      priceCents: priceCents ?? this.priceCents,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      status: status ?? this.status,
      description: description ?? this.description,
      recommendedSkillLevel: recommendedSkillLevel ?? this.recommendedSkillLevel,
      isPrivate: isPrivate ?? this.isPrivate,
      accessCode: accessCode ?? this.accessCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      organizer: organizer ?? this.organizer,
      participants: participants ?? this.participants,
    );
  }

  @override
  List<Object?> get props => [
        id,
        organizerId,
        locationName,
        locationAddress,
        latitude,
        longitude,
        startTime,
        durationMinutes,
        priceCents,
        maxPlayers,
        status,
        description,
        recommendedSkillLevel,
        isPrivate,
        accessCode,
        createdAt,
        updatedAt,
        organizer,
        participants,
      ];
}
