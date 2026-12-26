import 'package:eureka/features/auth/data/local_demo_auth_repository.dart';
import 'package:eureka/features/auth/domain/auth_failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('creates a local account, signs out, and signs back in', () async {
    final repository = LocalDemoAuthRepository();
    await repository.createAccount(
      email: ' Demo@Example.com ',
      password: 'demo-password',
    );

    final signedIn = await repository.userChanges.first;
    expect(signedIn?.email, 'demo@example.com');
    await repository.signOut();

    final signedOut = await repository.userChanges.first;
    expect(signedOut, isNull);
    await repository.signIn(
      email: 'DEMO@example.com',
      password: 'demo-password',
    );
    final signedInAgain = await repository.userChanges.first;
    expect(signedInAgain?.id, signedIn?.id);
  });

  test(
    'rejects invalid credentials and clears demo data on deletion',
    () async {
      final repository = LocalDemoAuthRepository();
      await repository.createAccount(
        email: 'demo@example.com',
        password: 'demo-password',
      );
      await expectLater(
        repository.signIn(email: 'demo@example.com', password: 'incorrect'),
        throwsA(
          isA<AuthFailure>().having(
            (failure) => failure.reason,
            'reason',
            AuthFailureReason.invalidCredentials,
          ),
        ),
      );

      await repository.deleteAccount();
      final preferences = await SharedPreferences.getInstance();
      expect(
        preferences.getKeys().where((key) => key.startsWith('eureka.')),
        isEmpty,
      );
    },
  );
}
