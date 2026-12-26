import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../features/exercises/domain/exercise_definition.dart';
import '../features/routines/presentation/cubit/routine_editor_state.dart';
import '../features/routines/presentation/routine_list_section.dart';
import '../features/workouts/presentation/cubit/active_workout_cubit.dart';
import '../features/workouts/presentation/widgets/workout_start_card.dart';
import '../l10n/app_localizations.dart';
import '../shared/widgets/app_page_frame.dart';
import '../shared/widgets/app_toolbar_title.dart';
import 'start_workout.dart';
import 'startup/app_entry_cubit.dart';
import 'startup/app_entry_state.dart';

class WorkoutStartPage extends StatelessWidget {
  const WorkoutStartPage({
    required this.exerciseDefinitions,
    required this.onCreate,
    required this.onOpenWorkout,
    required this.onOpen,
    required this.onEdit,
    required this.onCopy,
    super.key,
  });

  final Map<String, ExerciseDefinition> exerciseDefinitions;
  final VoidCallback onCreate;
  final VoidCallback onOpenWorkout;
  final ValueChanged<String> onOpen;
  final ValueChanged<String> onEdit;
  final ValueChanged<RoutineDraft> onCopy;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final entry = context.watch<AppEntryCubit>().state;
    return Scaffold(
      body: AppPageFrame(
        maxContentWidth: 840,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              primary: false,
              pinned: true,
              automaticallyImplyLeading: false,
              title: AppToolbarTitle(strings.workoutStartTitle),
            ),
            if (entry is EntryReady &&
                entry.uid == context.read<ActiveWorkoutCubit>().uid)
              SliverToBoxAdapter(
                child: WorkoutStartCard(
                  onStart: () => startWorkout(
                    context: context,
                    onOpenWorkout: onOpenWorkout,
                  ),
                ),
              ),
            RoutineListSection(
              exerciseDefinitions: exerciseDefinitions,
              onCreate: onCreate,
              onOpen: onOpen,
              onStart: (routine) => startWorkout(
                context: context,
                onOpenWorkout: onOpenWorkout,
                routine: routine,
              ),
              onEdit: onEdit,
              onCopy: onCopy,
            ),
          ],
        ),
      ),
    );
  }
}
