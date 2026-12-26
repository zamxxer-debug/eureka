import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/firebase/firebase_providers.dart';
import '../features/auth/presentation/auth_screen.dart';
import '../features/design_system/presentation/design_system_gallery_screen.dart';
import '../features/coach/presentation/coach_screen.dart';
import '../features/engagement/presentation/engagement_screen.dart';
import '../features/cardio/presentation/cardio_screen.dart';
import '../features/nutrition/presentation/nutrition_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/recovery/presentation/recovery_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/today/presentation/today_screen.dart';
import '../features/workouts/presentation/workout_library_screen.dart';
import 'app_session.dart';
import 'session_status_screens.dart';

final routerProvider = Provider.autoDispose<GoRouter>((ref) {
  final refresh = _SessionRefresh();
  ref.listen(appSessionProvider, (previous, next) => refresh.refresh());

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (kDebugMode && location == '/design-system') return null;

      final destination = ref
          .read(appSessionProvider)
          .when(
            data: (session) => switch (session.status) {
              AppSessionStatus.signedOut => '/auth',
              AppSessionStatus.onboardingRequired => '/onboarding',
              AppSessionStatus.ready => '/today',
            },
            error: (error, stackTrace) => '/startup-error',
            loading: () => '/loading',
          );

      if (location == destination) return null;
      return destination;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SizedBox.shrink()),
      GoRoute(
        path: '/loading',
        builder: (context, state) => const SessionLoadingScreen(),
      ),
      GoRoute(
        path: '/startup-error',
        builder: (context, state) => const SessionErrorScreen(),
      ),
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/plan', redirect: (context, state) => '/today'),
      GoRoute(path: '/today', builder: (context, state) => const TodayScreen()),
      GoRoute(
        path: '/workouts',
        builder: (context, state) => const WorkoutLibraryScreen(),
      ),
      GoRoute(
        path: '/progress',
        builder: (context, state) => const ProgressScreen(),
      ),
      GoRoute(
        path: '/nutrition',
        builder: (context, state) => const NutritionScreen(),
      ),
      GoRoute(
        path: '/cardio',
        builder: (context, state) => const CardioScreen(),
      ),
      GoRoute(
        path: '/recovery',
        builder: (context, state) => const RecoveryScreen(),
      ),
      GoRoute(
        path: '/community',
        builder: (context, state) => const EngagementScreen(),
      ),
      GoRoute(path: '/coach', builder: (context, state) => const CoachScreen()),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: '/design-system',
          builder: (context, state) => const DesignSystemGalleryScreen(),
        ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

class _SessionRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}
