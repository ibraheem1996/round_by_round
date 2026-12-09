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

  Stream<List<StoredRoutine>> watchActiveRoutines({required String uid}) {
    final query = _database.select(_database.routines)
      ..where((table) => table.uid.equals(uid) & table.deletedAt.isNull())
      ..orderBy([
        (table) => OrderingTerm.desc(table.createdAt),
        (table) => OrderingTerm.asc(table.routineId),
      ]);
    return _reportReadFailure(query.watch());
  }

  Future<StoredRoutine?> findActiveRoutine({
    required String uid,
    required String routineId,
  }) async {
    final query = _database.select(_database.routines)
      ..where(
        (table) =>
            _matchesRoutine(table: table, uid: uid, routineId: routineId) &
            table.deletedAt.isNull(),
      );
    try {
      return await query.getSingleOrNull();
    } catch (error, stack) {
      _reportStorageFailure(error, stack, reading: true);
      rethrow;
    }
  }

  Future<void> create({
    required String uid,
    required String routineId,
    required String name,
    required void Function() requireActiveUser,
  }) {
    return _saveAndEnqueue(
      uid: uid,
      routineId: routineId,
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

  Future<void> rename({
    required String uid,
    required String routineId,
    required String name,
    required void Function() requireActiveUser,
  }) {
    return _saveAndEnqueue(
      uid: uid,
      routineId: routineId,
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

    final isDeleted = incomingRoutine.deletedAt.value != null;

    Future<void> applyIncomingRoutine() {
      // A live document cannot revive a locally deleted routine.
      final onConflict = DoUpdate<$RoutinesTable, StoredRoutine>(
        (_) => incomingRoutine,
        where: isDeleted ? null : (oldTable) => oldTable.deletedAt.isNull(),
      );
      return _database
          .into(_database.routines)
          .insert(incomingRoutine, onConflict: onConflict);
    }

    return (isDeleted: isDeleted, apply: applyIncomingRoutine);
  }

  Future<void> _saveAndEnqueue({
    required String uid,
    required String routineId,
    required void Function() requireActiveUser,
    required Future<void> Function() writeRoutine,
  }) async {
    try {
      await _database.transaction(() async {
        requireActiveUser();
        await writeRoutine();

        final query = _database.select(_database.routines)
          ..where(
            (table) =>
                _matchesRoutine(table: table, uid: uid, routineId: routineId),
          );
        final savedRoutine = await query.getSingle();
        final syncPayload = _mapper.toSyncPayload(savedRoutine);

        await _pending.savePendingChange(
          uid: uid,
          collection: collection,
          documentId: routineId,
          documentData: syncPayload,
        );
        requireActiveUser();
      });
    } catch (error, stack) {
      _reportStorageFailure(error, stack, reading: false);
      rethrow;
    }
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

  Stream<List<StoredRoutine>> _reportReadFailure(
    Stream<List<StoredRoutine>> routineUpdates,
  ) {
    return routineUpdates.handleError((Object error, StackTrace stack) {
      _reportStorageFailure(error, stack, reading: true);
      Error.throwWithStackTrace(error, stack);
    });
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
