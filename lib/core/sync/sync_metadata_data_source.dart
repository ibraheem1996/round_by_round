import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../storage/training_database.dart';

@lazySingleton
final class SyncMetadataDataSource {
  SyncMetadataDataSource(this._database);

  final TrainingDatabase _database;

  Future<int?> readLastPulledAt(String uid, String collection) async {
    final query = _database.select(_database.syncMetadata)
      ..where(
        (table) => table.uid.equals(uid) & table.collection.equals(collection),
      );

    final metadata = await query.getSingleOrNull();

    return metadata?.lastPulledAt;
  }

  /// Save the checkpoint in the same transaction
  /// as the applied documents.
  Future<void> saveLastPulledAt(
    String uid,
    String collection,
    int lastPulledAt,
  ) async {
    await _database
        .into(_database.syncMetadata)
        .insertOnConflictUpdate(
          SyncMetadataCompanion.insert(
            uid: uid,
            collection: collection,
            lastPulledAt: lastPulledAt,
          ),
        );
  }
}
