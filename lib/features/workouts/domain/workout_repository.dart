import '../../routines/domain/routine.dart';
import 'workout_session.dart';
import 'workout_session_exercise.dart';
import 'workout_set.dart';

class WorkoutRoutineExerciseUnavailable implements Exception {
  const WorkoutRoutineExerciseUnavailable();
}

typedef SourceRoutineForFinish = ({
  Routine routine,
  Set<String> deletedExerciseIds,
});

typedef SourceRoutineUpdate = ({
  WorkoutSession preparedWorkout,
  bool updateValues,
  bool updatePlan,
});

abstract interface class WorkoutRepository {
  Future<WorkoutSession?> findActive(String uid);

  Future<({WorkoutSession session, bool created})> start({
    required String uid,
    required String name,
    required DateTime startedAt,
    required double bodyWeightKg,
    Routine? routine,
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
    required String workoutExerciseId,
    String? remainingSupersetMemberId,
  });

  Future<WorkoutSessionExercise> replaceExercise({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    required String exerciseId,
    required int? supersetId,
  });

  Future<String?> updatePerformanceNote({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    required String? note,
  });

  Future<void> updateSets({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    required List<WorkoutSet> sets,
    required bool autoFillEnabled,
  });

  Future<void> updateSupersetMemberships({
    required String uid,
    required String workoutId,
    required Map<String, int?> memberships,
  });

  Future<void> reorderExercises({
    required String uid,
    required String workoutId,
    required List<String> workoutExerciseIds,
  });

  Future<SourceRoutineForFinish?> findSourceRoutine({
    required String uid,
    required WorkoutSession workout,
  });

  /// Returns the exercise IDs excluded from the routine saved with the workout.
  Future<Set<String>> finish({
    required String uid,
    required WorkoutSession completedWorkout,
    required List<WorkoutSessionExercise> changedExercises,
    RoutineDraft? newRoutine,
    SourceRoutineUpdate? sourceUpdate,
  });

  Future<void> discard({required String uid, required String workoutId});
}
