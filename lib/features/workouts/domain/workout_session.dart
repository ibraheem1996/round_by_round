import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_session_exercise.dart';

part 'workout_session.freezed.dart';

enum WorkoutStatus { active, completed }

@freezed
abstract class WorkoutSession with _$WorkoutSession {
  const WorkoutSession._();

  const factory WorkoutSession({
    required String id,
    required String name,
    required WorkoutStatus status,
    required DateTime startedAt,
    required double bodyWeightKg,
    DateTime? finishedAt,
    required DateTime timerStartedAt,
    Duration? pausedDuration,
    @Default([]) List<WorkoutSessionExercise> exercises,
  }) = _WorkoutSession;

  bool get isTimerRunning => pausedDuration == null;

  Duration elapsedAt(DateTime now) {
    final elapsed = pausedDuration ?? now.difference(timerStartedAt);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }
}
