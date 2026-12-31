import 'dart:math';

import 'package:injectable/injectable.dart';

import '../../authentication/auth_gateway.dart';
import '../domain/routine.dart';
import '../domain/routine_repository.dart';
import 'routine_local_data_source.dart';
import 'routine_mapper.dart';

@LazySingleton(as: RoutineRepository)
final class DriftRoutineRepository implements RoutineRepository {
  DriftRoutineRepository(this._local, this._mapper, this._auth);

  static const _idCharacters =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

  final RoutineLocalDataSource _local;
  final RoutineMapper _mapper;
  final AuthGateway _auth;

  @override
  Stream<List<Routine>> watchAll(String uid) async* {
    _requireActiveUser(uid);
    await for (final routines in _local.watchActiveRoutines(uid: uid)) {
      _requireActiveUser(uid);
      yield routines;
    }
  }

  @override
  Stream<Routine?> watch({
    required String uid,
    required String routineId,
  }) async* {
    _requireActiveUser(uid);
    if (!_mapper.isValidId(routineId)) {
      yield null;
      return;
    }
    await for (final routine in _local.watchActiveRoutine(
      uid: uid,
      routineId: routineId,
    )) {
      _requireActiveUser(uid);
      yield routine;
    }
  }

  @override
  Future<Routine?> get(String uid, String routineId) async {
    _requireActiveUser(uid);
    if (!_mapper.isValidId(routineId)) return null;

    final routine = await _local.findActiveRoutine(
      uid: uid,
      routineId: routineId,
    );
    _requireActiveUser(uid);

    return routine;
  }

  @override
  Future<Set<String>> create({
    required String uid,
    required String name,
    List<PlannedExercise> exercises = const [],
  }) async {
    _requireActiveUser(uid);
    final trimmedName = _requireName(name);
    final random = Random.secure();
    final routineIdSuffix = List.generate(
      20,
      (_) => _idCharacters[random.nextInt(_idCharacters.length)],
    ).join();
    return _local.create(
      uid: uid,
      routineId: 'routine_$routineIdSuffix',
      name: trimmedName,
      exercises: exercises,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<Set<String>> findDeletedExerciseIds({
    required String uid,
    required Set<String> exerciseIds,
  }) async {
    _requireActiveUser(uid);
    final deletedExerciseIds = await _local.findDeletedExerciseIds(
      uid: uid,
      exerciseIds: exerciseIds,
    );
    _requireActiveUser(uid);
    return deletedExerciseIds;
  }

  @override
  Future<void> update({
    required String uid,
    required String routineId,
    required String name,
    required List<PlannedExercise> exercises,
  }) async {
    _requireActiveUser(uid);
    _requireId(routineId);
    final trimmedName = _requireName(name);

    await _local.update(
      uid: uid,
      routineId: routineId,
      name: trimmedName,
      exercises: exercises,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<void> remove(String uid, String routineId) async {
    _requireActiveUser(uid);
    _requireId(routineId);
    await _local.softDelete(
      uid: uid,
      routineId: routineId,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  void _requireActiveUser(String uid) {
    if (_auth.currentUserId != uid) throw StateError('Account changed');
  }

  void _requireId(String routineId) {
    if (!_mapper.isValidId(routineId)) {
      throw ArgumentError('Invalid routine ID');
    }
  }

  String _requireName(String name) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) throw ArgumentError('Routine name is required');
    return trimmedName;
  }
}
