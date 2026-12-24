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
    final trackingType = exercise.trackingType;
    final numbers = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );
    final labels = [
      for (final field in trackingType.setFields)
        setFieldLabel(
          strings: strings,
          trackingType: trackingType,
          field: field,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useStackedSets =
            constraints.maxWidth < 320 ||
            AppTextScaleValue.isLargeOrHigher(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.compactItemGap,
          children: [
            if (exercise.sets.isNotEmpty && !useStackedSets)
              _buildTableHeader(context: context, fieldLabels: labels),
            for (final (index, set) in exercise.sets.indexed)
              _WorkoutSetRow(
                key: ValueKey(set.id),
                number: numbers.format(index + 1),
                trackingType: trackingType,
                set: set,
                labels: labels,
                isStacked: useStackedSets,
                canEdit: canEdit,
                onEditValue: (field) => onEditValue(set: set, field: field),
                onToggleCompletion: () => onToggleCompletion(set.id),
                onRemove: () => onRemoveSet(set.id),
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

  Widget _buildTableHeader({
    required BuildContext context,
    required List<String> fieldLabels,
  }) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Row(
      spacing: AppSpacing.compactItemGap,
      children: [
        SizedBox(
          width: _numberWidth,
          child: Text(
            strings.routineDetailsSetColumn,
            style: labelStyle,
            textAlign: TextAlign.center,
          ),
        ),
        for (final label in [strings.activeWorkoutPrevious, ...fieldLabels])
          Expanded(
            child: Text(label, style: labelStyle, textAlign: TextAlign.center),
          ),
        const SizedBox(width: _completionSize),
      ],
    );
  }
}

class _WorkoutSetRow extends StatefulWidget {
  const _WorkoutSetRow({
    required this.number,
    required this.trackingType,
    required this.set,
    required this.labels,
    required this.isStacked,
    required this.canEdit,
    required this.onEditValue,
    required this.onToggleCompletion,
    required this.onRemove,
    super.key,
  });

  final String number;
  final ExerciseTrackingType trackingType;
  final WorkoutSet set;
  final List<String> labels;
  final bool isStacked;

  final bool canEdit;
  final ValueChanged<PlannedSetField> onEditValue;
  final VoidCallback onToggleCompletion;
  final VoidCallback onRemove;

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
    final number = Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        shape: BoxShape.circle,
      ),
      child: Text(
        widget.number,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleSmall,
      ),
    );
    final previous = Text('—', textAlign: TextAlign.center, style: labelStyle);
    final completion = _buildCompletionButton(context);
    final valueFields = [
      for (final (index, field) in trackingType.setFields.indexed)
        WorkoutSetValueField(
          label: widget.labels[index],
          field: field,
          trackingType: trackingType,
          value: set.valueFor(field),
          onPressed: widget.canEdit ? () => widget.onEditValue(field) : null,
        ),
    ];
    final background = set.isCompleted && isValid
        ? Color.alphaBlend(
            colors.tertiary.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.14 : 0.10,
            ),
            colors.surfaceContainer,
          )
        : colors.surfaceContainer;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.textFieldRadius),
      child: AppSwipeActionRow(
        enabled: widget.canEdit,
        actionExtentRatio: .20,
        action: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: IconButton(
            tooltip: strings.routineRemoveSet,
            style: IconButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
              shape: const RoundedRectangleBorder(),
            ),
            onPressed: widget.canEdit ? widget.onRemove : null,
            icon: Icon(
              Icons.delete_outline,
              size: AppIconSizes.compactControl(context),
              applyTextScaling: false,
            ),
          ),
        ),
        child: ColoredBox(
          color: background,
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: AppSpacing.compactItemGap,
              horizontal: widget.isStacked ? AppSpacing.relatedItemGap : 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.compactItemGap,
              children: [
                Row(
                  crossAxisAlignment: widget.isStacked ? .start : .center,
                  spacing: AppSpacing.compactItemGap,
                  children: [
                    SizedBox(
                      width: WorkoutSetsSection._numberWidth,
                      child: number,
                    ),
                    Expanded(
                      child: widget.isStacked
                          ? Column(
                              children: [
                                Text(
                                  strings.activeWorkoutPrevious,
                                  style: labelStyle,
                                  textAlign: TextAlign.center,
                                ),
                                previous,
                              ],
                            )
                          : previous,
                    ),
                    if (!widget.isStacked)
                      for (final field in valueFields) Expanded(child: field),
                    completion,
                  ],
                ),
                if (widget.isStacked)
                  for (final (index, field) in valueFields.indexed) ...[
                    Text(widget.labels[index], style: labelStyle),
                    field,
                  ],
                if (showWarning)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.compactItemGap,
                    ),
                    child: Text(
                      strings.activeWorkoutInvalidSet,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionButton(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final isCompleted = widget.set.isCompleted;
    final completionColor = isCompleted
        ? colors.tertiary
        : colors.onSurfaceVariant.withValues(alpha: 0.55);
    return SizedBox(
      width: WorkoutSetsSection._completionSize,
      height: WorkoutSetsSection._completionSize,
      child: IconButton(
        tooltip: isCompleted
            ? strings.activeWorkoutUndoCompletion
            : strings.activeWorkoutCompleteSet,
        onPressed: widget.canEdit ? _toggleCompletion : null,
        style: IconButton.styleFrom(
          foregroundColor: completionColor,
          backgroundColor: isCompleted
              ? completionColor.withValues(alpha: 0.14)
              : null,
          side: BorderSide(color: completionColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.textFieldRadius),
          ),
        ),
        icon: isCompleted
            ? Icon(
                Icons.check,
                size: AppIconSizes.buttonAction(context),
                applyTextScaling: false,
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
