import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_value.dart';
import '../../../../shared/widgets/app_numeric_value_sheet.dart';
import '../../../exercises/domain/exercise_definition.dart';

class RoutinePlannedSetRow extends StatelessWidget {
  const RoutinePlannedSetRow({
    required this.trackingType,
    required this.readValue,
    required this.position,
    required this.isSaving,
    required this.onValueChanged,
    required this.onRemove,
    this.onAddDrop,
    super.key,
  });

  final ExerciseTrackingType trackingType;
  final num? Function(PlannedSetField field) readValue;
  final int position;
  final bool isSaving;
  final void Function(PlannedSetField field, num? value) onValueChanged;
  final VoidCallback onRemove;
  final VoidCallback? onAddDrop;

  static const _metersPerKilometer = 1000;
  static const _maximumKilometers = double.maxFinite / _metersPerKilometer;

  bool _usesMinutesSeconds(PlannedSetField field) {
    return field == PlannedSetField.durationSeconds &&
        (trackingType == ExerciseTrackingType.duration ||
            trackingType == ExerciseTrackingType.durationDistance);
  }

  num? _displayValue(PlannedSetField field) {
    final value = readValue(field);
    if (field == PlannedSetField.distanceMeters && value != null) {
      return value / _metersPerKilometer;
    }
    return value;
  }

  Future<void> _editValue(
    BuildContext context, {
    required PlannedSetField field,
    required String label,
  }) async {
    final isDistance = field == PlannedSetField.distanceMeters;
    void changeValue(num? value) {
      if (!context.mounted) return;

      final storedValue = isDistance && value != null
          ? value * _metersPerKilometer
          : value;
      onValueChanged(field, storedValue);
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        if (_usesMinutesSeconds(field)) {
          return AppDurationValueSheet(
            initialSeconds: readValue(field) as int?,
            onChanged: changeValue,
          );
        }

        final wheelValues = switch (field) {
          PlannedSetField.weightKg => [
            for (var index = 0; index <= 600; index++) index / 2,
          ],
          PlannedSetField.reps => [
            for (var index = 0; index <= 200; index++) index,
          ],
          PlannedSetField.durationSeconds => [
            for (var seconds = 0; seconds <= 600; seconds++) seconds,
          ],
          PlannedSetField.distanceMeters => [
            for (var index = 0; index <= 600; index++) index / 10,
          ],
        };
        return AppNumericValueSheet(
          label: label,
          initialValue: _displayValue(field),
          allowsDecimal: isDistance || field == PlannedSetField.weightKg,
          wheelValues: wheelValues,
          onChanged: changeValue,
          maximumValue: isDistance ? _maximumKilometers : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final numbers = NumberFormat.decimalPattern(locale)
      ..maximumFractionDigits = 6;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final stringsByField = {
      PlannedSetField.weightKg: switch (trackingType) {
        ExerciseTrackingType.assistedReps => strings.routineAssistance,
        ExerciseTrackingType.bodyweightAddedReps ||
        ExerciseTrackingType.durationOptionalWeight =>
          strings.routineAddedWeight,
        _ => strings.routineWeight,
      },
      PlannedSetField.reps: strings.routineReps,
      PlannedSetField.durationSeconds:
          _usesMinutesSeconds(PlannedSetField.durationSeconds)
          ? strings.routineCardioDuration
          : strings.routineDurationSeconds,
      PlannedSetField.distanceMeters: strings.routineDistance,
    };
    const fieldRadius = BorderRadius.all(
      Radius.circular(AppRadius.textFieldRadius),
    );
    final fieldStyle = TextButton.styleFrom(
      backgroundColor: colors.surfaceContainerLow,
      disabledBackgroundColor: colors.surfaceContainerLow,
      foregroundColor: colors.onSurface,
      shape: const RoundedRectangleBorder(borderRadius: fieldRadius),
      minimumSize: const Size.fromHeight(kMinInteractiveDimension),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.relatedItemGap,
        vertical: AppSpacing.compactItemGap,
      ),
    );
    final fields = [
      for (final field in trackingType.setFields)
        TextButton(
          style: fieldStyle,
          onPressed: isSaving
              ? null
              : () => _editValue(
                  context,
                  field: field,
                  label: stringsByField[field]!,
                ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.compactItemGap,
            children: [
              Text(
                stringsByField[field]!,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall!.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                switch (_displayValue(field)) {
                  final int totalSeconds when _usesMinutesSeconds(field) =>
                    AppDurationValueSheet.formatMinutesSeconds(
                      totalSeconds: totalSeconds,
                      locale: locale,
                    ),
                  final value? => numbers.format(value),
                  null => '—',
                },
                textAlign: TextAlign.center,
                textDirection: _usesMinutesSeconds(field)
                    ? TextDirection.ltr
                    : null,
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
        ),
    ];
    final textScale = AppTextScaleValue.scaleFactor(context);
    final isDrop = onAddDrop == null;
    final positionLabel = numbers.format(position);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDrop ? colors.surface : colors.surfaceContainer,
        borderRadius: fieldRadius,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.relatedItemGap,
          top: AppSpacing.compactItemGap,
          bottom: AppSpacing.compactItemGap,
        ),
        child: Row(
          children: [
            if (onAddDrop case final addDrop?)
              PopupMenuButton<_SetAction>(
                enabled: !isSaving,
                tooltip: strings.routineSetActions(position),
                onSelected: (_) => addDrop(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _SetAction.addDrop,
                    child: Text(strings.routineAddDrop),
                  ),
                ],
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: kMinInteractiveDimension,
                    minHeight: kMinInteractiveDimension,
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.badgeHorizontalPadding,
                  ),
                  decoration: ShapeDecoration(
                    color: colors.surfaceContainerHigh,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    positionLabel,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              )
            else
              Text(
                'D$positionLabel',
                textDirection: TextDirection.ltr,
                style: theme.textTheme.labelMedium,
              ),
            const SizedBox(width: AppSpacing.relatedItemGap),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 210 * textScale),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (fields.length == 1 ||
                          constraints.maxWidth < 186 * textScale) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.compactItemGap,
                          children: fields,
                        );
                      }
                      return Row(
                        spacing: AppSpacing.compactItemGap,
                        children: [
                          for (final field in fields) Expanded(child: field),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: isDrop
                  ? strings.routineRemoveDrop
                  : strings.routineRemoveSet,
              color: colors.onSurfaceVariant,
              iconSize: AppIconSizes.compactControl(context),
              onPressed: isSaving ? null : onRemove,
              icon: const Icon(Icons.close, applyTextScaling: false),
            ),
          ],
        ),
      ),
    );
  }
}

enum _SetAction { addDrop }
