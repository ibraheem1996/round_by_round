import 'routine.dart';

abstract interface class RoutineRepository {
  Stream<List<Routine>> watchAll(String uid);

  Future<Routine?> get(String uid, String routineId);

  Future<void> create(String uid, String name);

  Future<void> rename(String uid, String routineId, String name);

  Future<void> remove(String uid, String routineId);
}
