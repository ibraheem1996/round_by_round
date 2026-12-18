import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/design_system/app_spacing.dart';
import '../exercise_catalog_cubit.dart';
import '../exercise_catalog_labels.dart';
import 'exercise_catalog_card.dart';

import '../../../domain/exercise_definition.dart';

class ExerciseCatalogResults extends StatelessWidget {
  const ExerciseCatalogResults({
    required this.state,
    required this.onRetry,
    required this.onExercisePressed,
    required this.excludedExerciseIds,
    required this.selectedExerciseIds,
    super.key,
  });

  final ExerciseCatalogState state;
  final VoidCallback onRetry;
  final ValueChanged<String> onExercisePressed;
  final Set<String> excludedExerciseIds;
  final Set<String>? selectedExerciseIds;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    if (state.loading) {
      return _fill(const CircularProgressIndicator.adaptive());
    }
    if (state.failed) {
      return _fill(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.exerciseLoadFailed),
            TextButton(onPressed: onRetry, child: Text(l.exerciseRetry)),
          ],
        ),
      );
    }

    final results = state.results;
    if (results.isEmpty) return _fill(Text(l.noMatchingExercises));

    final selectionNumbers = {
      if (selectedExerciseIds case final ids?)
        for (final (index, exerciseId) in ids.indexed) exerciseId: index + 1,
    };

    return SliverList.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final exercise = results[index];
        final group = exercise.group;
        final isAlreadyAdded = excludedExerciseIds.contains(
          exercise.exerciseId,
        );
        final startsGroup =
            state.grouped &&
            exercise.source == ExerciseSource.builtIn &&
            (index == 0 ||
                results[index - 1].source != exercise.source ||
                results[index - 1].group != group);

        return Column(
          key: ValueKey(exercise.exerciseId),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (startsGroup)
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.sectionGap,
                  bottom: AppSpacing.relatedItemGap,
                ),
                child: Text(
                  groupLabel(l, group),
                  style: context.appTypography.catalogSectionTitle,
                ),
              ),
            ExerciseCatalogCard(
              exercise: exercise,
              isAlreadyAdded: isAlreadyAdded,
              selectionNumber: selectionNumbers[exercise.exerciseId],
              showChevron: selectedExerciseIds == null,
              onTap: isAlreadyAdded
                  ? null
                  : () => onExercisePressed(exercise.exerciseId),
            ),
          ],
        );
      },
    );
  }

  Widget _fill(Widget child) =>
      SliverFillRemaining(hasScrollBody: false, child: Center(child: child));
}
