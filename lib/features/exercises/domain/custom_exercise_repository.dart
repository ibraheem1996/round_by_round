import 'exercise_definition.dart';

abstract interface class CustomExerciseRepository {
  String newId(String uid);

  Stream<List<ExerciseDefinition>> watchAll(String uid);

  Stream<ExerciseDefinition?> watch(String uid, String exerciseId);

  /// Completes when the change is visible locally or acknowledged by storage.
  Future<void> save(
    String uid,
    ExerciseDefinition exercise, {
    required bool create,
  });

  Future<void> remove(String uid, String exerciseId);
}
