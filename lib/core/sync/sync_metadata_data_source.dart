import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../storage/training_database.dart';

@lazySingleton
final class SyncMetadataDataSource {
  SyncMetadataDataSource(this._database);

  final TrainingDatabase _database;

  Future<int?> read(String uid, String collection) async {
    final query = _database.select(_database.syncMetadata)
      ..where((row) => row.uid.equals(uid) & row.collection.equals(collection));
    return (await query.getSingleOrNull())?.lastPulledAt;
  }

  /// Commit the checkpoint in the same transaction as the applied documents.
  Future<void> save(String uid, String collection, int lastPulledAt) =>
      _database
          .into(_database.syncMetadata)
          .insertOnConflictUpdate(
            SyncMetadataCompanion.insert(
              uid: uid,
              collection: collection,
              lastPulledAt: lastPulledAt,
            ),
          );
}
