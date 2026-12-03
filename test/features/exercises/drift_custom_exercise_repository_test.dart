import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/core/storage/tables/custom_exercises.dart';
import 'package:round_by_round/core/storage/training_database.dart';
import 'package:round_by_round/features/exercises/data/custom_exercise_sync.dart';
import 'package:round_by_round/features/exercises/data/drift_custom_exercise_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';

void main() {
  test('ignores acknowledgements for a replaced revision or session', () async {
    const uid = 'account-a';
    final auth = _Auth()..currentUser = _User(uid);
    final cloud = _DelayedFirestore();
    final database = TrainingDatabase(NativeDatabase.memory());
    final repository = DriftCustomExerciseRepository(database, auth);
    final sync = CustomExerciseSync(database, cloud, auth);
    final writes = StreamIterator(cloud.writes.stream);
    addTearDown(() async {
      sync.setForeground(false);
      sync.setAccount(null);
      await writes.cancel();
      await cloud.writes.close();
      await database.close();
    });

    final exercise = _exercise(repository.newId(uid));
    await repository.save(uid, exercise, create: true);
    sync.setAccount(uid);
    sync.setForeground(true);
    expect(await writes.moveNext(), isTrue);
    final first = writes.current;

    final updated = exercise.copyWith(customName: 'Newer edit');
    await repository.save(uid, updated, create: false);
    first.complete();
    expect(await writes.moveNext(), isTrue);
    final second = writes.current;
    final rows = database.select(database.customExercises);
    expect((await rows.getSingle()).syncState, ExerciseSyncState.pending);

    sync.setAccount(null);
    sync.setAccount(uid);
    second.complete();
    expect(await writes.moveNext(), isTrue);
    expect((await rows.getSingle()).syncState, ExerciseSyncState.pending);

    writes.current.complete();
    await rows.watchSingle().firstWhere(
      (row) => row.syncState == ExerciseSyncState.synced,
    );
    expect(await repository.watch(uid, exercise.exerciseId).first, updated);
  });

  test(
    'keeps saved edits and deletions on disk and isolates accounts',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'exercise_database_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/training.sqlite');
      final auth = _Auth()..currentUser = _User('account-a');
      final originalDatabase = TrainingDatabase(NativeDatabase(file));
      final repository = DriftCustomExerciseRepository(originalDatabase, auth);
      final edited = _exercise(repository.newId('account-a'));
      final deleted = _exercise(repository.newId('account-a'));

      try {
        await repository.save('account-a', edited, create: true);
        await repository.save('account-a', deleted, create: true);
        final update = edited.copyWith(customName: 'Run', note: null);
        final changes = StreamIterator(
          repository.watch('account-a', edited.exerciseId),
        );
        try {
          expect(await changes.moveNext(), isTrue);
          expect(changes.current, edited);
          await repository.save('account-a', update, create: false);
          expect(await changes.moveNext(), isTrue);
          expect(changes.current, update);
        } finally {
          await changes.cancel();
        }
        await repository.remove('account-a', deleted.exerciseId);
      } finally {
        await originalDatabase.close();
      }

      final reopenedDatabase = TrainingDatabase(NativeDatabase(file));
      addTearDown(reopenedDatabase.close);
      final reopened = DriftCustomExerciseRepository(reopenedDatabase, auth);
      expect(await reopened.watchAll('account-a').first, [
        edited.copyWith(customName: 'Run', note: null),
      ]);
      expect(
        await reopened.watch('account-a', deleted.exerciseId).first,
        isNull,
      );
      final rows = await reopenedDatabase
          .select(reopenedDatabase.customExercises)
          .get();
      expect(rows, hasLength(2));
      expect(rows.map((row) => row.revision), everyElement(2));
      expect(
        rows.map((row) => row.syncState),
        everyElement(ExerciseSyncState.pending),
      );
      expect(
        rows
            .singleWhere((row) => row.exerciseId == deleted.exerciseId)
            .deletedAt,
        isNotNull,
      );

      auth.currentUser = _User('account-b');
      expect(await reopened.watchAll('account-b').first, isEmpty);
      await expectLater(reopened.watchAll('account-a').first, throwsStateError);
      await expectLater(
        reopened.remove('account-a', edited.exerciseId),
        throwsStateError,
      );
      await expectLater(
        reopened.remove('account-b', edited.exerciseId),
        throwsStateError,
      );
      auth.currentUser = _User('account-a');
      expect(
        await reopened.watch('account-a', edited.exerciseId).first,
        isNotNull,
      );
    },
  );
}

ExerciseDefinition _exercise(String id) => ExerciseDefinition(
  exerciseId: id,
  source: ExerciseSource.custom,
  customName: 'Walk',
  createdAt: DateTime.utc(2026, 11, 30, 12, 34, 56, 789, 123),
  note: 'On the treadmill',
  aliases: const [],
  activity: ExerciseActivity.cardio,
  trackingType: ExerciseTrackingType.duration,
  group: ExerciseGroup.cardio,
  sortOrder: 0,
);

class _Auth extends Fake implements FirebaseAuth {
  @override
  User? currentUser;
}

class _User extends Fake implements User {
  _User(this.uid);

  @override
  final String uid;
}

/// Allows the test to release each cloud acknowledgement independently.
class _DelayedFirestore extends Fake implements FirebaseFirestore {
  final writes = StreamController<Completer<void>>();

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _EmptyCollection();

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> handler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    final acknowledgement = Completer<void>();
    writes.add(acknowledgement);
    await acknowledgement.future;
    return null as T;
  }
}

// These test doubles provide only the document path and an empty restore.
// ignore: subtype_of_sealed_class
class _EmptyCollection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) => _Document();

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => _EmptySnapshot();
}

// ignore: subtype_of_sealed_class
class _Document extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _EmptyCollection();
}

class _EmptySnapshot extends Fake
    implements QuerySnapshot<Map<String, dynamic>> {
  @override
  List<QueryDocumentSnapshot<Map<String, dynamic>>> get docs => [];
}
