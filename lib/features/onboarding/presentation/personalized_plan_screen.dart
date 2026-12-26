import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_status_screens.dart';
import '../../../core/design_system/eureka_design_system.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../domain/onboarding_answers.dart';
import '../domain/personalized_plan.dart';

class PersonalizedPlanScreen extends ConsumerWidget {
  const PersonalizedPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final session = ref.watch(appSessionProvider);
    final profile = session.when(
      data: (value) => value.profile,
      error: (error, stackTrace) => null,
      loading: () => null,
    );
    final answers = profile?.onboardingAnswers;

    if (profile == null || answers == null) {
      return const SessionLoadingScreen();
    }

    final plan = PersonalizedPlan.fromAnswers(answers);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your plan'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: AppSpacing.x1),
        ],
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
                Text(
                  'A plan that fits you.',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  'Your starter plan is saved, ${profile.email}.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(plan.name, style: theme.textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.x1),
                      Text(plan.description, style: theme.textTheme.bodyLarge),
                      const SizedBox(height: AppSpacing.x2),
                      Text(
                        '${answers.trainingDaysPerWeek} training days · '
                        '${answers.experience.label} · ${answers.equipment.label}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),
                Text('Your week', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.x2),
                for (var index = 0; index < plan.sessions.length; index++) ...[
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.x2),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                          foregroundColor: theme.colorScheme.secondary,
                          child: Text('${index + 1}'),
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Expanded(
                          child: Text(
                            plan.sessions[index],
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (index != plan.sessions.length - 1)
                    const SizedBox(height: AppSpacing.x1),
                ],
                const SizedBox(height: AppSpacing.x3),
                Text(
                  'This is a general fitness starting point. Adjust training to your comfort '
                  'and seek qualified medical advice when appropriate.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
