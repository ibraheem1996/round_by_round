import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_value.dart';
import '../../../../shared/widgets/app_swipe_action_row.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../../exercises/set_field_formatting.dart';
import '../../domain/workout_session_exercise.dart';
import '../../domain/workout_set.dart';

class WorkoutSetsSection extends StatelessWidget {
  const WorkoutSetsSection({
    required this.exercise,
    required this.canEdit,
    required this.onAddSet,
    required this.onRemoveSet,
    super.key,
  });

  final WorkoutSessionExercise exercise;
  final bool canEdit;
  final VoidCallback onAddSet;
  final ValueChanged<String> onRemoveSet;

  static const _completionSize = 44.0;
  static const _numberWidth = 44.0;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final trackingType = exercise.trackingType;
    final locale = Localizations.localeOf(context).toString();
    final numbers = NumberFormat.decimalPattern(locale);
    final labels = [
      for (final field in trackingType.setFields)
        setFieldLabel(
          strings: strings,
          trackingType: trackingType,
          field: field,
        ),
    ];
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = AppTextScaleValue.scaleFactor(context);
        final numberWidth = _numberWidth * textScale;
        final minimumColumnWidth = 62 * textScale;
        final availableWidth =
            constraints.maxWidth - numberWidth - _completionSize;
        final reflow =
            availableWidth <
            (labels.length + 1) *
                (minimumColumnWidth + AppSpacing.compactItemGap);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.compactItemGap,
          children: [
            if (exercise.sets.isNotEmpty && !reflow)
              Row(
                spacing: AppSpacing.compactItemGap,
                children: [
                  SizedBox(
                    width: numberWidth,
                    child: Text(
                      strings.routineDetailsSetColumn,
                      style: labelStyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      strings.activeWorkoutPrevious,
                      style: labelStyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  for (final label in labels)
                    Expanded(
                      child: Text(
                        label,
                        style: labelStyle,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  const SizedBox(width: _completionSize),
                ],
              ),
            for (final (index, set) in exercise.sets.indexed)
              ClipRRect(
                key: ValueKey(set.id),
                borderRadius: BorderRadius.circular(AppRadius.textFieldRadius),
                child: AppSwipeActionRow(
                  enabled: canEdit,
                  actionExtentRatio: .24,
                  action: IconButton(
                    tooltip: strings.routineRemoveSet,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.error,
                      foregroundColor: colors.onError,
                      shape: const RoundedRectangleBorder(),
                    ),
                    onPressed: canEdit ? () => onRemoveSet(set.id) : null,
                    icon: Icon(
                      Icons.delete_outline,
                      size: AppIconSizes.compactControl(context),
                      applyTextScaling: false,
                    ),
                  ),
                  child: ColoredBox(
                    color: colors.surfaceContainer,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.compactItemGap,
                      ),
                      child: _WorkoutSetRow(
                        number: numbers.format(index + 1),
                        trackingType: trackingType,
                        set: set,
                        labels: labels,
                        reflow: reflow,
                        numberWidth: numberWidth,
                        completionSize: _completionSize,
                      ),
                    ),
                  ),
                ),
              ),
            TextButton.icon(
              onPressed: canEdit ? onAddSet : null,
              icon: const Icon(Icons.add),
              label: Text(strings.routineAddSet),
            ),
          ],
        );
      },
    );
  }
}

class _WorkoutSetRow extends StatelessWidget {
  const _WorkoutSetRow({
    required this.number,
    required this.trackingType,
    required this.set,
    required this.labels,
    required this.reflow,
    required this.numberWidth,
    required this.completionSize,
  });

  final String number;
  final ExerciseTrackingType trackingType;
  final WorkoutSet set;
  final List<String> labels;
  final bool reflow;
  final double numberWidth;
  final double completionSize;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final numberCell = SizedBox(
      width: numberWidth,
      child: Text(
        number,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleSmall,
      ),
    );
    final previousCell = Text(
      '—',
      textAlign: TextAlign.center,
      style: labelStyle,
    );
    final completionColor = colors.onSurfaceVariant.withValues(alpha: 0.55);
    final completion = SizedBox(
      width: completionSize,
      height: completionSize,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: completionColor, width: 1.5),
            borderRadius: BorderRadius.circular(AppRadius.textFieldRadius),
          ),
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(
              Icons.check,
              color: completionColor,
              size: AppIconSizes.buttonAction(context),
              applyTextScaling: false,
            ),
          ),
        ),
      ),
    );
    final valueCells = [
      for (final (index, field) in trackingType.setFields.indexed)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.compactItemGap,
            children: [
              if (reflow)
                Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: labelStyle,
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(
                    AppRadius.textFieldRadius,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.relatedItemGap,
                    horizontal: AppSpacing.compactItemGap,
                  ),
                  child: Text(
                    formatSetValue(
                      field: field,
                      trackingType: trackingType,
                      value: switch (field) {
                        PlannedSetField.weightKg => set.weightKg,
                        PlannedSetField.reps => set.reps,
                        PlannedSetField.durationSeconds => set.durationSeconds,
                        PlannedSetField.distanceMeters => set.distanceMeters,
                      },
                      locale: locale,
                    ),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ),
            ],
          ),
        ),
    ];
    return Column(
      spacing: AppSpacing.compactItemGap,
      children: [
        Row(
          spacing: AppSpacing.compactItemGap,
          children: [
            numberCell,
            Expanded(
              child: reflow
                  ? Column(
                      children: [
                        Text(
                          strings.activeWorkoutPrevious,
                          style: labelStyle,
                          textAlign: TextAlign.center,
                        ),
                        previousCell,
                      ],
                    )
                  : previousCell,
            ),
            if (!reflow) ...valueCells,
            completion,
          ],
        ),
        if (reflow)
          Row(
            spacing: AppSpacing.compactItemGap,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: valueCells,
          ),
      ],
    );
  }
}
