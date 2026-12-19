import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/exercises/presentation/catalog/exercise_catalog_cubit.dart';
import '../../features/exercises/presentation/catalog/exercise_catalog_page.dart';
import '../../features/exercises/presentation/custom/custom_exercise_cubit.dart';
import '../../features/exercises/presentation/custom/custom_exercise_page.dart';
import '../../features/exercises/presentation/details/exercise_detail_placeholder_page.dart';
import 'app_route_guard.dart';
import 'ready_account_scope.dart';

GoRoute buildExerciseRoute({
  required GetIt dependencies,
  required GlobalKey<NavigatorState> rootNavigatorKey,
}) {
  return GoRoute(
    path: AppRoutes.exerciseCatalog,
    builder: (_, _) => _buildCatalogPage(dependencies: dependencies),
    routes: [
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.exerciseCreateChildPath,
        builder: (_, _) => _buildCustomExercisePage(
          dependencies: dependencies,
          mode: CustomExerciseMode.create,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.exercisePickerChildPath,
        builder: (_, state) {
          final pickerArguments = state.extra;
          final picker = switch (pickerArguments) {
            final ({Set<String> excludedExerciseIds, bool isReplacing})
            picker =>
              picker,
            _ => (excludedExerciseIds: const <String>{}, isReplacing: false),
          };
          return _buildCatalogPage(
            dependencies: dependencies,
            excludedExerciseIds: picker.excludedExerciseIds,
            isReplacing: picker.isReplacing,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.exerciseDetailsChildPath,
        builder: (_, state) => _buildExercisePage(
          dependencies: dependencies,
          mode: CustomExerciseMode.details,
          exerciseId: state.pathParameters[AppRoutes.exerciseIdParameter]!,
        ),
        routes: [
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: AppRoutes.exerciseEditChildPath,
            builder: (_, state) => _buildExercisePage(
              dependencies: dependencies,
              mode: CustomExerciseMode.edit,
              exerciseId: state.pathParameters[AppRoutes.exerciseIdParameter]!,
            ),
          ),
        ],
      ),
    ],
  );
}

Widget _buildCatalogPage({
  required GetIt dependencies,
  Set<String>? excludedExerciseIds,
  bool isReplacing = false,
}) {
  return ReadyAccountScope(
    builder: (uid) => BlocProvider(
      create: (_) {
        final catalog = dependencies<ExerciseCatalogCubit>(param1: uid);
        catalog.load();
        return catalog;
      },
      child: ExerciseCatalogPage(
        excludedExerciseIds: excludedExerciseIds,
        isReplacing: isReplacing,
      ),
    ),
  );
}

Widget _buildExercisePage({
  required GetIt dependencies,
  required CustomExerciseMode mode,
  required String exerciseId,
}) {
  if (!exerciseId.startsWith('custom_')) {
    return ExerciseDetailPlaceholderPage(exerciseId: exerciseId);
  }

  return _buildCustomExercisePage(
    dependencies: dependencies,
    mode: mode,
    exerciseId: exerciseId,
  );
}

Widget _buildCustomExercisePage({
  required GetIt dependencies,
  required CustomExerciseMode mode,
  String? exerciseId,
}) {
  return ReadyAccountScope(
    builder: (uid) => BlocProvider(
      create: (_) {
        final customExercise = dependencies<CustomExerciseCubit>(param1: uid);
        if (exerciseId != null) customExercise.load(exerciseId);
        return customExercise;
      },
      child: CustomExercisePage(mode: mode),
    ),
  );
}
