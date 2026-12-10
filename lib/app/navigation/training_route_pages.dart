import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../features/exercises/presentation/catalog/exercise_catalog_cubit.dart';
import '../../features/routines/presentation/cubit/routine_editor_cubit.dart';
import '../../features/routines/presentation/cubit/routine_list_cubit.dart';
import '../../features/routines/presentation/routine_editor_page.dart';
import '../routine_exercise_names.dart';
import '../workout_start_page.dart';
import 'ready_account_scope.dart';

Widget buildWorkoutStartPage({
  required GetIt dependencies,
  required VoidCallback onCreate,
  required ValueChanged<String> onEdit,
}) {
  return ReadyAccountScope(
    builder: (uid) => BlocProvider(
      create: (_) {
        final routineList = dependencies<RoutineListCubit>(param1: uid);
        routineList.load();
        return routineList;
      },
      child: _provideRoutineExerciseNames(
        dependencies: dependencies,
        uid: uid,
        builder: (exerciseNames) => WorkoutStartPage(
          exerciseNames: exerciseNames,
          onCreate: onCreate,
          onEdit: onEdit,
        ),
      ),
    ),
  );
}

Widget buildRoutineEditorPage({
  required GetIt dependencies,
  required Future<String?> Function(Set<String> excludedExerciseIds)
  onPickExercise,
  String? routineId,
}) {
  return ReadyAccountScope(
    builder: (uid) => BlocProvider(
      create: (_) {
        final routineEditor = dependencies<RoutineEditorCubit>(
          param1: uid,
          param2: routineId,
        );
        routineEditor.load();
        return routineEditor;
      },
      child: _provideRoutineExerciseNames(
        dependencies: dependencies,
        uid: uid,
        builder: (exerciseNames) => RoutineEditorPage(
          exerciseNames: exerciseNames,
          onPickExercise: onPickExercise,
        ),
      ),
    ),
  );
}

Widget _provideRoutineExerciseNames({
  required GetIt dependencies,
  required String uid,
  required Widget Function(Map<String, String> exerciseNames) builder,
}) {
  return BlocProvider(
    create: (_) {
      final catalog = dependencies<ExerciseCatalogCubit>(param1: uid);
      catalog.load();
      return catalog;
    },
    child: RoutineExerciseNames(builder: builder),
  );
}
