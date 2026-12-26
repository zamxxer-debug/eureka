import 'package:eureka/features/workouts/domain/workout_models.dart';
import 'package:eureka/features/workouts/domain/workout_repository.dart';

class FakeWorkoutRepository implements WorkoutRepository {
  FakeWorkoutRepository({
    WorkoutSession? active,
    List<WorkoutSession>? completed,
  }) : activeSession = active,
       completed = completed ?? <WorkoutSession>[];

  WorkoutSession? activeSession;
  List<WorkoutSession> completed;

  static const catalogue = <ExerciseDefinition>[
    ExerciseDefinition(
      id: 'barbell-back-squat',
      name: 'Barbell back squat',
      equipment: 'Barbell',
      muscleGroups: ['Quadriceps', 'Glutes'],
    ),
  ];

  @override
  Future<List<ExerciseDefinition>> searchExercises(String query) async {
    if (query.isEmpty) return catalogue;
    return catalogue
        .where(
          (exercise) =>
              exercise.name.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  @override
  Future<WorkoutSession?> getActiveSession() async => activeSession;

  @override
  Future<WorkoutSession> startSession(
    String name,
    List<ExerciseDefinition> exercises,
  ) async {
    final session = WorkoutSession(
      id: 'session-1',
      name: name,
      status: WorkoutStatus.active,
      startedAtEpochMillis: DateTime.now().millisecondsSinceEpoch,
      exercises: exercises
          .map((exercise) => LoggedExercise(exercise: exercise, sets: const []))
          .toList(),
    );
    activeSession = session;
    return session;
  }

  @override
  Future<void> saveSession(WorkoutSession session) async {
    activeSession = session;
  }

  @override
  Future<WorkoutSession> completeSession(WorkoutSession session) async {
    final completedSession = session.copyWith(
      status: WorkoutStatus.completed,
      completedAtEpochMillis: DateTime.now().millisecondsSinceEpoch,
    );
    activeSession = null;
    completed = [completedSession, ...completed];
    return completedSession;
  }

  @override
  Future<List<WorkoutSession>> completedSessions() async => completed;

  @override
  Future<int> pendingSyncCount() async => 0;

  @override
  Future<void> syncPending() async {}
}
