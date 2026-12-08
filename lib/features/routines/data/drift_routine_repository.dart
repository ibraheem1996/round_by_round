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
    await for (final rows in _local.watchAll(uid)) {
      _requireActiveUser(uid);
      yield rows.map(_mapper.toRoutine).toList(growable: false);
    }
  }

  @override
  Future<Routine?> get(String uid, String routineId) async {
    _requireActiveUser(uid);
    if (!_mapper.isValidId(routineId)) return null;

    final row = await _local.get(uid, routineId);
    _requireActiveUser(uid);
    return row == null ? null : _mapper.toRoutine(row);
  }

  @override
  Future<void> create(String uid, String name) async {
    _requireActiveUser(uid);
    final trimmedName = _requireName(name);
    final random = Random.secure();
    final suffix = List.generate(
      20,
      (_) => _idCharacters[random.nextInt(_idCharacters.length)],
    ).join();
    await _local.create(
      uid,
      'routine_$suffix',
      trimmedName,
      () => _requireActiveUser(uid),
    );
  }

  @override
  Future<void> rename(String uid, String routineId, String name) async {
    _requireActiveUser(uid);
    _requireId(routineId);
    await _local.rename(
      uid,
      routineId,
      _requireName(name),
      () => _requireActiveUser(uid),
    );
  }

  @override
  Future<void> remove(String uid, String routineId) async {
    _requireActiveUser(uid);
    _requireId(routineId);
    await _local.remove(uid, routineId, () => _requireActiveUser(uid));
  }

  void _requireActiveUser(String uid) {
    if (_auth.currentUserId != uid) throw StateError('Account changed');
  }

  void _requireId(String id) {
    if (!_mapper.isValidId(id)) throw ArgumentError('Invalid routine ID');
  }

  String _requireName(String name) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) throw ArgumentError('Routine name is required');
    return trimmedName;
  }
}
