import 'package:material_ui/material_ui.dart';

import '../features/exercises/domain/exercise_definition.dart';
import '../features/routines/presentation/cubit/routine_editor_state.dart';
import '../features/routines/presentation/routine_list_section.dart';
import '../features/workouts/presentation/widgets/workout_start_card.dart';
import '../l10n/app_localizations.dart';
import '../shared/widgets/app_page_frame.dart';
import '../shared/widgets/app_toolbar_title.dart';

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
            SliverToBoxAdapter(child: WorkoutStartCard(onOpen: onOpenWorkout)),
            RoutineListSection(
              exerciseDefinitions: exerciseDefinitions,
              onCreate: onCreate,
              onOpen: onOpen,
              onEdit: onEdit,
              onCopy: onCopy,
            ),
          ],
        ),
      ),
    );
  }
}
