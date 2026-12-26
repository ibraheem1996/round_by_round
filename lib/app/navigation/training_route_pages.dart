import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/exercises/exercise_definition_reader.dart';
import '../../features/routines/domain/routine.dart';
import '../../features/routines/presentation/cubit/routine_details_cubit.dart';
import '../../features/routines/presentation/cubit/routine_editor_cubit.dart';
import '../../features/routines/presentation/cubit/routine_editor_state.dart';
import '../../features/routines/presentation/cubit/routine_list_cubit.dart';
import '../../features/routines/presentation/routine_details_page.dart';
import '../../features/routines/presentation/routine_editor_page.dart';
import '../../features/routines/presentation/routine_exercise_definitions.dart';
import '../workout_start_page.dart';
import 'app_route_guard.dart';
import 'ready_account_scope.dart';

Widget buildWorkoutStartPage({
  required GetIt dependencies,
  required VoidCallback onCreate,
  required VoidCallback onOpenWorkout,
  required ValueChanged<String> onOpen,
  required ValueChanged<String> onEdit,
  required ValueChanged<RoutineDraft> onCopy,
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
          onOpenWorkout: onOpenWorkout,
          onOpen: onOpen,
          onEdit: onEdit,
          onCopy: onCopy,
        ),
      ),
    ),
  );
}

Widget buildRoutineEditorPage({
  required BuildContext context,
  required GetIt dependencies,
  String? routineId,
  RoutineDraft? initialDraft,
}) {
  return ReadyAccountScope(
    builder: (uid) => BlocProvider(
      create: (_) {
        final routineEditor = dependencies<RoutineEditorCubit>(
          param1: uid,
          param2: routineId,
        );
        if (initialDraft == null) {
          routineEditor.load();
        } else {
          routineEditor.initializeCopy(initialDraft);
        }
        return routineEditor;
      },
      child: RoutineExerciseDefinitions(
        reader: dependencies<ExerciseDefinitionReader>(),
        uid: uid,
        builder: (exerciseDefinitions) => RoutineEditorPage(
          exerciseDefinitions: exerciseDefinitions,
          onPickExercise:
              ({required excludedExerciseIds, required isReplacing}) {
                return context.push<List<String>>(
                  AppRoutes.exercisePicker,
                  extra: (
                    excludedExerciseIds: excludedExerciseIds,
                    isReplacing: isReplacing,
                  ),
                );
              },
        ),
      ),
    ),
  );
}

Widget buildRoutineDetailsPage({
  required GetIt dependencies,
  required String routineId,
  required VoidCallback onEdit,
  required ValueChanged<RoutineDraft> onCopy,
  required VoidCallback onReturnToList,
  required ValueChanged<Routine> onStart,
}) {
  return ReadyAccountScope(
    builder: (uid) => BlocProvider(
      create: (_) {
        final details = dependencies<RoutineDetailsCubit>(
          param1: uid,
          param2: routineId,
        );
        details.load();
        return details;
      },
      child: RoutineExerciseDefinitions(
        reader: dependencies<ExerciseDefinitionReader>(),
        uid: uid,
        builder: (exerciseDefinitions) => RoutineDetailsPage(
          exerciseDefinitions: exerciseDefinitions,
          onEdit: onEdit,
          onCopy: onCopy,
          onReturnToList: onReturnToList,
          onStart: onStart,
        ),
      ),
    ),
  );
}
