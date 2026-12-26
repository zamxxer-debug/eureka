import 'workout_models.dart';

abstract interface class WorkoutRepository {
  Future<List<ExerciseDefinition>> searchExercises(String query);
  Future<WorkoutSession?> getActiveSession();
  Future<WorkoutSession> startSession(
    String name,
    List<ExerciseDefinition> exercises,
  );
  Future<void> saveSession(WorkoutSession session);
  Future<WorkoutSession> completeSession(WorkoutSession session);
  Future<List<WorkoutSession>> completedSessions();
  Future<int> pendingSyncCount();
  Future<void> syncPending();
}
