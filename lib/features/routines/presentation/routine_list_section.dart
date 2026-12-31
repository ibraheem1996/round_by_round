import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/design_system/app_icon_sizes.dart';
import '../../../shared/design_system/app_spacing.dart';
import '../../../shared/design_system/app_text_scale_limits.dart';
import '../../exercises/domain/exercise_definition.dart';
import '../domain/routine.dart';
import 'cubit/routine_list_cubit.dart';
import 'cubit/routine_list_state.dart';
import 'widgets/routine_actions.dart';
import 'widgets/routine_card.dart';

class RoutineListSection extends StatelessWidget {
  const RoutineListSection({
    required this.exerciseDefinitions,
    required this.onCreate,
    required this.onOpen,
    required this.onStart,
    required this.onEdit,
    required this.onCopy,
    super.key,
  });

  final Map<String, ExerciseDefinition> exerciseDefinitions;
  final VoidCallback onCreate;
  final ValueChanged<String> onOpen;
  final ValueChanged<Routine> onStart;
  final ValueChanged<String> onEdit;
  final ValueChanged<RoutineDraft> onCopy;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final activeSourceId = watchActiveWorkoutSourceId(context);
    return BlocConsumer<RoutineListCubit, RoutineListState>(
      listenWhen: (previous, current) =>
          current is RoutineListReady &&
          current.deleteFailed &&
          (previous is! RoutineListReady || !previous.deleteFailed),
      listener: (context, _) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.routineDeleteFailed)));
      },
      builder: (context, state) {
        final count = state is RoutineListReady ? state.routines.length : 0;
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sectionGap),
                child: OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  overflowAlignment: OverflowBarAlignment.start,
                  spacing: AppSpacing.relatedItemGap,
                  overflowSpacing: AppSpacing.relatedItemGap,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.routinesTitle,
                          style: context.appTypography.routineSectionTitle,
                        ),
                        if (count > 0)
                          Text(
                            strings.routineCount(count),
                            style: context.appTypography.supportingBody,
                          ),
                      ],
                    ),
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: AppTextScaleLimits.compactButton,
                      child: FilledButton.tonalIcon(
                        onPressed: onCreate,
                        style: FilledButton.styleFrom(
                          foregroundColor: Theme.of(context)
                              .colorScheme
                              .onSurface,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainer,
                        ),
                        icon: Icon(
                          Icons.add,
                          size: AppIconSizes.compactControl(context),
                          applyTextScaling: false,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        label: Text(strings.routineCreate),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            state.map<Widget>(
              loading: (_) => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator.adaptive()),
              ),
              loadFailed: (_) => SliverToBoxAdapter(
                child: Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.routineListLoadFailed,
                        style: context.appTypography.supportingBody,
                      ),
                      TextButton(
                        onPressed: context.read<RoutineListCubit>().load,
                        child: Text(strings.routineRetry),
                      ),
                    ],
                  ),
                ),
              ),
              ready: (readyState) {
                final routines = readyState.routines;
                if (routines.isEmpty) {
                  return const SliverToBoxAdapter(child: _EmptyRoutines());
                }

                final deletingId = readyState.deletingId;
                return SliverList.separated(
                  itemCount: routines.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.relatedItemGap),
                  itemBuilder: (context, index) {
                    final routine = routines[index];
                    final isSourceLocked = routine.routineId == activeSourceId;
                    return RoutineCard(
                      key: ValueKey(routine.routineId),
                      routine: routine,
                      exerciseDefinitions: exerciseDefinitions,
                      onOpen: () => onOpen(routine.routineId),
                      onStart: () => onStart(routine),
                      onCopy: () => onCopy(routineCopyDraft(context, routine)),
                      onEdit: isSourceLocked
                          ? null
                          : () => onEdit(routine.routineId),
                      onDelete: !isSourceLocked && deletingId == null
                          ? () => _confirmDelete(
                              context: context,
                              routine: routine,
                            )
                          : null,
                      deleting: deletingId == routine.routineId,
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete({
    required BuildContext context,
    required Routine routine,
  }) async {
    final confirmed = await confirmRoutineDeletion(
      context: context,
      name: routine.name,
    );
    if (!context.mounted || confirmed != true) return;
    await context.read<RoutineListCubit>().remove(routine.routineId);
  }
}

class _EmptyRoutines extends StatelessWidget {
  const _EmptyRoutines();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sectionGap),
        child: Column(
          spacing: AppSpacing.relatedItemGap,
          children: [
            Icon(
              Icons.fitness_center,
              color: Theme.of(context).colorScheme.primary,
            ),
            Text(
              strings.routineEmpty,
              textAlign: TextAlign.center,
              style: context.appTypography.routineCardTitle,
            ),
            Text(
              strings.routineEmptyHint,
              textAlign: TextAlign.center,
              style: context.appTypography.supportingBody,
            ),
          ],
        ),
      ),
    );
  }
}
