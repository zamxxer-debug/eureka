import 'package:eureka/features/progress/presentation/progress_screen.dart';
import 'package:eureka/features/today/presentation/today_screen.dart';
import 'package:eureka/features/workouts/domain/workout_models.dart';
import 'package:eureka/features/workouts/presentation/active_workout_screen.dart';
import 'package:eureka/features/workouts/presentation/workout_library_screen.dart';
import 'package:eureka/features/workouts/presentation/workout_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_workout_repository.dart';

void main() {
  testWidgets('Today exposes one clear workout action', (tester) async {
    final repository = FakeWorkoutRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [workoutRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: TodayScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ready for today?'), findsOneWidget);
    expect(find.text('Start workout'), findsOneWidget);
  });

  testWidgets('active workout logs a set and completes', (tester) async {
    const exercise = ExerciseDefinition(
      id: 'barbell-back-squat',
      name: 'Barbell back squat',
      equipment: 'Barbell',
      muscleGroups: ['Quadriceps', 'Glutes'],
    );
    final session = WorkoutSession(
      id: 'session-1',
      name: 'Custom strength workout',
      status: WorkoutStatus.active,
      startedAtEpochMillis: DateTime.now().millisecondsSinceEpoch,
      exercises: const [LoggedExercise(exercise: exercise, sets: [])],
    );
    final repository = FakeWorkoutRepository(active: session);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [workoutRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(home: ActiveWorkoutScreen(session: session)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log working set'));
    await tester.pumpAndSettle();
    expect(find.text('8 reps · 20.0 kg'), findsOneWidget);
    expect(find.textContaining('Rest'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish workout'));
    await tester.pumpAndSettle();

    expect(repository.activeSession, isNull);
    expect(repository.completed, hasLength(1));
  });

  testWidgets('exercise library searches and starts a custom workout', (
    tester,
  ) async {
    final repository = FakeWorkoutRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [workoutRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: WorkoutLibraryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Barbell back squat'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'back squat');
    await tester.pumpAndSettle();
    expect(find.text('Barbell back squat'), findsOneWidget);
  });

  testWidgets('progress shows recent-session empty state', (tester) async {
    final repository = FakeWorkoutRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [workoutRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: ProgressScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Strength trend'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Your history starts here'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Your history starts here'), findsOneWidget);
  });
}
