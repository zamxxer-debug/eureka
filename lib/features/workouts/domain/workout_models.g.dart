// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExerciseDefinition _$ExerciseDefinitionFromJson(Map<String, dynamic> json) =>
    _ExerciseDefinition(
      id: json['id'] as String,
      name: json['name'] as String,
      equipment: json['equipment'] as String,
      muscleGroups: (json['muscleGroups'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$ExerciseDefinitionToJson(_ExerciseDefinition instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'equipment': instance.equipment,
      'muscleGroups': instance.muscleGroups,
    };

_LoggedSet _$LoggedSetFromJson(Map<String, dynamic> json) => _LoggedSet(
  id: json['id'] as String,
  kind: $enumDecode(_$SetKindEnumMap, json['kind']),
  reps: (json['reps'] as num).toInt(),
  loadKg: (json['loadKg'] as num).toDouble(),
  rpe: (json['rpe'] as num?)?.toDouble(),
);

Map<String, dynamic> _$LoggedSetToJson(_LoggedSet instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$SetKindEnumMap[instance.kind]!,
      'reps': instance.reps,
      'loadKg': instance.loadKg,
      'rpe': instance.rpe,
    };

const _$SetKindEnumMap = {SetKind.warmUp: 'warmUp', SetKind.working: 'working'};

_LoggedExercise _$LoggedExerciseFromJson(Map<String, dynamic> json) =>
    _LoggedExercise(
      exercise: ExerciseDefinition.fromJson(
        json['exercise'] as Map<String, dynamic>,
      ),
      sets: (json['sets'] as List<dynamic>)
          .map((e) => LoggedSet.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$LoggedExerciseToJson(_LoggedExercise instance) =>
    <String, dynamic>{'exercise': instance.exercise, 'sets': instance.sets};

_WorkoutSession _$WorkoutSessionFromJson(Map<String, dynamic> json) =>
    _WorkoutSession(
      id: json['id'] as String,
      name: json['name'] as String,
      status: $enumDecode(_$WorkoutStatusEnumMap, json['status']),
      startedAtEpochMillis: (json['startedAtEpochMillis'] as num).toInt(),
      completedAtEpochMillis: (json['completedAtEpochMillis'] as num?)?.toInt(),
      exercises: (json['exercises'] as List<dynamic>)
          .map((e) => LoggedExercise.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$WorkoutSessionToJson(_WorkoutSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'status': _$WorkoutStatusEnumMap[instance.status]!,
      'startedAtEpochMillis': instance.startedAtEpochMillis,
      'completedAtEpochMillis': instance.completedAtEpochMillis,
      'exercises': instance.exercises,
    };

const _$WorkoutStatusEnumMap = {
  WorkoutStatus.active: 'active',
  WorkoutStatus.completed: 'completed',
  WorkoutStatus.cancelled: 'cancelled',
};
