import 'package:eureka/app/eureka_app.dart';
import 'package:eureka/core/firebase/firebase_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_account_repositories.dart';

void main() {
  testWidgets('new account completes onboarding and gets a personalized plan', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    final profileRepository = FakeUserProfileRepository();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await authRepository.dispose();
      await profileRepository.dispose();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          userProfileRepositoryProvider.overrideWithValue(profileRepository),
        ],
        child: const EurekaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back.'), findsOneWidget);
    await tester.ensureVisible(find.text('New to Eureka? Create an account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New to Eureka? Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('auth-email')),
      'member@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth-password')),
      'secure-pass-123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth-confirm-password')),
      'secure-pass-123',
    );
    await tester.ensureVisible(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('What would you like to focus on?'), findsOneWidget);
    await tester.tap(find.text('Build strength'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(
      find.text('How would you describe your training experience?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Some experience'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(
      find.text('How many days can you train most weeks?'),
      findsOneWidget,
    );
    await tester.tap(find.text('4 days'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('What equipment can you use?'), findsOneWidget);
    await tester.tap(find.text('Home equipment'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create my plan'));
    await tester.tap(find.text('Create my plan'));
    await tester.pumpAndSettle();

    expect(find.text('A plan that fits you.'), findsOneWidget);
    expect(find.text('Strength foundations'), findsOneWidget);
    expect(find.text('Upper body A'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Lower body B'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Lower body B'), findsOneWidget);
    expect(find.textContaining('4 training days'), findsOneWidget);
  });

  testWidgets('invalid credentials produce an actionable error', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    final profileRepository = FakeUserProfileRepository();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await authRepository.dispose();
      await profileRepository.dispose();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          userProfileRepositoryProvider.overrideWithValue(profileRepository),
        ],
        child: const EurekaApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('auth-email')),
      'member@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth-password')),
      'wrong-password',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(
      find.text('That email and password combination was not recognized.'),
      findsOneWidget,
    );
  });

  testWidgets('password reset confirmation does not reveal account existence', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    final profileRepository = FakeUserProfileRepository();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await authRepository.dispose();
      await profileRepository.dispose();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          userProfileRepositoryProvider.overrideWithValue(profileRepository),
        ],
        child: const EurekaApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('auth-email')),
      'member@example.com',
    );
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(
      find.text('If an account matches, a password reset link has been sent.'),
      findsOneWidget,
    );
    expect(authRepository.resetRequests, ['member@example.com']);
  });
}
