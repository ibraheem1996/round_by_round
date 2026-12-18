import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../storage/tables/pending_changes.dart';
import '../storage/training_database.dart';

@lazySingleton
final class PendingChangesDataSource {
  PendingChangesDataSource(this._database);

  static const _encodedTimestampKey = r'$timestampMicros';

  final TrainingDatabase _database;
  final Random _random = Random.secure();

  /// Call inside the same transaction that saves the document locally.
  Future<void> savePendingChange({
    required String uid,
    required String collection,
    required String documentId,
    required Map<String, Object?> documentData,
    PendingChangeStatus status = PendingChangeStatus.pending,
  }) async {
    final documentJson = jsonEncode(
      documentData,
      toEncodable: (Object? value) {
        if (value is DateTime) {
          return {_encodedTimestampKey: value.microsecondsSinceEpoch};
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
            payload: documentJson,
            revision: revision,
            status: status,
          ),
        );
  }

  Map<String, Object?> decodeDocumentData(PendingChange pendingChange) {
    final decodedData = jsonDecode(
      pendingChange.payload,
      reviver: (_, Object? value) {
        if (value is Map<String, Object?> &&
            value.length == 1 &&
            value.containsKey(_encodedTimestampKey)) {
          final microseconds = value[_encodedTimestampKey];

          if (microseconds is! int) {
            throw const FormatException('Invalid timestamp');
          }

          return DateTime.fromMicrosecondsSinceEpoch(microseconds, isUtc: true);
        }

        return value;
      },
    );

    if (decodedData is! Map<String, Object?>) {
      throw const FormatException('Invalid pending document data');
    }

    return decodedData;
  }

  Stream<bool> watchHasPendingChanges(String uid) {
    final query = _selectPendingChanges(uid)..limit(1);

    return query.watch().map((pendingChanges) => pendingChanges.isNotEmpty);
  }

  Future<List<PendingChange>> readPendingChanges(String uid, int limit) {
    final query = _selectPendingChanges(uid)
      ..orderBy([
        (table) => OrderingTerm.asc(table.collection),
        (table) => OrderingTerm.asc(table.documentId),
      ])
      ..limit(limit);

    return query.get();
  }

  Future<bool> isCurrentPendingChange(PendingChange pendingChange) {
    final table = _database.pendingChanges;

    return _hasMatchingChange(_matchesPendingRevision(table, pendingChange));
  }

  Future<bool> hasLocalChange(
    String uid,
    String collection,
    String documentId,
  ) {
    final table = _database.pendingChanges;

    final condition =
        table.uid.equals(uid) &
        table.collection.equals(collection) &
        table.documentId.equals(documentId);

    return _hasMatchingChange(condition);
  }

  Future<PendingChange?> findLocalChange({
    required String uid,
    required String collection,
    required String documentId,
  }) {
    final query = _database.select(_database.pendingChanges)
      ..where(
        (table) =>
            table.uid.equals(uid) &
            table.collection.equals(collection) &
            table.documentId.equals(documentId),
      );
    return query.getSingleOrNull();
  }

  Future<int> removeSyncedChange(PendingChange pendingChange) {
    final query = _database.delete(_database.pendingChanges)
      ..where((table) => _matchesPendingRevision(table, pendingChange));

    return query.go();
  }

  Future<int> markAsBlocked(PendingChange pendingChange) {
    final query = _database.update(_database.pendingChanges)
      ..where((table) => _matchesPendingRevision(table, pendingChange));

    return query.write(
      const PendingChangesCompanion(status: Value(PendingChangeStatus.blocked)),
    );
  }

  Future<int> reactivateBlockedChanges(String uid) {
    final query = _database.update(_database.pendingChanges)
      ..where(
        (table) =>
            table.uid.equals(uid) &
            table.status.equalsValue(PendingChangeStatus.blocked),
      );

    return query.write(
      const PendingChangesCompanion(status: Value(PendingChangeStatus.pending)),
    );
  }

  /// A confirmed remote deletion takes precedence over local revisions.
  Future<int> removeChangeForDeletedDocument(
    String uid,
    String collection,
    String documentId,
  ) {
    final query = _database.delete(_database.pendingChanges)
      ..where(
        (table) =>
            table.uid.equals(uid) &
            table.collection.equals(collection) &
            table.documentId.equals(documentId),
      );

    return query.go();
  }

  Future<bool> _hasMatchingChange(Expression<bool> condition) async {
    final table = _database.pendingChanges;

    final query = _database.selectOnly(table)
      ..addColumns([table.revision])
      ..where(condition);

    final result = await query.getSingleOrNull();

    return result != null;
  }

  SimpleSelectStatement<$PendingChangesTable, PendingChange>
  _selectPendingChanges(String uid) {
    return _database.select(_database.pendingChanges)..where(
      (table) =>
          table.uid.equals(uid) &
          table.status.equalsValue(PendingChangeStatus.pending),
    );
  }

  Expression<bool> _matchesPendingRevision(
    $PendingChangesTable table,
    PendingChange pendingChange,
  ) {
    return table.uid.equals(pendingChange.uid) &
        table.collection.equals(pendingChange.collection) &
        table.documentId.equals(pendingChange.documentId) &
        table.revision.equals(pendingChange.revision) &
        table.status.equalsValue(PendingChangeStatus.pending);
  }
}
