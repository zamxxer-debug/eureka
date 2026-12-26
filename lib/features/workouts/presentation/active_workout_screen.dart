import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/design_system/eureka_design_system.dart';
import '../domain/workout_models.dart';
import 'workout_providers.dart';

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  const ActiveWorkoutScreen({required this.session, super.key});

  final WorkoutSession session;

  @override
  ConsumerState<ActiveWorkoutScreen> createState() =>
      _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  static const _uuid = Uuid();
  Timer? _timer;
  int _restRemaining = 0;
  late WorkoutSession _session;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final elapsed = Duration(
      milliseconds:
          DateTime.now().millisecondsSinceEpoch - _session.startedAtEpochMillis,
    );

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.x2),
      children: [
        Text(_session.name, style: theme.textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.x1),
        Text(
          '${_formatElapsed(elapsed)} elapsed',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
          ),
        ),
        if (_restRemaining > 0) ...[
          const SizedBox(height: AppSpacing.x2),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.x2),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: Text(
                    'Rest  $_restRemaining s',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                TextButton(onPressed: _stopRest, child: const Text('Skip')),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.x2),
        for (
          var exerciseIndex = 0;
          exerciseIndex < _session.exercises.length;
          exerciseIndex++
        ) ...[
          _exerciseCard(exerciseIndex, theme),
          const SizedBox(height: AppSpacing.x2),
        ],
        AppButton(
          label: 'Finish workout',
          expanded: true,
          icon: Icons.check,
          onPressed: _finish,
        ),
      ],
    );
  }

  Widget _exerciseCard(int exerciseIndex, ThemeData theme) {
    final logged = _session.exercises[exerciseIndex];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(logged.exercise.name, style: theme.textTheme.titleLarge),
          Text(
            logged.exercise.muscleGroups.join(' · '),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          for (var setIndex = 0; setIndex < logged.sets.length; setIndex++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x1),
              child: Row(
                children: [
                  CircleAvatar(radius: 16, child: Text('${setIndex + 1}')),
                  const SizedBox(width: AppSpacing.x1),
                  Expanded(
                    child: Text(
                      '${logged.sets[setIndex].reps} reps · '
                      '${logged.sets[setIndex].loadKg.toStringAsFixed(1)} kg',
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove set',
                    onPressed: () => _removeSet(exerciseIndex, setIndex),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.x1),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Log working set',
                  expanded: true,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => _addSet(exerciseIndex),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    await ref.read(workoutRepositoryProvider).saveSession(_session);
  }

  Future<void> _addSet(int exerciseIndex) async {
    final exercise = _session.exercises[exerciseIndex];
    final previous = exercise.sets.isEmpty ? null : exercise.sets.last;
    final set = LoggedSet(
      id: _uuid.v4(),
      kind: SetKind.working,
      reps: previous?.reps ?? 8,
      loadKg: previous?.loadKg ?? 20,
    );
    final updatedExercise = exercise.copyWith(sets: [...exercise.sets, set]);
    final exercises = [..._session.exercises];
    exercises[exerciseIndex] = updatedExercise;
    setState(() => _session = _session.copyWith(exercises: exercises));
    await _save();
    _startRest(90);
  }

  Future<void> _removeSet(int exerciseIndex, int setIndex) async {
    final exercise = _session.exercises[exerciseIndex];
    final sets = [...exercise.sets]..removeAt(setIndex);
    final exercises = [..._session.exercises];
    exercises[exerciseIndex] = exercise.copyWith(sets: sets);
    setState(() => _session = _session.copyWith(exercises: exercises));
    await _save();
  }

  void _startRest(int seconds) {
    _timer?.cancel();
    setState(() => _restRemaining = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _restRemaining--;
        if (_restRemaining <= 0) {
          _timer?.cancel();
          _restRemaining = 0;
        }
      });
    });
  }

  void _stopRest() {
    _timer?.cancel();
    setState(() => _restRemaining = 0);
  }

  Future<void> _finish() async {
    await ref.read(workoutRepositoryProvider).completeSession(_session);
    ref.invalidate(activeWorkoutProvider);
    ref.invalidate(completedWorkoutsProvider);
  }

  String _formatElapsed(Duration elapsed) {
    final hours = elapsed.inHours;
    final minutes = elapsed.inMinutes.remainder(60);
    final seconds = elapsed.inSeconds.remainder(60);
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
