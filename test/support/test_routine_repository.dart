import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/routines/domain/routine_repository.dart';

final class TestRoutineRepository implements RoutineRepository {
  @override
  Stream<List<Routine>> watchAll(String uid) => Stream.value([]);

  @override
  Future<Routine?> get(String uid, String routineId) async => null;

  @override
  Future<void> create({
    required String uid,
    required String name,
    List<String> exerciseIds = const [],
  }) async {}

  @override
  Future<void> update({
    required String uid,
    required String routineId,
    required String name,
    required List<String> exerciseIds,
  }) async {}

  @override
  Future<void> remove(String uid, String routineId) async {}
}
