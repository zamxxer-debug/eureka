enum AuthFailureReason {
  invalidCredentials,
  emailAlreadyInUse,
  invalidEmail,
  weakPassword,
  tooManyRequests,
  accountDisabled,
  network,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.reason);

  final AuthFailureReason reason;
}
