import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift/native.dart' show SqliteException;
import 'package:injectable/injectable.dart';

import '../../../core/services/crashlytics_service.dart';
import '../../../core/services/logger_service.dart';
import '../../../core/storage/tables/pending_changes.dart';
import '../../../core/storage/tables/routines.dart';
import '../../../core/storage/training_database.dart';
import '../../../core/sync/pending_changes_data_source.dart';
import '../domain/routine.dart';
import 'routine_mapper.dart';

@lazySingleton
final class RoutineLocalDataSource {
  RoutineLocalDataSource(this._database, this._pending, this._mapper);

  static const collection = 'routines';

  final TrainingDatabase _database;
  final PendingChangesDataSource _pending;
  final RoutineMapper _mapper;

  Stream<List<Routine>> watchActiveRoutines({required String uid}) {
    final query = _selectActiveRoutines(uid: uid);
    final routineUpdates = query.watch().map(_readJoinedRoutines);
    return routineUpdates.handleError((Object error, StackTrace stack) {
      _reportStorageFailure(error, stack, reading: true);
      Error.throwWithStackTrace(error, stack);
    });
  }

  Future<Routine?> findActiveRoutine({
    required String uid,
    required String routineId,
  }) async {
    final query = _selectActiveRoutines(uid: uid)
      ..where(_database.routines.routineId.equals(routineId));
    try {
      final storedRoutines = await query.get();
      final routines = _readJoinedRoutines(storedRoutines);
      return routines.firstOrNull;
    } catch (error, stack) {
      _reportStorageFailure(error, stack, reading: true);
      rethrow;
    }
  }

  JoinedSelectStatement<HasResultSet, dynamic> _selectActiveRoutines({
    required String uid,
  }) {
    final routines = _database.routines;
    final routineExercises = _database.routineExercises;
    return _database.select(routines).join([
        leftOuterJoin(
          routineExercises,
          routineExercises.uid.equalsExp(routines.uid) &
              routineExercises.routineId.equalsExp(routines.routineId),
        ),
      ])
      ..where(routines.uid.equals(uid) & routines.deletedAt.isNull())
      ..orderBy([
        OrderingTerm.desc(routines.createdAt),
        OrderingTerm.asc(routines.routineId),
        OrderingTerm.asc(routineExercises.position),
      ]);
  }

  List<Routine> _readJoinedRoutines(List<TypedResult> storedRoutines) {
    final exerciseIdsByRoutine = <StoredRoutine, List<String>>{};

    for (final storedResult in storedRoutines) {
      final routine = storedResult.readTable(_database.routines);

      final exercise = storedResult.readTableOrNull(_database.routineExercises);

      if (!exerciseIdsByRoutine.containsKey(routine)) {
        exerciseIdsByRoutine[routine] = [];
      }

      final exerciseIds = exerciseIdsByRoutine[routine]!;
      if (exercise != null) exerciseIds.add(exercise.exerciseId);
    }

    return [
      for (final entry in exerciseIdsByRoutine.entries)
        Routine(
          routineId: entry.key.routineId,
          name: entry.key.name,
          exerciseIds: entry.value,
        ),
    ];
  }

  Future<void> create({
    required String uid,
    required String routineId,
    required String name,
    required List<String> exerciseIds,
    required void Function() requireActiveUser,
  }) {
    return _saveAndEnqueue(
      uid: uid,
      routineId: routineId,
      exerciseIds: exerciseIds,
      requireActiveUser: requireActiveUser,
      writeRoutine: () async {
        final newRoutine = RoutinesCompanion.insert(
          uid: uid,
          routineId: routineId,
          name: name,
          createdAt: DateTime.now().microsecondsSinceEpoch,
        );
        await _database.into(_database.routines).insert(newRoutine);
      },
    );
  }

  Future<void> update({
    required String uid,
    required String routineId,
    required String name,
    required List<String> exerciseIds,
    required void Function() requireActiveUser,
  }) {
    return _saveAndEnqueue(
      uid: uid,
      routineId: routineId,
      exerciseIds: exerciseIds,
      requireActiveUser: requireActiveUser,
      writeRoutine: () {
        final updatedFields = RoutinesCompanion(name: Value(name));
        return _updateActiveRoutine(
          uid: uid,
          routineId: routineId,
          updatedFields: updatedFields,
        );
      },
    );
  }

  Future<void> softDelete({
    required String uid,
    required String routineId,
    required void Function() requireActiveUser,
  }) {
    return _saveAndEnqueue(
      uid: uid,
      routineId: routineId,
      exerciseIds: const [],
      requireActiveUser: requireActiveUser,
      writeRoutine: () {
        final deletedAt = DateTime.now().microsecondsSinceEpoch;
        final updatedFields = RoutinesCompanion(deletedAt: Value(deletedAt));
        return _updateActiveRoutine(
          uid: uid,
          routineId: routineId,
          updatedFields: updatedFields,
        );
      },
    );
  }

  /// Validates a remote document before the shared sync transaction applies it.
  ({bool isDeleted, Future<void> Function() apply})? prepareIncoming(
    String uid,
    String routineId,
    Map<String, Object?> documentData,
  ) {
    final incomingRoutine = _mapper.decodeRemoteRoutine(
      uid: uid,
      routineId: routineId,
      documentData: documentData,
    );
    if (incomingRoutine == null) return null;

    final routine = incomingRoutine.routine;
    final isDeleted = routine.deletedAt.value != null;

    Future<void> applyIncomingRoutine() async {
      final storedRoutine = await _readRoutine(uid: uid, routineId: routineId);
      if (!isDeleted && storedRoutine?.deletedAt != null) return;

      await _database.into(_database.routines).insertOnConflictUpdate(routine);
      await _replaceExerciseReferences(
        uid: uid,
        routineId: routineId,
        exerciseIds: incomingRoutine.exerciseIds,
      );
    }

    return (isDeleted: isDeleted, apply: applyIncomingRoutine);
  }

