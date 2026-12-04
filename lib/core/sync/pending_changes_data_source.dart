import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../storage/tables/pending_changes.dart';
import '../storage/training_database.dart';

@lazySingleton
final class PendingChangesDataSource {
  PendingChangesDataSource(this._database);

  static const _timestampKey = r'$timestampMicros';

  final TrainingDatabase _database;
  final Random _random = Random.secure();

  /// Call inside the same transaction that saves the document locally.
  Future<void> enqueue(
    String uid,
    String collection,
    String documentId,
    Map<String, Object?> payload,
  ) async {
    final encoded = jsonEncode(
      payload,
      toEncodable: (Object? value) {
        if (value is DateTime) {
          return {_timestampKey: value.microsecondsSinceEpoch};
        }
        throw JsonUnsupportedObjectError(value);
      },
    );
    final revision = List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await _database
        .into(_database.pendingChanges)
        .insertOnConflictUpdate(
          PendingChangesCompanion.insert(
            uid: uid,
            collection: collection,
            documentId: documentId,
            payload: encoded,
            revision: revision,
            status: PendingChangeStatus.pending,
          ),
        );
  }

  Map<String, Object?> decodePayload(PendingChange change) {
    final decoded = jsonDecode(
      change.payload,
      reviver: (_, Object? value) {
        if (value is Map<String, Object?> &&
            value.length == 1 &&
            value.containsKey(_timestampKey)) {
          final micros = value[_timestampKey];
          if (micros is! int) throw const FormatException('Invalid timestamp');
          return DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: true);
        }
        return value;
      },
    );
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Invalid pending payload');
    }
    return decoded;
  }

  /// Drift emits again after table changes even if a pending row already exists.
  Stream<bool> watchPending(String uid) =>
      (_pending(uid)..limit(1)).watch().map((rows) => rows.isNotEmpty);

  Future<List<PendingChange>> readBatch(String uid, int limit) =>
      (_pending(uid)
            ..orderBy([
              (row) => OrderingTerm.asc(row.collection),
              (row) => OrderingTerm.asc(row.documentId),
            ])
            ..limit(limit))
          .get();

  Future<bool> isCurrent(PendingChange change) =>
      _exists(_attempt(_database.pendingChanges, change));

  Future<bool> contains(String uid, String collection, String documentId) =>
      _exists(_key(_database.pendingChanges, uid, collection, documentId));

  Future<int> acknowledge(PendingChange change) {
    final delete = _database.delete(_database.pendingChanges)
      ..where((row) => _attempt(row, change));
    return delete.go();
  }

  Future<int> block(PendingChange change) =>
      (_database.update(
        _database.pendingChanges,
      )..where((row) => _attempt(row, change))).write(
        const PendingChangesCompanion(
          status: Value(PendingChangeStatus.blocked),
        ),
      );

  Future<int> reactivateBlocked(String uid) =>
      (_database.update(_database.pendingChanges)..where(
            (row) =>
                row.uid.equals(uid) &
                row.status.equalsValue(PendingChangeStatus.blocked),
          ))
          .write(
            const PendingChangesCompanion(
              status: Value(PendingChangeStatus.pending),
            ),
          );

  /// A confirmed tombstone takes precedence over every local revision.
  Future<int> removeForRemoteDeletion(
    String uid,
    String collection,
    String documentId,
  ) {
    final delete = _database.delete(_database.pendingChanges)
      ..where((row) => _key(row, uid, collection, documentId));
    return delete.go();
  }

  Future<bool> _exists(Expression<bool> predicate) async {
    final table = _database.pendingChanges;
    final query = _database.selectOnly(table)
      ..addColumns([table.revision])
      ..where(predicate);
    return await query.getSingleOrNull() != null;
  }

  SimpleSelectStatement<$PendingChangesTable, PendingChange> _pending(
    String uid,
  ) => _database.select(_database.pendingChanges)
    ..where(
      (row) =>
          row.uid.equals(uid) &
          row.status.equalsValue(PendingChangeStatus.pending),
    );

  Expression<bool> _attempt($PendingChangesTable row, PendingChange change) =>
      _key(row, change.uid, change.collection, change.documentId) &
      row.revision.equals(change.revision) &
      row.status.equalsValue(PendingChangeStatus.pending);

  Expression<bool> _key(
    $PendingChangesTable row,
    String uid,
    String collection,
    String documentId,
  ) =>
      row.uid.equals(uid) &
      row.collection.equals(collection) &
      row.documentId.equals(documentId);
}
