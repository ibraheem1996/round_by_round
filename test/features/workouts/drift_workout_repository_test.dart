import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/core/storage/training_database.dart';
import 'package:round_by_round/features/workouts/data/drift_workout_repository.dart';
import 'package:round_by_round/features/workouts/data/workout_local_data_source.dart';

import '../../support/test_auth_gateway.dart';

void main() {
  test(
    'persists one active workout per account without outbox entries',
    () async {
      final folder = await Directory.systemTemp.createTemp('workouts-test');
      addTearDown(() => folder.delete(recursive: true));
      final file = File('${folder.path}/training.sqlite');
      var database = TrainingDatabase(NativeDatabase(file));
      final auth = TestAuthGateway(userId: 'a');
      addTearDown(auth.close);
      addTearDown(() => database.close());
      var repository = DriftWorkoutRepository(
        WorkoutLocalDataSource(database),
        auth,
      );
      final startedAt = DateTime(2026, 12, 19, 23, 59);
      final starts = await Future.wait([
        repository.start(uid: 'a', name: 'Workout', startedAt: startedAt),
        repository.start(uid: 'a', name: 'Other', startedAt: startedAt),
      ]);
      expect(starts.where((start) => start.created), hasLength(1));
      expect(starts.first.session, starts.last.session);
      final session = starts.first.session;
      final entry = WorkoutSessionsCompanion.insert(
        uid: 'a',
        id: 'second',
        name: 'Second',
        status: 'active',
        startedAt: 1,
        timerStartedAt: 1,
        createdAt: 1,
      );
      await expectLater(
        database.into(database.workoutSessions).insert(entry),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        database
            .into(database.workoutSessions)
            .insert(
              entry.copyWith(uid: const Value('b'), finishedAt: const Value(2)),
            ),
        throwsA(isA<SqliteException>()),
      );
      await database
          .into(database.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              uid: 'a',
              id: 'completed',
              name: 'Completed',
              status: 'completed',
              startedAt: 1,
              timerStartedAt: 1,
              createdAt: 1,
            ),
          );

      final renamed = await repository.rename(
        uid: 'a',
        workoutId: session.id,
        name: 'Renamed',
      );
      expect(renamed.id, session.id);
      expect(renamed.startedAt, startedAt);
      final timerStartedAt = startedAt.subtract(const Duration(minutes: 65));
      final updated = await repository.updateTimer(
        uid: 'a',
        workoutId: session.id,
        timerStartedAt: timerStartedAt,
      );
      expect(updated.elapsedAt(startedAt), const Duration(minutes: 65));
      expect(updated.startedAt, startedAt);

      await database.close();
      database = TrainingDatabase(NativeDatabase(file));
      repository = DriftWorkoutRepository(
        WorkoutLocalDataSource(database),
        auth,
      );
      final restored = await repository.findActive('a');
      expect(restored, updated);
      expect(restored?.isTimerRunning, isTrue);
      auth.userId = 'b';
      final other = await repository.start(
        uid: 'b',
        name: 'Other user',
        startedAt: startedAt,
      );
      expect(other.created, isTrue);
      await expectLater(repository.findActive('a'), throwsStateError);
      auth.userId = 'a';
      await repository.discard(uid: 'a', workoutId: session.id);
      expect(await repository.findActive('a'), isNull);
      auth.userId = 'b';
      expect(await repository.findActive('b'), other.session);
      expect(
        await database.select(database.workoutSessions).get(),
        hasLength(2),
      );
      expect(await database.select(database.pendingChanges).get(), isEmpty);
    },
  );
}
