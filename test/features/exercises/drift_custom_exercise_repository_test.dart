import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/app/sync/sync_coordinator.dart';
import 'package:round_by_round/core/storage/tables/custom_exercises.dart';
import 'package:round_by_round/core/storage/training_database.dart';
import 'package:round_by_round/core/sync/feature_sync.dart';
import 'package:round_by_round/features/exercises/data/custom_exercise_sync.dart';
import 'package:round_by_round/features/exercises/data/drift_custom_exercise_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';

void main() {
  testWidgets('a late transaction read cannot write after the send deadline', (
    tester,
  ) async {
    const uid = 'account-a';
    final auth = _Auth()..currentUser = _User(uid);
    final cloud = _ExerciseFirestore();
    final database = TrainingDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftCustomExerciseRepository(database, auth);
    final worker = CustomExerciseSync(
      database,
      cloud,
      SyncSession(uid, () => true),
    );
    final readStarted = Completer<void>();
    final releaseRead = Completer<void>();
    cloud.beforeTransactionRead = () {
      readStarted.complete();
      return releaseRead.future;
    };
    await tester.runAsync(
      () => repository.save(
        uid,
        _exercise('custom_00000000000000000001'),
        create: true,
      ),
    );

    final send = expectLater(
      worker.sendNext(),
      throwsA(isA<TimeoutException>()),
    );
    await tester.pump();
    expect(readStarted.isCompleted, isTrue);
    await tester.pump(const Duration(seconds: 20));
    await send;
    releaseRead.complete();
    await tester.pump();
    expect(cloud.documents, isEmpty);
    expect(
      (await database.select(database.customExercises).getSingle()).syncState,
      ExerciseSyncState.pending,
    );
  });

  test(
    'replays final state and preserves a conflicting local revision',
    () async {
      const uid = 'account-a';
      final auth = _Auth()..currentUser = _User(uid);
      final cloud = _ExerciseFirestore();
      final database = TrainingDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = DriftCustomExerciseRepository(database, auth);
      final worker = CustomExerciseSync(
        database,
        cloud,
        SyncSession(uid, () => true),
      );
      final deleted = _exercise('custom_00000000000000000001');
      final conflict = _exercise('custom_00000000000000000002');
      final other = _exercise('custom_00000000000000000003');
      String path(ExerciseDefinition exercise) =>
          'users/$uid/customExercises/${exercise.exerciseId}';

      await repository.save(uid, deleted, create: true);
      await repository.remove(uid, deleted.exerciseId);
      cloud.loseNextAcknowledgement = true;
      await expectLater(worker.sendNext(), throwsA(isA<TimeoutException>()));
      expect(cloud.documents[path(deleted)]!['deletedAt'], isA<Timestamp>());
      expect(
        (await database.select(database.customExercises).getSingle()).syncState,
        ExerciseSyncState.pending,
      );
      expect(await worker.sendNext(), isTrue);
      expect(cloud.writeCount, 1);

      await repository.save(uid, conflict, create: true);
      await repository.save(uid, other, create: true);
      cloud.documents[path(conflict)] = {
        ...cloud.documents[path(deleted)]!,
        'createdAt': Timestamp.fromMillisecondsSinceEpoch(0),
        'deletedAt': null,
      };
      expect(await worker.sendNext(), isTrue);
      expect(await worker.sendNext(), isTrue);
      final rows = await database.select(database.customExercises).get();
      expect(
        {for (final row in rows) row.exerciseId: row.syncState},
        {
          deleted.exerciseId: ExerciseSyncState.synced,
          conflict.exerciseId: ExerciseSyncState.blocked,
          other.exerciseId: ExerciseSyncState.synced,
        },
      );
      expect(await repository.watch(uid, conflict.exerciseId).first, conflict);
      expect(
        cloud.documents[path(conflict)]!['createdAt'],
        Timestamp.fromMillisecondsSinceEpoch(0),
      );
      expect(cloud.documents[path(other)]!['name'], other.customName);
    },
  );

  test(
    'merges valid restore rows and preserves local pending and blocked rows',
    () async {
      const uid = 'account-a';
      final auth = _Auth()..currentUser = _User(uid);
      final cloud = _ExerciseFirestore();
      final database = TrainingDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = DriftCustomExerciseRepository(database, auth);
      final worker = CustomExerciseSync(
        database,
        cloud,
        SyncSession(uid, () => true),
      );
      const activeId = 'custom_00000000000000000001';
      const deletedId = 'custom_00000000000000000002';
      final pending = _exercise('custom_00000000000000000003');
      final blocked = _exercise('custom_00000000000000000004');
      final cloudData = <String, dynamic>{
        'name': 'From cloud',
        'group': 'cardio',
        'trackingType': 'duration',
        'equipment': null,
        'note': null,
        'createdAt': Timestamp.fromMillisecondsSinceEpoch(1),
        'deletedAt': null,
      };
      final snapshot = Completer<QuerySnapshot<Map<String, dynamic>>>();
      cloud.readCollection = () => snapshot.future;
      await repository.save(uid, blocked, create: true);
      await (database.update(
        database.customExercises,
      )..where((row) => row.exerciseId.equals(blocked.exerciseId))).write(
        const CustomExercisesCompanion(
          syncState: Value(ExerciseSyncState.blocked),
        ),
      );

      final restored = worker.restore();
      await repository.save(uid, pending, create: true);
      snapshot.complete(
        _Snapshot([
          _QueryDocument(activeId, cloudData),
          _QueryDocument(deletedId, {
            ...cloudData,
            'deletedAt': Timestamp.now(),
          }),
          _QueryDocument(pending.exerciseId, cloudData),
          _QueryDocument(blocked.exerciseId, cloudData),
          _QueryDocument('malformed', {}),
        ]),
      );
      expect(await restored, RestoreResult.partial);
      final rows = await database.select(database.customExercises).get();
      expect(
        {for (final row in rows) row.exerciseId: (row.name, row.syncState)},
        {
          activeId: ('From cloud', ExerciseSyncState.synced),
          deletedId: ('From cloud', ExerciseSyncState.synced),
          pending.exerciseId: (pending.customName, ExerciseSyncState.pending),
          blocked.exerciseId: (blocked.customName, ExerciseSyncState.blocked),
        },
      );
      expect(await repository.watch(uid, deletedId).first, isNull);
    },
  );

  test('ignores acknowledgements for a replaced revision or session', () async {
    const uid = 'account-a';
    final auth = _Auth()..currentUser = _User(uid);
    final cloud = _DelayedFirestore();
    final database = TrainingDatabase(NativeDatabase.memory());
    final repository = DriftCustomExerciseRepository(database, auth);
    final sync = SyncCoordinator([
      (session) => CustomExerciseSync(database, cloud, session),
    ], currentUserId: () => auth.currentUser?.uid);
    final writes = StreamIterator(cloud.writes.stream);
    addTearDown(() async {
      sync.stop();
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
class _DelayedFirestore extends _ExerciseFirestore {
  final writes = StreamController<Completer<void>>();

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

class _ExerciseFirestore extends Fake implements FirebaseFirestore {
  final documents = <String, Map<String, dynamic>>{};
  Future<QuerySnapshot<Map<String, dynamic>>> Function()? readCollection;
  Future<void> Function()? beforeTransactionRead;
  bool loseNextAcknowledgement = false;
  int writeCount = 0;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(this, path);

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> handler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    final result = await handler(_Transaction(this));
    if (loseNextAcknowledgement) {
      loseNextAcknowledgement = false;
      throw TimeoutException('Lost acknowledgement');
    }
    return result;
  }
}

// ignore: subtype_of_sealed_class
class _Collection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _Collection(this.cloud, this.path);

  final _ExerciseFirestore cloud;
  @override
  final String path;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? id]) =>
      _Document(cloud, '$path/$id');

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => await cloud.readCollection?.call() ?? _Snapshot([]);
}

// ignore: subtype_of_sealed_class
class _Document extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _Document(this.cloud, this.path);

  final _ExerciseFirestore cloud;
  @override
  final String path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String name) =>
      _Collection(cloud, '$path/$name');
}

