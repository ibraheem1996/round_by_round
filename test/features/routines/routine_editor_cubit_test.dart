import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/routines/presentation/cubit/routine_editor_cubit.dart';
import 'package:round_by_round/features/routines/presentation/cubit/routine_editor_state.dart';

import '../../support/test_routine_repository.dart';

void main() {
  test('edits copied values without autofilling other copied sets', () {
    final editor = RoutineEditorCubit(
      const TestRoutineRepository(),
      'account',
      null,
    );
    addTearDown(editor.close);
    const initialDraft = RoutineDraft(
      name: 'Strength (Copy)',
      exercises: [
        PlannedExercise(
          exerciseId: 'strength',
          sets: [
            PlannedSet(setId: 'first', reps: 5),
            PlannedSet(setId: 'second', reps: 5),
          ],
        ),
      ],
    );
    editor.initializeCopy(initialDraft);
    expect(editor.hasUnsavedChanges, isFalse);

    editor.changeSetValue(
      exerciseId: 'strength',
      setId: 'first',
      field: PlannedSetField.reps,
      value: 8,
    );
    final editing = editor.state as RoutineEditing;
    expect(editing.draft.exercises.single.sets.map((set) => set.reps), [8, 5]);
    expect(editing.original, initialDraft);
    expect(editor.hasUnsavedChanges, isTrue);
  });

  test('changes membership independently of exercise order and sets', () {
    final editor = RoutineEditorCubit(
      const TestRoutineRepository(),
      'account',
      null,
    );
    addTearDown(editor.close);
    List<PlannedExercise> exercises() =>
        (editor.state as RoutineEditing).draft.exercises;
    editor.selectExercises(
      trackingTypesByExerciseId: const {
        'strength': ExerciseTrackingType.weightReps,
        'standalone': ExerciseTrackingType.repsOnly,
        'cardio': ExerciseTrackingType.durationDistance,
        'third': ExerciseTrackingType.duration,
      },
    );
    final setId = exercises().first.sets.single.setId;
    editor.changeSetValue(
      exerciseId: 'strength',
      setId: setId,
      field: PlannedSetField.weightKg,
      value: 42.5,
    );
    editor.addDrop(exerciseId: 'strength', setId: setId);
    final initial = exercises();
    editor.addToSuperset(exerciseId: 'strength', targetExerciseId: 'cardio');
    editor.addToSuperset(exerciseId: 'third', targetExerciseId: 'cardio');
    expect(exercises().map((exercise) => exercise.supersetId), [1, null, 1, 1]);
    expect(
      exercises().map((exercise) => exercise.sets),
      initial.map((exercise) => exercise.sets),
    );

    editor.removeFromSuperset('third');
    expect(exercises().map((exercise) => exercise.supersetId), [
      1,
      null,
      1,
      null,
    ]);
    expect(
      exercises().map((exercise) => exercise.sets),
      initial.map((exercise) => exercise.sets),
    );
    editor.addToSuperset(exerciseId: 'third', targetExerciseId: 'cardio');
    editor.selectExercises(
      replacingExerciseId: 'third',
      trackingTypesByExerciseId: const {
        'replacement': ExerciseTrackingType.duration,
      },
    );
    expect(exercises().last.exerciseId, 'replacement');
    expect(exercises().last.supersetId, 1);
    expect(
      exercises().last.sets.single.setId,
      isNot(initial.last.sets.single.setId),
    );

    editor.removeExercise('replacement');
    expect(exercises().map((exercise) => exercise.supersetId), [1, null, 1]);
    editor.removeExercise('strength');
    expect(exercises().map((exercise) => exercise.supersetId), [null, null]);
    expect(exercises().map((exercise) => exercise.exerciseId), [
      'standalone',
      'cardio',
    ]);
  });

  test('all new and replacement exercises start with one empty set', () async {
    final editor = RoutineEditorCubit(
      const TestRoutineRepository(),
      'account',
      null,
    );
    addTearDown(editor.close);

    editor.selectExercises(
      trackingTypesByExerciseId: {
        for (final trackingType in ExerciseTrackingType.values)
          trackingType.name: trackingType,
      },
    );
    final exercises = (editor.state as RoutineEditing).draft.exercises;
    expect(exercises.map((exercise) => exercise.sets.length), [
      1,
      1,
      1,
      1,
      1,
      1,
      1,
    ]);
    final sets = exercises.expand((exercise) => exercise.sets).toList();
    expect(sets.map((set) => set.setId).toSet(), hasLength(7));
    expect(
      sets.every(
        (set) =>
            set.weightKg == null &&
            set.reps == null &&
            set.durationSeconds == null &&
            set.distanceMeters == null,
      ),
      isTrue,
    );

    editor.selectExercises(
      trackingTypesByExerciseId: {
        'new': ExerciseTrackingType.weightReps,
        ExerciseTrackingType.weightReps.name: ExerciseTrackingType.weightReps,
      },
    );
    expect((editor.state as RoutineEditing).draft.exercises, exercises);
    editor.removeExercise(ExerciseTrackingType.duration.name);
    editor.selectExercises(
      trackingTypesByExerciseId: {
        ExerciseTrackingType.duration.name: ExerciseTrackingType.duration,
      },
      replacingExerciseId: ExerciseTrackingType.weightReps.name,
    );
    final replacement = (editor.state as RoutineEditing).draft.exercises.first;
    expect(replacement.exerciseId, ExerciseTrackingType.duration.name);
    final replacementSet = replacement.sets.single;
    expect(replacementSet, PlannedSet(setId: replacementSet.setId));
  });

  for (final (tracking, firstField, secondField) in [
    (
      ExerciseTrackingType.weightReps,
      PlannedSetField.weightKg,
      PlannedSetField.reps,
    ),
    (
      ExerciseTrackingType.durationDistance,
      PlannedSetField.distanceMeters,
      PlannedSetField.durationSeconds,
    ),
  ]) {
    test(
      '${tracking.name} autofill is independent, resets after zero, and copies the last set',
      () async {
        final editor = RoutineEditorCubit(
          const TestRoutineRepository(),
          'account',
          null,
        );
        addTearDown(editor.close);
        const exerciseId = 'bench';
        editor.selectExercises(
          trackingTypesByExerciseId: {exerciseId: tracking, 'row': tracking},
        );

        List<PlannedSet> sets() => (editor.state as RoutineEditing)
            .draft
            .exercises
            .singleWhere((exercise) => exercise.exerciseId == exerciseId)
            .sets;
        void edit({
          required int index,
          required PlannedSetField field,
          required num? value,
        }) {
          editor.changeSetValue(
            exerciseId: exerciseId,
            setId: sets()[index].setId,
            field: field,
            value: value,
          );
        }

        editor.addSet(exerciseId: exerciseId, trackingType: tracking);
        editor.addSet(exerciseId: exerciseId, trackingType: tracking);
        final originalIds = sets().map((set) => set.setId).toList();
        edit(index: 0, field: firstField, value: 13.125);
        edit(index: 1, field: firstField, value: 0);
        edit(index: 0, field: firstField, value: null);
        edit(index: 0, field: secondField, value: 5);
        expect(sets().map((set) => set.valueFor(firstField)), [
          null,
          0,
          13.125,
        ]);
        expect(sets().map((set) => set.valueFor(secondField)), [5, 5, 5]);

        edit(index: 2, field: firstField, value: null);
        editor.addSet(exerciseId: exerciseId, trackingType: tracking);
        expect(sets().last.valueFor(firstField), isNull);
        expect(sets().last.valueFor(secondField), 5);
        expect(sets().take(3).map((set) => set.setId), originalIds);
        expect(originalIds, isNot(contains(sets().last.setId)));
        expect(
          (editor.state as RoutineEditing).draft.exercises[1].sets.single
              .valueFor(secondField),
          isNull,
        );

        for (final set in sets()) {
          editor.removeSet(exerciseId: exerciseId, setId: set.setId);
        }
        expect(sets(), isEmpty);
        editor.addSet(exerciseId: exerciseId, trackingType: tracking);
        editor.addSet(exerciseId: exerciseId, trackingType: tracking);
        edit(index: 0, field: firstField, value: 2.75);
        expect(sets().map((set) => set.valueFor(firstField)), [2.75, 2.75]);
      },
    );
  }

  test('copies Drop values once and only removes the requested entries', () {
    final editor = RoutineEditorCubit(
      const TestRoutineRepository(),
      'account',
      null,
    );
    addTearDown(editor.close);
    const tracking = ExerciseTrackingType.durationDistance;
    const exerciseId = 'treadmill';
    editor.selectExercises(trackingTypesByExerciseId: {exerciseId: tracking});

    List<PlannedSet> sets() {
      return (editor.state as RoutineEditing).draft.exercises.single.sets;
    }

    final setId = sets().first.setId;
    void editDuration({required int? seconds, String? dropId}) {
      editor.changeSetValue(
        exerciseId: exerciseId,
        setId: setId,
        field: PlannedSetField.durationSeconds,
        value: seconds,
        dropId: dropId,
      );
    }

    editDuration(seconds: 185);
    editor.addDrop(exerciseId: exerciseId, setId: setId);
    final firstDrop = sets().first.drops.single;
    expect(firstDrop.durationSeconds, 185);
    expect(firstDrop.distanceMeters, isNull);

    editDuration(seconds: null, dropId: firstDrop.dropId);
    editor.addDrop(exerciseId: exerciseId, setId: setId);
    final secondDrop = sets().first.drops.last;
    expect(secondDrop.dropId, isNot(firstDrop.dropId));
    expect(secondDrop.durationSeconds, isNull);

    editor.addSet(exerciseId: exerciseId, trackingType: tracking);
    expect(sets().last.durationSeconds, 185);
    expect(sets().last.drops, isEmpty);

    editDuration(seconds: 420);
    editDuration(seconds: 600, dropId: firstDrop.dropId);
    expect(sets().first.durationSeconds, 420);
    expect(sets().last.durationSeconds, 420);
    expect(sets().first.drops.map((drop) => drop.durationSeconds), [600, null]);

    editor.removeDrop(
      exerciseId: exerciseId,
      setId: setId,
      dropId: firstDrop.dropId,
    );
    expect(sets().first.drops, [secondDrop]);
    final remainingSet = sets().last;
    editor.removeSet(exerciseId: exerciseId, setId: setId);
    expect(sets(), [remainingSet]);
  });

  test(
    'saved equal values are independent and undo restores draft equality',
    () async {
      const exercise = PlannedExercise(
        exerciseId: 'bench',
        sets: [
          PlannedSet(setId: 's1', weightKg: 1.125, reps: 0),
          PlannedSet(setId: 's2', weightKg: 1.125, reps: 0),
        ],
      );
      const empty = PlannedExercise(exerciseId: 'other');
      const routine = Routine(
        routineId: 'routine',
        name: 'Workout',
        exercises: [exercise, empty],
      );
      final editor = RoutineEditorCubit(
        const TestRoutineRepository(routine: routine),
        'account',
        routine.routineId,
      );
      addTearDown(editor.close);
      await editor.load();
      expect((editor.state as RoutineEditing).draft.exercises, [
        exercise,
        empty,
      ]);
      expect(editor.hasUnsavedChanges, isFalse);

      editor.changeSetValue(
        exerciseId: 'bench',
        setId: 's1',
        field: PlannedSetField.weightKg,
        value: 0,
      );
      expect(
        (editor.state as RoutineEditing).draft.exercises.first.sets[1],
        exercise.sets[1],
      );
      expect(editor.hasUnsavedChanges, isTrue);
      editor.changeSetValue(
        exerciseId: 'bench',
        setId: 's1',
        field: PlannedSetField.weightKg,
        value: 1.125,
      );
      expect(editor.hasUnsavedChanges, isFalse);

      editor.moveExercise(fromIndex: 0, toIndex: 1);
      expect((editor.state as RoutineEditing).draft.exercises, [
        empty,
        exercise,
      ]);
      editor.moveExercise(fromIndex: 1, toIndex: 0);
      expect(editor.hasUnsavedChanges, isFalse);
    },
  );
}
