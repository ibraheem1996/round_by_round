import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift/native.dart' show SqliteException;
import 'package:injectable/injectable.dart';

import '../../../core/services/crashlytics_service.dart';
import '../../../core/storage/training_database.dart';
import '../../../core/sync/pending_changes_data_source.dart';
import '../domain/exercise_definition.dart';
import 'custom_exercise_mapper.dart';

@lazySingleton
final class CustomExerciseLocalDataSource {
  CustomExerciseLocalDataSource(this._database, this._pending, this._mapper);

  static const collection = 'customExercises';

  final TrainingDatabase _database;
  final PendingChangesDataSource _pending;
  final CustomExerciseMapper _mapper;

  Stream<List<StoredCustomExercise>> watchAll(String uid) {
    final query = _database.select(_database.customExercises)
      ..where((table) => table.uid.equals(uid) & table.deletedAt.isNull());
    return _reportReadFailure(query.watch());
  }

  Stream<StoredCustomExercise?> watch(String uid, String exerciseId) {
    final query = _database.select(_database.customExercises)
      ..where(
        (table) =>
            table.uid.equals(uid) &
            table.exerciseId.equals(exerciseId) &
            table.deletedAt.isNull(),
      );
    return _reportReadFailure(query.watchSingleOrNull());
  }

  Stream<T> _reportReadFailure<T>(Stream<T> exerciseUpdates) =>
      exerciseUpdates.handleError((Object error, StackTrace stack) {
        _reportStorageFailure(error, stack, reading: true);
        Error.throwWithStackTrace(error, stack);
      });

  Future<void> save(
    String uid,
    ExerciseDefinition exercise, {
    required bool create,
    required void Function() requireActiveUser,
  }) => _saveAndEnqueue(uid, exercise.exerciseId, requireActiveUser, () async {
    final fields = CustomExercisesCompanion(
      name: Value(exercise.customName!.trim()),
      exerciseGroup: Value(exercise.group.name),
      trackingType: Value(exercise.trackingType.name),
      equipment: Value(exercise.equipment?.name),
      note: Value(exercise.note),
    );
    if (create) {
      await _database
          .into(_database.customExercises)
          .insert(
            fields.copyWith(
              uid: Value(uid),
              exerciseId: Value(exercise.exerciseId),
              createdAt: Value(exercise.createdAt!.microsecondsSinceEpoch),
            ),
          );
    } else {
      await _updateActive(uid, exercise.exerciseId, fields);
    }
  });

  Future<void> remove(
    String uid,
    String id,
    void Function() requireActiveUser,
  ) => _saveAndEnqueue(
    uid,
    id,
    requireActiveUser,
    () => _updateActive(
      uid,
      id,
      CustomExercisesCompanion(
        deletedAt: Value(DateTime.now().microsecondsSinceEpoch),
      ),
    ),
  );

  /// Validates the snapshot before the sync transaction decides whether to write it.
  ({bool isDeleted, Future<void> Function() apply})? prepareIncoming(
    String uid,
    String id,
    Map<String, Object?> data,
  ) {
    final incomingExercise = _mapper.fromRemoteData(uid, id, data);
    if (incomingExercise == null) return null;
    final isDeleted = incomingExercise.deletedAt.value != null;
    return (
      isDeleted: isDeleted,
      apply: () => _database
          .into(_database.customExercises)
          .insert(
            incomingExercise,
            onConflict: DoUpdate(
              (_) => incomingExercise,
              where: isDeleted ? null : (table) => table.deletedAt.isNull(),
            ),
          ),
    );
  }

  Future<void> _saveAndEnqueue(
    String uid,
    String id,
    void Function() requireActiveUser,
    Future<void> Function() write,
  ) async {
    try {
      await _database.transaction(() async {
        requireActiveUser();
        await write();
        final savedExercise = await _read(uid, id);
        if (savedExercise == null) {
          throw StateError('Custom exercise was not saved');
        }
        await _pending.savePendingChange(
          uid: uid,
          collection: collection,
          documentId: id,
          documentData: _mapper.toSyncData(savedExercise),
        );
        requireActiveUser();
      });
    } catch (error, stack) {
      _reportStorageFailure(error, stack, reading: false);
      rethrow;
    }
  }

  void _reportStorageFailure(
    Object error,
    StackTrace stack, {
    required bool reading,
  }) {
    final cause = error is DriftRemoteException ? error.remoteCause : error;
    if (cause is SqliteException ||
        cause is FileSystemException ||
        (!reading && cause is JsonUnsupportedObjectError)) {
      unawaited(
        CrashlyticsService.recordHandledError(
          cause,
          stack,
          reason: reading
              ? 'custom_exercise_local_read_failed'
              : 'custom_exercise_local_write_failed',
          oncePerProcess: reading,
        ),
      );
    }
  }

  Future<void> _updateActive(
    String uid,
    String id,
    CustomExercisesCompanion fields,
  ) async {
    final updated =
        await (_database.update(_database.customExercises)..where(
              (table) =>
                  table.uid.equals(uid) &
                  table.exerciseId.equals(id) &
                  table.deletedAt.isNull(),
            ))
            .write(fields);
    if (updated != 1) {
      throw StateError('Custom exercise is no longer available');
    }
  }

  Future<StoredCustomExercise?> _read(String uid, String exerciseId) {
    final query = _database.select(_database.customExercises)
      ..where(
        (table) => table.uid.equals(uid) & table.exerciseId.equals(exerciseId),
      );
    return query.getSingleOrNull();
  }
}
