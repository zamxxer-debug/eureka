import '../../auth/domain/auth_user.dart';
import 'onboarding_answers.dart';
import 'user_profile.dart';

abstract interface class UserProfileRepository {
  Stream<UserProfile?> watchProfile(String uid);

  Future<void> saveOnboarding({
    required AuthUser user,
    required OnboardingAnswers answers,
  });
}
