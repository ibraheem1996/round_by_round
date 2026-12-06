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

  Stream<List<CustomExerciseRow>> watchAll(String uid) {
    final query = _database.select(_database.customExercises)
      ..where((row) => row.uid.equals(uid) & row.deletedAt.isNull());
    return _reportReadFailure(query.watch());
  }

  Stream<CustomExerciseRow?> watch(String uid, String id) => _reportReadFailure(
    (_database.select(_database.customExercises)..where(
          (row) =>
              row.uid.equals(uid) &
              row.exerciseId.equals(id) &
              row.deletedAt.isNull(),
        ))
        .watchSingleOrNull(),
  );

  Stream<T> _reportReadFailure<T>(Stream<T> rows) =>
      rows.handleError((Object error, StackTrace stack) {
        unawaited(
          CrashlyticsService.recordHandledError(
            error,
            stack,
            reason: 'custom_exercise_local_read_failed',
            oncePerProcess: true,
          ),
        );
        Error.throwWithStackTrace(error, stack);
      }, test: (error) => error is Object && _isStorageFailure(error));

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
    final row = _mapper.fromRemoteData(uid, id, data);
    if (row == null) return null;
    final isDeleted = row.deletedAt.value != null;
    return (
      isDeleted: isDeleted,
      apply: () => _database
          .into(_database.customExercises)
          .insert(
            row,
            onConflict: DoUpdate(
              (_) => row,
              where: isDeleted ? null : (stored) => stored.deletedAt.isNull(),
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
        final row = await _read(uid, id);
        if (row == null) throw StateError('Custom exercise was not saved');
        await _pending.savePendingChange(
          uid: uid,
          collection: collection,
          documentId: id,
          documentData: _mapper.toSyncData(row),
        );
        requireActiveUser();
      });
    } catch (error, stack) {
      final reason = switch (error) {
        JsonUnsupportedObjectError() => 'custom_exercise_outbox_encode_failed',
        _ when _isStorageFailure(error) => 'custom_exercise_local_write_failed',
        _ => null,
      };
      if (reason != null) {
        unawaited(
          CrashlyticsService.recordHandledError(error, stack, reason: reason),
        );
      }
      rethrow;
    }
  }

  bool _isStorageFailure(Object error) {
    final cause = error is DriftRemoteException ? error.remoteCause : error;
    return cause is SqliteException || cause is FileSystemException;
  }

  Future<void> _updateActive(
    String uid,
    String id,
    CustomExercisesCompanion fields,
  ) async {
    final updated =
        await (_database.update(_database.customExercises)..where(
              (row) =>
                  row.uid.equals(uid) &
                  row.exerciseId.equals(id) &
                  row.deletedAt.isNull(),
            ))
            .write(fields);
    if (updated != 1) {
      throw StateError('Custom exercise is no longer available');
    }
  }

  Future<CustomExerciseRow?> _read(String uid, String id) {
    final query = _database.select(_database.customExercises)
      ..where((row) => row.uid.equals(uid) & row.exerciseId.equals(id));
    return query.getSingleOrNull();
  }
}
