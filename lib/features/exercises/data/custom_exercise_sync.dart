import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';

import '../../../core/services/logger_service.dart';
import '../../../core/storage/tables/custom_exercises.dart';
import '../../../core/storage/training_database.dart';
import '../domain/exercise_definition.dart';

/// Copies changes between SQLite and Firestore for the ready account.
///
/// The current row is the only copy waiting to be sent. Finishing a cloud write
/// can change its sync state, but never the exercise values the user saved.
@lazySingleton
final class CustomExerciseSync {
  CustomExerciseSync(this._database, this._firestore, this._auth);

  static final _idPattern = RegExp(r'^custom_[A-Za-z0-9]{20}$');
  static const _documentFields = {
    'name',
    'group',
    'trackingType',
    'equipment',
    'note',
    'createdAt',
    'deletedAt',
  };

  final TrainingDatabase _database;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  StreamSubscription<List<CustomExerciseRow>>? _pendingChanges;
  Timer? _retry;
  int _retrySeconds = 2;
  String? _uid;
  int _session = 0;
  bool _foreground = false;
  bool _running = false;
  bool _requested = false;
  bool _retryBlocked = false;
  bool _needsRestore = true;
  String? _lastAttemptedExerciseId;

  /// Drops results from the old session, including when the same UID returns.
  void setAccount(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    final session = ++_session;
    _retry?.cancel();
    _retry = null;
    _retrySeconds = 2;
    _needsRestore = true;
    _retryBlocked = true;
    unawaited(_pendingChanges?.cancel());
    _pendingChanges = null;
    if (uid == null) return;

    _pendingChanges = _getPending(uid).watch().listen(
      (rows) {
        if (rows.isNotEmpty && _isCurrent(uid, session)) _wake();
      },
      onError: (Object error) {
        LoggerService.warning(
          'Custom exercise queue read failed (${error.runtimeType}).',
        );
      },
    );
    _wake();
  }

  void setForeground(bool value) {
    _foreground = value;
    _retry?.cancel();
    _retry = null;
    if (value) {
      _retrySeconds = 2;
      _wake();
    }
  }

  void _wake() {
    final uid = _uid;
    if (uid == null || !_foreground || _retry != null) return;
    _requested = true;
    if (!_running) unawaited(_run(uid, _session));
  }

  Future<void> _run(String uid, int session) async {
    _running = true;
    _requested = false;
    try {
      if (!_isCurrent(uid, session)) return;
      if (_needsRestore) {
        await _restore(uid, session);
      }
      if (_retryBlocked && _isCurrent(uid, session)) {
        final table = _database.customExercises;
        await (_database.update(table)..where(
              (table) =>
                  table.uid.equals(uid) &
                  table.syncState.equalsValue(ExerciseSyncState.blocked),
            ))
            .write(
              const CustomExercisesCompanion(
                syncState: Value(ExerciseSyncState.pending),
              ),
            );
        if (_isCurrent(uid, session)) _retryBlocked = false;
      }
      while (_foreground && _isCurrent(uid, session)) {
        var row = await _getPending(
          uid,
          afterId: _lastAttemptedExerciseId,
        ).getSingleOrNull();

        if (row == null && _lastAttemptedExerciseId != null) {
          row = await _getPending(uid).getSingleOrNull();
        }

        if (row == null || !_foreground || !_isCurrent(uid, session)) {
          break;
        }

        _lastAttemptedExerciseId = row.exerciseId;

        await _send(row, session);
      }
      if (_isCurrent(uid, session)) _retrySeconds = 2;
    } on Object catch (error) {
      if (_isCurrent(uid, session)) {
        LoggerService.warning(
          'Custom exercise sync deferred (${_reason(error)}).',
        );
        if (_foreground) {
          _retry = Timer(Duration(seconds: _retrySeconds), () {
            _retry = null;
            _wake();
          });
          _retrySeconds = min(_retrySeconds * 2, 300);
        }
      }
    } finally {
      _running = false;
      if (_requested) _wake();
    }
  }

  SimpleSelectStatement<$CustomExercisesTable, CustomExerciseRow> _getPending(
    String uid, {
    String? afterId,
  }) {
    final query = _database.select(_database.customExercises);

    query.where((table) {
      final condition =
          table.uid.equals(uid) &
          table.syncState.equalsValue(ExerciseSyncState.pending);

      if (afterId == null) {
        return condition;
      }

      return condition & table.exerciseId.isBiggerThanValue(afterId);
    });

    query.orderBy([(table) => OrderingTerm.asc(table.exerciseId)]);

    query.limit(1);

    return query;
  }

