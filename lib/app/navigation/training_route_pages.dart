import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../features/exercises/exercise_definition_reader.dart';
import '../../features/routines/presentation/cubit/routine_editor_cubit.dart';
import '../../features/routines/presentation/cubit/routine_list_cubit.dart';
import '../../features/routines/presentation/routine_editor_page.dart';
import '../../features/routines/presentation/routine_exercise_definitions.dart';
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
      child: RoutineExerciseDefinitions(
        reader: dependencies<ExerciseDefinitionReader>(),
        uid: uid,
        builder: (exerciseDefinitions) => WorkoutStartPage(
          exerciseDefinitions: exerciseDefinitions,
          onCreate: onCreate,
          onEdit: onEdit,
        ),
      ),
    ),
  );
}

Widget buildRoutineEditorPage({
  required GetIt dependencies,
  required Future<List<String>?> Function({
    required Set<String> excludedExerciseIds,
    required bool isReplacing,
  })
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
      child: RoutineExerciseDefinitions(
        reader: dependencies<ExerciseDefinitionReader>(),
        uid: uid,
        builder: (exerciseDefinitions) => RoutineEditorPage(
          exerciseDefinitions: exerciseDefinitions,
          onPickExercise: onPickExercise,
        ),
      ),
    ),
  );
}
