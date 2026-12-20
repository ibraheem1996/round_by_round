import 'package:round_by_round/features/workouts/domain/workout_repository.dart';
import 'package:round_by_round/features/workouts/domain/workout_session.dart';

class TestWorkoutRepository implements WorkoutRepository {
  final sessions = <String, WorkoutSession>{};
  int reads = 0;
  int renameCalls = 0;
  bool failRename = false;

  @override
  Future<WorkoutSession?> findActive(String uid) async {
    reads++;
    return sessions[uid];
  }

  @override
  Future<({WorkoutSession session, bool created})> start({
    required String uid,
    required String name,
    required DateTime startedAt,
  }) async {
    final existing = sessions[uid];
    if (existing != null) return (session: existing, created: false);
    final session = WorkoutSession(
      id: 'workout_test',
      name: name,
      startedAt: startedAt,
      timerStartedAt: startedAt,
      status: WorkoutStatus.active,
    );
    sessions[uid] = session;
    return (session: session, created: true);
  }

  @override
  Future<WorkoutSession> rename({
    required String uid,
    required String workoutId,
    required String name,
  }) async {
    renameCalls++;
    if (failRename) throw StateError('Rename failed');
    final session = sessions[uid]!.copyWith(name: name);
    sessions[uid] = session;
    return session;
  }

  @override
  Future<WorkoutSession> updateTimer({
    required String uid,
    required String workoutId,
    required DateTime timerStartedAt,
  }) async {
    final session = sessions[uid]!.copyWith(timerStartedAt: timerStartedAt);
    sessions[uid] = session;
    return session;
  }

  @override
  Future<void> discard({required String uid, required String workoutId}) async {
    sessions.remove(uid);
  }
}
