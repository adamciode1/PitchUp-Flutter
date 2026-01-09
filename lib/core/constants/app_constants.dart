/// Application constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'PitchUp';
  static const String appVersion = '1.0.0';

  // Geofencing
  static const double checkInRadiusMeters = 100.0;
  static const int checkInGracePeriodMinutes = 15;

  // Payments
  static const int defaultMatchPriceCents = 2000; // $20.00
  static const int noShowPenaltyCents = 2000; // $20.00

  // Match Settings
  static const int defaultMaxPlayers = 10;
  static const int minPlayersForMatch = 4;
  static const List<int> playerCountOptions = [6, 8, 10, 12, 14, 16, 18, 20, 22];

  // Reliability System
  static const int maxReliabilityPoints = 100;
  static const int reliabilityPointsPerAttendance = 5;
  static const int reliabilityPointsPerNoShow = -15;
  static const int reliabilityPointsPerRating = 2;

  // Notification Timing
  static const int ratingPromptDelayHours = 2;
  static const int matchReminderHoursBefore = 24;
  static const int matchReminderMinutesBefore = 60;

  // Animation Durations
  static const Duration cardSwipeDuration = Duration(milliseconds: 300);
  static const Duration pageTransitionDuration = Duration(milliseconds: 250);
  static const Duration shimmerDuration = Duration(milliseconds: 1500);

  // API
  static const int apiTimeoutSeconds = 30;
  static const int maxRetryAttempts = 3;

  // Cache
  static const Duration matchCacheDuration = Duration(minutes: 5);
  static const Duration profileCacheDuration = Duration(hours: 1);

  // Pagination
  static const int matchesPerPage = 20;

  // Search Radius
  static const double defaultSearchRadiusKm = 25.0;
  static const List<double> searchRadiusOptions = [5.0, 10.0, 25.0, 50.0, 100.0];
}

/// Player positions on the pitch
enum PlayerPosition {
  goalkeeper('GK', 'Goalkeeper'),
  defender('DEF', 'Defender'),
  midfielder('MID', 'Midfielder'),
  forward('FWD', 'Forward'),
  any('ANY', 'Any Position');

  final String abbreviation;
  final String displayName;

  const PlayerPosition(this.abbreviation, this.displayName);
}

/// Skill levels for matchmaking
enum SkillLevel {
  beginner(1, 'Beginner'),
  casual(2, 'Casual'),
  intermediate(3, 'Intermediate'),
  advanced(4, 'Advanced'),
  competitive(5, 'Competitive');

  final int value;
  final String displayName;

  const SkillLevel(this.value, this.displayName);
}

/// Match status states
enum MatchStatus {
  draft('draft', 'Draft'),
  open('open', 'Open'),
  full('full', 'Full'),
  inProgress('in_progress', 'In Progress'),
  completed('completed', 'Completed'),
  cancelled('cancelled', 'Cancelled');

  final String value;
  final String displayName;

  const MatchStatus(this.value, this.displayName);
}

/// Payment status for participants
enum PaymentStatus {
  pending('pending', 'Pending'),
  confirmed('confirmed', 'Confirmed'),
  refunded('refunded', 'Refunded'),
  captured('captured', 'Captured');

  final String value;
  final String displayName;

  const PaymentStatus(this.value, this.displayName);
}

/// Team assignment for participants
enum TeamAssignment {
  unassigned('unassigned', 'Unassigned'),
  teamA('team_a', 'Team A'),
  teamB('team_b', 'Team B');

  final String value;
  final String displayName;

  const TeamAssignment(this.value, this.displayName);
}
