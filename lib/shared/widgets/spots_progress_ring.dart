import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Custom painter for the "Spots Left" progress ring
class SpotsProgressRing extends StatelessWidget {
  final int spotsLeft;
  final int maxSpots;
  final double size;
  final double strokeWidth;
  final Color? progressColor;
  final Color? backgroundColor;

  const SpotsProgressRing({
    super.key,
    required this.spotsLeft,
    required this.maxSpots,
    this.size = 60,
    this.strokeWidth = 4,
    this.progressColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final fillPercentage = ((maxSpots - spotsLeft) / maxSpots).clamp(0.0, 1.0);
    final isFull = spotsLeft == 0;
    final isAlmostFull = spotsLeft <= 2 && spotsLeft > 0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ProgressRingPainter(
              progress: fillPercentage,
              strokeWidth: strokeWidth,
              progressColor: progressColor ??
                  (isFull
                      ? AppColors.warningRed
                      : isAlmostFull
                          ? AppColors.accentOrange
                          : AppColors.pitchGreen),
              backgroundColor:
                  backgroundColor ?? AppColors.grey700.withValues(alpha: 0.5),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isFull ? 'FULL' : '$spotsLeft',
                style: AppTypography.headlineMedium.copyWith(
                  color: isFull
                      ? AppColors.warningRed
                      : isAlmostFull
                          ? AppColors.accentOrange
                          : AppColors.pitchGreen,
                  fontSize: isFull ? 10 : 16,
                ),
              ),
              if (!isFull)
                Text(
                  'spots',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.grey400,
                    fontSize: 8,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color progressColor;
  final Color backgroundColor;

  _ProgressRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.progressColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Start from top
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor;
  }
}

/// Linear version of spots indicator
class SpotsProgressBar extends StatelessWidget {
  final int spotsLeft;
  final int maxSpots;
  final double height;

  const SpotsProgressBar({
    super.key,
    required this.spotsLeft,
    required this.maxSpots,
    this.height = 6,
  });

  @override
  Widget build(BuildContext context) {
    final fillPercentage = ((maxSpots - spotsLeft) / maxSpots).clamp(0.0, 1.0);
    final isFull = spotsLeft == 0;
    final isAlmostFull = spotsLeft <= 2 && spotsLeft > 0;

    final progressColor = isFull
        ? AppColors.warningRed
        : isAlmostFull
            ? AppColors.accentOrange
            : AppColors.pitchGreen;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: LinearProgressIndicator(
            value: fillPercentage,
            minHeight: height,
            backgroundColor: AppColors.grey700.withValues(alpha: 0.5),
            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isFull
              ? 'Match is full'
              : '$spotsLeft spot${spotsLeft == 1 ? '' : 's'} left',
          style: AppTypography.labelSmall.copyWith(
            color: progressColor,
          ),
        ),
      ],
    );
  }
}
