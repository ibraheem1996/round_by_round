import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../core/services/logger_service.dart';
import '../../../core/storage/tables/custom_exercises.dart';
import '../../../core/storage/training_database.dart';
import '../../../core/sync/feature_sync.dart';
import '../domain/exercise_definition.dart';

/// Copies changes between SQLite and Firestore for the ready account.
///
/// The current row is the only copy waiting to be sent. Finishing a cloud write
/// can change its sync state, but never the exercise values the user saved.
@injectable
final class CustomExerciseSync implements FeatureSync {
  CustomExerciseSync(
    this._database,
    this._firestore,
    @factoryParam this._session,
  );

  static const _restoreTimeout = Duration(seconds: 15);
  static const _transactionTimeout = Duration(seconds: 15);
  static const _sendTimeout = Duration(seconds: 20);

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
  final SyncSession _session;
  bool _retryBlocked = true;
  String? _lastAttemptedExerciseId;

  @override
  Stream<void> get pendingChanges =>
      _getPending(_session.uid)
          .watch()
          .where((rows) => rows.isNotEmpty)
          .map<void>((_) {});

  @override
  Future<bool> sendNext() async {
    final uid = _session.uid;
    if (_retryBlocked) {
      await _requeueBlocked(uid);
      _retryBlocked = false;
    }

    var row = await _getPending(
      uid,
      afterId: _lastAttemptedExerciseId,
    ).getSingleOrNull();
    if (row == null && _lastAttemptedExerciseId != null) {
      row = await _getPending(uid).getSingleOrNull();
    }
    if (row == null || !_session.isCurrent) return false;

    _lastAttemptedExerciseId = row.exerciseId;
    await _send(row);
    return true;
  }

  Future<void> _requeueBlocked(String uid) => _writeForSession(() async {
    await (_database.update(_database.customExercises)..where(
          (table) =>
              table.uid.equals(uid) &
              table.syncState.equalsValue(ExerciseSyncState.blocked),
        ))
        .write(
          const CustomExercisesCompanion(
            syncState: Value(ExerciseSyncState.pending),
          ),
        );
  });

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

  @override
  Future<RestoreResult> restore() async {
    final uid = _session.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await _collection(uid)
          .get(const GetOptions(source: Source.server))
          .timeout(_restoreTimeout);
    } on FirebaseException catch (error) {
      if (!_isPermanent(error)) rethrow;

      LoggerService.warning(
        'Custom exercise restore rejected (${error.code}).',
      );
      return RestoreResult.rejected;
    }

    var skipped = 0;
    final table = _database.customExercises;
    await _writeForSession(() async {
      for (final document in snapshot.docs) {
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
        // A user can save while the server read is in flight.
        if (local != null && local.syncState != ExerciseSyncState.synced) {
          continue;
        }

        await _database
            .into(table)
            .insertOnConflictUpdate(
              remote.copyWith(revision: Value(local?.revision ?? 0)),
            );
      }
    });
    if (skipped == 0) return RestoreResult.complete;

    LoggerService.warning(
      'Custom exercise restore skipped $skipped invalid or pending document(s).',
    );
    return RestoreResult.partial;
  }

  Future<void> _send(CustomExerciseRow row) async {
    final uid = row.uid;
    final exerciseId = row.exerciseId;
    final sentRevision = row.revision;

    final documentReference = _collection(uid).doc(exerciseId);
    final localData = _documentFieldsFor(row);

    String? rejectionReason;

    var acceptingWrites = true;

    try {
      rejectionReason = await _firestore
          .runTransaction<String?>((transaction) async {
            if (!acceptingWrites || !_session.isCurrent) return null;

            final snapshot = await transaction.get(documentReference);
            final remoteData = snapshot.data();

            if (!acceptingWrites || !_session.isCurrent) return null;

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
          }, timeout: _transactionTimeout)
          .timeout(_sendTimeout);
    } on FirebaseException catch (error) {
      if (!_isPermanent(error)) {
        rethrow;
      }

      rejectionReason = error.code;
    } finally {
      // A late callback may still run, and a submitted commit may still finish.
      acceptingWrites = false;
    }

    final newSyncState = rejectionReason == null
        ? ExerciseSyncState.synced
        : ExerciseSyncState.blocked;

    final updatedRowsCount = await _writeForSession(() {
      final update = _database.update(_database.customExercises)
        ..where(
          (table) =>
              table.uid.equals(uid) &
              table.exerciseId.equals(exerciseId) &
              table.revision.equals(sentRevision) &
              table.syncState.equalsValue(ExerciseSyncState.pending),
        );
      return update.write(
        CustomExercisesCompanion(syncState: Value(newSyncState)),
      );
    });

    if (rejectionReason != null && updatedRowsCount > 0) {
      LoggerService.warning(
        'Custom exercise write rejected ($rejectionReason).',
      );
    }
  }

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('customExercises');

  // Check inside the transaction so a session change rolls back local effects.
  Future<T> _writeForSession<T>(Future<T> Function() write) =>
      _database.transaction(() async {
        if (!_session.isCurrent) throw StateError('Sync session ended.');
        final result = await write();
        if (!_session.isCurrent) throw StateError('Sync session ended.');
        return result;
      });

  bool _isPermanent(FirebaseException error) => switch (error.code) {
    'permission-denied' || 'invalid-argument' || 'failed-precondition' => true,
    _ => false,
  };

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
