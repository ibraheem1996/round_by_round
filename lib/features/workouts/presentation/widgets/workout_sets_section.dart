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
import 'workout_set_value_field.dart';

class WorkoutSetsSection extends StatelessWidget {
  const WorkoutSetsSection({
    required this.exercise,
    required this.canEdit,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onEditValue,
    required this.onToggleCompletion,
    super.key,
  });

  final WorkoutSessionExercise exercise;
  final bool canEdit;
  final VoidCallback onAddSet;
  final ValueChanged<String> onRemoveSet;
  final void Function({required WorkoutSet set, required PlannedSetField field})
  onEditValue;
  final ValueChanged<String> onToggleCompletion;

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
                    color: set.isCompleted && set.isValidFor(trackingType)
                        ? Color.alphaBlend(
                            colors.tertiary.withValues(
                              alpha: theme.brightness == Brightness.dark
                                  ? 0.14
                                  : 0.10,
                            ),
                            colors.surfaceContainer,
                          )
                        : colors.surfaceContainer,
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
                        canEdit: canEdit,
                        onEditValue: (field) =>
                            onEditValue(set: set, field: field),
                        onToggleCompletion: () => onToggleCompletion(set.id),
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

class _WorkoutSetRow extends StatefulWidget {
  const _WorkoutSetRow({
    required this.number,
    required this.trackingType,
    required this.set,
    required this.labels,
    required this.reflow,
    required this.numberWidth,
    required this.completionSize,
    required this.canEdit,
    required this.onEditValue,
    required this.onToggleCompletion,
  });

  final String number;
  final ExerciseTrackingType trackingType;
  final WorkoutSet set;
  final List<String> labels;
  final bool reflow;
  final double numberWidth;
  final double completionSize;

  final bool canEdit;
  final ValueChanged<PlannedSetField> onEditValue;
  final VoidCallback onToggleCompletion;

  @override
  State<_WorkoutSetRow> createState() => _WorkoutSetRowState();
}

class _WorkoutSetRowState extends State<_WorkoutSetRow> {
  bool _attemptedCompletion = false;

  @override
  void didUpdateWidget(covariant _WorkoutSetRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.set.isValidFor(widget.trackingType)) {
      _attemptedCompletion = false;
    }
  }

  void _toggleCompletion() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!widget.set.isCompleted &&
        !widget.set.isValidFor(widget.trackingType)) {
      setState(() => _attemptedCompletion = true);
      return;
    }
    setState(() => _attemptedCompletion = false);
    widget.onToggleCompletion();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final set = widget.set;
    final trackingType = widget.trackingType;
    final isValid = set.isValidFor(trackingType);
    final showWarning = !isValid && (set.isCompleted || _attemptedCompletion);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final numberCell = SizedBox(
      width: widget.numberWidth,
      child: Text(
        widget.number,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleSmall,
      ),
    );
    final previousCell = Text(
      '—',
      textAlign: TextAlign.center,
      style: labelStyle,
    );
    final completionColor = set.isCompleted
        ? colors.tertiary
        : colors.onSurfaceVariant.withValues(alpha: 0.55);
    final completion = SizedBox(
      width: widget.completionSize,
      height: widget.completionSize,
      child: IconButton(
        tooltip: set.isCompleted
            ? strings.activeWorkoutUndoCompletion
            : strings.activeWorkoutCompleteSet,
        onPressed: widget.canEdit ? _toggleCompletion : null,
        style: IconButton.styleFrom(
          foregroundColor: completionColor,
          backgroundColor: set.isCompleted
              ? completionColor.withValues(alpha: 0.14)
              : null,
          side: BorderSide(color: completionColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.textFieldRadius),
          ),
        ),
        icon: set.isCompleted
            ? Icon(
                Icons.check,
                size: AppIconSizes.buttonAction(context),
                applyTextScaling: false,
              )
            : const SizedBox.shrink(),
      ),
    );
    final valueCells = [
      for (final (index, field) in trackingType.setFields.indexed)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.compactItemGap,
            children: [
              if (widget.reflow)
                Text(
                  widget.labels[index],
                  textAlign: TextAlign.center,
                  style: labelStyle,
                ),
              WorkoutSetValueField(
                label: widget.labels[index],
                field: field,
                trackingType: trackingType,
                value: set.valueFor(field),
                onPressed: widget.canEdit
                    ? () => widget.onEditValue(field)
                    : null,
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
              child: widget.reflow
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
            if (!widget.reflow) ...valueCells,
            completion,
          ],
        ),
        if (widget.reflow)
          Row(
            spacing: AppSpacing.compactItemGap,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: valueCells,
          ),
        if (showWarning)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.relatedItemGap,
            ),
            child: Text(
              strings.activeWorkoutInvalidSet,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
