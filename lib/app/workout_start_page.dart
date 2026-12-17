import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/exercises/domain/exercise_definition.dart';
import '../features/routines/presentation/cubit/routine_editor_state.dart';
import '../features/routines/presentation/routine_list_section.dart';
import '../l10n/app_localizations.dart';
import '../shared/design_system/app_spacing.dart';
import '../shared/widgets/app_page_frame.dart';
import 'navigation/app_route_guard.dart';
import 'theme/app_typography.dart';

class WorkoutStartPage extends StatelessWidget {
  const WorkoutStartPage({
    required this.exerciseDefinitions,
    required this.onCreate,
    required this.onOpen,
    required this.onEdit,
    required this.onCopy,
    super.key,
  });

  final Map<String, ExerciseDefinition> exerciseDefinitions;
  final VoidCallback onCreate;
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
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sectionGap),
                child: Column(
                  children: [
                    Row(
                      children: [
                        BackButton(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.home);
                            }
                          },
                        ),
                        Expanded(
                          child: Text(
                            strings.workoutStartTitle,
                            style: context.appTypography.routeHeaderTitle,
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                  ],
                ),
              ),
            ),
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
