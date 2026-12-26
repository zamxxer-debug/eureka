import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/eureka_design_system.dart';
import '../../../core/app_mode.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../domain/auth_failure.dart';

enum _AuthMode { signIn, createAccount }

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  _AuthMode _mode = _AuthMode.signIn;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final creatingAccount = _mode == _AuthMode.createAccount;

    return Scaffold(
      appBar: AppBar(title: const Text('Eureka')),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.authFormMaxWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.x3),
              children: [
                const SizedBox(height: AppSpacing.x3),
                Icon(
                  Icons.bolt,
                  size: AppSpacing.x6,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  creatingAccount
                      ? 'Start with what matters to you.'
                      : 'Welcome back.',
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  isLocalDemo
                      ? 'Local demo account. Your profile and activity stay on this phone.'
                      : creatingAccount
                      ? 'Create an account to save your plan and keep your progress.'
                      : 'Sign in to pick up where you left off.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.x4),
                AppCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          key: const ValueKey('auth-email'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: _validateEmail,
                        ),
                        const SizedBox(height: AppSpacing.x2),
                        TextFormField(
                          key: const ValueKey('auth-password'),
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: creatingAccount
                              ? TextInputAction.next
                              : TextInputAction.done,
                          autofillHints: [
                            creatingAccount
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword
                                  ? 'Show password'
                                  : 'Hide password',
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: _validatePassword,
                          onFieldSubmitted: creatingAccount
                              ? null
                              : (_) => _submit(),
                        ),
                        if (!creatingAccount && !isLocalDemo)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _isSubmitting
                                  ? null
                                  : _sendPasswordReset,
                              child: const Text('Forgot password?'),
                            ),
                          ),
                        if (creatingAccount) ...[
                          const SizedBox(height: AppSpacing.x2),
                          TextFormField(
                            key: const ValueKey('auth-confirm-password'),
                            controller: _confirmPasswordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.newPassword],
                            decoration: const InputDecoration(
                              labelText: 'Confirm password',
                              prefixIcon: Icon(Icons.lock_outline),
                            ),
                            validator: _validateConfirmPassword,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                        ],
                        if (_errorMessage != null) ...[
                          const SizedBox(height: AppSpacing.x2),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _errorMessage!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                        if (_successMessage != null) ...[
                          const SizedBox(height: AppSpacing.x2),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _successMessage!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.x3),
                        AppButton(
                          label: creatingAccount ? 'Create account' : 'Sign in',
                          expanded: true,
                          isLoading: _isSubmitting,
                          onPressed: _isSubmitting ? null : _submit,
                        ),
                        const SizedBox(height: AppSpacing.x1),
                        TextButton(
                          onPressed: _isSubmitting ? null : _toggleMode,
                          child: Text(
                            creatingAccount
                                ? 'Already have an account? Sign in'
                                : 'New to Eureka? Create an account',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter your password.';
    if (_mode == _AuthMode.createAccount && value.length < 8) {
      return 'Use at least 8 characters.';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value != _passwordController.text) return 'Passwords do not match.';
    return null;
  }

  void _toggleMode() {
    setState(() {
      _mode = _mode == _AuthMode.signIn
          ? _AuthMode.createAccount
          : _AuthMode.signIn;
      _errorMessage = null;
      _successMessage = null;
      _formKey.currentState?.reset();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final repository = ref.read(authRepositoryProvider);
      if (_mode == _AuthMode.createAccount) {
        await repository.createAccount(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await repository.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _errorMessage = _messageFor(failure.reason));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _sendPasswordReset() async {
    if (_validateEmail(_emailController.text) != null) {
      setState(() {
        _errorMessage = 'Enter a valid email above before requesting a reset.';
        _successMessage = null;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _successMessage = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .sendPasswordResetEmail(email: _emailController.text.trim());
      if (mounted) {
        setState(
          () => _successMessage =
              'If an account matches, a password reset link has been sent.',
        );
      }
    } on AuthFailure catch (failure) {
      if (mounted) {
        setState(() => _errorMessage = _resetErrorFor(failure.reason));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _resetErrorFor(AuthFailureReason reason) {
    return switch (reason) {
      AuthFailureReason.network =>
        'We could not reach the reset service. Check your connection.',
      AuthFailureReason.tooManyRequests =>
        'Too many reset requests. Wait a moment and try again.',
      _ => 'We could not send a reset link. Check your email and try again.',
    };
  }

  String _messageFor(AuthFailureReason reason) {
    return switch (reason) {
      AuthFailureReason.invalidCredentials =>
        'That email and password combination was not recognized.',
      AuthFailureReason.emailAlreadyInUse =>
        'An account already exists for this email. Try signing in.',
      AuthFailureReason.invalidEmail => 'Enter a valid email address.',
      AuthFailureReason.weakPassword =>
        'Choose a stronger password with at least 8 characters.',
      AuthFailureReason.tooManyRequests =>
        'Too many attempts. Wait a moment and try again.',
      AuthFailureReason.accountDisabled =>
        'This account is unavailable. Contact support for help.',
      AuthFailureReason.network =>
        'We could not reach the sign-in service. Check your connection.',
      AuthFailureReason.unknown =>
        'We could not complete sign-in. Try again in a moment.',
    };
  }
}
