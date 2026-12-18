import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/routines/presentation/cubit/routine_editor_state.dart';
import 'app_route_guard.dart';
import 'training_route_pages.dart';

GoRoute buildTrainingRoute({required GetIt dependencies}) {
  return GoRoute(
    path: AppRoutes.training,
    builder: (context, _) => buildWorkoutStartPage(
      dependencies: dependencies,
      onCreate: () => context.pushNamed('routine-create'),
      onOpen: (routineId) => context.pushNamed(
        'routine-details',
        pathParameters: {'routineId': routineId},
      ),
      onEdit: (routineId) =>
          _editRoutine(context: context, routineId: routineId),
      onCopy: (draft) => context.pushNamed('routine-create', extra: draft),
    ),
    routes: [
      GoRoute(
        name: 'routine-create',
        path: 'routines/new',
        builder: (context, state) => buildRoutineEditorPage(
          context: context,
          dependencies: dependencies,
          initialDraft: state.extra as RoutineDraft?,
        ),
      ),
      GoRoute(
        name: 'routine-edit',
        path: 'routines/:routineId/edit',
        builder: (context, state) => buildRoutineEditorPage(
          context: context,
          dependencies: dependencies,
          routineId: state.pathParameters['routineId'],
        ),
      ),
      GoRoute(
        name: 'routine-details',
        path: 'routines/:routineId',
        builder: (context, state) {
          final routineId = state.pathParameters['routineId']!;
          return buildRoutineDetailsPage(
            dependencies: dependencies,
            routineId: routineId,
            onEdit: () => _editRoutine(context: context, routineId: routineId),
            onCopy: (draft) =>
                context.pushNamed('routine-create', extra: draft),
            onReturnToList: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.training);
              }
            },
          );
        },
      ),
    ],
  );
}

void _editRoutine({required BuildContext context, required String routineId}) {
  context.pushNamed('routine-edit', pathParameters: {'routineId': routineId});
}