class _Snapshot extends Fake implements QuerySnapshot<Map<String, dynamic>> {
  _Snapshot(this.docs);

  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;
}

// ignore: subtype_of_sealed_class
class _QueryDocument extends Fake
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _QueryDocument(this.id, this.fields);

  @override
  final String id;
  final Map<String, dynamic> fields;

  @override
  SnapshotMetadata get metadata => _Metadata();

  @override
  Map<String, dynamic> data() => fields;
}

class _Metadata extends Fake implements SnapshotMetadata {
  @override
  bool get hasPendingWrites => false;
}

// ignore: subtype_of_sealed_class
class _DocumentSnapshot<T extends Object?> extends Fake
    implements DocumentSnapshot<T> {
  _DocumentSnapshot(this.fields);

  final T? fields;

  @override
  T? data() => fields;
}

class _Transaction extends Fake implements Transaction {
  _Transaction(this.cloud);

  final _ExerciseFirestore cloud;

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> documentReference,
  ) async {
    await cloud.beforeTransactionRead?.call();
    return _DocumentSnapshot(cloud.documents[documentReference.path] as T?);
  }

  @override
  Transaction set<T>(
    DocumentReference<T> documentReference,
    T data, [
    SetOptions? options,
  ]) {
    cloud.documents[documentReference.path] = data as Map<String, dynamic>;
    cloud.writeCount++;
    return this;
  }
}
