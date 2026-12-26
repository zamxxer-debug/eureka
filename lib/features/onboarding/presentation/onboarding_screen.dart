import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/eureka_design_system.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../auth/domain/auth_user.dart';
import '../domain/onboarding_answers.dart';
import '../../../app/session_status_screens.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _questionCount = 4;

  int _step = 0;
  FitnessGoal? _goal;
  ExperienceLevel? _experience;
  int? _trainingDays;
  EquipmentAccess? _equipment;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = ref.watch(appSessionProvider);
    final user = session.when(
      data: (value) => value.user,
      error: (error, stackTrace) => null,
      loading: () => null,
    );

    if (user == null) {
      return const SessionLoadingScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your plan'),
        leading: _step == 0
            ? null
            : IconButton(
                tooltip: 'Previous question',
                onPressed: _isSaving ? null : () => setState(() => _step--),
                icon: const Icon(Icons.arrow_back),
              ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.galleryMaxWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.x3),
              children: [
                Semantics(
                  label: 'Question ${_step + 1} of $_questionCount',
                  child: LinearProgressIndicator(
                    value: (_step + 1) / _questionCount,
                    minHeight: AppSpacing.x1 / 2,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
                Text(_questionTitle, style: theme.textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  _questionSubtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),
                AppCard(child: _questionChoices()),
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
                const SizedBox(height: AppSpacing.x3),
                AppButton(
                  label: _step == _questionCount - 1
                      ? 'Create my plan'
                      : 'Continue',
                  expanded: true,
                  isLoading: _isSaving,
                  onPressed: _canContinue && !_isSaving
                      ? () => _continue(user)
                      : null,
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'Your answers shape a general fitness plan, not medical advice. '
                  'Choose a pace that feels safe for you.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _questionTitle => switch (_step) {
    0 => 'What would you like to focus on?',
    1 => 'How would you describe your training experience?',
    2 => 'How many days can you train most weeks?',
    _ => 'What equipment can you use?',
  };

  String get _questionSubtitle => switch (_step) {
    0 => 'We’ll use your goal to shape a realistic starting plan.',
    1 => 'There’s no wrong answer. Your plan starts at your level.',
    2 => 'Choose the number that fits your usual schedule.',
    _ => 'We’ll keep your plan within the equipment you have.',
  };

  bool get _canContinue => switch (_step) {
    0 => _goal != null,
    1 => _experience != null,
    2 => _trainingDays != null,
    _ => _equipment != null,
  };

  Widget _questionChoices() {
    return switch (_step) {
      0 => Wrap(
        spacing: AppSpacing.x1,
        runSpacing: AppSpacing.x1,
        children: FitnessGoal.values
            .map(
              (goal) => ChoiceChip(
                label: Text(goal.label),
                selected: _goal == goal,
                onSelected: (selected) {
                  if (selected) setState(() => _goal = goal);
                },
              ),
            )
            .toList(),
      ),
      1 => Wrap(
        spacing: AppSpacing.x1,
        runSpacing: AppSpacing.x1,
        children: ExperienceLevel.values
            .map(
              (level) => ChoiceChip(
                label: Text(level.label),
                selected: _experience == level,
                onSelected: (selected) {
                  if (selected) setState(() => _experience = level);
                },
              ),
            )
            .toList(),
      ),
      2 => Wrap(
        spacing: AppSpacing.x1,
        runSpacing: AppSpacing.x1,
        children: [2, 3, 4, 5, 6]
            .map(
              (days) => ChoiceChip(
                label: Text('$days days'),
                selected: _trainingDays == days,
                onSelected: (selected) {
                  if (selected) setState(() => _trainingDays = days);
                },
              ),
            )
            .toList(),
      ),
      _ => Wrap(
        spacing: AppSpacing.x1,
        runSpacing: AppSpacing.x1,
        children: EquipmentAccess.values
            .map(
              (equipment) => ChoiceChip(
                label: Text(equipment.label),
                selected: _equipment == equipment,
                onSelected: (selected) {
                  if (selected) setState(() => _equipment = equipment);
                },
              ),
            )
            .toList(),
      ),
    };
  }

  Future<void> _continue(AuthUser user) async {
    if (_step < _questionCount - 1) {
      setState(() {
        _step++;
        _errorMessage = null;
      });
      return;
    }

    final answers = OnboardingAnswers(
      goal: _goal!,
      experience: _experience!,
      trainingDaysPerWeek: _trainingDays!,
      equipment: _equipment!,
    );

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(userProfileRepositoryProvider)
          .saveOnboarding(user: user, answers: answers);
    } on FirebaseException catch (error) {
      if (mounted) {
        setState(
          () => _errorMessage = error.code == 'permission-denied'
              ? 'Your plan could not be saved for this account. Please sign in again.'
              : 'Your plan could not be saved. Check your connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
