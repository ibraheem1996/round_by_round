import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/workout_session.dart';

part 'active_workout_state.freezed.dart';

enum WorkoutWrite { start, rename, timer, finish, discard, exercises }

@freezed
abstract class ActiveWorkoutState with _$ActiveWorkoutState {
  const factory ActiveWorkoutState.loading() = WorkoutLoading;
  const factory ActiveWorkoutState.loadFailed() = WorkoutLoadFailed;
  const factory ActiveWorkoutState.ready({
    WorkoutSession? session,
    WorkoutWrite? writing,
    @Default(<String>{}) Set<String> collapsedExerciseIds,
  }) = WorkoutReady;
}
