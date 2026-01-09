import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glassmorphic_card.dart';
import '../providers/match_providers.dart';
import '../widgets/swipe_card_stack.dart';
import 'package:shimmer/shimmer.dart';

/// Home screen with swipe discovery engine
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize location and load matches
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeDiscovery();
    });
  }

  Future<void> _initializeDiscovery() async {
    final locationNotifier = ref.read(locationProvider.notifier);
    await locationNotifier.getCurrentLocation();

    final discoveryNotifier = ref.read(discoveryProvider.notifier);
    await discoveryNotifier.loadMatches(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final locationState = ref.watch(locationProvider);
    final discoveryState = ref.watch(discoveryProvider);

    return Scaffold(
      backgroundColor: AppColors.deepTurf,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            _buildAppBar(context),

            // Main content
            Expanded(
              child: _buildContent(
                context,
                locationState,
                discoveryState,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo/Title
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.pitchGradient,
                ),
                child: const Icon(
                  Icons.sports_soccer,
                  color: AppColors.deepTurf,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'PitchUp',
                style: AppTypography.headlineLarge,
              ),
            ],
          ),

          // Actions
          Row(
            children: [
              // Filter button
              GlassmorphicButton(
                onPressed: () => _showFilterSheet(context),
                child: const Icon(
                  Icons.tune,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              // Create match button
              GlassmorphicButton(
                onPressed: () => context.push('/match/create'),
                backgroundColor: AppColors.pitchGreen.withValues(alpha: 0.2),
                child: Row(
                  children: [
                    const Icon(
                      Icons.add,
                      color: AppColors.pitchGreen,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Host',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.pitchGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    LocationState locationState,
    DiscoveryState discoveryState,
  ) {
    // Loading state
    if (locationState.isLoading || discoveryState.isLoading) {
      return _buildLoadingState();
    }

    // Error state
    if (locationState.error != null) {
      return _buildErrorState(
        'Location Error',
        locationState.error!,
        onRetry: () {
          ref.read(locationProvider.notifier).getCurrentLocation();
        },
      );
    }

    if (discoveryState.error != null) {
      return _buildErrorState(
        'Failed to load matches',
        discoveryState.error!,
        onRetry: () {
          ref.read(discoveryProvider.notifier).loadMatches(refresh: true);
        },
      );
    }

    // Main swipe stack
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SwipeCardStack(
        matches: discoveryState.visibleMatches,
        userLatitude: locationState.position?.latitude,
        userLongitude: locationState.position?.longitude,
        onSwipe: _handleSwipe,
        onTap: (match) => context.push('/match/${match.id}'),
      ),
    );
  }

  void _handleSwipe(match, SwipeDirection direction) {
    HapticFeedback.lightImpact();

    final discoveryNotifier = ref.read(discoveryProvider.notifier);

    if (direction == SwipeDirection.right) {
      // User wants to join - navigate to details/payment
      discoveryNotifier.swipeRight();
      context.push('/match/${match.id}');
    } else {
      // User passed
      discoveryNotifier.swipeLeft();
    }
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Shimmer.fromColors(
        baseColor: AppColors.surfaceSmokeSolid,
        highlightColor: AppColors.grey700,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceSmokeSolid,
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(
    String title,
    String message, {
    VoidCallback? onRetry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.warningRed.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: AppTypography.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.grey400,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Try Again'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    final discoveryState = ref.read(discoveryProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassmorphicCard(
        borderRadius: 24,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Search Filters',
              style: AppTypography.headlineMedium,
            ),
            const SizedBox(height: 24),

            // Search radius
            Text(
              'Search Radius',
              style: AppTypography.titleMedium,
            ),
            const SizedBox(height: 12),
            StatefulBuilder(
              builder: (context, setState) {
                double radius = discoveryState.searchRadiusKm;
                return Column(
                  children: [
                    Slider(
                      value: radius,
                      min: 5,
                      max: 100,
                      divisions: 19,
                      label: '${radius.round()}km',
                      onChanged: (value) {
                        setState(() => radius = value);
                      },
                      onChangeEnd: (value) {
                        ref
                            .read(discoveryProvider.notifier)
                            .setSearchRadius(value);
                        Navigator.pop(context);
                      },
                    ),
                    Text(
                      '${radius.round()} km',
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),

            // Refresh button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ref
                      .read(discoveryProvider.notifier)
                      .loadMatches(refresh: true);
                  Navigator.pop(context);
                },
                child: const Text('Refresh Matches'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
