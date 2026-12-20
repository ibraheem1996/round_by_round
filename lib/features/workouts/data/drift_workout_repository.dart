import 'dart:math';

import 'package:injectable/injectable.dart';

import '../../authentication/auth_gateway.dart';
import '../domain/workout_repository.dart';
import '../domain/workout_session.dart';
import 'workout_local_data_source.dart';

@LazySingleton(as: WorkoutRepository)
class DriftWorkoutRepository implements WorkoutRepository {
  DriftWorkoutRepository(this._local, this._auth);

  final WorkoutLocalDataSource _local;
  final AuthGateway _auth;

  static const _idCharacters =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

  @override
  Future<WorkoutSession?> findActive(String uid) async {
    _requireActiveUser(uid);
    final session = await _local.findActive(uid);
    _requireActiveUser(uid);
    return session;
  }

  @override
  Future<({WorkoutSession session, bool created})> start({
    required String uid,
    required String name,
    required DateTime startedAt,
  }) async {
    _requireActiveUser(uid);
    final trimmedName = _requireName(name);
    final random = Random.secure();
    final suffix = List.generate(
      20,
      (_) => _idCharacters[random.nextInt(_idCharacters.length)],
    ).join();
    final session = WorkoutSession(
      id: 'workout_$suffix',
      name: trimmedName,
      status: WorkoutStatus.active,
      startedAt: startedAt,
      timerStartedAt: startedAt,
    );
    return _local.start(
      uid: uid,
      session: session,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<WorkoutSession> rename({
    required String uid,
    required String workoutId,
    required String name,
  }) {
    _requireActiveUser(uid);
    final trimmedName = _requireName(name);
    return _local.rename(
      uid: uid,
      workoutId: workoutId,
      name: trimmedName,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<WorkoutSession> updateTimer({
    required String uid,
    required String workoutId,
    required DateTime timerStartedAt,
  }) {
    _requireActiveUser(uid);

    return _local.updateTimer(
      uid: uid,
      workoutId: workoutId,
      timerStartedAt: timerStartedAt,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<void> discard({required String uid, required String workoutId}) {
    _requireActiveUser(uid);
    return _local.discard(
      uid: uid,
      workoutId: workoutId,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  void _requireActiveUser(String uid) {
    if (_auth.currentUserId != uid) throw StateError('Account changed');
  }

  String _requireName(String name) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) throw ArgumentError('Workout name is required');
    return trimmedName;
  }
}
