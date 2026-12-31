import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/routines/domain/routine_repository.dart';

final class TestRoutineRepository implements RoutineRepository {
  const TestRoutineRepository({this.routine});

  final Routine? routine;

  @override
  Stream<List<Routine>> watchAll(String uid) => Stream.value([?routine]);

  @override
  Stream<Routine?> watch({required String uid, required String routineId}) {
    return Stream.value(routine);
  }

  @override
  Future<Routine?> get(String uid, String routineId) async => routine;

  @override
  Future<Set<String>> create({
    required String uid,
    required String name,
    List<PlannedExercise> exercises = const [],
  }) async => const {};

  @override
  Future<Set<String>> findDeletedExerciseIds({
    required String uid,
    required Set<String> exerciseIds,
  }) async => const {};

  @override
  Future<void> update({
    required String uid,
    required String routineId,
    required String name,
    required List<PlannedExercise> exercises,
  }) async {}

  @override
  Future<void> remove(String uid, String routineId) async {}
}
