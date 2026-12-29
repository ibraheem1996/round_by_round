import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/routines/presentation/cubit/routine_editor_state.dart';
import '../../features/workouts/domain/workout_finish.dart';
import '../../features/workouts/presentation/active_workout_page.dart';
import '../../features/workouts/presentation/workout_finish_page.dart';
import '../start_workout.dart';
import 'app_route_guard.dart';
import 'training_route_pages.dart';

GoRoute buildTrainingRoute({
  required GetIt dependencies,
  required GlobalKey<NavigatorState> rootNavigatorKey,
}) {
  return GoRoute(
    path: AppRoutes.training,
    builder: (context, _) => buildWorkoutStartPage(
      dependencies: dependencies,
      onCreate: () => context.push(AppRoutes.routineCreate),
      onOpenWorkout: () => openActiveWorkout(GoRouter.of(context)),
      onOpen: (routineId) => context.push(AppRoutes.routineDetails(routineId)),
      onEdit: (routineId) => context.push(AppRoutes.routineEdit(routineId)),
      onCopy: (draft) => context.push(AppRoutes.routineCreate, extra: draft),
    ),
    routes: [
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.activeWorkoutChildPath,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: ActiveWorkoutPage(
            onFinish: (workout) =>
                context.push(AppRoutes.workoutFinish, extra: workout),
            onPickExercise:
                ({required excludedExerciseIds, required isReplacing}) =>
                    context.push<List<String>>(
                      AppRoutes.exercisePicker,
                      extra: (
                        excludedExerciseIds: excludedExerciseIds,
                        isReplacing: isReplacing,
                      ),
                    ),
            onClose: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.training);
              }
            },
          ),
          transitionsBuilder: (_, animation, _, child) {
            return SlideTransition(
              position: animation.drive(
                Tween(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeInOut)),
              ),
              child: child,
            );
          },
        ),
        routes: [
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: AppRoutes.workoutFinishChildPath,
            redirect: (_, state) => state.extra is WorkoutFinishReady
                ? null
                : AppRoutes.activeWorkout,
            builder: (context, state) => WorkoutFinishPage(
              workout: state.extra as WorkoutFinishReady,
              onWorkoutClosed: () => context.go(AppRoutes.training),
            ),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.routineCreateChildPath,
        builder: (context, state) => buildRoutineEditorPage(
          context: context,
          dependencies: dependencies,
          initialDraft: state.extra as RoutineDraft?,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.routineEditChildPath,
        builder: (context, state) => buildRoutineEditorPage(
          context: context,
          dependencies: dependencies,
          routineId: state.pathParameters[AppRoutes.routineIdParameter],
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.routineDetailsChildPath,
        builder: (context, state) {
          final routineId = state.pathParameters[AppRoutes.routineIdParameter]!;
          return buildRoutineDetailsPage(
            dependencies: dependencies,
            routineId: routineId,
            onEdit: () => context.push(AppRoutes.routineEdit(routineId)),
            onCopy: (draft) =>
                context.push(AppRoutes.routineCreate, extra: draft),
            onStart: (routine) => startWorkout(
              context: context,
              onOpenWorkout: () => openActiveWorkout(GoRouter.of(context)),
              routine: routine,
            ),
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

void openActiveWorkout(GoRouter router) {
  if (router.routeInformationProvider.value.uri.path ==
          AppRoutes.activeWorkout ||
      router.routerDelegate.currentConfiguration.lastOrNull?.route.path ==
          AppRoutes.activeWorkoutChildPath) {
    return;
  }
  router.push(AppRoutes.activeWorkout);
}
