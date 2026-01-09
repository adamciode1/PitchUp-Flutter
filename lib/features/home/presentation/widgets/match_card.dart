import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/spots_progress_ring.dart';
import '../../../../shared/widgets/reliability_indicator.dart';
import '../../../match/domain/models/match.dart';

/// Match card for the swipe discovery engine
class MatchCard extends StatelessWidget {
  final Match match;
  final double? distanceKm;
  final VoidCallback? onTap;

  const MatchCard({
    super.key,
    required this.match,
    this.distanceKm,
    this.onTap,
  });

  String _formatDistance(double km) {
    if (km < 1) {
      return '${(km * 1000).round()}m';
    }
    return '${km.toStringAsFixed(1)}km';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final matchDate = DateTime(date.year, date.month, date.day);

    if (matchDate == today) {
      return 'Today';
    } else if (matchDate == tomorrow) {
      return 'Tomorrow';
    } else if (date.difference(now).inDays < 7) {
      return DateFormat('EEEE').format(date);
    } else {
      return DateFormat('MMM d').format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image or gradient
              _buildBackground(),

              // Gradient overlay
              _buildGradientOverlay(),

              // Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row - Location and spots
                    _buildTopRow(),

                    const Spacer(),

                    // Bottom section - Match details
                    _buildBottomSection(),
                  ],
                ),
              ),

              // Swipe indicator overlays
              _buildSwipeOverlays(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackground() {
    // Use a placeholder gradient or pitch image
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A472A), // Dark green
            Color(0xFF0F172A), // Deep turf
          ],
        ),
      ),
      child: CustomPaint(
        painter: _PitchPatternPainter(),
        size: Size.infinite,
      ),
    );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.3),
            Colors.black.withValues(alpha: 0.8),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }

  Widget _buildTopRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Location and distance
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSmoke,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 14,
                      color: AppColors.pitchGreen,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        match.locationName,
                        style: AppTypography.labelMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (distanceKm != null) ...[
                const SizedBox(height: 8),
                Text(
                  _formatDistance(distanceKm!),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.grey400,
                  ),
                ),
              ],
            ],
          ),
        ),

        // Spots progress ring
        SpotsProgressRing(
          spotsLeft: match.spotsLeft,
          maxSpots: match.maxPlayers,
          size: 56,
        ),
      ],
    );
  }

  Widget _buildBottomSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Organizer info
        if (match.organizer != null) ...[
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.grey700,
                backgroundImage: match.organizer!.avatarUrl != null
                    ? CachedNetworkImageProvider(match.organizer!.avatarUrl!)
                    : null,
                child: match.organizer!.avatarUrl == null
                    ? Text(
                        match.organizer!.username[0].toUpperCase(),
                        style: AppTypography.labelMedium,
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hosted by ${match.organizer!.username}',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.grey400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    ReliabilityBadge(
                      reliabilityPoints: match.organizer!.reliabilityPoints,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        // Date and time
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.pitchGreen.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.pitchGreen.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: AppColors.pitchGreen,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatDate(match.startTime),
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.pitchGreen,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceSmoke,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 14,
                    color: AppColors.white,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('h:mm a').format(match.startTime),
                    style: AppTypography.labelMedium,
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Price and player count
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Price
            Text(
              match.formattedPrice,
              style: AppTypography.headlineLarge.copyWith(
                color: AppColors.pitchGreen,
              ),
            ),

            // Player count
            Row(
              children: [
                const Icon(
                  Icons.people,
                  size: 18,
                  color: AppColors.grey400,
                ),
                const SizedBox(width: 4),
                Text(
                  '${match.maxPlayers - match.spotsLeft}/${match.maxPlayers}',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.grey300,
                  ),
                ),
              ],
            ),
          ],
        ),

        // Skill level badge
        if (match.recommendedSkillLevel != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.grey700,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              match.recommendedSkillLevel!.displayName,
              style: AppTypography.labelSmall,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSwipeOverlays() {
    return const SizedBox.shrink();
  }
}

/// Custom painter for pitch pattern background
class _PitchPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.pitchGreen.withValues(alpha: 0.1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Draw center circle
    final centerX = size.width / 2;
    final centerY = size.height * 0.4;
    canvas.drawCircle(
      Offset(centerX, centerY),
      size.width * 0.15,
      paint,
    );

    // Draw center line
    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      paint,
    );

    // Draw penalty area outline (simplified)
    final penaltyWidth = size.width * 0.6;
    final penaltyHeight = size.height * 0.2;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(centerX, size.height * 0.85),
        width: penaltyWidth,
        height: penaltyHeight,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
