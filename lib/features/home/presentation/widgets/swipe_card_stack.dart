import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../match/domain/models/match.dart';
import 'match_card.dart';

/// Swipeable card stack for match discovery
class SwipeCardStack extends StatefulWidget {
  final List<Match> matches;
  final Function(Match match, SwipeDirection direction)? onSwipe;
  final Function(Match match)? onTap;
  final double? userLatitude;
  final double? userLongitude;

  const SwipeCardStack({
    super.key,
    required this.matches,
    this.onSwipe,
    this.onTap,
    this.userLatitude,
    this.userLongitude,
  });

  @override
  State<SwipeCardStack> createState() => _SwipeCardStackState();
}

class _SwipeCardStackState extends State<SwipeCardStack>
    with TickerProviderStateMixin {
  late AnimationController _swipeController;
  late AnimationController _scaleController;

  Offset _dragOffset = Offset.zero;
  double _dragRotation = 0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _swipeController = AnimationController(
      vsync: this,
      duration: AppConstants.cardSwipeDuration,
    );
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
  }

  @override
  void dispose() {
    _swipeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  double _calculateDistance(Match match) {
    if (widget.userLatitude == null || widget.userLongitude == null) {
      return 0;
    }
    // Haversine formula simplified
    final lat1 = widget.userLatitude! * math.pi / 180;
    final lat2 = match.latitude * math.pi / 180;
    final deltaLat = (match.latitude - widget.userLatitude!) * math.pi / 180;
    final deltaLon = (match.longitude - widget.userLongitude!) * math.pi / 180;

    final a = math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(deltaLon / 2) *
            math.sin(deltaLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return 6371 * c; // Earth's radius in km
  }

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _isDragging = true;
    });
    _scaleController.forward();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta;
      _dragRotation = _dragOffset.dx * 0.001;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    _scaleController.reverse();

    final velocity = details.velocity.pixelsPerSecond;
    final screenWidth = MediaQuery.of(context).size.width;
    final swipeThreshold = screenWidth * 0.3;

    if (_dragOffset.dx.abs() > swipeThreshold ||
        velocity.dx.abs() > 1000) {
      // Swipe detected
      final direction = _dragOffset.dx > 0
          ? SwipeDirection.right
          : SwipeDirection.left;

      _animateSwipeOut(direction);
    } else {
      // Return to center
      _animateReturn();
    }
  }

  void _animateSwipeOut(SwipeDirection direction) {
    HapticFeedback.lightImpact();

    final screenWidth = MediaQuery.of(context).size.width;
    final targetX = direction == SwipeDirection.right
        ? screenWidth * 1.5
        : -screenWidth * 1.5;

    final startOffset = _dragOffset;
    final startRotation = _dragRotation;

    _swipeController.reset();
    _swipeController.forward().then((_) {
      if (widget.matches.isNotEmpty) {
        widget.onSwipe?.call(widget.matches.first, direction);
      }
      setState(() {
        _dragOffset = Offset.zero;
        _dragRotation = 0;
        _isDragging = false;
      });
    });

    _swipeController.addListener(() {
      final t = Curves.easeOut.transform(_swipeController.value);
      setState(() {
        _dragOffset = Offset.lerp(startOffset, Offset(targetX, 0), t)!;
        _dragRotation = startRotation * (1 + t);
      });
    });
  }

  void _animateReturn() {
    final startOffset = _dragOffset;
    final startRotation = _dragRotation;

    _swipeController.reset();
    _swipeController.forward().then((_) {
      setState(() {
        _isDragging = false;
      });
    });

    _swipeController.addListener(() {
      final t = Curves.elasticOut.transform(_swipeController.value);
      setState(() {
        _dragOffset = Offset.lerp(startOffset, Offset.zero, t)!;
        _dragRotation = startRotation * (1 - t);
      });
    });
  }

  /// Programmatically swipe the top card
  void swipe(SwipeDirection direction) {
    _animateSwipeOut(direction);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.matches.isEmpty) {
      return _buildEmptyState();
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        // Background cards (max 2 visible behind)
        for (int i = math.min(widget.matches.length - 1, 2); i > 0; i--)
          _buildBackgroundCard(i),

        // Top card (draggable)
        _buildTopCard(),

        // Swipe indicators
        _buildSwipeIndicators(),
      ],
    );
  }

  Widget _buildBackgroundCard(int index) {
    final scale = 1.0 - (index * 0.05);
    final yOffset = index * 10.0;

    return Transform.translate(
      offset: Offset(0, yOffset),
      child: Transform.scale(
        scale: scale,
        child: Opacity(
          opacity: 1.0 - (index * 0.2),
          child: IgnorePointer(
            child: MatchCard(
              match: widget.matches[index],
              distanceKm: _calculateDistance(widget.matches[index]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopCard() {
    final match = widget.matches.first;

    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      onTap: () => widget.onTap?.call(match),
      child: AnimatedBuilder(
        animation: _scaleController,
        builder: (context, child) {
          final scale = 1.0 + (_scaleController.value * 0.02);
          return Transform.translate(
            offset: _dragOffset,
            child: Transform.rotate(
              angle: _dragRotation,
              child: Transform.scale(
                scale: scale,
                child: Stack(
                  children: [
                    MatchCard(
                      match: match,
                      distanceKm: _calculateDistance(match),
                    ),
                    // Like/Nope overlays
                    if (_isDragging) _buildCardOverlay(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCardOverlay() {
    final opacity = (_dragOffset.dx.abs() / 100).clamp(0.0, 1.0);

    if (_dragOffset.dx > 0) {
      // Right swipe - JOIN
      return Positioned.fill(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.pitchGreen.withValues(alpha: opacity),
              width: 4,
            ),
          ),
          child: Center(
            child: Opacity(
              opacity: opacity,
              child: Transform.rotate(
                angle: -0.3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.pitchGreen,
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'JOIN',
                    style: AppTypography.displaySmall.copyWith(
                      color: AppColors.pitchGreen,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      // Left swipe - PASS
      return Positioned.fill(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.warningRed.withValues(alpha: opacity),
              width: 4,
            ),
          ),
          child: Center(
            child: Opacity(
              opacity: opacity,
              child: Transform.rotate(
                angle: 0.3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.warningRed,
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'PASS',
                    style: AppTypography.displaySmall.copyWith(
                      color: AppColors.warningRed,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
  }

  Widget _buildSwipeIndicators() {
    return Positioned(
      bottom: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _SwipeButton(
            icon: Icons.close,
            color: AppColors.warningRed,
            onTap: () => swipe(SwipeDirection.left),
          ),
          const SizedBox(width: 20),
          _SwipeButton(
            icon: Icons.info_outline,
            color: AppColors.infoBlue,
            onTap: () => widget.onTap?.call(widget.matches.first),
            isSmall: true,
          ),
          const SizedBox(width: 20),
          _SwipeButton(
            icon: Icons.check,
            color: AppColors.pitchGreen,
            onTap: () => swipe(SwipeDirection.right),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sports_soccer,
            size: 80,
            color: AppColors.grey600,
          ),
          const SizedBox(height: 16),
          Text(
            'No matches nearby',
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.grey400,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try expanding your search radius\nor create your own match!',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.grey500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SwipeButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isSmall;

  const _SwipeButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = isSmall ? 48.0 : 64.0;
    final iconSize = isSmall ? 24.0 : 32.0;

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        onTap();
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceSmokeSolid,
          border: Border.all(
            color: color.withValues(alpha: 0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          icon,
          size: iconSize,
          color: color,
        ),
      ),
    );
  }
}

enum SwipeDirection { left, right }
