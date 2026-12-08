import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/routines/domain/routine_repository.dart';

final class TestRoutineRepository implements RoutineRepository {
  @override
  Stream<List<Routine>> watchAll(String uid) => Stream.value([]);

  @override
  Future<Routine?> get(String uid, String routineId) async => null;

  @override
  Future<void> create(String uid, String name) async {}

  @override
  Future<void> rename(String uid, String routineId, String name) async {}

  @override
  Future<void> remove(String uid, String routineId) async {}
}
