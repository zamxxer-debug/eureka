import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../domain/workout_models.dart';
import '../domain/workout_repository.dart';

class LocalWorkoutRepository implements WorkoutRepository {
  LocalWorkoutRepository(this._uid, {this._firestore});

  final FirebaseFirestore? _firestore;
  final String _uid;
  static const _activeKey = 'eureka.activeWorkout';
  static const _completedKey = 'eureka.completedWorkouts';
  static const _syncKey = 'eureka.workoutSyncQueue';
  static const _uuid = Uuid();

  static const _catalogue = [
    ExerciseDefinition(
      id: 'barbell-back-squat',
      name: 'Barbell back squat',
      equipment: 'Barbell',
      muscleGroups: ['Quadriceps', 'Glutes'],
    ),
    ExerciseDefinition(
      id: 'barbell-bench-press',
      name: 'Barbell bench press',
      equipment: 'Barbell',
      muscleGroups: ['Chest', 'Triceps'],
    ),
    ExerciseDefinition(
      id: 'pull-up',
      name: 'Pull-up',
      equipment: 'Bodyweight',
      muscleGroups: ['Lats', 'Biceps'],
    ),
    ExerciseDefinition(
      id: 'romanian-deadlift',
      name: 'Romanian deadlift',
      equipment: 'Barbell',
      muscleGroups: ['Hamstrings', 'Glutes'],
    ),
    ExerciseDefinition(
      id: 'dumbbell-overhead-press',
      name: 'Dumbbell overhead press',
      equipment: 'Dumbbells',
      muscleGroups: ['Shoulders', 'Triceps'],
    ),
  ];

  @override
  Future<List<ExerciseDefinition>> searchExercises(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return _catalogue;
    return _catalogue.where((exercise) {
      return exercise.name.toLowerCase().contains(normalized) ||
          exercise.equipment.toLowerCase().contains(normalized) ||
          exercise.muscleGroups.any(
            (muscle) => muscle.toLowerCase().contains(normalized),
          );
    }).toList();
  }

  @override
  Future<WorkoutSession?> getActiveSession() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_activeKeyForUser);
    if (raw == null) return null;
    return WorkoutSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<WorkoutSession> startSession(
    String name,
    List<ExerciseDefinition> exercises,
  ) async {
    final session = WorkoutSession(
      id: _uuid.v4(),
      name: name,
      status: WorkoutStatus.active,
      startedAtEpochMillis: DateTime.now().millisecondsSinceEpoch,
      exercises: exercises
          .map((exercise) => LoggedExercise(exercise: exercise, sets: const []))
          .toList(),
    );
    await saveSession(session);
    return session;
  }

  @override
  Future<void> saveSession(WorkoutSession session) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _activeKeyForUser,
      jsonEncode(session.toJson()),
    );
  }

  @override
  Future<WorkoutSession> completeSession(WorkoutSession session) async {
    final completed = session.copyWith(
      status: WorkoutStatus.completed,
      completedAtEpochMillis: DateTime.now().millisecondsSinceEpoch,
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_activeKeyForUser);

    final rawCompleted =
        preferences.getStringList(_completedKeyForUser) ?? <String>[];
    rawCompleted.insert(0, jsonEncode(completed.toJson()));
    await preferences.setStringList(_completedKeyForUser, rawCompleted);

    if (_firestore != null) await _queueSync(completed.id);
    await syncPending();
    return completed;
  }

  @override
  Future<List<WorkoutSession>> completedSessions() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getStringList(_completedKeyForUser) ?? <String>[];
    return raw
        .map(
          (item) =>
              WorkoutSession.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
  }

  @override
  Future<int> pendingSyncCount() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(_syncKeyForUser) ?? <String>[]).length;
  }

  @override
  Future<void> syncPending() async {
    final firestore = _firestore;
    if (firestore == null) return;
    final preferences = await SharedPreferences.getInstance();
    final queue = preferences.getStringList(_syncKeyForUser) ?? <String>[];
    final remaining = <String>[];
    final completed = await completedSessions();

    for (final id in queue) {
      WorkoutSession? session;
      for (final item in completed) {
        if (item.id == id) {
          session = item;
          break;
        }
      }
      if (session == null) continue;
      try {
        await firestore
            .collection('users')
            .doc(_uid)
            .collection('workoutSessions')
            .doc(session.id)
            .set(session.toJson());
      } catch (_) {
        remaining.add(id);
      }
    }
    await preferences.setStringList(_syncKeyForUser, remaining);
  }

  Future<void> _queueSync(String id) async {
    final preferences = await SharedPreferences.getInstance();
    final queue = preferences.getStringList(_syncKeyForUser) ?? <String>[];
    if (!queue.contains(id)) queue.add(id);
    await preferences.setStringList(_syncKeyForUser, queue);
  }

  String get _activeKeyForUser => '$_activeKey.$_uid';
  String get _completedKeyForUser => '$_completedKey.$_uid';
  String get _syncKeyForUser => '$_syncKey.$_uid';
}
