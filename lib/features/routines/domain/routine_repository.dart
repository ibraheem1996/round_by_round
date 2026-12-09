import 'routine.dart';

abstract interface class RoutineRepository {
  Stream<List<Routine>> watchAll(String uid);

  Future<Routine?> get(String uid, String routineId);

  Future<void> create({
    required String uid,
    required String name,
    List<String> exerciseIds = const [],
  });

  Future<void> update({
    required String uid,
    required String routineId,
    required String name,
    required List<String> exerciseIds,
  });

  Future<void> remove(String uid, String routineId);
}
