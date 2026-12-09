import 'dart:io';

import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/core/storage/training_database.dart';
import 'package:round_by_round/core/sync/pending_changes_data_source.dart';
import 'package:round_by_round/features/exercises/data/custom_exercise_local_data_source.dart';
import 'package:round_by_round/features/exercises/data/custom_exercise_mapper.dart';
import 'package:round_by_round/features/exercises/data/drift_custom_exercise_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';

import '../../support/test_auth_gateway.dart';

void main() {
  test(
    'commits the stored final exercise and replaces its pending revision',
    () async {
      final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
      addTearDown(storage.close);
      final exercise = _exercise(storage.repository.newId('account-a'));
      await storage.repository.save('account-a', exercise, create: true);
      final first = await storage.database
          .select(storage.database.pendingChanges)
          .getSingle();

      final edited = exercise.copyWith(customName: '  Updated  ', note: null);
      await storage.repository.save('account-a', edited, create: false);
      final second = await storage.database
          .select(storage.database.pendingChanges)
          .getSingle();
      expect(second.revision, isNot(first.revision));
      expect(second.documentId, exercise.exerciseId);
      expect(storage.pending.decodeDocumentData(second), {
        'name': 'Updated',
        'group': 'cardio',
        'trackingType': 'duration',
        'equipment': 'machines',
        'note': null,
        'createdAt': exercise.createdAt,
        'deletedAt': null,
      });
      expect(await storage.pending.removeSyncedChange(first), 0);
      expect(await storage.pending.markAsBlocked(first), 0);
      expect(await storage.pending.isCurrentPendingChange(second), isTrue);

      await storage.repository.remove('account-a', exercise.exerciseId);
      final deleted = await storage.database
          .select(storage.database.pendingChanges)
          .getSingle();
      expect(deleted.revision, isNot(second.revision));
      expect(storage.pending.decodeDocumentData(deleted), {
        ...storage.pending.decodeDocumentData(second),
        'deletedAt': isA<DateTime>(),
      });
      expect(
        await storage.repository.watch('account-a', exercise.exerciseId).first,
        isNull,
      );
      await expectLater(
        storage.repository.save('account-a', edited, create: false),
        throwsStateError,
      );
      expect(
        (await storage.database
                .select(storage.database.pendingChanges)
                .getSingle())
            .revision,
        deleted.revision,
      );
    },
  );

  test('rolls back the exercise when enqueue fails', () async {
    final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
    addTearDown(storage.close);
    final exercise = _exercise(storage.repository.newId('account-a'));
    await storage.repository.save('account-a', exercise, create: true);
    final before = await storage.database
        .select(storage.database.pendingChanges)
        .getSingle();
    await storage.database.customStatement('''
      CREATE TRIGGER reject_pending_update BEFORE INSERT ON pending_changes
      BEGIN
        SELECT RAISE(ABORT, 'test enqueue failure');
      END
    ''');

    await expectLater(
      storage.repository.save(
        'account-a',
        exercise.copyWith(customName: 'Changed'),
        create: false,
      ),
      throwsA(isA<Exception>()),
    );
    expect(await storage.repository.watchAll('account-a').first, [exercise]);
    expect(
      await storage.database
          .select(storage.database.pendingChanges)
          .getSingle(),
      before,
    );
  });

  test(
    'background SQLite failures preserve their typed cause and roll back',
    () async {
      final directory = await Directory.systemTemp.createTemp();
      final database = TrainingDatabase(
        NativeDatabase.createBackgroundConnection(
          File('${directory.path}/training.sqlite'),
        ),
      );
      final storage = _Storage(database);
      addTearDown(() async {
        await storage.close();
        await directory.delete(recursive: true);
      });
      final exercise = _exercise(storage.repository.newId('account-a'));
      await database.customStatement('''
      CREATE TRIGGER reject_pending_insert BEFORE INSERT ON pending_changes
      BEGIN
        SELECT RAISE(ABORT, 'test enqueue failure');
      END
    ''');

      await expectLater(
        storage.repository.save('account-a', exercise, create: true),
        throwsA(
          isA<DriftRemoteException>().having(
            (error) => error.remoteCause,
            'SQLite cause',
            isA<SqliteException>(),
          ),
        ),
      );
      expect(await storage.repository.watchAll('account-a').first, isEmpty);
    },
  );

  test('keeps exercises and outbox requests across reopening and isolates accounts', () async {
    final directory = await Directory.systemTemp.createTemp(
      'exercise_database_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/training.sqlite');
    final original = _Storage(TrainingDatabase(NativeDatabase(file)));
    final edited = _exercise(original.repository.newId('account-a'));
    final removed = _exercise(original.repository.newId('account-a'));
    try {
      await original.repository.save('account-a', edited, create: true);
      await original.repository.save('account-a', removed, create: true);
      await original.repository.remove('account-a', removed.exerciseId);
    } finally {
      await original.close();
    }

    final reopened = _Storage(TrainingDatabase(NativeDatabase(file)));
    addTearDown(reopened.close);
    expect(await reopened.repository.watchAll('account-a').first, [edited]);
    expect(
      await reopened.repository.watch('account-a', removed.exerciseId).first,
      isNull,
    );
    final batch = await reopened.pending.readPendingChanges('account-a', 32);
    expect(
      batch.map((pendingChange) => pendingChange.documentId),
      unorderedEquals([edited.exerciseId, removed.exerciseId]),
    );
    expect(
      reopened.pending.decodeDocumentData(
        batch.singleWhere(
          (pendingChange) => pendingChange.documentId == removed.exerciseId,
        ),
      )['deletedAt'],
      isA<DateTime>(),
    );

    reopened.auth.userId = 'account-b';
    expect(await reopened.repository.watchAll('account-b').first, isEmpty);
    expect(await reopened.pending.readPendingChanges('account-b', 32), isEmpty);
    await expectLater(
      reopened.repository.watchAll('account-a').first,
      throwsStateError,
    );
    await expectLater(
      reopened.repository.remove('account-a', edited.exerciseId),
      throwsStateError,
    );
    await expectLater(
      reopened.repository.remove('account-b', edited.exerciseId),
      throwsStateError,
    );
  });

  test(
    'applies a validated remote deletion without enqueueing or reviving it',
    () async {
      final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
      addTearDown(storage.close);
      const id = 'custom_00000000000000000001';
      final payload = <String, Object?>{
        'name': 'Run',
        'group': 'cardio',
        'trackingType': 'duration',
        'equipment': null,
        'note': null,
        'createdAt': DateTime.utc(2026),
        'deletedAt': DateTime.utc(2026, 2),
      };
      expect(
        storage.local.prepareIncoming('account-a', id, {
          ...payload,
          'name': 42,
        }),
        isNull,
      );
      final deleted = storage.local.prepareIncoming('account-a', id, payload)!;
      expect(deleted.isDeleted, isTrue);
      await storage.database.transaction(deleted.apply);
      final live = storage.local.prepareIncoming('account-a', id, {
        ...payload,
        'deletedAt': null,
      })!;
      await storage.database.transaction(live.apply);
      expect(await storage.repository.watch('account-a', id).first, isNull);
      expect(
        await storage.pending.readPendingChanges('account-a', 32),
        isEmpty,
      );
      expect(
        (await storage.database
                .select(storage.database.customExercises)
                .getSingle())
            .deletedAt,
        isNotNull,
      );
    },
  );
}

ExerciseDefinition _exercise(String id) => ExerciseDefinition(
  exerciseId: id,
  source: ExerciseSource.custom,
  activity: ExerciseActivity.cardio,
  customName: 'Run',
  aliases: const [],
  trackingType: ExerciseTrackingType.duration,
  group: ExerciseGroup.cardio,
  equipment: Equipment.machines,
  note: 'Outdoor',
  createdAt: DateTime.fromMicrosecondsSinceEpoch(1700000000000001, isUtc: true),
  sortOrder: 0,
);

final class _Storage {
  _Storage(this.database) : pending = PendingChangesDataSource(database) {
    final mapper = CustomExerciseMapper();
    local = CustomExerciseLocalDataSource(database, pending, mapper);
    repository = DriftCustomExerciseRepository(local, mapper, auth);
  }

  final TrainingDatabase database;
  final PendingChangesDataSource pending;
  final auth = TestAuthGateway(userId: 'account-a');
  late final CustomExerciseLocalDataSource local;
  late final DriftCustomExerciseRepository repository;

  Future<void> close() => database.close();
}
