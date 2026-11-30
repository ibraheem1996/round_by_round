import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';

import '../../../core/services/logger_service.dart';
import '../domain/custom_exercise_repository.dart';
import '../domain/exercise_definition.dart';

@LazySingleton(as: CustomExerciseRepository)
final class FirestoreCustomExerciseRepository
    implements CustomExerciseRepository {
  FirestoreCustomExerciseRepository(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('customExercises');

  void _requireActiveUser(String uid) {
    if (_auth.currentUser?.uid != uid) throw StateError('Account changed');
  }

  @override
  String newId(String uid) {
    _requireActiveUser(uid);
    final collection = _collection(uid);

    final document = collection.doc();

    final id = document.id;

    return 'custom_$id';
  }

  @override
  Stream<List<ExerciseDefinition>> watchAll(String uid) async* {
    _requireActiveUser(uid);

    final collection = _collection(uid);

    await for (final snapshot in collection.snapshots()) {
      _requireActiveUser(uid);
      final documents = snapshot.docs;
      final exercises = documents.map(_read).nonNulls;
      yield exercises.toList(growable: false);
    }
  }

  @override
  Stream<ExerciseDefinition?> watch(String uid, String exerciseId) async* {
    _requireActiveUser(uid);
    final document = _collection(uid).doc(exerciseId);
    await for (final snapshot in document.snapshots()) {
      _requireActiveUser(uid);
      yield _read(snapshot);
    }
  }

  ExerciseDefinition? _read(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null || data['deletedAt'] != null) return null;
    final group = ExerciseGroup.values.byName(data['group'] as String);
    final equipment = data['equipment'] as String?;
    return ExerciseDefinition(
      exerciseId: snapshot.id,
      source: ExerciseSource.custom,
      customName: data['name'] as String,
      note: data['note'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      aliases: const [],
      activity: group.activity,
      trackingType: ExerciseTrackingType.values.byName(
        data['trackingType'] as String,
      ),
      group: group,
      equipment: equipment == null ? null : Equipment.values.byName(equipment),
      sortOrder: 0,
    );
  }

  @override
  Future<void> save(
    String uid,
    ExerciseDefinition exercise, {
    required bool create,
  }) {
    final name = exercise.customName?.trim();
    if (name == null ||
        name.isEmpty ||
        !exercise.group.trackingTypes.contains(exercise.trackingType)) {
      throw ArgumentError('Invalid custom exercise');
    }
    return _write(uid, exercise.exerciseId, {
      'name': name,
      'group': exercise.group.name,
      'trackingType': exercise.trackingType.name,
      'equipment': exercise.equipment?.name,
      'note': exercise.note,
      if (create) 'createdAt': Timestamp.fromDate(exercise.createdAt!),
      if (create) 'deletedAt': null,
    }, create: create);
  }

  @override
  Future<void> remove(String uid, String exerciseId) =>
      _write(uid, exerciseId, {'deletedAt': Timestamp.now()});

  Future<void> _write(
    String uid,
    String exerciseId,
    Map<String, dynamic> fields, {
    bool create = false,
  }) async {
    _requireActiveUser(uid);
    final document = _collection(uid).doc(exerciseId);
    final accepted = Completer<void>();
    final snapshots = document
        .snapshots(includeMetadataChanges: true)
        .listen(
          (snapshot) {
            if (accepted.isCompleted || _auth.currentUser?.uid != uid) return;
            final data = snapshot.data();
            if (snapshot.metadata.hasPendingWrites &&
                data != null &&
                fields.entries.every(
                  (field) => data[field.key] == field.value,
                )) {
              accepted.complete();
            }
          },
          onError: (Object error, StackTrace stack) {
            if (!accepted.isCompleted) accepted.completeError(error, stack);
          },
        );
    try {
      // The native write Future can remain pending until the device reconnects.
      final write = create ? document.set(fields) : document.update(fields);
      unawaited(
        write.then<void>(
          (_) {
            if (!accepted.isCompleted) accepted.complete();
          },
          onError: (Object error, StackTrace stack) {
            if (!accepted.isCompleted) {
              accepted.completeError(error, stack);
            } else {
              LoggerService.warning(
                'Custom exercise write failed (${error.runtimeType}).',
              );
            }
          },
        ),
      );
      await accepted.future.timeout(const Duration(seconds: 5));
      _requireActiveUser(uid);
    } finally {
      await snapshots.cancel();
    }
  }
}
