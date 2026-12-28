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
import '../../domain/workout_finish.dart';
import '../../domain/workout_drop.dart';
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
    required this.onAddDrop,
    required this.onEditDropValue,
    required this.onToggleDropCompletion,
    required this.onRemoveDrop,
    super.key,
  });

  final WorkoutSessionExercise exercise;
  final bool canEdit;
  final VoidCallback onAddSet;
  final ValueChanged<String> onRemoveSet;
  final void Function({required WorkoutSet set, required PlannedSetField field})
  onEditValue;
  final ValueChanged<String> onToggleCompletion;
  final ValueChanged<String> onAddDrop;
  final void Function({
    required String setId,
    required WorkoutDrop drop,
    required PlannedSetField field,
  })
  onEditDropValue;
  final void Function({required String setId, required String dropId})
  onToggleDropCompletion;
  final void Function({required String setId, required String dropId})
  onRemoveDrop;

  static const _completionSize = 44.0;
  static const _numberWidth = 44.0;
  static const _stackedNumberWidth = 64.0;
  static const _dropInset =
      AppSpacing.relatedItemGap + AppSpacing.compactItemGap;

  bool _useStackedRows({required BuildContext context, required double width}) {
    return width < 320 || AppTextScaleValue.isLargeOrHigher(context);
  }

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
        final useStackedSets = _useStackedRows(
          context: context,
          width: constraints.maxWidth,
        );
        final useStackedDrops = _useStackedRows(
          context: context,
          width: constraints.maxWidth - _dropInset,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.compactItemGap,
          children: [
            if (exercise.sets.isNotEmpty && !useStackedSets)
              _buildTableHeader(context: context, fieldLabels: labels),
            for (final (index, set) in exercise.sets.indexed)
              Column(
                key: ValueKey(set.id),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.compactItemGap,
                children: [
                  _WorkoutPerformanceRow(
                    number: _WorkoutSetNumberMenu(
                      number: numbers.format(index + 1),
                      position: index + 1,
                      canEdit: canEdit,
                      onAddDrop: () => onAddDrop(set.id),
                    ),
                    numberWidth: useStackedSets
                        ? _stackedNumberWidth
                        : _numberWidth,
                    trackingType: trackingType,
                    readValue: set.valueFor,
                    isCompleted: set.isCompleted,
                    isValid: set.isValidFor(trackingType),
                    hasEligibleDrop: hasCompletedValidDrop(
                      set: set,
                      trackingType: trackingType,
                    ),
                    labels: labels,
                    isStacked: useStackedSets,
                    canEdit: canEdit,
                    removeTooltip: strings.routineRemoveSet,
                    onEditValue: (field) => onEditValue(set: set, field: field),
                    onToggleCompletion: () => onToggleCompletion(set.id),
                    onRemove: () => onRemoveSet(set.id),
                  ),
                  if (set.drops.isNotEmpty)
                    _buildDropGroup(
                      context: context,
                      set: set,
                      labels: labels,
                      numbers: numbers,
                      isStacked: useStackedDrops,
                    ),
                ],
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

  Widget _buildDropGroup({
    required BuildContext context,
    required WorkoutSet set,
    required List<String> labels,
    required NumberFormat numbers,
    required bool isStacked,
  }) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final trackingType = exercise.trackingType;
    return Container(
      margin: const EdgeInsetsDirectional.only(
        start: AppSpacing.compactItemGap,
      ),
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.relatedItemGap,
      ),
      foregroundDecoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(
            color: colors.primary.withValues(alpha: 0.6),
            width: 2,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.compactItemGap,
        children: [
          for (final (index, drop) in set.drops.indexed)
            _WorkoutPerformanceRow(
              key: ValueKey(drop.id),
              number: _WorkoutDropBadge(
                number: 'D${numbers.format(index + 1)}',
              ),
              // Keep the Previous, performance, and completion columns aligned.
              numberWidth: isStacked
                  ? _stackedNumberWidth
                  : _numberWidth - _dropInset,
              trackingType: trackingType,
              readValue: drop.valueFor,
              isCompleted: drop.isCompleted,
              isValid: drop.isValidFor(trackingType),
              labels: labels,
              isStacked: isStacked,
              canEdit: canEdit,
              removeTooltip: strings.routineRemoveDrop,
              onEditValue: (field) =>
                  onEditDropValue(setId: set.id, drop: drop, field: field),
              onToggleCompletion: () =>
                  onToggleDropCompletion(setId: set.id, dropId: drop.id),
              onRemove: () => onRemoveDrop(setId: set.id, dropId: drop.id),
            ),
        ],
      ),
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

enum _WorkoutSetAction { addDrop }

class _WorkoutSetNumberMenu extends StatelessWidget {
  const _WorkoutSetNumberMenu({
    required this.number,
    required this.position,
    required this.canEdit,
    required this.onAddDrop,
  });

  final String number;
  final int position;
  final bool canEdit;
  final VoidCallback onAddDrop;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return PopupMenuButton<_WorkoutSetAction>(
      enabled: canEdit,
      tooltip: strings.routineSetActions(position),
      onSelected: (_) => onAddDrop(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _WorkoutSetAction.addDrop,
          child: Text(strings.routineAddDrop),
        ),
      ],
      child: Container(
        constraints: const BoxConstraints(
          minHeight: WorkoutSetsSection._completionSize,
        ),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: colors.surfaceContainerLow,
          shape: const StadiumBorder(),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(number, style: theme.textTheme.titleSmall),
            Icon(
              Icons.arrow_drop_down,
              size: AppIconSizes.compactControl(context),
              color: colors.primary,
              applyTextScaling: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkoutDropBadge extends StatelessWidget {
  const _WorkoutDropBadge({required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.primary.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.badgeVerticalPadding,
        ),
        child: Text(
          number,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(color: colors.primary),
        ),
      ),
    );
  }
}

class _WorkoutPerformanceRow extends StatefulWidget {
  const _WorkoutPerformanceRow({
    required this.number,
    required this.numberWidth,
    required this.trackingType,
    required this.readValue,
    required this.isCompleted,
    required this.isValid,
    this.hasEligibleDrop = false,
    required this.labels,
    required this.isStacked,
    required this.canEdit,
    required this.removeTooltip,
    required this.onEditValue,
    required this.onToggleCompletion,
    required this.onRemove,
    super.key,
  });

  final Widget number;
  final double numberWidth;
  final ExerciseTrackingType trackingType;
  final num Function(PlannedSetField field) readValue;
  final bool isCompleted;
  final bool isValid;
  final bool hasEligibleDrop;
  final List<String> labels;
  final bool isStacked;

  final bool canEdit;
  final String removeTooltip;
  final ValueChanged<PlannedSetField> onEditValue;
  final VoidCallback onToggleCompletion;
  final VoidCallback onRemove;

  @override
  State<_WorkoutPerformanceRow> createState() => _WorkoutPerformanceRowState();
}

class _WorkoutPerformanceRowState extends State<_WorkoutPerformanceRow> {
  bool _attemptedCompletion = false;

  @override
  void didUpdateWidget(covariant _WorkoutPerformanceRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isValid) {
      _attemptedCompletion = false;
    }
  }

  void _toggleCompletion() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!widget.isCompleted && !widget.isValid) {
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
    final trackingType = widget.trackingType;
    final isValid = widget.isValid;
    final showWarning =
        !isValid &&
        (widget.isCompleted || widget.hasEligibleDrop || _attemptedCompletion);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final previous = Text('—', textAlign: TextAlign.center, style: labelStyle);
    final completion = _buildCompletionButton(context);
    final valueFields = [
      for (final (index, field) in trackingType.setFields.indexed)
        WorkoutSetValueField(
          label: widget.labels[index],
          field: field,
          trackingType: trackingType,
          value: widget.readValue(field),
          onPressed: widget.canEdit ? () => widget.onEditValue(field) : null,
        ),
    ];
    final background = widget.isCompleted && isValid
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
            tooltip: widget.removeTooltip,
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
                    SizedBox(width: widget.numberWidth, child: widget.number),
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
    final isCompleted = widget.isCompleted;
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
