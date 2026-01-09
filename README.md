# PitchUp - Football Matchmaking Platform

A decentralized football matchmaking mobile app built with Flutter. PitchUp solves the "Organizer Headache" by allowing users to swipe through local games, pay upfront to secure their spot, and build a reputation based on actual attendance.

## Features

### Swipe Discovery Engine
- Card-based match discovery with smooth animations
- Location-based filtering using PostGIS
- Real-time spots availability indicator

### Match Management
- Visual pitch lineup with team assignments
- One-tap payment via Stripe
- GPS-based check-in verification

### Reliability System
- Player reputation tracking
- No-show penalty protection
- Post-match rating prompts

### Match Creation
- 3-step organizer flow
- Map-based location selection
- Auto-balance team algorithm

## Tech Stack

- **Framework**: Flutter (Stable Channel)
- **Language**: Dart (with Null Safety)
- **State Management**: Riverpod
- **Navigation**: GoRouter
- **Backend**: Supabase (PostgreSQL + GoTrue Auth + Real-time)
- **Payments**: Stripe
- **Local Storage**: Hive

## Design System

### Colors
- **Pitch Green** (`0xFF39FF14`): Primary actions, join swipes
- **Deep Turf** (`0xFF0F172A`): Scaffold background
- **Surface Smoke** (`0x801E293B`): Translucent card backgrounds

### Typography
- **Headers**: Archivo Black
- **Body**: Inter

## Project Structure

```
lib/
├── core/
│   ├── constants/        # App constants and enums
│   ├── router/           # GoRouter configuration
│   └── theme/            # Colors, typography, theme
├── features/
│   ├── auth/             # Authentication flow
│   ├── home/             # Discovery/swipe engine
│   ├── match/            # Match details & creation
│   ├── profile/          # User profile & stats
│   └── notifications/    # Push notifications
├── shared/
│   ├── repositories/     # Data repositories
│   ├── services/         # External services
│   └── widgets/          # Reusable UI components
├── app.dart              # App configuration
└── main.dart             # Entry point
```

## Getting Started

### Prerequisites
- Flutter SDK (>=3.2.0)
- Dart SDK (>=3.2.0)
- Supabase project
- Stripe account

### Environment Setup

1. Clone the repository:
```bash
git clone https://github.com/your-org/PitchUp-Flutter.git
cd PitchUp-Flutter
```

2. Install dependencies:
```bash
flutter pub get
```

3. Set up environment variables:
```bash
# Create .env file or pass via --dart-define
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
STRIPE_PUBLISHABLE_KEY=pk_test_xxx
```

4. Run the app:
```bash
flutter run --dart-define=SUPABASE_URL=xxx --dart-define=SUPABASE_ANON_KEY=xxx
```

## Database Schema

### Tables

| Table | Fields |
|-------|--------|
| `profiles` | id, username, avatar_url, position, skill_level, reliability_points |
| `matches` | id, organizer_id, location_name, lat_long, start_time, price_cents, max_players, status |
| `participants` | match_id, user_id, team_assignment, payment_status, checked_in |

## Key Features Implementation

### GPS Check-in Verification
```dart
double distance = Geolocator.distanceBetween(userLat, userLng, pitchLat, pitchLng);
if (distance <= 100) {
  unlockCheckIn();
}
```

### No-Show Protection
- Funds held in Stripe Connected Account (escrow)
- Supabase Edge Function runs 1 hour after match start
- If `checked_in == false`, penalty is captured and distributed to host

## Development Roadmap

- [x] Phase 1: Theme & Project Setup
- [x] Phase 2: UI Shell & Animations
- [x] Phase 3: Supabase Integration
- [ ] Phase 4: Payments & Escrow
- [ ] Phase 5: Polish & Haptics

## License

MIT License - see [LICENSE](LICENSE) for details.
