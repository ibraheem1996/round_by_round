import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/design_system/app_icon_sizes.dart';
import '../../../shared/design_system/app_spacing.dart';
import '../../../shared/design_system/app_text_scale_limits.dart';
import '../../../shared/widgets/app_page_frame.dart';
import '../../../shared/widgets/app_toolbar_title.dart';
import '../../../shared/widgets/app_superset_badge.dart';
import '../../exercises/domain/exercise_definition.dart';
import '../domain/routine.dart';
import 'cubit/routine_details_cubit.dart';
import 'cubit/routine_details_state.dart';
import 'widgets/routine_actions.dart';
import 'widgets/routine_details_exercise_card.dart';

class RoutineDetailsPage extends StatelessWidget {
  const RoutineDetailsPage({
    required this.exerciseDefinitions,
    required this.onEdit,
    required this.onCopy,
    required this.onReturnToList,
    required this.onStart,
    super.key,
  });

  final Map<String, ExerciseDefinition> exerciseDefinitions;
  final VoidCallback onEdit;
  final ValueChanged<RoutineDraft> onCopy;
  final VoidCallback onReturnToList;
  final ValueChanged<Routine> onStart;

  Future<void> _delete({
    required BuildContext context,
    required Routine routine,
  }) async {
    final confirmed = await confirmRoutineDeletion(
      context: context,
      name: routine.name,
    );
    if (!context.mounted || confirmed != true) return;

    try {
      await context.read<RoutineDetailsCubit>().remove();
    } catch (_) {
      if (!context.mounted) return;

      final strings = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.routineDeleteFailed)));
      return;
    }
    if (context.mounted && ModalRoute.isCurrentOf(context) == true) {
      onReturnToList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final activeSourceId = watchActiveWorkoutSourceId(context);
    return Scaffold(
      body: AppPageFrame(
        maxContentWidth: 840,
        child: BlocBuilder<RoutineDetailsCubit, RoutineDetailsState>(
          builder: (context, state) {
            final colors = Theme.of(context).colorScheme;
            final routine = switch (state) {
              RoutineDetailsReady(:final routine) => routine,
              _ => null,
            };
            final isSourceLocked =
                routine != null && routine.routineId == activeSourceId;
            final exercises = routine?.exercises ?? const <PlannedExercise>[];
            final supersetColors = AppSupersetBadge.colorsFor(
              supersetIds: exercises
                  .map((exercise) => exercise.supersetId)
                  .nonNulls,
              brightness: colors.brightness,
            );
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  primary: false,
                  pinned: true,
                  leading: BackButton(onPressed: onReturnToList),
                  title: AppToolbarTitle(strings.routineDetails),
                  actions: [
                    if (routine != null)
                      RoutineActionsMenu(
                        onEdit: isSourceLocked ? null : onEdit,
                        onCopy: () =>
                            onCopy(routineCopyDraft(context, routine)),
                        onDelete: isSourceLocked
                            ? null
                            : () => _delete(context: context, routine: routine),
                      ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sectionGap,
                    ),
                    child: state.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator.adaptive(),
                      ),
                      unavailable: () => Text(strings.routineUnavailable),
                      loadFailed: () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(strings.routineLoadFailed),
                          TextButton(
                            onPressed: context.read<RoutineDetailsCubit>().load,
                            child: Text(strings.routineRetry),
                          ),
                        ],
                      ),
                      ready: (routine) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.compactItemGap,
                        children: [
                          Text(
                            routine.name,
                            style: context.appTypography.routeHeaderTitle,
                          ),
                          Wrap(
                            spacing: AppSpacing.relatedItemGap,
                            runSpacing: AppSpacing.compactItemGap,
                            children: [
                              Text(
                                strings.routineExerciseCount(exercises.length),
                                style: context.appTypography.supportingBody,
                              ),
                              Text(
                                strings.routineSetCount(
                                  exercises.fold(
                                    0,
                                    (count, exercise) =>
                                        count + exercise.sets.length,
                                  ),
                                ),
                                style: context.appTypography.supportingBody,
                              ),
                            ],
                          ),
                          FilledButton.icon(
                            onPressed: () => onStart(routine),
                            icon: const Icon(Icons.play_arrow),
                            label: Text(strings.workoutStartRoutine),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (routine != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.relatedItemGap,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OverflowBar(
                            alignment: MainAxisAlignment.spaceBetween,
                            overflowAlignment: OverflowBarAlignment.start,
                            spacing: AppSpacing.relatedItemGap,
                            children: [
                              Text(
                                strings.routineExercisesTitle,
                                style: context.appTypography.routineCardTitle,
                              ),
                              MediaQuery.withClampedTextScaling(
                                maxScaleFactor:
                                    AppTextScaleLimits.compactButton,
                                child: TextButton.icon(
                                  onPressed: isSourceLocked ? null : onEdit,
                                  icon: Icon(
                                    Icons.edit_outlined,
                                    size: AppIconSizes.compactControl(context),
                                    applyTextScaling: false,
                                  ),
                                  label: Text(strings.routineEdit),
                                ),
                              ),
                            ],
                          ),
                          if (isSourceLocked)
                            Text(strings.routineLockedByWorkout),
                          if (exercises.isEmpty)
                            Text(
                              strings.routineExercisesEmpty,
                              style: context.appTypography.supportingBody,
                            ),
                        ],
                      ),
                    ),
                  ),
                SliverList.builder(
                  itemCount: exercises.length,
                  itemBuilder: (context, index) {
                    final exercise = exercises[index];
                    return RoutineDetailsExerciseCard(
                      key: ValueKey(exercise.exerciseId),
                      exercise: exercise,
                      definition: exerciseDefinitions[exercise.exerciseId],
                      supersetColor: supersetColors[exercise.supersetId],
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