  Future<void> _restore(String uid, int session) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await _collection(uid)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 15));
    } on FirebaseException catch (error) {
      if (!_isPermanent(error)) rethrow;

      if (_isCurrent(uid, session)) {
        _needsRestore = false;
        LoggerService.warning(
          'Custom exercise restore rejected (${error.code}).',
        );
      }
      return;
    }
    if (!_isCurrent(uid, session)) return;

    var skipped = 0;
    final table = _database.customExercises;
    await _database.transaction(() async {
      for (final document in snapshot.docs) {
        if (!_isCurrent(uid, session)) return;
        final remote = _readDocument(uid, document);
        if (remote == null) {
          skipped++;
          continue;
        }
        final query = _database.select(table)
          ..where(
            (row) => row.uid.equals(uid) & row.exerciseId.equals(document.id),
          );
        final local = await query.getSingleOrNull();
        if (!_isCurrent(uid, session)) return;
        // A user can save while the server read is in flight.
        final canStoreRemote =
            local == null || local.syncState == ExerciseSyncState.synced;

        if (!canStoreRemote) {
          continue;
        }
        await _database
            .into(table)
            .insertOnConflictUpdate(
              remote.copyWith(revision: Value(local?.revision ?? 0)),
            );
      }
    });
    if (!_isCurrent(uid, session)) return;
    if (skipped == 0) {
      _needsRestore = false;
    } else {
      LoggerService.warning(
        'Custom exercise restore skipped $skipped invalid or pending document(s).',
      );
    }
  }

  Future<void> _send(CustomExerciseRow row, int session) async {
    final uid = row.uid;
    final exerciseId = row.exerciseId;
    final sentRevision = row.revision;

    final documentReference = _collection(uid).doc(exerciseId);
    final localData = _documentFieldsFor(row);

    String? rejectionReason;

    try {
      rejectionReason = await _firestore.runTransaction<String?>((
        transaction,
      ) async {
        if (!_isCurrent(uid, session)) return null;

        final snapshot = await transaction.get(documentReference);
        final remoteData = snapshot.data();

        if (!_isCurrent(uid, session)) return null;

        if (remoteData != null) {
          final hasIdenticalData = localData.entries.every(
            (field) => remoteData[field.key] == field.value,
          );

          if (hasIdenticalData) {
            return null;
          }

          final hasDifferentCreationTime =
              remoteData['createdAt'] != localData['createdAt'];

          if (hasDifferentCreationTime) {
            return 'creation-time mismatch';
          }

          final isRemotelyDeleted = remoteData['deletedAt'] != null;

          if (isRemotelyDeleted) {
            return 'document already deleted';
          }
        }

        transaction.set(documentReference, localData);

        return null;
      });
    } on FirebaseException catch (error) {
      if (!_isPermanent(error)) {
        rethrow;
      }

      rejectionReason = error.code;
    }

    if (!_isCurrent(uid, session)) return;

    final newSyncState = rejectionReason == null
        ? ExerciseSyncState.synced
        : ExerciseSyncState.blocked;

    final table = _database.customExercises;

    final updateQuery = _database.update(table)
      ..where(
        (table) =>
            table.uid.equals(uid) &
            table.exerciseId.equals(exerciseId) &
            table.revision.equals(sentRevision),
      );

    final updatedRowsCount = await updateQuery.write(
      CustomExercisesCompanion(syncState: Value(newSyncState)),
    );

    if (rejectionReason != null && updatedRowsCount > 0) {
      LoggerService.warning(
        'Custom exercise write rejected ($rejectionReason).',
      );
    }
  }

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('customExercises');

  bool _isCurrent(String uid, int session) {
    final isCurrent =
        _uid == uid && _session == session && _auth.currentUser?.uid == uid;
    if (!isCurrent) {
      _needsRestore = true;
      _lastAttemptedExerciseId = null;
    }
    return isCurrent;
  }

  bool _isPermanent(FirebaseException error) => switch (error.code) {
    'permission-denied' || 'invalid-argument' || 'failed-precondition' => true,
    _ => false,
  };

  String _reason(Object error) =>
      error is FirebaseException ? error.code : error.runtimeType.toString();

  Map<String, Object?> _documentFieldsFor(CustomExerciseRow row) {
    final deletedAt = row.deletedAt;
    return {
      'name': row.name,
      'group': row.exerciseGroup,
      'trackingType': row.trackingType,
      'equipment': row.equipment,
      'note': row.note,
      'createdAt': Timestamp.fromMicrosecondsSinceEpoch(row.createdAt),
      'deletedAt': deletedAt == null
          ? null
          : Timestamp.fromMicrosecondsSinceEpoch(deletedAt),
    };
  }

  CustomExercisesCompanion? _readDocument(
    String uid,
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (document.metadata.hasPendingWrites ||
        !_idPattern.hasMatch(document.id) ||
        data.length != _documentFields.length ||
        !_documentFields.every(data.containsKey)) {
      return null;
    }
    final name = data['name'];
    final group = ExerciseGroup.values
        .where((group) => group.name == data['group'])
        .firstOrNull;
    final tracking = group?.trackingTypes
        .where((type) => type.name == data['trackingType'])
        .firstOrNull;
    final equipment = data['equipment'];
    final note = data['note'];
    final createdAt = data['createdAt'];
    final deletedAt = data['deletedAt'];
    if (name is! String ||
        name.trim().isEmpty ||
        group == null ||
        tracking == null ||
        (equipment != null &&
            !Equipment.values.any((value) => value.name == equipment)) ||
        (note != null && note is! String) ||
        createdAt is! Timestamp ||
        (deletedAt != null && deletedAt is! Timestamp)) {
      return null;
    }
    return CustomExercisesCompanion.insert(
      uid: uid,
      exerciseId: document.id,
      name: name,
      exerciseGroup: group.name,
      trackingType: tracking.name,
      equipment: Value(equipment as String?),
      note: Value(note as String?),
      createdAt: createdAt.microsecondsSinceEpoch,
      deletedAt: Value((deletedAt as Timestamp?)?.microsecondsSinceEpoch),
      revision: 0,
      syncState: ExerciseSyncState.synced,
    );
  }
}
