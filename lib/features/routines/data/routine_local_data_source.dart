import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift/native.dart' show SqliteException;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:injectable/injectable.dart';

import '../../../core/services/crashlytics_service.dart';
import '../../../core/services/logger_service.dart';
import '../../../core/storage/tables/pending_changes.dart';
import '../../../core/storage/tables/routines.dart';
import '../../../core/storage/training_database.dart';
import '../../../core/sync/pending_changes_data_source.dart';
import '../../exercises/domain/exercise_catalog_repository.dart';
import '../../exercises/domain/exercise_definition.dart';
import '../domain/routine.dart';
import '../domain/routine_repository.dart';
import '../../workouts/domain/workout_session.dart';
import 'routine_mapper.dart';

@lazySingleton
final class RoutineLocalDataSource {
  RoutineLocalDataSource({
    required this._database,
    required this._pending,
    required this._mapper,
    required this._catalog,
  });

  static const collection = 'routines';

  final TrainingDatabase _database;
  final PendingChangesDataSource _pending;
  final RoutineMapper _mapper;
  final ExerciseCatalogRepository _catalog;

  Stream<List<Routine>> watchActiveRoutines({required String uid}) {
    final query = _selectActiveRoutines(uid: uid);
    final routineUpdates = query.watch().map(_readJoinedRoutines);
    return routineUpdates.handleError((Object error, StackTrace stack) {
      _reportStorageFailure(error, stack, reading: true);
      Error.throwWithStackTrace(error, stack);
    });
  }

