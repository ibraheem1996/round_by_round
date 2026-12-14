import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'app_route_guard.dart';
import 'training_route_pages.dart';

GoRoute buildTrainingRoute({required GetIt dependencies}) {
  return GoRoute(
    path: AppRoutes.training,
    builder: (context, _) => buildWorkoutStartPage(
      dependencies: dependencies,
      onCreate: () => context.pushNamed('routine-create'),
      onEdit: (routineId) => context.pushNamed(
        'routine-edit',
        pathParameters: {'routineId': routineId},
      ),
    ),
    routes: [
      GoRoute(
        name: 'routine-create',
        path: 'routines/new',
        builder: (context, _) => _buildRoutineEditorForRoute(
          context: context,
          dependencies: dependencies,
        ),
      ),
      GoRoute(
        name: 'routine-edit',
        path: 'routines/:routineId/edit',
        builder: (context, state) => _buildRoutineEditorForRoute(
          context: context,
          dependencies: dependencies,
          routineId: state.pathParameters['routineId'],
        ),
      ),
    ],
  );
}

Widget _buildRoutineEditorForRoute({
  required BuildContext context,
  required GetIt dependencies,
  String? routineId,
}) {
  return buildRoutineEditorPage(
    dependencies: dependencies,
    routineId: routineId,
    onPickExercise: ({required excludedExerciseIds, required isReplacing}) {
      return context.pushNamed<List<String>>(
        'exercise-picker',
        extra: (
          excludedExerciseIds: excludedExerciseIds,
          isReplacing: isReplacing,
        ),
      );
    },
  );
}
