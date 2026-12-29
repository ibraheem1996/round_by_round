import 'package:drift/drift.dart';
import 'package:drift/native.dart' show SqliteException;
import 'package:injectable/injectable.dart';

import '../../../core/storage/tables/workout_sessions.dart';
import '../../../core/storage/training_database.dart';
import '../../../core/sync/pending_changes_data_source.dart';
import '../domain/workout_session.dart';
import '../domain/workout_session_exercise.dart';
import '../domain/workout_set.dart';
import 'workout_mapper.dart';
import 'workout_session_exercise_mapper.dart';

@lazySingleton
class WorkoutLocalDataSource {
  WorkoutLocalDataSource(this._database, this._pending);

  final TrainingDatabase _database;
  final PendingChangesDataSource _pending;

  static const collection = 'workouts';

  static const _sqliteUniqueConstraint = 2067;

  Expression<bool> _activeFor(WorkoutSessions table, String uid) =>
      table.uid.equals(uid) &
      table.status.equals(WorkoutStatus.active.name) &
      table.deletedAt.isNull();

  Future<WorkoutSession?> findActive(String uid) =>
      _database.transaction(() => _findActive(uid));

  Future<WorkoutSession?> _findActive(String uid) async {
    final query = _database.select(_database.workoutSessions)
      ..where((table) => _activeFor(table, uid));
    final storedWorkout = await query.getSingleOrNull();
    if (storedWorkout == null) return null;
    final storedExercises = await _readExercises(
      uid: uid,
      workoutId: storedWorkout.id,
    );
    return _toSession(storedWorkout).copyWith(
      exercises: storedExercises
          .map(WorkoutSessionExerciseMapper.fromStored)
          .toList(),
    );
  }