  /// Called after recording the custom exercise tombstone in the same transaction.
  Future<void> removeDeletedExerciseReferences({
    required String uid,
    required String exerciseId,
    required bool isRemoteDeletion,
  }) async {
    final deletion = _database.delete(_database.routineExercises)
      ..where(
        (table) => table.uid.equals(uid) & table.exerciseId.equals(exerciseId),
      );
    final removedReferences = await deletion.goAndReturn();

    for (final reference in removedReferences) {
      final routineId = reference.routineId;
      var status = PendingChangeStatus.pending;
      if (isRemoteDeletion) {
        final localChange = await _pending.findLocalChange(
          uid: uid,
          collection: collection,
          documentId: routineId,
        );
        if (localChange == null) continue;
        status = localChange.status;
      }

      await _enqueueStoredRoutine(
        uid: uid,
        routineId: routineId,
        status: status,
      );
    }
  }

  Future<void> _saveAndEnqueue({
    required String uid,
    required String routineId,
    required List<String> exerciseIds,
    required void Function() requireActiveUser,
    required Future<void> Function() writeRoutine,
  }) async {
    try {
      await _database.transaction(() async {
        requireActiveUser();
        await writeRoutine();
        await _replaceExerciseReferences(
          uid: uid,
          routineId: routineId,
          exerciseIds: exerciseIds,
        );
        await _enqueueStoredRoutine(
          uid: uid,
          routineId: routineId,
          status: PendingChangeStatus.pending,
        );
        requireActiveUser();
      });
    } catch (error, stack) {
      _reportStorageFailure(error, stack, reading: false);
      rethrow;
    }
  }

  Future<void> _replaceExerciseReferences({
    required String uid,
    required String routineId,
    required List<String> exerciseIds,
  }) async {
    final deletion = _database.delete(_database.routineExercises)
      ..where(
        (table) => table.uid.equals(uid) & table.routineId.equals(routineId),
      );
    await deletion.go();
    if (exerciseIds.isEmpty) return;

    // An absent definition may arrive later. Only a tombstone removes the reference.
    final customExercises = _database.customExercises;
    final deletedExerciseQuery = _database.selectOnly(customExercises)
      ..addColumns([customExercises.exerciseId])
      ..where(
        customExercises.uid.equals(uid) &
            customExercises.deletedAt.isNotNull() &
            customExercises.exerciseId.isIn(exerciseIds),
      );
    final deletedExercises = await deletedExerciseQuery.get();
    final deletedExerciseIds = <String>{};

    for (final exercise in deletedExercises) {
      final exerciseId = exercise.read(customExercises.exerciseId)!;

      deletedExerciseIds.add(exerciseId);
    }

    final references = <RoutineExercisesCompanion>[];
    for (final (position, exerciseId) in exerciseIds.indexed) {
      if (deletedExerciseIds.contains(exerciseId)) continue;
      references.add(
        RoutineExercisesCompanion.insert(
          uid: uid,
          routineId: routineId,
          exerciseId: exerciseId,
          position: position,
        ),
      );
    }
    await _database.batch((batch) {
      batch.insertAll(_database.routineExercises, references);
    });
  }

  Future<void> _enqueueStoredRoutine({
    required String uid,
    required String routineId,
    required PendingChangeStatus status,
  }) async {
    final routine = await _readRoutine(uid: uid, routineId: routineId);
    if (routine == null) throw StateError('Routine was not saved');

    final query = _database.select(_database.routineExercises)
      ..where(
        (table) => table.uid.equals(uid) & table.routineId.equals(routineId),
      )
      ..orderBy([(table) => OrderingTerm.asc(table.position)]);
    final references = await query.get();
    final payload = _mapper.toSyncPayload(
      routine: routine,
      exerciseIds: [for (final reference in references) reference.exerciseId],
    );
    await _pending.savePendingChange(
      uid: uid,
      collection: collection,
      documentId: routineId,
      documentData: payload,
      status: status,
    );
  }

  Future<StoredRoutine?> _readRoutine({
    required String uid,
    required String routineId,
  }) {
    final query = _database.select(_database.routines)
      ..where(
        (table) =>
            _matchesRoutine(table: table, uid: uid, routineId: routineId),
      );
    return query.getSingleOrNull();
  }

  Future<void> _updateActiveRoutine({
    required String uid,
    required String routineId,
    required RoutinesCompanion updatedFields,
  }) async {
    final query = _database.update(_database.routines)
      ..where(
        (table) =>
            _matchesRoutine(table: table, uid: uid, routineId: routineId) &
            table.deletedAt.isNull(),
      );
    final updatedCount = await query.write(updatedFields);
    if (updatedCount != 1) {
      throw StateError('Routine is no longer available');
    }
  }

  Expression<bool> _matchesRoutine({
    required Routines table,
    required String uid,
    required String routineId,
  }) {
    return table.uid.equals(uid) & table.routineId.equals(routineId);
  }

  void _reportStorageFailure(
    Object error,
    StackTrace stack, {
    required bool reading,
  }) {
    final cause = error is DriftRemoteException ? error.remoteCause : error;
    if (cause is! SqliteException &&
        cause is! FileSystemException &&
        (reading || cause is! JsonUnsupportedObjectError)) {
      return;
    }
    final reason = reading
        ? 'routine_local_read_failed'
        : 'routine_local_write_failed';
    LoggerService.error(reason, cause.runtimeType, stack);
    unawaited(
      CrashlyticsService.recordHandledError(
        cause,
        stack,
        reason: reason,
        oncePerProcess: reading,
      ),
    );
  }
}
