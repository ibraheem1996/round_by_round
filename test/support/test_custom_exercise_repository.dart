import 'dart:async';

import 'package:round_by_round/features/exercises/domain/custom_exercise_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';

final class TestCustomExerciseRepository implements CustomExerciseRepository {
  final _byAccount = <String, Map<String, ExerciseDefinition>>{};
  final _changes = StreamController<String>.broadcast();
  int _nextId = 0;
  bool failSave = false;

  Iterable<ExerciseDefinition> _definitions(String uid) =>
      _byAccount[uid]?.values ?? const [];

  @override
  String newId(String uid) => 'custom_${_nextId++}';

  @override
  Stream<List<ExerciseDefinition>> watchAll(String uid) => Stream.multi((sink) {
    final subscription = _changes.stream
        .where((id) => id == uid)
        .listen((_) => sink.add(_definitions(uid).toList()));
    sink.onCancel = subscription.cancel;
    sink.add(_definitions(uid).toList());
  });

  @override
  Stream<ExerciseDefinition?> watch(String uid, String exerciseId) =>
      watchAll(uid).map(
        (items) =>
            items.where((item) => item.exerciseId == exerciseId).firstOrNull,
      );

  @override
  Future<void> save(
    String uid,
    ExerciseDefinition exercise, {
    required bool create,
  }) async {
    if (failSave) throw StateError('Local write failed');
    (_byAccount[uid] ??= {})[exercise.exerciseId] = exercise;
    _changes.add(uid);
  }

  @override
  Future<void> remove(String uid, String exerciseId) async {
    _byAccount[uid]?.remove(exerciseId);
    _changes.add(uid);
  }
}
