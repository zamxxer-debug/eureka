import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/firebase/firebase_providers.dart';
import '../features/auth/presentation/auth_screen.dart';
import '../features/design_system/presentation/design_system_gallery_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/personalized_plan_screen.dart';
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
              AppSessionStatus.ready => '/plan',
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
      GoRoute(
        path: '/plan',
        builder: (context, state) => const PersonalizedPlanScreen(),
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
