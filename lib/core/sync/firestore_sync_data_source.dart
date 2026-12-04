import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

typedef CloudSyncDocument = ({
  String id,
  int? updatedAt,
  Map<String, Object?> data,
});

final class FirestoreSyncFailure implements Exception {
  const FirestoreSyncFailure(this.code);

  final String code;

  bool get rejectsDocument =>
      code == 'permission-denied' || code == 'invalid-argument';

  bool get rejectsPull =>
      rejectsDocument || code == 'failed-precondition' || code == 'not-found';
}

@lazySingleton
class FirestoreSyncDataSource {
  FirestoreSyncDataSource(this._firestore);

  static const _server = GetOptions(source: Source.server);

  final FirebaseFirestore _firestore;

  /// False means the session lost eligibility before the callback added a write.
  Future<bool> write(
    String uid,
    String collection,
    String id,
    Map<String, Object?> payload, {
    required bool Function() canStart,
  }) => _request(() {
    final document = _collection(uid, collection).doc(id);
    final data = payload.map((key, value) => MapEntry(key, _toCloud(value)));
    data['updatedAt'] = FieldValue.serverTimestamp();

    // Wait for the native commit. The SDK timeout governs the callback.
    return _firestore.runTransaction(
      (transaction) async {
        if (!canStart()) return false;
        transaction.set(document, data);
        return true;
      },
      maxAttempts: 1,
      timeout: const Duration(seconds: 15),
    );
  });

  Future<List<CloudSyncDocument>> pull(
    String uid,
    String collection,
    int? lastPulledAt,
  ) => _request(() async {
    Query<Map<String, dynamic>> query = _collection(uid, collection);
    if (lastPulledAt != null) {
      query = query.where(
        'updatedAt',
        isGreaterThanOrEqualTo: Timestamp.fromMicrosecondsSinceEpoch(
          lastPulledAt,
        ),
      );
    }
    final snapshot = await query.get(_server);
    _requireServerSnapshot(snapshot.metadata);
    return snapshot.docs.map(_read).toList(growable: false);
  });

  Future<CloudSyncDocument?> readDocument(
    String uid,
    String collection,
    String id,
  ) => _request(() async {
    final snapshot = await _collection(uid, collection).doc(id).get(_server);
    _requireServerSnapshot(snapshot.metadata);
    return snapshot.exists ? _read(snapshot) : null;
  });

  CollectionReference<Map<String, dynamic>> _collection(
    String uid,
    String collection,
  ) => _firestore.collection('users').doc(uid).collection(collection);

  CloudSyncDocument _read(DocumentSnapshot<Map<String, dynamic>> document) {
    _requireServerSnapshot(document.metadata);
    final data = document.data()!;
    final updatedAt = data['updatedAt'];
    final payload = <String, Object?>{
      for (final entry in data.entries)
        if (entry.key != 'updatedAt') entry.key: _fromCloud(entry.value),
    };
    return (
      id: document.id,
      updatedAt: updatedAt is Timestamp
          ? updatedAt.microsecondsSinceEpoch
          : null,
      data: payload,
    );
  }

  void _requireServerSnapshot(SnapshotMetadata metadata) {
    if (metadata.isFromCache || metadata.hasPendingWrites) {
      throw const FirestoreSyncFailure('unconfirmed-snapshot');
    }
  }

  Object? _toCloud(Object? value) => switch (value) {
    DateTime() => Timestamp.fromDate(value),
    Map<String, Object?>() => value.map(
      (key, child) => MapEntry(key, _toCloud(child)),
    ),
    List<Object?>() => value.map(_toCloud).toList(growable: false),
    _ => value,
  };

  Object? _fromCloud(Object? value) => switch (value) {
    Timestamp() => value.toDate().toUtc(),
    Map<String, Object?>() => value.map(
      (key, child) => MapEntry(key, _fromCloud(child)),
    ),
    List<Object?>() => value.map(_fromCloud).toList(growable: false),
    _ => value,
  };

  Future<T> _request<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseException catch (error) {
      throw FirestoreSyncFailure(error.code);
    }
  }
}
