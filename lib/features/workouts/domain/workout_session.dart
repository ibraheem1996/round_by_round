import 'package:freezed_annotation/freezed_annotation.dart';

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
    DateTime? finishedAt,
    required DateTime timerStartedAt,
    Duration? pausedDuration,
  }) = _WorkoutSession;

  bool get isTimerRunning => pausedDuration == null;

  Duration elapsedAt(DateTime now) {
    final elapsed = pausedDuration ?? now.difference(timerStartedAt);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }
}
