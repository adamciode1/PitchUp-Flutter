import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/glassmorphic_card.dart';
import '../../../../shared/widgets/reliability_indicator.dart';
import '../../../../shared/widgets/pitch_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../home/presentation/providers/match_providers.dart';
import '../../domain/models/user_profile.dart';
import '../widgets/stats_radar_chart.dart';

/// User profile screen with stats and settings
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final profile = authState.profile;

    if (profile == null) {
      return const Scaffold(
        backgroundColor: AppColors.deepTurf,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.pitchGreen),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.deepTurf,
      body: CustomScrollView(
        slivers: [
          // App bar
          SliverAppBar(
            backgroundColor: AppColors.deepTurf,
            pinned: true,
            expandedHeight: 280,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => context.push('/settings'),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _ProfileHeader(profile: profile),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Reliability section
                  _buildReliabilitySection(profile),

                  const SizedBox(height: 24),

                  // Stats grid
                  Text('Statistics', style: AppTypography.headlineMedium),
                  const SizedBox(height: 12),
                  GlassmorphicCard(
                    padding: const EdgeInsets.all(20),
                    child: StatsGrid(
                      matchesPlayed: profile.matchesPlayed,
                      matchesOrganized: profile.matchesOrganized,
                      attendanceRate: profile.attendanceRate,
                      averageRating: profile.averageRating,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Position preferences
                  Text('Playing Style', style: AppTypography.headlineMedium),
                  const SizedBox(height: 12),
                  _buildPlayingStyleSection(profile),

                  const SizedBox(height: 24),

                  // Match history
                  _buildMatchHistorySection(context, ref, profile),

                  const SizedBox(height: 24),

                  // Quick actions
                  _buildQuickActions(context, ref),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReliabilitySection(UserProfile profile) {
    return GlassmorphicCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Reliability Score', style: AppTypography.titleMedium),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.pitchGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  profile.reliabilityTier,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.deepTurf,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ReliabilityIndicator(
            reliabilityPoints: profile.reliabilityPoints,
            showLabel: false,
            height: 12,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${profile.reliabilityPoints}/100 points',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.grey400,
                ),
              ),
              if (profile.noShows > 0)
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber,
                      size: 16,
                      color: AppColors.accentOrange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${profile.noShows} no-show${profile.noShows > 1 ? 's' : ''}',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.accentOrange,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayingStyleSection(UserProfile profile) {
    // Mock stats for radar chart
    final stats = {
      'Attack': 0.7,
      'Defense': 0.5,
      'Speed': 0.8,
      'Stamina': 0.6,
      'Passing': 0.75,
    };

    return GlassmorphicCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preferred Position',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.grey400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.pitchGreen.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.pitchGreen),
                    ),
                    child: Text(
                      profile.position.displayName,
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.pitchGreen,
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Skill Level',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.grey400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSmokeSolid,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      profile.skillLevel.displayName,
                      style: AppTypography.titleMedium,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: StatsRadarChart(
              stats: stats,
              size: 180,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchHistorySection(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Matches', style: AppTypography.headlineMedium),
            TextButton(
              onPressed: () => context.push('/matches/history'),
              child: Text(
                'See All',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.pitchGreen,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GlassmorphicCard(
          padding: const EdgeInsets.all(20),
          child: profile.matchesPlayed == 0
              ? Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.history,
                        size: 48,
                        color: AppColors.grey600,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No matches yet',
                        style: AppTypography.titleMedium.copyWith(
                          color: AppColors.grey400,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Start playing to build your history!',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.grey500,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    _MatchHistoryItem(
                      locationName: 'Central Park Field',
                      date: DateTime.now().subtract(const Duration(days: 2)),
                      result: 'Attended',
                      isPositive: true,
                    ),
                    const Divider(color: AppColors.grey700),
                    _MatchHistoryItem(
                      locationName: 'Downtown Sports Center',
                      date: DateTime.now().subtract(const Duration(days: 7)),
                      result: 'Attended',
                      isPositive: true,
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: AppTypography.headlineMedium),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickActionButton(
                icon: Icons.add_circle,
                label: 'Host Match',
                color: AppColors.pitchGreen,
                onTap: () => context.push('/match/create'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.search,
                label: 'Find Games',
                color: AppColors.infoBlue,
                onTap: () => context.go('/'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickActionButton(
                icon: Icons.edit,
                label: 'Edit Profile',
                color: AppColors.accentOrange,
                onTap: () => context.push('/profile/edit'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.logout,
                label: 'Sign Out',
                color: AppColors.warningRed,
                onTap: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: AppColors.surfaceSmokeSolid,
                      title: const Text('Sign Out'),
                      content: const Text('Are you sure you want to sign out?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(
                            'Sign Out',
                            style: TextStyle(color: AppColors.warningRed),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true) {
                    ref.read(authProvider.notifier).signOut();
                    if (context.mounted) {
                      context.go('/auth');
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final UserProfile profile;

  const _ProfileHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Avatar
              Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.pitchGreen,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.pitchGreen.withValues(alpha: 0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.grey700,
                      backgroundImage: profile.avatarUrl != null
                          ? CachedNetworkImageProvider(profile.avatarUrl!)
                          : null,
                      child: profile.avatarUrl == null
                          ? Text(
                              profile.username[0].toUpperCase(),
                              style: AppTypography.displayMedium,
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.pitchGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified,
                        size: 20,
                        color: AppColors.deepTurf,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Username
              Text(
                profile.username,
                style: AppTypography.headlineLarge,
              ),

              const SizedBox(height: 4),

              // Member since
              Text(
                'Member since ${_formatDate(profile.createdAt)}',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.grey400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

class _MatchHistoryItem extends StatelessWidget {
  final String locationName;
  final DateTime date;
  final String result;
  final bool isPositive;

  const _MatchHistoryItem({
    required this.locationName,
    required this.date,
    required this.result,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isPositive
                  ? AppColors.pitchGreen.withValues(alpha: 0.2)
                  : AppColors.warningRed.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isPositive ? Icons.check : Icons.close,
              color: isPositive ? AppColors.pitchGreen : AppColors.warningRed,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locationName,
                  style: AppTypography.titleSmall,
                ),
                Text(
                  _formatRelativeDate(date),
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            result,
            style: AppTypography.labelMedium.copyWith(
              color: isPositive ? AppColors.pitchGreen : AppColors.warningRed,
            ),
          ),
        ],
      ),
    );
  }

  String _formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return 'Today';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${(diff.inDays / 7).floor()} weeks ago';
    }
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
