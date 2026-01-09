import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Custom radar chart for player position/skill stats
class StatsRadarChart extends StatelessWidget {
  final Map<String, double> stats; // Values should be 0.0 to 1.0
  final double size;
  final Color? fillColor;
  final Color? strokeColor;

  const StatsRadarChart({
    super.key,
    required this.stats,
    this.size = 200,
    this.fillColor,
    this.strokeColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RadarChartPainter(
          stats: stats,
          fillColor: fillColor ?? AppColors.pitchGreen.withValues(alpha: 0.3),
          strokeColor: strokeColor ?? AppColors.pitchGreen,
        ),
        child: _buildLabels(),
      ),
    );
  }

  Widget _buildLabels() {
    final labels = stats.keys.toList();
    final count = labels.length;

    return Stack(
      children: List.generate(count, (index) {
        final angle = (2 * math.pi * index / count) - (math.pi / 2);
        final labelRadius = size / 2 + 20;

        return Positioned(
          left: size / 2 + labelRadius * math.cos(angle) - 30,
          top: size / 2 + labelRadius * math.sin(angle) - 10,
          child: SizedBox(
            width: 60,
            child: Text(
              labels[index],
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.grey300,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        );
      }),
    );
  }
}

class _RadarChartPainter extends CustomPainter {
  final Map<String, double> stats;
  final Color fillColor;
  final Color strokeColor;

  _RadarChartPainter({
    required this.stats,
    required this.fillColor,
    required this.strokeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 30;
    final values = stats.values.toList();
    final count = values.length;

    // Draw background grid
    _drawGrid(canvas, center, radius, count);

    // Draw data polygon
    _drawDataPolygon(canvas, center, radius, values);
  }

  void _drawGrid(Canvas canvas, Offset center, double radius, int sides) {
    final gridPaint = Paint()
      ..color = AppColors.grey700.withValues(alpha: 0.5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Draw concentric polygons
    for (int level = 1; level <= 4; level++) {
      final levelRadius = radius * level / 4;
      final path = Path();

      for (int i = 0; i < sides; i++) {
        final angle = (2 * math.pi * i / sides) - (math.pi / 2);
        final x = center.dx + levelRadius * math.cos(angle);
        final y = center.dy + levelRadius * math.sin(angle);

        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    // Draw radial lines
    for (int i = 0; i < sides; i++) {
      final angle = (2 * math.pi * i / sides) - (math.pi / 2);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      canvas.drawLine(center, Offset(x, y), gridPaint);
    }
  }

  void _drawDataPolygon(
    Canvas canvas,
    Offset center,
    double radius,
    List<double> values,
  ) {
    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = strokeColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.fill;

    final path = Path();
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final angle = (2 * math.pi * i / values.length) - (math.pi / 2);
      final value = values[i].clamp(0.0, 1.0);
      final x = center.dx + radius * value * math.cos(angle);
      final y = center.dy + radius * value * math.sin(angle);
      points.add(Offset(x, y));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);

    // Draw points
    for (final point in points) {
      canvas.drawCircle(point, 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarChartPainter oldDelegate) {
    return oldDelegate.stats != stats;
  }
}

/// Stats card showing key metrics
class StatsGrid extends StatelessWidget {
  final int matchesPlayed;
  final int matchesOrganized;
  final double attendanceRate;
  final double averageRating;

  const StatsGrid({
    super.key,
    required this.matchesPlayed,
    required this.matchesOrganized,
    required this.attendanceRate,
    required this.averageRating,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatItem(
            value: '$matchesPlayed',
            label: 'Matches',
            icon: Icons.sports_soccer,
          ),
        ),
        Expanded(
          child: _StatItem(
            value: '$matchesOrganized',
            label: 'Hosted',
            icon: Icons.flag,
          ),
        ),
        Expanded(
          child: _StatItem(
            value: '${(attendanceRate * 100).toInt()}%',
            label: 'Attendance',
            icon: Icons.check_circle,
            valueColor: attendanceRate >= 0.9
                ? AppColors.pitchGreen
                : attendanceRate >= 0.7
                    ? AppColors.accentOrange
                    : AppColors.warningRed,
          ),
        ),
        Expanded(
          child: _StatItem(
            value: averageRating.toStringAsFixed(1),
            label: 'Rating',
            icon: Icons.star,
            valueColor: AppColors.accentOrange,
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color? valueColor;

  const _StatItem({
    required this.value,
    required this.label,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.grey500),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTypography.headlineMedium.copyWith(
            color: valueColor ?? AppColors.white,
          ),
        ),
        const SizedBox(height: 2),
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
