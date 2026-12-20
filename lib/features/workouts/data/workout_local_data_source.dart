import 'package:drift/drift.dart';
import 'package:drift/native.dart' show SqliteException;
import 'package:injectable/injectable.dart';

import '../../../core/storage/tables/workout_sessions.dart';
import '../../../core/storage/training_database.dart';
import '../domain/workout_session.dart';

@lazySingleton
class WorkoutLocalDataSource {
  WorkoutLocalDataSource(this._database);

  final TrainingDatabase _database;

  static const _sqliteUniqueConstraint = 2067;

  Expression<bool> _activeFor(WorkoutSessions table, String uid) =>
      table.uid.equals(uid) &
      table.status.equals(WorkoutStatus.active.name) &
      table.deletedAt.isNull();

  Future<WorkoutSession?> findActive(String uid) async {
    final query = _database.select(_database.workoutSessions)
      ..where((table) => _activeFor(table, uid));
    final storedWorkout = await query.getSingleOrNull();
    if (storedWorkout == null) return null;
    return _toSession(storedWorkout);
  }

  Future<({WorkoutSession session, bool created})> start({
    required String uid,
    required WorkoutSession session,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      final existing = await findActive(uid);
      if (existing != null) {
        requireActiveUser();
        return (session: existing, created: false);
      }

      final startedAt = session.startedAt.microsecondsSinceEpoch;
      try {
        await _database
            .into(_database.workoutSessions)
            .insert(
              WorkoutSessionsCompanion.insert(
                uid: uid,
                id: session.id,
                name: session.name,
                status: session.status.name,
                startedAt: startedAt,
                createdAt: startedAt,
                timerStartedAt: startedAt,
              ),
            );
      } on SqliteException catch (error) {
        if (error.extendedResultCode != _sqliteUniqueConstraint) rethrow;
        final conflictingWorkout = await findActive(uid);
        if (conflictingWorkout == null) rethrow;
        requireActiveUser();
        return (session: conflictingWorkout, created: false);
      }
      requireActiveUser();
      return (session: session, created: true);
    });
  }

  Future<WorkoutSession> rename({
    required String uid,
    required String workoutId,
    required String name,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      final update = _database.update(_database.workoutSessions)
        ..where((table) => _activeFor(table, uid) & table.id.equals(workoutId));
      final updated = await update.writeReturning(
        WorkoutSessionsCompanion(name: Value(name)),
      );
      requireActiveUser();
      if (updated.length != 1) throw StateError('Active workout changed');
      return _toSession(updated.single);
    });
  }

  Future<WorkoutSession> updateTimer({
    required String uid,
    required String workoutId,
    required DateTime timerStartedAt,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      final update = _database.update(_database.workoutSessions)
        ..where((table) => _activeFor(table, uid) & table.id.equals(workoutId));
      final updated = await update.writeReturning(
        WorkoutSessionsCompanion(
          timerStartedAt: Value(timerStartedAt.microsecondsSinceEpoch),
        ),
      );
      requireActiveUser();
      if (updated.length != 1) throw StateError('Active workout changed');
      return _toSession(updated.single);
    });
  }

  Future<void> discard({
    required String uid,
    required String workoutId,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      final delete = _database.delete(_database.workoutSessions)
        ..where((table) => _activeFor(table, uid) & table.id.equals(workoutId));
      final deleted = await delete.go();
      requireActiveUser();
      if (deleted != 1) throw StateError('Active workout changed');
    });
  }

  WorkoutSession _toSession(StoredWorkoutSession storedWorkout) {
    if (storedWorkout.id.isEmpty ||
        storedWorkout.name.trim().isEmpty ||
        storedWorkout.finishedAt != null ||
        storedWorkout.deletedAt != null) {
      throw StateError('Invalid active workout');
    }
    return WorkoutSession(
      id: storedWorkout.id,
      name: storedWorkout.name,
      status: WorkoutStatus.values.byName(storedWorkout.status),
      startedAt: DateTime.fromMicrosecondsSinceEpoch(storedWorkout.startedAt),
      timerStartedAt: DateTime.fromMicrosecondsSinceEpoch(
        storedWorkout.timerStartedAt,
      ),
    );
  }
}
