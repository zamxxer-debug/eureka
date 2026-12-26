import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/eureka_design_system.dart';
import '../../workouts/presentation/workout_providers.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final active = ref.watch(activeWorkoutProvider);
    final completed = ref.watch(completedWorkoutsProvider);
    final pendingSync = ref.watch(pendingWorkoutSyncProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: 'View progress',
            onPressed: () => context.go('/progress'),
            icon: const Icon(Icons.insights),
          ),
          const SizedBox(width: AppSpacing.x1),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x2),
        children: [
          Text('Ready for today?', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.x3),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quick actions', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.x2),
                Wrap(
                  spacing: AppSpacing.x1,
                  runSpacing: AppSpacing.x1,
                  children: [
                    AppButton(
                      label: 'Log food',
                      icon: Icons.restaurant,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => context.go('/nutrition'),
                    ),
                    AppButton(
                      label: 'Start cardio',
                      icon: Icons.directions_run,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => context.go('/cardio'),
                    ),
                    AppButton(
                      label: 'Recovery',
                      icon: Icons.favorite_outline,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => context.go('/recovery'),
                    ),
                    AppButton(
                      label: 'Community',
                      icon: Icons.groups_outlined,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => context.go('/community'),
                    ),
                    AppButton(
                      label: 'AI coach',
                      icon: Icons.auto_awesome,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => context.go('/coach'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          AppCard(
            child: Row(
              children: [
                const AppProgressRing(
                  value: 0.68,
                  valueLabel: '68%',
                  caption: 'move',
                  semanticLabel: 'Daily move goal',
                  size: 112,
                ),
                const SizedBox(width: AppSpacing.x3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Next workout', style: theme.textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.x1),
                      Text(
                        active.when(
                          data: (session) => session == null
                              ? 'Full body · 45 min'
                              : 'Session in progress',
                          error: (_, _) => 'Full body · 45 min',
                          loading: () => 'Loading plan',
                        ),
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: AppSpacing.x2),
                      AppButton(
                        label: active.value == null
                            ? 'Start workout'
                            : 'Resume workout',
                        icon: Icons.fitness_center,
                        onPressed: () => context.go('/workouts'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = (constraints.maxWidth - AppSpacing.x2) / 2;
              return Wrap(
                spacing: AppSpacing.x2,
                runSpacing: AppSpacing.x2,
                children: [
                  SizedBox(
                    width: tileWidth,
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.x2),
                      child: const AppStatTile(
                        label: 'Streak',
                        value: '5 days',
                        icon: Icons.local_fire_department,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.x2),
                      child: AppStatTile(
                        label: 'Sessions',
                        value: completed.when(
                          data: (sessions) => '${sessions.length}',
                          error: (_, _) => '—',
                          loading: () => '—',
                        ),
                        detail: 'completed',
                        icon: Icons.check_circle_outline,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.x2),
                      child: const AppStatTile(
                        label: 'Nutrition',
                        value: '1,840',
                        detail: 'kcal logged',
                        icon: Icons.restaurant,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.x2),
                      child: AppStatTile(
                        label: 'Workout sync',
                        value: pendingSync.when(
                          data: (count) =>
                              count == 0 ? 'Synced' : '$count queued',
                          error: (_, _) => 'Unknown',
                          loading: () => 'Checking',
                        ),
                        icon: Icons.sync,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.x3),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Weekly insight', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  'Your consistency is trending up. Keep today moderate and finish with clean reps.',
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          switch (index) {
            case 1:
              context.go('/workouts');
            case 2:
              context.go('/progress');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center),
            label: 'Workouts',
          ),
          NavigationDestination(icon: Icon(Icons.insights), label: 'Progress'),
        ],
      ),
    );
  }
}
