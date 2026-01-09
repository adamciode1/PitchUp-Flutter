import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/glassmorphic_card.dart';
import '../../../../shared/widgets/spots_progress_ring.dart';
import '../../../../shared/widgets/reliability_indicator.dart';
import '../../../../shared/widgets/pitch_button.dart';
import '../../../home/presentation/providers/match_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/match.dart';
import '../../domain/models/participant.dart';
import '../widgets/pitch_lineup.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Match details screen with roster and join functionality
class MatchDetailsScreen extends ConsumerStatefulWidget {
  final String matchId;

  const MatchDetailsScreen({
    super.key,
    required this.matchId,
  });

  @override
  ConsumerState<MatchDetailsScreen> createState() => _MatchDetailsScreenState();
}

class _MatchDetailsScreenState extends ConsumerState<MatchDetailsScreen> {
  bool _isJoining = false;

  @override
  Widget build(BuildContext context) {
    final matchAsync = ref.watch(matchDetailProvider(widget.matchId));
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.deepTurf,
      body: matchAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.pitchGreen),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.warningRed),
              const SizedBox(height: 16),
              Text('Failed to load match', style: AppTypography.bodyMedium),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.refresh(matchDetailProvider(widget.matchId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (match) {
          if (match == null) {
            return const Center(child: Text('Match not found'));
          }

          return _buildContent(context, match, currentUser?.id);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, Match match, String? currentUserId) {
    final isParticipant = match.participants?.any(
      (p) => p.oderId == currentUserId && p.isConfirmed,
    ) ?? false;

    final isOrganizer = match.organizerId == currentUserId;

    return CustomScrollView(
      slivers: [
        // App bar with back button
        SliverAppBar(
          backgroundColor: AppColors.deepTurf,
          pinned: true,
          expandedHeight: 200,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          actions: [
            if (isOrganizer)
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => context.push('/match/${match.id}/edit'),
              ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => _shareMatch(match),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: _buildHeader(match),
          ),
        ),

        // Content
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Match info card
                _buildMatchInfoCard(match),

                const SizedBox(height: 24),

                // Organizer section
                _buildOrganizerSection(match),

                const SizedBox(height: 24),

                // Lineup section
                Text('The Lineup', style: AppTypography.headlineMedium),
                const SizedBox(height: 12),
                _buildLineupSection(match),

                const SizedBox(height: 24),

                // Participants list
                _buildParticipantsList(match),

                const SizedBox(height: 100), // Space for bottom button
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(Match match) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.pitchGreen.withValues(alpha: 0.3),
            AppColors.deepTurf,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location
              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: AppColors.pitchGreen,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      match.locationName,
                      style: AppTypography.titleLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (match.locationAddress != null) ...[
                const SizedBox(height: 4),
                Text(
                  match.locationAddress!,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.grey400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatchInfoCard(Match match) {
    return GlassmorphicCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Date, time, price row
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  icon: Icons.calendar_today,
                  label: 'Date',
                  value: DateFormat('EEE, MMM d').format(match.startTime),
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.grey700,
              ),
              Expanded(
                child: _InfoTile(
                  icon: Icons.access_time,
                  label: 'Time',
                  value: DateFormat('h:mm a').format(match.startTime),
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.grey700,
              ),
              Expanded(
                child: _InfoTile(
                  icon: Icons.attach_money,
                  label: 'Price',
                  value: match.formattedPrice,
                  valueColor: AppColors.pitchGreen,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: AppColors.grey700),
          const SizedBox(height: 16),

          // Spots and duration
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    SpotsProgressRing(
                      spotsLeft: match.spotsLeft,
                      maxSpots: match.maxPlayers,
                      size: 48,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${match.maxPlayers - match.spotsLeft}/${match.maxPlayers}',
                          style: AppTypography.titleMedium,
                        ),
                        Text(
                          'Players joined',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.grey400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.grey700,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.timer,
                      size: 16,
                      color: AppColors.grey300,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${match.durationMinutes} min',
                      style: AppTypography.labelMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Skill level
          if (match.recommendedSkillLevel != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.grey700.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.sports,
                    size: 18,
                    color: AppColors.accentOrange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Recommended: ${match.recommendedSkillLevel!.displayName}',
                    style: AppTypography.bodyMedium,
                  ),
                ],
              ),
            ),
          ],

          // Description
          if (match.description != null && match.description!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              match.description!,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.grey300,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrganizerSection(Match match) {
    final organizer = match.organizer;
    if (organizer == null) return const SizedBox.shrink();

    return GlassmorphicCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.grey700,
            backgroundImage: organizer.avatarUrl != null
                ? CachedNetworkImageProvider(organizer.avatarUrl!)
                : null,
            child: organizer.avatarUrl == null
                ? Text(
                    organizer.username[0].toUpperCase(),
                    style: AppTypography.headlineMedium,
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hosted by',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.grey400,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  organizer.username,
                  style: AppTypography.titleMedium,
                ),
                const SizedBox(height: 8),
                ReliabilityIndicator(
                  reliabilityPoints: organizer.reliabilityPoints,
                  showLabel: false,
                  height: 6,
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                '${organizer.matchesOrganized}',
                style: AppTypography.statNumber.copyWith(fontSize: 24),
              ),
              Text(
                'matches hosted',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.grey400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLineupSection(Match match) {
    final participants = match.participants ?? [];
    final teamA = participants
        .where((p) => p.teamAssignment == TeamAssignment.teamA && p.isConfirmed)
        .toList();
    final teamB = participants
        .where((p) => p.teamAssignment == TeamAssignment.teamB && p.isConfirmed)
        .toList();

    return PitchLineup(
      teamA: teamA,
      teamB: teamB,
      maxPerTeam: match.maxPlayers ~/ 2,
    );
  }

  Widget _buildParticipantsList(Match match) {
    final participants = match.participants ?? [];
    final confirmed = participants.where((p) => p.isConfirmed).toList();

    if (confirmed.isEmpty) {
      return GlassmorphicCard(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.people_outline,
                size: 48,
                color: AppColors.grey500,
              ),
              const SizedBox(height: 12),
              Text(
                'No players yet',
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.grey400,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Be the first to join!',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.grey500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Players (${confirmed.length})',
          style: AppTypography.titleMedium,
        ),
        const SizedBox(height: 12),
        ...confirmed.map((p) => _ParticipantTile(participant: p)),
      ],
    );
  }

  void _shareMatch(Match match) {
    HapticFeedback.mediumImpact();
    // Share functionality would go here
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.grey400),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.titleMedium.copyWith(
            color: valueColor ?? AppColors.white,
          ),
        ),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.grey500,
          ),
        ),
      ],
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  final Participant participant;

  const _ParticipantTile({required this.participant});

  @override
  Widget build(BuildContext context) {
    final user = participant.user;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSmokeSolid,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.grey700,
            backgroundImage: user?.avatarUrl != null
                ? CachedNetworkImageProvider(user!.avatarUrl!)
                : null,
            child: user?.avatarUrl == null
                ? Text(
                    user?.username[0].toUpperCase() ?? '?',
                    style: AppTypography.labelMedium,
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.username ?? 'Unknown',
                  style: AppTypography.titleSmall,
                ),
                if (user != null) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        user.position.abbreviation,
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.grey400,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ReliabilityBadge(
                        reliabilityPoints: user.reliabilityPoints,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (participant.teamAssignment != TeamAssignment.unassigned)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: participant.teamAssignment == TeamAssignment.teamA
                    ? AppColors.teamA.withValues(alpha: 0.2)
                    : AppColors.teamB.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: participant.teamAssignment == TeamAssignment.teamA
                      ? AppColors.teamA
                      : AppColors.teamB,
                ),
              ),
              child: Text(
                participant.teamAssignment == TeamAssignment.teamA
                    ? 'Team A'
                    : 'Team B',
                style: AppTypography.labelSmall.copyWith(
                  color: participant.teamAssignment == TeamAssignment.teamA
                      ? AppColors.teamA
                      : AppColors.teamB,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
