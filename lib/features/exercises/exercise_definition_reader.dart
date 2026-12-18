import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../core/services/crashlytics_service.dart';
import '../../core/services/logger_service.dart';
import 'domain/custom_exercise_repository.dart';
import 'domain/exercise_catalog_repository.dart';
import 'domain/exercise_definition.dart';

@lazySingleton
final class ExerciseDefinitionReader {
  const ExerciseDefinitionReader({
    required this._catalog,
    required this._customExercises,
  });

  final ExerciseCatalogRepository _catalog;
  final CustomExerciseRepository _customExercises;

  /// Loads built-ins once, then includes them in each custom snapshot for [uid].
  /// A catalog error is reported before custom updates begin.
  Stream<Map<String, ExerciseDefinition>> watchById({
    required String uid,
  }) async* {
    var builtInDefinitions = const <ExerciseDefinition>[];
    try {
      builtInDefinitions = await _catalog.loadAll();
    } catch (error, stack) {
      LoggerService.warning(
        'Exercise catalog read failed (${error.runtimeType}).',
      );
      unawaited(
        CrashlyticsService.recordHandledError(
          error,
          stack,
          reason: 'exercise_catalog_load_failed',
        ),
      );
      yield* Stream<Map<String, ExerciseDefinition>>.error(error, stack);
    }

    yield* _customExercises.watchAll(uid).map((customDefinitions) {
      return Map.unmodifiable({
        for (final definition in builtInDefinitions)
          definition.exerciseId: definition,
        for (final definition in customDefinitions)
          definition.exerciseId: definition,
      });
    });
  }
}
