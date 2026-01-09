import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../profile/domain/models/user_profile.dart';
import '../../domain/models/participant.dart';

/// Visual pitch lineup showing player positions
class PitchLineup extends StatelessWidget {
  final List<Participant> teamA;
  final List<Participant> teamB;
  final int maxPerTeam;

  const PitchLineup({
    super.key,
    required this.teamA,
    required this.teamB,
    required this.maxPerTeam,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.7,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A472A),
              Color(0xFF2D5A3F),
              Color(0xFF1A472A),
            ],
          ),
        ),
        child: CustomPaint(
          painter: _PitchPainter(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Team A (top half)
                Expanded(
                  child: _TeamSection(
                    participants: teamA,
                    maxPlayers: maxPerTeam,
                    teamColor: AppColors.teamA,
                    isTopHalf: true,
                  ),
                ),

                // Center divider with team labels
                _buildCenterDivider(),

                // Team B (bottom half)
                Expanded(
                  child: _TeamSection(
                    participants: teamB,
                    maxPlayers: maxPerTeam,
                    teamColor: AppColors.teamB,
                    isTopHalf: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterDivider() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 2,
              color: Colors.white.withValues(alpha: 0.3),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceSmoke,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                _TeamBadge(
                  color: AppColors.teamA,
                  count: teamA.length,
                ),
                const SizedBox(width: 8),
                Text(
                  'vs',
                  style: AppTypography.labelSmall,
                ),
                const SizedBox(width: 8),
                _TeamBadge(
                  color: AppColors.teamB,
                  count: teamB.length,
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              height: 2,
              color: Colors.white.withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamSection extends StatelessWidget {
  final List<Participant> participants;
  final int maxPlayers;
  final Color teamColor;
  final bool isTopHalf;

  const _TeamSection({
    required this.participants,
    required this.maxPlayers,
    required this.teamColor,
    required this.isTopHalf,
  });

  @override
  Widget build(BuildContext context) {
    // Arrange players in a formation-like layout
    final rows = _getFormationRows();

    return Column(
      mainAxisAlignment:
          isTopHalf ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!isTopHalf) const SizedBox(height: 8),
        for (int i = 0; i < rows.length; i++) ...[
          _buildRow(rows[i], i),
          if (i < rows.length - 1) const SizedBox(height: 8),
        ],
        if (isTopHalf) const SizedBox(height: 8),
      ],
    );
  }

  List<List<Participant?>> _getFormationRows() {
    // Simple 2-3-2 or 2-2-1 formation based on team size
    final List<List<Participant?>> rows = [];
    int playerIndex = 0;

    if (maxPlayers <= 3) {
      rows.add(_getPlayersForRow(1, playerIndex));
      rows.add(_getPlayersForRow(2, 1));
    } else if (maxPlayers <= 5) {
      rows.add(_getPlayersForRow(1, playerIndex));
      rows.add(_getPlayersForRow(2, 1));
      rows.add(_getPlayersForRow(2, 3));
    } else {
      rows.add(_getPlayersForRow(2, playerIndex));
      rows.add(_getPlayersForRow(3, 2));
      rows.add(_getPlayersForRow(2, 5));
    }

    return isTopHalf ? rows.reversed.toList() : rows;
  }

  List<Participant?> _getPlayersForRow(int count, int startIndex) {
    final row = <Participant?>[];
    for (int i = 0; i < count; i++) {
      final index = startIndex + i;
      if (index < participants.length) {
        row.add(participants[index]);
      } else if (index < maxPlayers) {
        row.add(null); // Empty slot
      }
    }
    return row;
  }

  Widget _buildRow(List<Participant?> players, int rowIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: players.map((p) => _PlayerAvatar(
        participant: p,
        teamColor: teamColor,
      )).toList(),
    );
  }
}

class _PlayerAvatar extends StatelessWidget {
  final Participant? participant;
  final Color teamColor;

  const _PlayerAvatar({
    this.participant,
    required this.teamColor,
  });

  @override
  Widget build(BuildContext context) {
    final user = participant?.user;

    if (participant == null) {
      // Empty slot
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 2,
            strokeAlign: BorderSide.strokeAlignCenter,
          ),
        ),
        child: Icon(
          Icons.add,
          color: Colors.white.withValues(alpha: 0.3),
          size: 20,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: teamColor,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: teamColor.withValues(alpha: 0.3),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.grey700,
            backgroundImage: user?.avatarUrl != null
                ? CachedNetworkImageProvider(user!.avatarUrl!)
                : null,
            child: user?.avatarUrl == null
                ? Text(
                    user?.username[0].toUpperCase() ?? '?',
                    style: AppTypography.titleMedium,
                  )
                : null,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surfaceSmoke,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            _truncateName(user?.username ?? 'Unknown'),
            style: AppTypography.labelSmall.copyWith(fontSize: 9),
          ),
        ),
      ],
    );
  }

  String _truncateName(String name) {
    if (name.length <= 8) return name;
    return '${name.substring(0, 7)}...';
  }
}

class _TeamBadge extends StatelessWidget {
  final Color color;
  final int count;

  const _TeamBadge({
    required this.color,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Text(
        '$count',
        style: AppTypography.labelMedium.copyWith(color: color),
      ),
    );
  }
}

/// Custom painter for pitch markings
class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Outer boundary
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8, 8, size.width - 16, size.height - 16),
        const Radius.circular(8),
      ),
      paint,
    );

    // Center line
    canvas.drawLine(
      Offset(8, size.height / 2),
      Offset(size.width - 8, size.height / 2),
      paint,
    );

    // Center circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      40,
      paint,
    );

    // Center dot
    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      4,
      dotPaint,
    );

    // Goal areas
    final goalWidth = size.width * 0.4;
    final goalHeight = 30.0;

    // Top goal
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, 8 + goalHeight / 2),
        width: goalWidth,
        height: goalHeight,
      ),
      paint,
    );

    // Bottom goal
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height - 8 - goalHeight / 2),
        width: goalWidth,
        height: goalHeight,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
