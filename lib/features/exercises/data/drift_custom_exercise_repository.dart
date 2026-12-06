import 'dart:async';
import 'dart:math';

import 'package:injectable/injectable.dart';

import '../../../core/services/crashlytics_service.dart';
import '../../authentication/auth_gateway.dart';
import '../domain/custom_exercise_repository.dart';
import '../domain/exercise_definition.dart';
import 'custom_exercise_local_data_source.dart';
import 'custom_exercise_mapper.dart';

@LazySingleton(as: CustomExerciseRepository)
final class DriftCustomExerciseRepository implements CustomExerciseRepository {
  DriftCustomExerciseRepository(this._local, this._mapper, this._auth);

  static const _idCharacters =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

  final CustomExerciseLocalDataSource _local;
  final CustomExerciseMapper _mapper;
  final AuthGateway _auth;

  @override
  String newId(String uid) {
    _requireActiveUser(uid);
    final random = Random.secure();
    final suffix = List.generate(
      20,
      (_) => _idCharacters[random.nextInt(_idCharacters.length)],
    ).join();
    return 'custom_$suffix';
  }

  @override
  Stream<List<ExerciseDefinition>> watchAll(String uid) async* {
    _requireActiveUser(uid);
    await for (final rows in _local.watchAll(uid)) {
      _requireActiveUser(uid);
      yield _mapLocalRows(
        () => rows.map(_mapper.toDefinition).toList(growable: false),
      );
    }
  }

  @override
  Stream<ExerciseDefinition?> watch(String uid, String exerciseId) async* {
    _requireActiveUser(uid);
    await for (final row in _local.watch(uid, exerciseId)) {
      _requireActiveUser(uid);
      yield row == null ? null : _mapLocalRows(() => _mapper.toDefinition(row));
    }
  }

  @override
  Future<void> save(
    String uid,
    ExerciseDefinition exercise, {
    required bool create,
  }) async {
    _requireActiveUser(uid);
    final name = exercise.customName?.trim();
    if (exercise.source != ExerciseSource.custom ||
        !_mapper.isValidId(exercise.exerciseId) ||
        name == null ||
        name.isEmpty ||
        exercise.createdAt == null ||
        !exercise.group.trackingTypes.contains(exercise.trackingType)) {
      throw ArgumentError('Invalid custom exercise');
    }
    await _local.save(
      uid,
      exercise,
      create: create,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<void> remove(String uid, String exerciseId) async {
    _requireActiveUser(uid);
    await _local.remove(uid, exerciseId, () => _requireActiveUser(uid));
  }

  T _mapLocalRows<T>(T Function() map) {
    try {
      return map();
    } catch (error, stack) {
      unawaited(
        CrashlyticsService.recordHandledError(
          error,
          stack,
          reason: 'custom_exercise_local_row_invalid',
          oncePerProcess: true,
        ),
      );
      rethrow;
    }
  }

  void _requireActiveUser(String uid) {
    if (_auth.currentUserId != uid) throw StateError('Account changed');
  }
}