  Stream<Routine?> watchActiveRoutine({
    required String uid,
    required String routineId,
  }) {
    final query = _selectActiveRoutines(uid: uid)
      ..where(_database.routines.routineId.equals(routineId));
    return query
        .watch()
        .map((storedRoutines) {
          return _readJoinedRoutines(storedRoutines).firstOrNull;
        })
        .handleError((Object error, StackTrace stack) {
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
    final exercisesByRoutine = <StoredRoutine, List<PlannedExercise>>{};

    for (final storedResult in storedRoutines) {
      final storedRoutine = storedResult.readTable(_database.routines);
      final storedExercise = storedResult.readTableOrNull(
        _database.routineExercises,
      );
      final exercises = exercisesByRoutine.putIfAbsent(storedRoutine, () => []);

      if (storedExercise != null) {
        exercises.add(_mapper.decodeStoredExercise(storedExercise));
      }
    }

    return [
      for (final entry in exercisesByRoutine.entries)
        Routine(
          routineId: entry.key.routineId,
          name: entry.key.name,
          exercises: entry.value,
        ),
    ];
  }

  Future<Set<String>> create({
    required String uid,
    required String routineId,
    required String name,
    required List<PlannedExercise> exercises,
    required void Function() requireActiveUser,
  }) {
    return _saveAndEnqueue(
      uid: uid,
      routineId: routineId,
      exercises: exercises,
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

  Future<Set<String>> update({
    required String uid,
    required String routineId,
    required String name,
    required List<PlannedExercise> exercises,
    required void Function() requireActiveUser,
    List<PlannedExercise>? currentExercises,
  }) {
    return _saveAndEnqueue(
      uid: uid,
      routineId: routineId,
      exercises: exercises,
      requireActiveUser: requireActiveUser,
      currentExercises: currentExercises,
      requiresUnlockedRoutine: true,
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
      exercises: const [],
      requireActiveUser: requireActiveUser,
      requiresUnlockedRoutine: true,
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

  Future<void> _requireRoutineUnlocked({
    required String uid,
    required String routineId,
  }) async {
    final workouts = _database.workoutSessions;
    final activeSource = _database.selectOnly(workouts)
      ..addColumns([workouts.id])
      ..where(
        workouts.uid.equals(uid) &
            workouts.status.equals(WorkoutStatus.active.name) &
            workouts.source.equals(WorkoutSource.routine.name) &
            workouts.sourceId.equals(routineId),
      );
    if (await activeSource.getSingleOrNull() != null) {
      throw const RoutineLockedByActiveWorkout();
    }
  }

  /// Validates a remote document before the shared sync transaction applies it.
  Future<({bool isDeleted, Future<void> Function() apply})?> prepareIncoming(
    String uid,
    String routineId,
    Map<String, Object?> documentData,
  ) async {
    final incomingRoutine = await _mapper.decodeRemoteRoutine(
      uid: uid,
      routineId: routineId,
      documentData: documentData,
      readTrackingTypes: (exercises) =>
          _readTrackingTypes(uid: uid, exercises: exercises),
    );
    if (incomingRoutine == null) return null;

    final routine = incomingRoutine.routine;
    final isDeleted = routine.deletedAt.value != null;

    Future<void> applyIncomingRoutine() async {
      final storedRoutine = await _readRoutine(uid: uid, routineId: routineId);
      if (!isDeleted && storedRoutine?.deletedAt != null) return;

      await _database.into(_database.routines).insertOnConflictUpdate(routine);
      final deletedExerciseIds = await _findDeletedExerciseIds(
        uid: uid,
        exercises: incomingRoutine.exercises,
      );
      final remainingExercises = excludeDeletedRoutineExercises(
        exercises: incomingRoutine.exercises,
        deletedExerciseIds: deletedExerciseIds,
      );
      await _replaceExerciseReferences(
        uid: uid,
        routineId: routineId,
        exercises: remainingExercises,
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
      final removedExercise = _mapper.decodeStoredExercise(reference);
      if (removedExercise.supersetId != null) {
        final referencesQuery = _database.select(_database.routineExercises)
          ..where(
            (table) =>
                table.uid.equals(uid) & table.routineId.equals(routineId),
          );
        final references = await referencesQuery.get();
        final exercises = references.map(_mapper.decodeStoredExercise).toList();
        final cleanedExercises = clearSingletonSupersets(exercises);
        for (final (index, exercise) in cleanedExercises.indexed) {
          if (exercise == exercises[index]) continue;

          final update = _database.update(_database.routineExercises)
            ..where(
              (table) =>
                  table.uid.equals(uid) &
                  table.routineId.equals(routineId) &
                  table.exerciseId.equals(exercise.exerciseId),
            );
          await update.write(
            RoutineExercisesCompanion(
              contentJson: Value(_mapper.encodeStoredContent(exercise)),
            ),
          );
        }
      }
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

  Future<Set<String>> _saveAndEnqueue({
    required String uid,
    required String routineId,
    required List<PlannedExercise> exercises,
    required void Function() requireActiveUser,
    required Future<void> Function() writeRoutine,
    List<PlannedExercise>? currentExercises,
    bool requiresUnlockedRoutine = false,
  }) async {
    try {
      return await _database.transaction(() async {
        requireActiveUser();
        if (requiresUnlockedRoutine) {
          await _requireRoutineUnlocked(uid: uid, routineId: routineId);
        }
        final excludedExerciseIds = await _findDeletedExerciseIds(
          uid: uid,
          exercises: exercises,
        );
        final remainingExercises = excludeDeletedRoutineExercises(
          exercises: exercises,
          deletedExerciseIds: excludedExerciseIds,
        );
        requireActiveUser();
        if (listEquals(currentExercises, remainingExercises)) {
          return excludedExerciseIds;
        }

        final exercisesToValidate = currentExercises == null
            ? exercises
            : remainingExercises;
        final trackingTypes = await _readTrackingTypes(
          uid: uid,
          exercises: exercisesToValidate,
        );
        if (!_mapper.hasValidExercises(
          exercises: exercisesToValidate,
          trackingTypes: trackingTypes,
        )) {
          throw ArgumentError('Invalid routine exercises or sets');
        }
        requireActiveUser();
        await writeRoutine();
        await _replaceExerciseReferences(
          uid: uid,
          routineId: routineId,
          exercises: remainingExercises,
        );
        await _enqueueStoredRoutine(
          uid: uid,
          routineId: routineId,
          status: PendingChangeStatus.pending,
        );
        requireActiveUser();
        return excludedExerciseIds;
      });
    } catch (error, stack) {
      _reportStorageFailure(error, stack, reading: false);
      rethrow;
    }
  }

  Future<Map<String, ExerciseTrackingType>> _readTrackingTypes({
    required String uid,
    required List<PlannedExercise> exercises,
  }) async {
    final exerciseIds = {
      for (final exercise in exercises)
        if (exercise.sets.isNotEmpty) exercise.exerciseId,
    };
    final trackingTypes = <String, ExerciseTrackingType>{};

    if (exerciseIds.any((exerciseId) => exerciseId.startsWith('builtin:'))) {
      try {
        final definitions = await _catalog.loadAll();
        for (final definition in definitions) {
          if (exerciseIds.contains(definition.exerciseId)) {
            trackingTypes[definition.exerciseId] = definition.trackingType;
          }
        }
      } catch (error, stack) {
        const reason = 'routine_tracking_catalog_read_failed';
        LoggerService.warning('$reason (${error.runtimeType}).');
        unawaited(
          CrashlyticsService.recordHandledError(
            error,
            stack,
            reason: reason,
            oncePerProcess: true,
          ),
        );
      }
    }

    final customIds = exerciseIds.where(
      (exerciseId) => exerciseId.startsWith('custom_'),
    );
    if (customIds.isNotEmpty) {
      final customExercises = _database.customExercises;
      final query = _database.selectOnly(customExercises)
        ..addColumns([customExercises.exerciseId, customExercises.trackingType])
        ..where(
          customExercises.uid.equals(uid) &
              customExercises.exerciseId.isIn(customIds) &
              customExercises.deletedAt.isNull(),
        );
      final storedDefinitions = await query.get();
      for (final definition in storedDefinitions) {
        final exerciseId = definition.read(customExercises.exerciseId)!;
        final trackingType = definition.read(customExercises.trackingType)!;
        trackingTypes[exerciseId] = ExerciseTrackingType.values.byName(
          trackingType,
        );
      }
    }
    return trackingTypes;
  }

  Future<void> _replaceExerciseReferences({
    required String uid,
    required String routineId,
    required List<PlannedExercise> exercises,
  }) async {
    final deletion = _database.delete(_database.routineExercises)
      ..where(
        (table) => table.uid.equals(uid) & table.routineId.equals(routineId),
      );
    await deletion.go();
    if (exercises.isEmpty) return;

    final references = <RoutineExercisesCompanion>[];
    for (final (position, exercise) in exercises.indexed) {
      final exerciseId = exercise.exerciseId;
      references.add(
        RoutineExercisesCompanion.insert(
          uid: uid,
          routineId: routineId,
          exerciseId: exerciseId,
          position: position,
          contentJson: _mapper.encodeStoredContent(exercise),
        ),
      );
    }
    await _database.batch((batch) {
      batch.insertAll(_database.routineExercises, references);
    });
  }

  Future<Set<String>> _findDeletedExerciseIds({
    required String uid,
    required List<PlannedExercise> exercises,
  }) async {
    final exerciseIds = {
      for (final exercise in exercises)
        if (exercise.exerciseId.startsWith('custom_')) exercise.exerciseId,
    };
    if (exerciseIds.isEmpty) return const {};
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

    return deletedExerciseIds;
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
      exercises: references.map(_mapper.decodeStoredExercise).toList(),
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
        cause is! FormatException &&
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
