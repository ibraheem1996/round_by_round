import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift/native.dart' show SqliteException;
import 'package:injectable/injectable.dart';

import '../../../core/services/crashlytics_service.dart';
import '../../../core/services/logger_service.dart';
import '../../../core/storage/tables/routines.dart';
import '../../../core/storage/training_database.dart';
import '../../../core/sync/pending_changes_data_source.dart';
import 'routine_mapper.dart';

@lazySingleton
final class RoutineLocalDataSource {
  RoutineLocalDataSource(this._database, this._pending, this._mapper);

  static const collection = 'routines';

  final TrainingDatabase _database;
  final PendingChangesDataSource _pending;
  final RoutineMapper _mapper;

  Stream<List<RoutineRow>> watchAll(String uid) {
    final query = _database.select(_database.routines)
      ..where((row) => row.uid.equals(uid) & row.deletedAt.isNull())
      ..orderBy([
        (row) => OrderingTerm.desc(row.createdAt),
        (row) => OrderingTerm.asc(row.routineId),
      ]);
    return _reportReadFailure(query.watch());
  }

  Future<RoutineRow?> get(String uid, String id) async {
    final query = _database.select(_database.routines)
      ..where((row) => _matches(row, uid, id) & row.deletedAt.isNull());
    try {
      return await query.getSingleOrNull();
    } catch (error, stack) {
      _reportStorageFailure(error, stack, reading: true);
      rethrow;
    }
  }

  Future<void> create(
    String uid,
    String id,
    String name,
    void Function() requireActiveUser,
  ) => _saveAndEnqueue(uid, id, requireActiveUser, () async {
    await _database
        .into(_database.routines)
        .insert(
          RoutinesCompanion.insert(
            uid: uid,
            routineId: id,
            name: name,
            createdAt: DateTime.now().microsecondsSinceEpoch,
          ),
        );
  });

  Future<void> rename(
    String uid,
    String id,
    String name,
    void Function() requireActiveUser,
  ) => _saveAndEnqueue(
    uid,
    id,
    requireActiveUser,
    () => _updateActive(uid, id, RoutinesCompanion(name: Value(name))),
  );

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
      RoutinesCompanion(
        deletedAt: Value(DateTime.now().microsecondsSinceEpoch),
      ),
    ),
  );

  /// Validates a remote document before the shared sync transaction applies it.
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
          .into(_database.routines)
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
        final query = _database.select(_database.routines)
          ..where((row) => _matches(row, uid, id));
        final row = await query.getSingle();
        await _pending.savePendingChange(
          uid: uid,
          collection: collection,
          documentId: id,
          documentData: _mapper.toSyncData(row),
        );
        requireActiveUser();
      });
    } catch (error, stack) {
      _reportStorageFailure(error, stack, reading: false);
      rethrow;
    }
  }

  Future<void> _updateActive(
    String uid,
    String id,
    RoutinesCompanion fields,
  ) async {
    final query = _database.update(_database.routines)
      ..where((row) => _matches(row, uid, id) & row.deletedAt.isNull());
    if (await query.write(fields) != 1) {
      throw StateError('Routine is no longer available');
    }
  }

  Expression<bool> _matches(Routines row, String uid, String id) =>
      row.uid.equals(uid) & row.routineId.equals(id);

  Stream<T> _reportReadFailure<T>(Stream<T> rows) =>
      rows.handleError((Object error, StackTrace stack) {
        _reportStorageFailure(error, stack, reading: true);
        Error.throwWithStackTrace(error, stack);
      });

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
