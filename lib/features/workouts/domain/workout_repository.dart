import 'workout_session.dart';

abstract interface class WorkoutRepository {
  Future<WorkoutSession?> findActive(String uid);

  Future<({WorkoutSession session, bool created})> start({
    required String uid,
    required String name,
    required DateTime startedAt,
  });

  Future<WorkoutSession> rename({
    required String uid,
    required String workoutId,
    required String name,
  });

  Future<WorkoutSession> updateTimer({
    required String uid,
    required String workoutId,
    required DateTime timerStartedAt,
  });

  Future<void> discard({required String uid, required String workoutId});
}
