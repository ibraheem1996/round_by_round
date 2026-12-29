import 'routine.dart';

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

  Future<void> update({
    required String uid,
    required String routineId,
    required String name,
    required List<PlannedExercise> exercises,
  });

  Future<void> remove(String uid, String routineId);
}
