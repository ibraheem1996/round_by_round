import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/features/exercises/domain/custom_exercise_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/exercises/exercise_definition_reader.dart';

void main() {
  test(
    'combines the built-in catalog with each custom snapshot for the account',
    () async {
      final custom = _CustomExerciseUpdates();
      final reader = ExerciseDefinitionReader(
        catalog: const _Catalog(),
        customExercises: custom,
      );
      final renamedIntervals = _intervals.copyWith(
        customName: 'Short intervals',
      );
      final observed = expectLater(
        reader.watchById(uid: 'account-a'),
        emitsInOrder([
          {
            _benchPress.exerciseId: _benchPress,
            _intervals.exerciseId: _intervals,
          },
          {
            _benchPress.exerciseId: _benchPress,
            _intervals.exerciseId: renamedIntervals,
          },
          {_benchPress.exerciseId: _benchPress},
          emitsDone,
        ]),
      );

      custom.updates
        ..add([_intervals])
        ..add([renamedIntervals])
        ..add([]);
      await custom.updates.close();
      await observed;
      expect(custom.watchedUid, 'account-a');
    },
  );

  test('emits a catalog error and continues with custom definitions', () async {
    const failure = FormatException('Invalid catalog');
    final custom = _CustomExerciseUpdates();
    final reader = ExerciseDefinitionReader(
      catalog: const _Catalog(failure: failure),
      customExercises: custom,
    );
    final observed = expectLater(
      reader.watchById(uid: 'account-a'),
      emitsInOrder([
        emitsError(same(failure)),
        {_intervals.exerciseId: _intervals},
        emitsDone,
      ]),
    );

    custom.updates.add([_intervals]);
    await custom.updates.close();
    await observed;
  });
}

final class _Catalog implements ExerciseCatalogRepository {
  const _Catalog({this.failure});

  final FormatException? failure;

  @override
  Future<List<ExerciseDefinition>> loadAll() async {
    if (failure case final catalogError?) throw catalogError;
    return const [_benchPress];
  }
}

final class _CustomExerciseUpdates extends Fake
    implements CustomExerciseRepository {
  final updates = StreamController<List<ExerciseDefinition>>();
  String? watchedUid;

  @override
  Stream<List<ExerciseDefinition>> watchAll(String uid) {
    watchedUid = uid;
    return updates.stream;
  }
}

const _benchPress = ExerciseDefinition(
  exerciseId: 'builtin:barbell_bench_press',
  source: ExerciseSource.builtIn,
  nameEn: 'Bench press',
  equipment: Equipment.barbell,
  aliases: ['Press'],
  activity: ExerciseActivity.strength,
  trackingType: ExerciseTrackingType.weightReps,
  group: ExerciseGroup.chest,
  sortOrder: 0,
);

const _intervals = ExerciseDefinition(
  exerciseId: 'custom_00000000000000000001',
  source: ExerciseSource.custom,
  customName: 'Intervals',
  note: 'Warm up first',
  aliases: [],
  activity: ExerciseActivity.cardio,
  trackingType: ExerciseTrackingType.durationDistance,
  group: ExerciseGroup.cardio,
  sortOrder: 0,
);
