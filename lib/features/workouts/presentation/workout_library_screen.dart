import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/eureka_design_system.dart';
import '../domain/workout_models.dart';
import 'active_workout_screen.dart';
import 'workout_providers.dart';

class WorkoutLibraryScreen extends ConsumerStatefulWidget {
  const WorkoutLibraryScreen({super.key});

  @override
  ConsumerState<WorkoutLibraryScreen> createState() =>
      _WorkoutLibraryScreenState();
}

class _WorkoutLibraryScreenState extends ConsumerState<WorkoutLibraryScreen> {
  final _searchController = TextEditingController();
  final _selected = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = ref.watch(activeWorkoutProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Workouts')),
      body: SafeArea(
        top: false,
        child: active.when(
          data: (session) {
            if (session != null) {
              return ActiveWorkoutScreen(session: session);
            }
            return _library(theme);
          },
          error: (error, stackTrace) => _error(theme),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 1,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/today');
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

  Widget _library(ThemeData theme) {
    return FutureBuilder<List<ExerciseDefinition>>(
      future: ref
          .read(workoutRepositoryProvider)
          .searchExercises(_searchController.text),
      builder: (context, snapshot) {
        final exercises = snapshot.data ?? const <ExerciseDefinition>[];
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.x2),
          children: [
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Search exercises',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
            Text('Exercise library', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.x1),
            for (final exercise in exercises) ...[
              AppCard(
                onTap: () => setState(() {
                  if (_selected.contains(exercise.id)) {
                    _selected.remove(exercise.id);
                  } else {
                    _selected.add(exercise.id);
                  }
                }),
                padding: const EdgeInsets.all(AppSpacing.x2),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise.name,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.x1),
                          Text(
                            '${exercise.equipment} · ${exercise.muscleGroups.join(', ')}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.72,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Checkbox(
                      value: _selected.contains(exercise.id),
                      onChanged: (_) => setState(() {
                        if (_selected.contains(exercise.id)) {
                          _selected.remove(exercise.id);
                        } else {
                          _selected.add(exercise.id);
                        }
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x1),
            ],
            const SizedBox(height: AppSpacing.x2),
            AppButton(
              label: _selected.isEmpty
                  ? 'Start custom workout'
                  : 'Start ${_selected.length} exercise${_selected.length == 1 ? '' : 's'}',
              icon: Icons.bolt,
              expanded: true,
              onPressed: () => _startWorkout(exercises),
            ),
          ],
        );
      },
    );
  }

  Widget _error(ThemeData theme) {
    return AppEmptyState(
      icon: Icons.cloud_off_outlined,
      title: 'Workout storage unavailable',
      message: 'Close and reopen the app, or sign in again.',
    );
  }

  Future<void> _startWorkout(List<ExerciseDefinition> exercises) async {
    final selected = _selected.isEmpty
        ? exercises.take(3).toList()
        : exercises.where((item) => _selected.contains(item.id)).toList();
    if (selected.isEmpty) return;

    await ref
        .read(workoutRepositoryProvider)
        .startSession('Custom strength workout', selected);
    ref.invalidate(activeWorkoutProvider);
  }
}
