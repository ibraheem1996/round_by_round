import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/workouts/domain/source_routine_update.dart';
import 'package:round_by_round/features/workouts/domain/workout_drop.dart';
import 'package:round_by_round/features/workouts/domain/workout_finish.dart';
import 'package:round_by_round/features/workouts/domain/workout_session.dart';
import 'package:round_by_round/features/workouts/domain/workout_routine_draft.dart';
import 'package:round_by_round/features/workouts/domain/workout_session_exercise.dart';
import 'package:round_by_round/features/workouts/domain/workout_set.dart';
import 'package:round_by_round/features/workouts/domain/workout_summary.dart';

void main() {
  test(
    'retains an unresolved reference and clears the singleton after a deletion',
    () {
      final surviving = _exercise(ExerciseTrackingType.weightReps, [
        const WorkoutSet(id: 'new', reps: 8, isCompleted: true),
      ]).copyWith(supersetId: 1);
      final unresolved = surviving.copyWith(
        id: 'unresolved-occurrence',
        exerciseId: 'unresolved',
        supersetId: null,
        sets: [],
      );
      final deleted = surviving.copyWith(
        id: 'deleted-occurrence',
        exerciseId: 'deleted',
        sets: [],
      );
      final ready = prepareWorkoutFinish(
        _session([unresolved, deleted, surviving]),
      ) as WorkoutFinishReady;
      final updated = applyWorkoutToSourceRoutine(
        sourceRoutine: const Routine(routineId: 'routine', name: 'Source'),
        preparedWorkout: ready.session,
        updateValues: false,
        updatePlan: true,
        deletedExerciseIds: {'deleted'},
      );
      expect(updated.exercises.map((exercise) => exercise.exerciseId), [
        unresolved.exerciseId,
        surviving.exerciseId,
      ]);
      expect(updated.exercises.last.supersetId, isNull);
      expect(updated.exercises.last.sets.single.reps, 8);
    },
  );

  test(
    'applies each source update independently before finish-time pruning',
    () {
      final exercise = _exercise(ExerciseTrackingType.weightReps, [
        const WorkoutSet(
          id: 'original',
          reps: 8,
          drops: [
            WorkoutDrop(id: 'completed-drop', reps: 4, isCompleted: true),
            WorkoutDrop(id: 'unfinished-drop', reps: 10),
            WorkoutDrop(id: 'new-drop', reps: 3, isCompleted: true),
          ],
        ),
        const WorkoutSet(id: 'unfinished-original', reps: 11),
        const WorkoutSet(id: 'new-completed', reps: 7, isCompleted: true),
        const WorkoutSet(id: 'new-unfinished', reps: 15),
      ]);
      final source = Routine(
        routineId: 'routine',
        name: 'Source',
        exercises: [
          PlannedExercise(
            exerciseId: exercise.exerciseId,
            sets: const [
              PlannedSet(
                setId: 'original',
                reps: 6,
                drops: [
                  PlannedDrop(dropId: 'completed-drop', reps: 5),
                  PlannedDrop(dropId: 'unfinished-drop', reps: 2),
                  PlannedDrop(dropId: 'deleted-drop', reps: 1),
                ],
              ),
              PlannedSet(setId: 'deleted-original', reps: 3),
              PlannedSet(setId: 'unfinished-original', reps: 4),
            ],
          ),
        ],
      );
      final ready =
          prepareWorkoutFinish(_session([exercise])) as WorkoutFinishReady;
      for (final updateValues in [false, true]) {
        for (final updatePlan in [false, true]) {
          final merged = applyWorkoutToSourceRoutine(
            sourceRoutine: source,
            preparedWorkout: ready.session,
            updateValues: updateValues,
            updatePlan: updatePlan,
            deletedExerciseIds: const {},
          );
          final sets = merged.exercises.single.sets;
          expect(merged.name, 'Source');
          expect(sets.map((set) => set.setId), [
            'original',
            if (!updatePlan) 'deleted-original',
            'unfinished-original',
            if (updatePlan) 'new-completed',
          ]);
          expect(sets.first.reps, updateValues ? 8 : 6);
          expect(sets.first.weightKg, updateValues ? 0 : null);
          expect(sets.first.drops.map((drop) => drop.reps), [
            updateValues ? 4 : 5,
            2,
            if (updatePlan) 3 else 1,
          ]);
          expect(
            sets.firstWhere((set) => set.setId == 'unfinished-original').reps,
            4,
          );
          if (updatePlan) expect(sets.last.reps, 7);
        }
      }
    },
  );

  test(
    'promotes a valid parent in memory and counts incomplete rows separately',
    () {
      final workout = _session([
        _exercise(ExerciseTrackingType.weightReps, [
          const WorkoutSet(
            id: 'main',
            reps: 5,
            weightKg: 10,
            drops: [
              WorkoutDrop(
                id: 'completed',
                reps: 3,
                weightKg: 8,
                isCompleted: true,
              ),
              WorkoutDrop(id: 'incomplete'),
            ],
          ),
          const WorkoutSet(id: 'unfinished'),
        ]).copyWith(supersetId: 1),
        _exercise(ExerciseTrackingType.repsOnly, [
          const WorkoutSet(id: 'empty-exercise-set'),
        ]).copyWith(supersetId: 1, autoFillEnabled: false),
      ]);

      final ready = prepareWorkoutFinish(workout) as WorkoutFinishReady;
      expect(ready.incompleteMainSets, 2);
      expect(ready.incompleteDrops, 1);
      expect(workout.exercises.first.sets.first.isCompleted, isFalse);
      expect(ready.session.exercises.first.sets.first.isCompleted, isTrue);
      final startedAt = DateTime(2026, 12, 27, 15);
      const duration = Duration(minutes: 45, seconds: 7);
      final completed = ready.complete(
        name: 'Completed workout',
        startedAt: startedAt,
        duration: duration,
        removeIncomplete: true,
      );
      expect(completed.finishedAt, startedAt.add(duration));
      expect(completed.elapsedAt(DateTime(2027)), duration);
      expect(completed.timerStartedAt, workout.timerStartedAt);
      expect(completed.isTimerRunning, isFalse);
      expect(completed.exercises[1].sets, isEmpty);
      expect(completed.exercises[1].supersetId, 1);
      expect(completed.exercises[1].autoFillEnabled, isTrue);
      final keptSet = completed.exercises.first.sets.single;
      expect(keptSet.id, 'main');
      expect(keptSet.drops.single.id, 'completed');
      final summary = calculateWorkoutSummary(ready.session);
      final savedSummary = calculateWorkoutSummary(completed);
      expect(savedSummary.volumeKg, summary.volumeKg);
      expect(savedSummary.reps, summary.reps);
      expect(summary.strengthMainSets, 1);
      expect(summary.volumeKg, 74);
      expect(summary.reps, 8);
    },
  );

  test(
    'copies unfinished sets and Drops and keeps Supersets and empty exercises',
    () {
      final workout = _session([
        _exercise(
          ExerciseTrackingType.durationDistance,
          [
            const WorkoutSet(
              id: 'completed',
              durationSeconds: 60,
              distanceMeters: 31.125,
              isCompleted: true,
            ),
            const WorkoutSet(
              id: 'unfinished',
              durationSeconds: 45,
              distanceMeters: 0,
              drops: [
                WorkoutDrop(
                  id: 'unfinished-drop',
                  durationSeconds: 12,
                  distanceMeters: 9.125,
                ),
              ],
            ),
          ],
          group: ExerciseGroup.cardio,
        ).copyWith(supersetId: 2, performanceNote: 'Do not copy'),
        _exercise(ExerciseTrackingType.weightReps, []).copyWith(supersetId: 2),
      ]);
      final ready = prepareWorkoutFinish(workout) as WorkoutFinishReady;
      final completed = ready.complete(
        name: 'Final name',
        startedAt: workout.startedAt,
        duration: const Duration(minutes: 15),
        removeIncomplete: false,
      );
      final draft = routineDraftFromWorkout(completed);
      expect(draft.name, completed.name);
      expect(draft.exercises, const [
        PlannedExercise(
          exerciseId: 'durationDistance',
          supersetId: 2,
          sets: [
            PlannedSet(
              setId: 'completed',
              durationSeconds: 60,
              distanceMeters: 31.125,
            ),
            PlannedSet(
              setId: 'unfinished',
              durationSeconds: 45,
              distanceMeters: 0,
              drops: [
                PlannedDrop(
                  dropId: 'unfinished-drop',
                  durationSeconds: 12,
                  distanceMeters: 9.125,
                ),
              ],
            ),
          ],
        ),
        PlannedExercise(exerciseId: 'weightReps', supersetId: 2),
      ]);
    },
  );

  test(
    'reports invalid marked performance before missing completed main sets',
    () {
      const drop = WorkoutDrop(id: 'drop', reps: 2, isCompleted: true);
      final workout = _session([
        _exercise(ExerciseTrackingType.repsOnly, [
          const WorkoutSet(id: 'main', drops: [drop]),
        ]),
      ]);

      expect(
        prepareWorkoutFinish(workout),
        isA<WorkoutFinishNeedsCorrection>(),
      );
      expect(
        prepareWorkoutFinish(_session([])),
        isA<WorkoutFinishWithoutPerformance>(),
      );
    },
  );

  test('clamps assistance volume and keeps cardio totals separate', () {
    final workout = _session([
      _exercise(ExerciseTrackingType.assistedReps, [
        const WorkoutSet(
          id: 'assisted',
          weightKg: 100,
          reps: 4,
          isCompleted: true,
        ),
      ]),
      _exercise(ExerciseTrackingType.durationDistance, [
        const WorkoutSet(
          id: 'cardio',
          durationSeconds: 60,
          distanceMeters: 150,
          isCompleted: true,
          drops: [
            WorkoutDrop(
              id: 'drop',
              durationSeconds: 30,
              distanceMeters: 75,
              isCompleted: true,
            ),
          ],
        ),
      ], group: ExerciseGroup.cardio),
    ]);

    final summary = calculateWorkoutSummary(workout);
    expect(summary.volumeKg, 0);
    expect(summary.reps, 4);
    expect(summary.strengthMainSets, 1);
    expect(summary.hasCardio, isTrue);
    expect(summary.cardioSeconds, 90);
    expect(summary.cardioMeters, 225);
  });
}

WorkoutSession _session(List<WorkoutSessionExercise> exercises) {
  final startedAt = DateTime(2026);
  return WorkoutSession(
    id: 'workout',
    name: 'Workout',
    status: WorkoutStatus.active,
    source: WorkoutSource.empty,
    startedAt: startedAt,
    bodyWeightKg: 80,
    timerStartedAt: startedAt,
    exercises: exercises,
  );
}

WorkoutSessionExercise _exercise(
  ExerciseTrackingType trackingType,
  List<WorkoutSet> sets, {
  ExerciseGroup group = ExerciseGroup.chest,
}) {
  return WorkoutSessionExercise(
    id: trackingType.name,
    exerciseId: trackingType.name,
    nameAr: 'تمرين',
    nameEn: 'Exercise',
    trackingType: trackingType,
    exerciseGroup: group,
    sets: sets,
  );
}
