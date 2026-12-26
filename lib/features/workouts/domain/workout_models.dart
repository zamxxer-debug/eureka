import 'package:freezed_annotation/freezed_annotation.dart';

part 'workout_models.freezed.dart';
part 'workout_models.g.dart';

enum SetKind { warmUp, working }

enum WorkoutStatus { active, completed, cancelled }

@freezed
abstract class ExerciseDefinition with _$ExerciseDefinition {
  const factory ExerciseDefinition({
    required String id,
    required String name,
    required String equipment,
    required List<String> muscleGroups,
  }) = _ExerciseDefinition;

  factory ExerciseDefinition.fromJson(Map<String, dynamic> json) =>
      _$ExerciseDefinitionFromJson(json);
}

@freezed
abstract class LoggedSet with _$LoggedSet {
  const factory LoggedSet({
    required String id,
    required SetKind kind,
    required int reps,
    required double loadKg,
    double? rpe,
  }) = _LoggedSet;

  factory LoggedSet.fromJson(Map<String, dynamic> json) =>
      _$LoggedSetFromJson(json);
}

@freezed
abstract class LoggedExercise with _$LoggedExercise {
  const factory LoggedExercise({
    required ExerciseDefinition exercise,
    required List<LoggedSet> sets,
  }) = _LoggedExercise;

  factory LoggedExercise.fromJson(Map<String, dynamic> json) =>
      _$LoggedExerciseFromJson(json);
}

@freezed
abstract class WorkoutSession with _$WorkoutSession {
  const factory WorkoutSession({
    required String id,
    required String name,
    required WorkoutStatus status,
    required int startedAtEpochMillis,
    int? completedAtEpochMillis,
    required List<LoggedExercise> exercises,
  }) = _WorkoutSession;

  factory WorkoutSession.fromJson(Map<String, dynamic> json) =>
      _$WorkoutSessionFromJson(json);
}
