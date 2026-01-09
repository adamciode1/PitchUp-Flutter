import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Reliability score indicator with themed LinearProgressIndicator
class ReliabilityIndicator extends StatelessWidget {
  final int reliabilityPoints;
  final int maxPoints;
  final bool showLabel;
  final bool showTier;
  final double height;

  const ReliabilityIndicator({
    super.key,
    required this.reliabilityPoints,
    this.maxPoints = 100,
    this.showLabel = true,
    this.showTier = false,
    this.height = 8,
  });

  String get tier {
    if (reliabilityPoints >= 90) return 'Elite';
    if (reliabilityPoints >= 75) return 'Trusted';
    if (reliabilityPoints >= 50) return 'Regular';
    if (reliabilityPoints >= 25) return 'New';
    return 'At Risk';
  }

  Color get tierColor {
    if (reliabilityPoints >= 90) return AppColors.pitchGreen;
    if (reliabilityPoints >= 75) return AppColors.successGreen;
    if (reliabilityPoints >= 50) return AppColors.infoBlue;
    if (reliabilityPoints >= 25) return AppColors.accentOrange;
    return AppColors.warningRed;
  }

  IconData get tierIcon {
    if (reliabilityPoints >= 90) return Icons.verified;
    if (reliabilityPoints >= 75) return Icons.thumb_up;
    if (reliabilityPoints >= 50) return Icons.person;
    if (reliabilityPoints >= 25) return Icons.person_outline;
    return Icons.warning;
  }

  @override
  Widget build(BuildContext context) {
    final progress = (reliabilityPoints / maxPoints).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      tierIcon,
                      size: 14,
                      color: tierColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Reliability',
                      style: AppTypography.labelSmall,
                    ),
                  ],
                ),
                Row(
                  children: [
                    if (showTier)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: tierColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tier,
                          style: AppTypography.labelSmall.copyWith(
                            color: tierColor,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    Text(
                      '$reliabilityPoints%',
                      style: AppTypography.labelMedium.copyWith(
                        color: tierColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: height,
            backgroundColor: AppColors.grey700.withValues(alpha: 0.5),
            valueColor: AlwaysStoppedAnimation<Color>(tierColor),
          ),
        ),
      ],
    );
  }
}

/// Compact reliability badge for cards
class ReliabilityBadge extends StatelessWidget {
  final int reliabilityPoints;
  final bool showIcon;

  const ReliabilityBadge({
    super.key,
    required this.reliabilityPoints,
    this.showIcon = true,
  });

  Color get color {
    if (reliabilityPoints >= 90) return AppColors.pitchGreen;
    if (reliabilityPoints >= 75) return AppColors.successGreen;
    if (reliabilityPoints >= 50) return AppColors.infoBlue;
    if (reliabilityPoints >= 25) return AppColors.accentOrange;
    return AppColors.warningRed;
  }

  IconData get icon {
    if (reliabilityPoints >= 90) return Icons.verified;
    if (reliabilityPoints >= 75) return Icons.thumb_up;
    if (reliabilityPoints >= 50) return Icons.person;
    return Icons.warning;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            '$reliabilityPoints%',
            style: AppTypography.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
