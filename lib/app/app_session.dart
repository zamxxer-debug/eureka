import '../features/auth/domain/auth_user.dart';
import '../features/onboarding/domain/user_profile.dart';

enum AppSessionStatus { signedOut, onboardingRequired, ready }

class AppSession {
  const AppSession._({required this.status, this.user, this.profile});

  const AppSession.signedOut() : this._(status: AppSessionStatus.signedOut);

  const AppSession.onboardingRequired({
    required AuthUser user,
    UserProfile? profile,
  }) : this._(
         status: AppSessionStatus.onboardingRequired,
         user: user,
         profile: profile,
       );

  const AppSession.ready({required AuthUser user, required UserProfile profile})
    : this._(status: AppSessionStatus.ready, user: user, profile: profile);

  final AppSessionStatus status;
  final AuthUser? user;
  final UserProfile? profile;
}
