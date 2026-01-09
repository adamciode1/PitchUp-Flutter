import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/auth_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/match/presentation/screens/match_details_screen.dart';
import '../../features/match/presentation/screens/create_match_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../theme/app_colors.dart';

/// App navigation shell with bottom navigation
class AppShell extends StatelessWidget {
  final Widget child;
  final int currentIndex;

  const AppShell({
    super.key,
    required this.child,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.surfaceSmokeSolid,
        indicatorColor: AppColors.pitchGreen.withValues(alpha: 0.2),
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/');
              break;
            case 1:
              context.go('/matches');
              break;
            case 2:
              context.go('/profile');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore, color: AppColors.pitchGreen),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today, color: AppColors.pitchGreen),
            label: 'My Matches',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.pitchGreen),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/// Router provider
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final isAuthRoute = state.matchedLocation == '/auth';
      final isLoading = authState.status == AuthStatus.initial ||
          authState.status == AuthStatus.loading;

      // Don't redirect while loading
      if (isLoading) return null;

      // Redirect to auth if not authenticated
      if (!isAuthenticated && !isAuthRoute) {
        return '/auth';
      }

      // Redirect to home if authenticated but on auth route
      if (isAuthenticated && isAuthRoute) {
        return '/';
      }

      return null;
    },
    routes: [
      // Auth route
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),

      // Main shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) {
          // Determine current tab index
          int index = 0;
          final location = state.matchedLocation;
          if (location.startsWith('/matches')) {
            index = 1;
          } else if (location.startsWith('/profile')) {
            index = 2;
          }

          return AppShell(
            currentIndex: index,
            child: child,
          );
        },
        routes: [
          // Home/Discover
          GoRoute(
            path: '/',
            builder: (context, state) => const HomeScreen(),
          ),

          // My Matches
          GoRoute(
            path: '/matches',
            builder: (context, state) => const _MyMatchesScreen(),
            routes: [
              GoRoute(
                path: 'history',
                builder: (context, state) => const _MatchHistoryScreen(),
              ),
            ],
          ),

          // Profile
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) => const _EditProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Match routes (outside shell for full-screen experience)
      GoRoute(
        path: '/match/create',
        builder: (context, state) => const CreateMatchScreen(),
      ),
      GoRoute(
        path: '/match/:id',
        builder: (context, state) {
          final matchId = state.pathParameters['id']!;
          return MatchDetailsScreen(matchId: matchId);
        },
        routes: [
          GoRoute(
            path: 'edit',
            builder: (context, state) {
              final matchId = state.pathParameters['id']!;
              return _EditMatchScreen(matchId: matchId);
            },
          ),
        ],
      ),

      // Settings
      GoRoute(
        path: '/settings',
        builder: (context, state) => const _SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: AppColors.deepTurf,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.warningRed,
            ),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

// Placeholder screens for routes not yet implemented
class _MyMatchesScreen extends StatelessWidget {
  const _MyMatchesScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepTurf,
      appBar: AppBar(
        title: const Text('My Matches'),
        backgroundColor: AppColors.deepTurf,
      ),
      body: const Center(
        child: Text('My Matches Screen - Coming Soon'),
      ),
    );
  }
}

class _MatchHistoryScreen extends StatelessWidget {
  const _MatchHistoryScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepTurf,
      appBar: AppBar(
        title: const Text('Match History'),
        backgroundColor: AppColors.deepTurf,
      ),
      body: const Center(
        child: Text('Match History - Coming Soon'),
      ),
    );
  }
}

class _EditProfileScreen extends StatelessWidget {
  const _EditProfileScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepTurf,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: AppColors.deepTurf,
      ),
      body: const Center(
        child: Text('Edit Profile - Coming Soon'),
      ),
    );
  }
}

class _EditMatchScreen extends StatelessWidget {
  final String matchId;

  const _EditMatchScreen({required this.matchId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepTurf,
      appBar: AppBar(
        title: const Text('Edit Match'),
        backgroundColor: AppColors.deepTurf,
      ),
      body: Center(
        child: Text('Edit Match $matchId - Coming Soon'),
      ),
    );
  }
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepTurf,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.deepTurf,
      ),
      body: const Center(
        child: Text('Settings - Coming Soon'),
      ),
    );
  }
}
