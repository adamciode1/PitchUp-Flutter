import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../../features/match/domain/models/match.dart';
import '../../features/match/domain/models/participant.dart';
import '../../core/constants/app_constants.dart';

/// Repository for match-related database operations
class MatchRepository {
  final SupabaseClient _client = SupabaseService.client;

  /// Fetch nearby matches using PostGIS
  Future<List<Match>> getNearbyMatches({
    required double latitude,
    required double longitude,
    double radiusKm = AppConstants.defaultSearchRadiusKm,
    int limit = AppConstants.matchesPerPage,
    int offset = 0,
  }) async {
    final response = await _client.rpc(
      SupabaseService.nearbyMatchesRpc,
      params: {
        'user_lat': latitude,
        'user_lng': longitude,
        'radius_km': radiusKm,
        'result_limit': limit,
        'result_offset': offset,
      },
    );

    return (response as List)
        .map((json) => Match.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetch matches with filters
  Future<List<Match>> getMatches({
    MatchStatus? status,
    String? organizerId,
    DateTime? fromDate,
    DateTime? toDate,
    int limit = AppConstants.matchesPerPage,
    int offset = 0,
  }) async {
    var query = _client
        .from(SupabaseService.matchesTable)
        .select('*, organizer:profiles!organizer_id(*), participants(*, user:profiles!user_id(*))')
        .order('start_time', ascending: true)
        .range(offset, offset + limit - 1);

    if (status != null) {
      query = query.eq('status', status.value);
    }

    if (organizerId != null) {
      query = query.eq('organizer_id', organizerId);
    }

    if (fromDate != null) {
      query = query.gte('start_time', fromDate.toIso8601String());
    }

    if (toDate != null) {
      query = query.lte('start_time', toDate.toIso8601String());
    }

    final response = await query;

    return (response as List)
        .map((json) => Match.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetch a single match by ID
  Future<Match?> getMatchById(String matchId) async {
    final response = await _client
        .from(SupabaseService.matchesTable)
        .select('*, organizer:profiles!organizer_id(*), participants(*, user:profiles!user_id(*))')
        .eq('id', matchId)
        .maybeSingle();

    if (response == null) return null;
    return Match.fromJson(response);
  }

  /// Create a new match
  Future<Match> createMatch(Match match) async {
    final response = await _client
        .from(SupabaseService.matchesTable)
        .insert(match.toJson())
        .select('*, organizer:profiles!organizer_id(*)')
        .single();

    return Match.fromJson(response);
  }

  /// Update a match
  Future<Match> updateMatch(Match match) async {
    final response = await _client
        .from(SupabaseService.matchesTable)
        .update(match.toJson())
        .eq('id', match.id)
        .select('*, organizer:profiles!organizer_id(*), participants(*, user:profiles!user_id(*))')
        .single();

    return Match.fromJson(response);
  }

  /// Cancel a match
  Future<void> cancelMatch(String matchId) async {
    await _client
        .from(SupabaseService.matchesTable)
        .update({'status': MatchStatus.cancelled.value})
        .eq('id', matchId);
  }

  /// Stream match updates in real-time
  Stream<Match> streamMatch(String matchId) {
    return _client
        .from(SupabaseService.matchesTable)
        .stream(primaryKey: ['id'])
        .eq('id', matchId)
        .map((event) => Match.fromJson(event.first));
  }

  /// Get user's upcoming matches (as participant)
  Future<List<Match>> getUserUpcomingMatches(String oderId) async {
    final response = await _client
        .from(SupabaseService.participantsTable)
        .select('match:matches!match_id(*, organizer:profiles!organizer_id(*), participants(*, user:profiles!user_id(*)))')
        .eq('user_id', oderId)
        .eq('payment_status', PaymentStatus.confirmed.value)
        .gte('match.start_time', DateTime.now().toIso8601String());

    return (response as List)
        .map((json) => Match.fromJson(json['match'] as Map<String, dynamic>))
        .toList();
  }

  /// Get user's match history
  Future<List<Match>> getUserMatchHistory(String oderId) async {
    final response = await _client
        .from(SupabaseService.participantsTable)
        .select('match:matches!match_id(*, organizer:profiles!organizer_id(*))')
        .eq('user_id', oderId)
        .eq('payment_status', PaymentStatus.confirmed.value)
        .lte('match.start_time', DateTime.now().toIso8601String())
        .order('match.start_time', ascending: false);

    return (response as List)
        .map((json) => Match.fromJson(json['match'] as Map<String, dynamic>))
        .toList();
  }

  /// Trigger auto-balance teams via Edge Function
  Future<void> autoBalanceTeams(String matchId) async {
    await _client.rpc(
      SupabaseService.autoBalanceTeamsRpc,
      params: {'match_id': matchId},
    );
  }
}

/// Repository for participant-related database operations
class ParticipantRepository {
  final SupabaseClient _client = SupabaseService.client;

  /// Join a match
  Future<Participant> joinMatch({
    required String matchId,
    required String oderId,
    String? paymentIntentId,
  }) async {
    final response = await _client
        .from(SupabaseService.participantsTable)
        .insert({
          'match_id': matchId,
          'user_id': oderId,
          'payment_intent_id': paymentIntentId,
          'payment_status': PaymentStatus.pending.value,
          'team_assignment': TeamAssignment.unassigned.value,
        })
        .select('*, user:profiles!user_id(*)')
        .single();

    return Participant.fromJson(response);
  }

  /// Update payment status
  Future<Participant> updatePaymentStatus({
    required String participantId,
    required PaymentStatus status,
    String? paymentIntentId,
  }) async {
    final updateData = <String, dynamic>{
      'payment_status': status.value,
    };

    if (paymentIntentId != null) {
      updateData['payment_intent_id'] = paymentIntentId;
    }

    final response = await _client
        .from(SupabaseService.participantsTable)
        .update(updateData)
        .eq('id', participantId)
        .select('*, user:profiles!user_id(*)')
        .single();

    return Participant.fromJson(response);
  }

  /// Check in to a match
  Future<Participant> checkIn(String participantId) async {
    final response = await _client
        .from(SupabaseService.participantsTable)
        .update({
          'checked_in': true,
          'checked_in_at': DateTime.now().toIso8601String(),
        })
        .eq('id', participantId)
        .select('*, user:profiles!user_id(*)')
        .single();

    return Participant.fromJson(response);
  }

  /// Leave a match (before payment confirmation)
  Future<void> leaveMatch({
    required String matchId,
    required String oderId,
  }) async {
    await _client
        .from(SupabaseService.participantsTable)
        .delete()
        .eq('match_id', matchId)
        .eq('user_id', oderId)
        .eq('payment_status', PaymentStatus.pending.value);
  }

  /// Submit rating for match participants
  Future<void> submitRating({
    required String participantId,
    required int rating,
    String? comment,
  }) async {
    await _client
        .from(SupabaseService.participantsTable)
        .update({
          'rating': rating,
          'rating_comment': comment,
        })
        .eq('id', participantId);
  }

  /// Get participant by match and user
  Future<Participant?> getParticipant({
    required String matchId,
    required String oderId,
  }) async {
    final response = await _client
        .from(SupabaseService.participantsTable)
        .select('*, user:profiles!user_id(*)')
        .eq('match_id', matchId)
        .eq('user_id', oderId)
        .maybeSingle();

    if (response == null) return null;
    return Participant.fromJson(response);
  }

  /// Stream participants for a match in real-time
  Stream<List<Participant>> streamParticipants(String matchId) {
    return _client
        .from(SupabaseService.participantsTable)
        .stream(primaryKey: ['id'])
        .eq('match_id', matchId)
        .map((event) => event
            .map((json) => Participant.fromJson(json))
            .toList());
  }
}
