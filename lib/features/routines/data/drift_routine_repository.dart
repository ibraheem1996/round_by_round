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
    await for (final storedRoutines in _local.watchActiveRoutines(uid: uid)) {
      _requireActiveUser(uid);

      final routines = storedRoutines.map(
        (storedRoutine) => _mapper.toRoutine(storedRoutine),
      );
      yield routines.toList(growable: false);
    }
  }

  @override
  Future<Routine?> get(String uid, String routineId) async {
    _requireActiveUser(uid);
    if (!_mapper.isValidId(routineId)) return null;

    final storedRoutine = await _local.findActiveRoutine(
      uid: uid,
      routineId: routineId,
    );
    _requireActiveUser(uid);

    return storedRoutine == null ? null : _mapper.toRoutine(storedRoutine);
  }

  @override
  Future<void> create(String uid, String name) async {
    _requireActiveUser(uid);
    final trimmedName = _requireName(name);
    final random = Random.secure();
    final routineIdSuffix = List.generate(
      20,
      (_) => _idCharacters[random.nextInt(_idCharacters.length)],
    ).join();
    await _local.create(
      uid: uid,
      routineId: 'routine_$routineIdSuffix',
      name: trimmedName,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<void> rename(String uid, String routineId, String name) async {
    _requireActiveUser(uid);
    _requireId(routineId);
    final trimmedName = _requireName(name);

    await _local.rename(
      uid: uid,
      routineId: routineId,
      name: trimmedName,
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
