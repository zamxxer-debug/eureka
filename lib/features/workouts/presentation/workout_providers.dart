import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/app_mode.dart';
import '../data/local_workout_repository.dart';
import '../domain/workout_models.dart';
import '../domain/workout_repository.dart';

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final session = ref.watch(appSessionProvider).value;
  final uid = session?.user?.id;
  if (uid == null) {
    throw StateError('A signed-in account is required for workout storage.');
  }
  return LocalWorkoutRepository(
    uid,
    firestore: isLocalDemo ? null : FirebaseFirestore.instance,
  );
});

final activeWorkoutProvider = FutureProvider.autoDispose<WorkoutSession?>((
  ref,
) {
  return ref.watch(workoutRepositoryProvider).getActiveSession();
});

final completedWorkoutsProvider =
    FutureProvider.autoDispose<List<WorkoutSession>>((ref) {
      return ref.watch(workoutRepositoryProvider).completedSessions();
    });

final pendingWorkoutSyncProvider = FutureProvider.autoDispose<int>((ref) {
  return ref.watch(workoutRepositoryProvider).pendingSyncCount();
});
