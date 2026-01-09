import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../shared/repositories/match_repository.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../match/domain/models/match.dart';
import '../../../match/domain/models/participant.dart';

/// Match repository provider
final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepository();
});

/// Participant repository provider
final participantRepositoryProvider = Provider<ParticipantRepository>((ref) {
  return ParticipantRepository();
});

/// User location state
class LocationState {
  final Position? position;
  final bool isLoading;
  final String? error;

  const LocationState({
    this.position,
    this.isLoading = false,
    this.error,
  });

  LocationState copyWith({
    Position? position,
    bool? isLoading,
    String? error,
  }) {
    return LocationState(
      position: position ?? this.position,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Location notifier for managing user's current position
class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier() : super(const LocationState());

  /// Request location permission and get current position
  Future<void> getCurrentLocation() async {
    state = state.copyWith(isLoading: true);

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = LocationState(error: 'Location services are disabled');
        return;
      }

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          state = LocationState(error: 'Location permission denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        state = LocationState(
          error: 'Location permissions are permanently denied',
        );
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      state = LocationState(position: position);
    } catch (e) {
      state = LocationState(error: 'Failed to get location: $e');
    }
  }

  /// Check distance to a specific location
  double? distanceTo(double latitude, double longitude) {
    if (state.position == null) return null;

    return Geolocator.distanceBetween(
      state.position!.latitude,
      state.position!.longitude,
      latitude,
      longitude,
    );
  }

  /// Check if user is within check-in range
  bool isWithinCheckInRange(double latitude, double longitude) {
    final distance = distanceTo(latitude, longitude);
    if (distance == null) return false;
    return distance <= AppConstants.checkInRadiusMeters;
  }
}

/// Location provider
final locationProvider =
    StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  return LocationNotifier();
});

/// Discovery state for the swipe engine
class DiscoveryState {
  final List<Match> matches;
  final int currentIndex;
  final bool isLoading;
  final bool hasMore;
  final String? error;
  final double searchRadiusKm;

  const DiscoveryState({
    this.matches = const [],
    this.currentIndex = 0,
    this.isLoading = false,
    this.hasMore = true,
    this.error,
    this.searchRadiusKm = AppConstants.defaultSearchRadiusKm,
  });

  DiscoveryState copyWith({
    List<Match>? matches,
    int? currentIndex,
    bool? isLoading,
    bool? hasMore,
    String? error,
    double? searchRadiusKm,
  }) {
    return DiscoveryState(
      matches: matches ?? this.matches,
      currentIndex: currentIndex ?? this.currentIndex,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      error: error,
      searchRadiusKm: searchRadiusKm ?? this.searchRadiusKm,
    );
  }

  Match? get currentMatch {
    if (currentIndex >= matches.length) return null;
    return matches[currentIndex];
  }

  List<Match> get visibleMatches {
    if (currentIndex >= matches.length) return [];
    return matches.sublist(currentIndex);
  }
}

/// Discovery notifier for managing the swipe card stack
class DiscoveryNotifier extends StateNotifier<DiscoveryState> {
  final MatchRepository _matchRepository;
  final Ref _ref;

  DiscoveryNotifier(this._matchRepository, this._ref)
      : super(const DiscoveryState());

  /// Load nearby matches
  Future<void> loadMatches({bool refresh = false}) async {
    if (state.isLoading) return;

    final locationState = _ref.read(locationProvider);
    if (locationState.position == null) {
      state = state.copyWith(error: 'Location not available');
      return;
    }

    state = state.copyWith(
      isLoading: true,
      currentIndex: refresh ? 0 : state.currentIndex,
    );

    try {
      final matches = await _matchRepository.getNearbyMatches(
        latitude: locationState.position!.latitude,
        longitude: locationState.position!.longitude,
        radiusKm: state.searchRadiusKm,
        offset: refresh ? 0 : state.matches.length,
      );

      final newMatches = refresh ? matches : [...state.matches, ...matches];

      state = state.copyWith(
        matches: newMatches,
        isLoading: false,
        hasMore: matches.length >= AppConstants.matchesPerPage,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load matches: $e',
      );
    }
  }

  /// Swipe left (pass) on current match
  void swipeLeft() {
    if (state.currentIndex < state.matches.length) {
      state = state.copyWith(currentIndex: state.currentIndex + 1);

      // Load more if running low
      if (state.visibleMatches.length < 5 && state.hasMore) {
        loadMatches();
      }
    }
  }

  /// Swipe right (interested) on current match
  void swipeRight() {
    // Same behavior as swipeLeft for navigation
    // The actual "join" action is handled separately
    swipeLeft();
  }

  /// Update search radius
  void setSearchRadius(double radiusKm) {
    state = state.copyWith(searchRadiusKm: radiusKm);
    loadMatches(refresh: true);
  }

  /// Reset to beginning
  void reset() {
    state = state.copyWith(currentIndex: 0);
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Discovery provider
final discoveryProvider =
    StateNotifierProvider<DiscoveryNotifier, DiscoveryState>((ref) {
  return DiscoveryNotifier(
    ref.read(matchRepositoryProvider),
    ref,
  );
});

/// Single match provider for detail view
final matchDetailProvider =
    FutureProvider.family<Match?, String>((ref, matchId) async {
  final repository = ref.read(matchRepositoryProvider);
  return repository.getMatchById(matchId);
});

/// User's upcoming matches provider
final userUpcomingMatchesProvider =
    FutureProvider.family<List<Match>, String>((ref, oderId) async {
  final repository = ref.read(matchRepositoryProvider);
  return repository.getUserUpcomingMatches(oderId);
});

/// User's match history provider
final userMatchHistoryProvider =
    FutureProvider.family<List<Match>, String>((ref, oderId) async {
  final repository = ref.read(matchRepositoryProvider);
  return repository.getUserMatchHistory(oderId);
});

/// Open matches list provider (for non-swipe views)
final openMatchesProvider = FutureProvider<List<Match>>((ref) async {
  final repository = ref.read(matchRepositoryProvider);
  return repository.getMatches(
    status: MatchStatus.open,
    fromDate: DateTime.now(),
  );
});
