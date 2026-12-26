import 'package:eureka/features/auth/domain/auth_user.dart';
import 'package:eureka/features/onboarding/data/local_demo_user_profile_repository.dart';
import 'package:eureka/features/onboarding/domain/onboarding_answers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists onboarding profile locally', () async {
    final repository = LocalDemoUserProfileRepository();
    final user = AuthUser(id: 'demo-user', email: 'demo@example.com');
    const answers = OnboardingAnswers(
      goal: FitnessGoal.strength,
      experience: ExperienceLevel.beginner,
      trainingDaysPerWeek: 3,
      equipment: EquipmentAccess.homeEquipment,
    );

    await repository.saveOnboarding(user: user, answers: answers);
    final profile = await repository.watchProfile(user.id).first;

    expect(profile?.email, user.email);
    expect(profile?.onboardingCompleted, isTrue);
    expect(profile?.onboardingAnswers, answers);
  });
}