  Future<({WorkoutSession session, bool created})> start({
    required String uid,
    required WorkoutSession session,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      final existing = await _findActive(uid);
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
                source: session.source.name,
                sourceId: Value(session.sourceId),
                startedAt: startedAt,
                bodyWeightKg: session.bodyWeightKg,
                createdAt: startedAt,
                timerStartedAt: startedAt,
              ),
            );
      } on SqliteException catch (error) {
        if (error.extendedResultCode != _sqliteUniqueConstraint) rethrow;
        final conflictingWorkout = await _findActive(uid);
        if (conflictingWorkout == null) rethrow;
        requireActiveUser();
        return (session: conflictingWorkout, created: false);
      }
      if (session.exercises.isNotEmpty) {
        await _insertExercises(
          uid: uid,
          workoutId: session.id,
          exercises: session.exercises,
          startPosition: 0,
        );
      }
      requireActiveUser();
      return (session: session, created: true);
    });
  }

  Future<String> rename({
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
      return updated.single.name;
    });
  }

  Future<DateTime> updateTimer({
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
      return DateTime.fromMicrosecondsSinceEpoch(updated.single.timerStartedAt);
    });
  }

  Future<void> finish({
    required String uid,
    required WorkoutSession completedWorkout,
    required List<WorkoutSessionExercise> changedExercises,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      final workoutId = completedWorkout.id;
      final update = _database.update(_database.workoutSessions)
        ..where((table) => _activeFor(table, uid) & table.id.equals(workoutId));
      final finishedAt = completedWorkout.finishedAt!;
      final updatedWorkouts = await update.writeReturning(
        WorkoutSessionsCompanion(
          name: Value(completedWorkout.name),
          status: Value(WorkoutStatus.completed.name),
          startedAt: Value(completedWorkout.startedAt.microsecondsSinceEpoch),
          finishedAt: Value(finishedAt.microsecondsSinceEpoch),
        ),
      );
      if (updatedWorkouts.length != 1) {
        throw StateError('Active workout changed');
      }

      for (final exercise in changedExercises) {
        await _writeSets(
          uid: uid,
          workoutId: workoutId,
          workoutExerciseId: exercise.id,
          sets: exercise.sets,
          autoFillEnabled: exercise.autoFillEnabled,
        );
      }

      final document = WorkoutMapper.toDocument(
        storedWorkout: updatedWorkouts.single,
        exercises: completedWorkout.exercises,
      );
      await _pending.savePendingChange(
        uid: uid,
        collection: collection,
        documentId: workoutId,
        documentData: document,
      );
      requireActiveUser();
    });
  }

  Future<({bool isDeleted, Future<void> Function() apply})?> prepareIncoming(
    String uid,
    String workoutId,
    Map<String, Object?> documentData,
  ) async {
    final incoming = WorkoutMapper.fromDocument(
      uid: uid,
      workoutId: workoutId,
      document: documentData,
    );
    if (incoming == null) return null;

    final activeWorkoutQuery = _database.select(_database.workoutSessions)
      ..where((table) => _activeFor(table, uid) & table.id.equals(workoutId));
    if (await activeWorkoutQuery.getSingleOrNull() != null) return null;

    if (incoming.exercises.isNotEmpty) {
      final exerciseIds = incoming.exercises.map((exercise) => exercise.id);
      final conflictingExerciseQuery =
          _database.select(_database.workoutSessionExercises)
            ..where(
              (table) =>
                  table.uid.equals(uid) &
                  table.workoutId.equals(workoutId).not() &
                  table.id.isIn(exerciseIds),
            )
            ..limit(1);
      if (await conflictingExerciseQuery.getSingleOrNull() != null) return null;
    }

    Future<void> restoreWorkout() async {
      await _database
          .into(_database.workoutSessions)
          .insertOnConflictUpdate(incoming.workout);
      final deleteExercises =
          _database.delete(_database.workoutSessionExercises)..where(
            (table) =>
                table.uid.equals(uid) & table.workoutId.equals(workoutId),
          );
      await deleteExercises.go();
      await _insertExercises(
        uid: uid,
        workoutId: workoutId,
        exercises: incoming.exercises,
        startPosition: 0,
      );
    }

    return (isDeleted: false, apply: restoreWorkout);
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

  Future<List<StoredWorkoutSessionExercise>> _readExercises({
    required String uid,
    required String workoutId,
  }) {
    final query = _database.select(_database.workoutSessionExercises)
      ..where(
        (table) => table.uid.equals(uid) & table.workoutId.equals(workoutId),
      )
      ..orderBy([(table) => OrderingTerm.asc(table.position)]);
    return query.get();
  }

  Future<void> _requireActiveWorkout({
    required String uid,
    required String workoutId,
  }) async {
    final query = _database.select(_database.workoutSessions)
      ..where((table) => _activeFor(table, uid) & table.id.equals(workoutId));
    if (await query.getSingleOrNull() == null) {
      throw StateError('Active workout changed');
    }
  }

  Future<void> addExercises({
    required String uid,
    required String workoutId,
    required List<WorkoutSessionExercise> exercises,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      await _requireActiveWorkout(uid: uid, workoutId: workoutId);
      final table = _database.workoutSessionExercises;
      final count = table.id.count();
      final query = _database.selectOnly(table)
        ..addColumns([count])
        ..where(table.uid.equals(uid) & table.workoutId.equals(workoutId));
      final exerciseCount = await query.getSingle();
      await _insertExercises(
        uid: uid,
        workoutId: workoutId,
        exercises: exercises,
        startPosition: exerciseCount.read(count)!,
      );
      requireActiveUser();
    });
  }

  Future<void> _insertExercises({
    required String uid,
    required String workoutId,
    required List<WorkoutSessionExercise> exercises,
    required int startPosition,
  }) async {
    var position = startPosition;
    final companions = <WorkoutSessionExercisesCompanion>[];
    for (final exercise in exercises) {
      final companion = WorkoutSessionExerciseMapper.toCompanion(exercise);
      companions.add(
        companion.copyWith(
          uid: Value(uid),
          workoutId: Value(workoutId),
          position: Value(position++),
        ),
      );
    }
    await _database.batch((batch) {
      batch.insertAll(_database.workoutSessionExercises, companions);
    });
  }

  Future<void> removeExercise({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    String? remainingSupersetMemberId,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      await _requireActiveWorkout(uid: uid, workoutId: workoutId);
      final deletion = _database.delete(_database.workoutSessionExercises)
        ..where(
          (table) =>
              table.uid.equals(uid) &
              table.workoutId.equals(workoutId) &
              table.id.equals(workoutExerciseId),
        );
      final deleted = await deletion.goAndReturn();
      if (deleted.length != 1) throw StateError('Workout exercise changed');
      await _database.customUpdate(
        'UPDATE workout_session_exercises SET position = position - 1 WHERE uid = ? AND workout_id = ? AND position > ?',
        variables: [
          Variable(uid),
          Variable(workoutId),
          Variable(deleted.single.position),
        ],
        updates: {_database.workoutSessionExercises},
      );
      if (remainingSupersetMemberId != null) {
        await _writeSupersetMembership(
          uid: uid,
          workoutId: workoutId,
          workoutExerciseId: remainingSupersetMemberId,
          supersetId: null,
        );
      }
      requireActiveUser();
    });
  }

  Future<void> replaceExercise({
    required String uid,
    required String workoutId,
    required WorkoutSessionExercise exercise,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      await _requireActiveWorkout(uid: uid, workoutId: workoutId);
      final update = _database.update(_database.workoutSessionExercises)
        ..where(
          (table) =>
              table.uid.equals(uid) &
              table.workoutId.equals(workoutId) &
              table.id.equals(exercise.id),
        );
      final companion = WorkoutSessionExerciseMapper.toCompanion(exercise);
      final updated = await update.write(companion);
      if (updated != 1) throw StateError('Workout exercise changed');
      requireActiveUser();
    });
  }

  Future<String?> updatePerformanceNote({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    required String? note,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      await _requireActiveWorkout(uid: uid, workoutId: workoutId);
      final query = _database.select(_database.workoutSessionExercises)
        ..where(
          (table) =>
              table.uid.equals(uid) &
              table.workoutId.equals(workoutId) &
              table.id.equals(workoutExerciseId),
        );
      final storedExercise = await query.getSingle();
      if (storedExercise.performanceNote != note) {
        final update = _database.update(_database.workoutSessionExercises)
          ..where(
            (table) =>
                table.uid.equals(uid) &
                table.workoutId.equals(workoutId) &
                table.id.equals(workoutExerciseId),
          );
        final updated = await update.write(
          WorkoutSessionExercisesCompanion(performanceNote: Value(note)),
        );
        if (updated != 1) throw StateError('Workout exercise changed');
      }
      requireActiveUser();
      return note;
    });
  }

  Future<void> updateSets({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    required List<WorkoutSet> sets,
    required bool autoFillEnabled,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      await _requireActiveWorkout(uid: uid, workoutId: workoutId);
      await _writeSets(
        uid: uid,
        workoutId: workoutId,
        workoutExerciseId: workoutExerciseId,
        sets: sets,
        autoFillEnabled: autoFillEnabled,
      );
      requireActiveUser();
    });
  }

  Future<void> _writeSets({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    required List<WorkoutSet> sets,
    required bool autoFillEnabled,
  }) async {
    final setsJson = WorkoutSessionExerciseMapper.encodeSets(sets);
    final update = _database.update(_database.workoutSessionExercises)
      ..where(
        (table) =>
            table.uid.equals(uid) &
            table.workoutId.equals(workoutId) &
            table.id.equals(workoutExerciseId),
      );
    final updated = await update.write(
      WorkoutSessionExercisesCompanion(
        setsJson: Value(setsJson),
        autoFillEnabled: Value(autoFillEnabled),
      ),
    );
    if (updated != 1) throw StateError('Workout exercise changed');
  }

  Future<void> updateSupersetMemberships({
    required String uid,
    required String workoutId,
    required Map<String, int?> memberships,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      await _requireActiveWorkout(uid: uid, workoutId: workoutId);
      for (final membership in memberships.entries) {
        await _writeSupersetMembership(
          uid: uid,
          workoutId: workoutId,
          workoutExerciseId: membership.key,
          supersetId: membership.value,
        );
      }
      requireActiveUser();
    });
  }

  Future<void> _writeSupersetMembership({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    required int? supersetId,
  }) async {
    final update = _database.update(_database.workoutSessionExercises)
      ..where(
        (table) =>
            table.uid.equals(uid) &
            table.workoutId.equals(workoutId) &
            table.id.equals(workoutExerciseId),
      );
    final updated = await update.write(
      WorkoutSessionExercisesCompanion(supersetId: Value(supersetId)),
    );
    if (updated != 1) throw StateError('Workout exercise changed');
  }

  Future<void> reorderExercises({
    required String uid,
    required String workoutId,
    required List<String> workoutExerciseIds,
    required void Function() requireActiveUser,
  }) {
    return _database.transaction(() async {
      requireActiveUser();
      await _requireActiveWorkout(uid: uid, workoutId: workoutId);
      final table = _database.workoutSessionExercises;
      final query = _database.selectOnly(table)
        ..addColumns([table.id, table.position])
        ..where(table.uid.equals(uid) & table.workoutId.equals(workoutId));
      final storedPositions = await query.get();
      final positions = {
        for (final storedPosition in storedPositions)
          storedPosition.read(table.id)!: storedPosition.read(table.position)!,
      };
      if (workoutExerciseIds.length != positions.length ||
          workoutExerciseIds.toSet().length != positions.length ||
          !positions.keys.toSet().containsAll(workoutExerciseIds)) {
        throw ArgumentError('Invalid exercise order');
      }
      for (var position = 0; position < workoutExerciseIds.length; position++) {
        final workoutExerciseId = workoutExerciseIds[position];
        if (positions[workoutExerciseId] == position) continue;
        final update = _database.update(_database.workoutSessionExercises)
          ..where(
            (table) =>
                table.uid.equals(uid) &
                table.workoutId.equals(workoutId) &
                table.id.equals(workoutExerciseId),
          );
        final updated = await update.write(
          WorkoutSessionExercisesCompanion(position: Value(position)),
        );
        if (updated != 1) throw StateError('Workout exercise changed');
      }
      requireActiveUser();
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
      bodyWeightKg: storedWorkout.bodyWeightKg,
      status: WorkoutStatus.values.byName(storedWorkout.status),
      source: WorkoutSource.values.byName(storedWorkout.source),
      sourceId: storedWorkout.sourceId,
      startedAt: DateTime.fromMicrosecondsSinceEpoch(storedWorkout.startedAt),
      timerStartedAt: DateTime.fromMicrosecondsSinceEpoch(
        storedWorkout.timerStartedAt,
      ),
    );
  }
}
