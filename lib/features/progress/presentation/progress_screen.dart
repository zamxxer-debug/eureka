import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/eureka_design_system.dart';
import '../../workouts/presentation/workout_providers.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final completed = ref.watch(completedWorkoutsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        leading: IconButton(
          tooltip: 'Back to Today',
          onPressed: () => context.go('/today'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x2),
        children: [
          Text('Strength trend', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.x2),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Training volume', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.x1),
                const AppLineChart(
                  points: [
                    FlSpot(0, 32),
                    FlSpot(1, 43),
                    FlSpot(2, 39),
                    FlSpot(3, 58),
                    FlSpot(4, 64),
                    FlSpot(5, 78),
                  ],
                  semanticLabel: 'Illustrative weekly training volume trend',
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
                      child: AppStatTile(
                        label: 'Completed',
                        value: completed.when(
                          data: (sessions) => '${sessions.length}',
                          error: (_, _) => '—',
                          loading: () => '—',
                        ),
                        detail: 'workouts',
                        icon: Icons.verified_outlined,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.x2),
                      child: const AppStatTile(
                        label: 'Personal record',
                        value: '100 kg',
                        detail: 'back squat',
                        icon: Icons.emoji_events_outlined,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.x2),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recent sessions', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.x2),
                completed.when(
                  data: (sessions) {
                    if (sessions.isEmpty) {
                      return const AppEmptyState(
                        icon: Icons.auto_graph,
                        title: 'Your history starts here',
                        message: 'Complete a workout to add strength and volume trends.',
                      );
                    }
                    return Column(
                      children: [
                        for (final session in sessions.take(5))
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor:
                                  theme.colorScheme.surfaceContainerHighest,
                              child: const Icon(Icons.fitness_center),
                            ),
                            title: Text(session.name),
                            subtitle: Text(
                              '${session.exercises.fold<int>(0, (total, exercise) => total + exercise.sets.length)} sets',
                            ),
                          ),
                      ],
                    );
                  },
                  error: (_, _) => const Text('Progress history unavailable'),
                  loading: () => const CircularProgressIndicator(),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 2,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/today');
            case 1:
              context.go('/workouts');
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
