import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

typedef CloudSyncDocument = ({
  String documentId,
  int? updatedAt,
  Map<String, Object?> documentData,
});

final class FirestoreSyncFailure implements Exception {
  const FirestoreSyncFailure(this.code);

  final String code;

  bool get rejectsDocumentWrite =>
      code == 'permission-denied' || code == 'invalid-argument';

  bool get rejectsPullRequest =>
      rejectsDocumentWrite ||
      code == 'failed-precondition' ||
      code == 'not-found';
}

@lazySingleton
class FirestoreSyncDataSource {
  FirestoreSyncDataSource(this._firestore);

  static const _serverReadOptions = GetOptions(source: Source.server);

  final FirebaseFirestore _firestore;

  /// Returns false if the session becomes ineligible
  /// before adding the document write to the transaction.
  Future<bool> writeDocument({
    required String uid,
    required String collection,
    required String documentId,
    required Map<String, Object?> documentData,
    required bool Function() canStartWrite,
  }) {
    return _runFirestoreRequest(() {
      final documentReference = _userCollection(
        uid,
        collection,
      ).doc(documentId);

      final firestoreData = documentData.map((key, value) {
        final convertedValue = _toFirestoreValue(value);

        return MapEntry(key, convertedValue);
      });

      firestoreData['updatedAt'] = FieldValue.serverTimestamp();

      // Wait for the native commit.
      // The SDK timeout governs the callback.
      return _firestore.runTransaction(
        (transaction) async {
          if (!canStartWrite()) {
            return false;
          }

          transaction.set(documentReference, firestoreData);

          return true;
        },
        maxAttempts: 1,
        timeout: const Duration(seconds: 15),
      );
    });
  }

  Future<List<CloudSyncDocument>> pullDocuments(
    String uid,
    String collection,
    int? lastPulledAt,
  ) {
    return _runFirestoreRequest(() async {
      Query<Map<String, dynamic>> query = _userCollection(uid, collection);

      if (lastPulledAt != null) {
        final checkpointTimestamp = Timestamp.fromMicrosecondsSinceEpoch(
          lastPulledAt,
        );

        query = query.where(
          'updatedAt',
          isGreaterThanOrEqualTo: checkpointTimestamp,
        );
      }

      final querySnapshot = await query.get(_serverReadOptions);

      _requireConfirmedServerSnapshot(querySnapshot.metadata);

      return querySnapshot.docs
          .map(_decodeDocumentSnapshot)
          .toList(growable: false);
    });
  }

  Future<CloudSyncDocument?> readDocument(
    String uid,
    String collection,
    String documentId,
  ) {
    return _runFirestoreRequest(() async {
      final documentReference = _userCollection(
        uid,
        collection,
      ).doc(documentId);

      final documentSnapshot = await documentReference.get(_serverReadOptions);

      _requireConfirmedServerSnapshot(documentSnapshot.metadata);

      if (!documentSnapshot.exists) {
        return null;
      }

      return _decodeDocumentSnapshot(documentSnapshot);
    });
  }

  CollectionReference<Map<String, dynamic>> _userCollection(
    String uid,
    String collection,
  ) {
    return _firestore.collection('users').doc(uid).collection(collection);
  }

  CloudSyncDocument _decodeDocumentSnapshot(
    DocumentSnapshot<Map<String, dynamic>> documentSnapshot,
  ) {
    _requireConfirmedServerSnapshot(documentSnapshot.metadata);

    final firestoreData = documentSnapshot.data()!;

    final updatedAtValue = firestoreData['updatedAt'];

    final documentData = <String, Object?>{
      for (final entry in firestoreData.entries)
        if (entry.key != 'updatedAt')
          entry.key: _fromFirestoreValue(entry.value),
    };

    return (
      documentId: documentSnapshot.id,
      updatedAt: updatedAtValue is Timestamp
          ? updatedAtValue.microsecondsSinceEpoch
          : null,
      documentData: documentData,
    );
  }

  void _requireConfirmedServerSnapshot(SnapshotMetadata metadata) {
    if (metadata.isFromCache || metadata.hasPendingWrites) {
      throw const FirestoreSyncFailure('unconfirmed-snapshot');
    }
  }

  Object? _toFirestoreValue(Object? value) => switch (value) {
    DateTime() => Timestamp.fromDate(value),

    Map<String, Object?>() => value.map(
      (key, childValue) => MapEntry(key, _toFirestoreValue(childValue)),
    ),

    List<Object?>() => value.map(_toFirestoreValue).toList(growable: false),

    _ => value,
  };

  Object? _fromFirestoreValue(Object? value) => switch (value) {
    Timestamp() => value.toDate().toUtc(),

    Map<String, Object?>() => value.map(
      (key, childValue) => MapEntry(key, _fromFirestoreValue(childValue)),
    ),

    List<Object?>() => value.map(_fromFirestoreValue).toList(growable: false),

    _ => value,
  };

  Future<T> _runFirestoreRequest<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on FirebaseException catch (error, stack) {
      Error.throwWithStackTrace(FirestoreSyncFailure(error.code), stack);
    }
  }
}
