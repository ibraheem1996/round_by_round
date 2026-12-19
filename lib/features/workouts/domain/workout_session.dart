import 'package:freezed_annotation/freezed_annotation.dart';

part 'workout_session.freezed.dart';

enum WorkoutStatus { active, completed }

@freezed
abstract class WorkoutSession with _$WorkoutSession {
  const factory WorkoutSession({
    required String id,
    required String name,
    required WorkoutStatus status,
    required DateTime startedAt,
    DateTime? finishedAt,
  }) = _WorkoutSession;
}
