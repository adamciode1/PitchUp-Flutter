import 'package:equatable/equatable.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../profile/domain/models/user_profile.dart';

/// Participant model matching Supabase 'participants' table
class Participant extends Equatable {
  final String id;
  final String matchId;
  final String oderId;
  final TeamAssignment teamAssignment;
  final PaymentStatus paymentStatus;
  final String? paymentIntentId;
  final bool checkedIn;
  final DateTime? checkedInAt;
  final int? rating;
  final String? ratingComment;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Joined relation (optional)
  final UserProfile? user;

  const Participant({
    required this.id,
    required this.matchId,
    required this.oderId,
    this.teamAssignment = TeamAssignment.unassigned,
    this.paymentStatus = PaymentStatus.pending,
    this.paymentIntentId,
    this.checkedIn = false,
    this.checkedInAt,
    this.rating,
    this.ratingComment,
    required this.createdAt,
    required this.updatedAt,
    this.user,
  });

  /// Check if participant has confirmed payment
  bool get isConfirmed => paymentStatus == PaymentStatus.confirmed;

  /// Check if participant can check in
  bool get canCheckIn => isConfirmed && !checkedIn;

  /// Check if participant was a no-show
  bool get isNoShow => isConfirmed && !checkedIn;

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      id: json['id'] as String,
      matchId: json['match_id'] as String,
      oderId: json['user_id'] as String,
      teamAssignment: TeamAssignment.values.firstWhere(
        (t) => t.value == json['team_assignment'],
        orElse: () => TeamAssignment.unassigned,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (p) => p.value == json['payment_status'],
        orElse: () => PaymentStatus.pending,
      ),
      paymentIntentId: json['payment_intent_id'] as String?,
      checkedIn: json['checked_in'] as bool? ?? false,
      checkedInAt: json['checked_in_at'] != null
          ? DateTime.parse(json['checked_in_at'] as String)
          : null,
      rating: json['rating'] as int?,
      ratingComment: json['rating_comment'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      user: json['user'] != null
          ? UserProfile.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'match_id': matchId,
      'user_id': oderId,
      'team_assignment': teamAssignment.value,
      'payment_status': paymentStatus.value,
      'payment_intent_id': paymentIntentId,
      'checked_in': checkedIn,
      'checked_in_at': checkedInAt?.toIso8601String(),
      'rating': rating,
      'rating_comment': ratingComment,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Participant copyWith({
    String? id,
    String? matchId,
    String? userId,
    TeamAssignment? teamAssignment,
    PaymentStatus? paymentStatus,
    String? paymentIntentId,
    bool? checkedIn,
    DateTime? checkedInAt,
    int? rating,
    String? ratingComment,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserProfile? user,
  }) {
    return Participant(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      oderId: userId ?? this.oderId,
      teamAssignment: teamAssignment ?? this.teamAssignment,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentIntentId: paymentIntentId ?? this.paymentIntentId,
      checkedIn: checkedIn ?? this.checkedIn,
      checkedInAt: checkedInAt ?? this.checkedInAt,
      rating: rating ?? this.rating,
      ratingComment: ratingComment ?? this.ratingComment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [
        id,
        matchId,
        oderId,
        teamAssignment,
        paymentStatus,
        paymentIntentId,
        checkedIn,
        checkedInAt,
        rating,
        ratingComment,
        createdAt,
        updatedAt,
        user,
      ];
}
