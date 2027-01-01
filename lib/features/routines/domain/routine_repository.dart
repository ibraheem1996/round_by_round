import 'routine.dart';

class RoutineLockedByActiveWorkout implements Exception {
  const RoutineLockedByActiveWorkout();
}

abstract interface class RoutineRepository {
  Stream<List<Routine>> watchAll(String uid);

  Stream<Routine?> watch({required String uid, required String routineId});

  Future<Routine?> get(String uid, String routineId);

  /// Returns the definition IDs omitted because they were confirmed deleted.
  Future<Set<String>> create({
    required String uid,
    required String name,
    List<PlannedExercise> exercises = const [],
  });

  /// Returns the confirmed-deleted definitions omitted from the plan.
  /// Pass currentExercises only from a read in the same transaction, with the
  /// existing routine name, to skip a write when the cleaned plan matches.
  Future<Set<String>> update({
    required String uid,
    required String routineId,
    required String name,
    required List<PlannedExercise> exercises,
    List<PlannedExercise>? currentExercises,
  });

  Future<void> remove(String uid, String routineId);
}
