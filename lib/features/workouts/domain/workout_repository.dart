import 'workout_session.dart';
import 'workout_session_exercise.dart';

abstract interface class WorkoutRepository {
  Future<WorkoutSession?> findActive(String uid);

  Future<({WorkoutSession session, bool created})> start({
    required String uid,
    required String name,
    required DateTime startedAt,
  });

  Future<String> rename({
    required String uid,
    required String workoutId,
    required String name,
  });

  Future<DateTime> updateTimer({
    required String uid,
    required String workoutId,
    required DateTime timerStartedAt,
  });

  Future<List<WorkoutSessionExercise>> addExercises({
    required String uid,
    required String workoutId,
    required List<String> exerciseIds,
  });

  Future<void> removeExercise({
    required String uid,
    required String workoutId,
    required String occurrenceId,
  });

  Future<WorkoutSessionExercise> replaceExercise({
    required String uid,
    required String workoutId,
    required String occurrenceId,
    required String exerciseId,
  });

  Future<String?> updatePerformanceNote({
    required String uid,
    required String workoutId,
    required String occurrenceId,
    required String? note,
  });

  Future<void> reorderExercises({
    required String uid,
    required String workoutId,
    required List<String> occurrenceIds,
  });

  Future<void> discard({required String uid, required String workoutId});
}
