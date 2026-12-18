import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/widgets/app_numeric_value_sheet.dart';
import '../../../exercises/domain/exercise_definition.dart';

String routineSetFieldLabel({
  required AppLocalizations strings,
  required ExerciseTrackingType trackingType,
  required PlannedSetField field,
}) {
  return switch (field) {
    PlannedSetField.weightKg => switch (trackingType) {
      ExerciseTrackingType.assistedReps => strings.routineAssistance,
      ExerciseTrackingType.bodyweightAddedReps ||
      ExerciseTrackingType.durationOptionalWeight => strings.routineAddedWeight,
      _ => strings.routineWeight,
    },
    PlannedSetField.reps => strings.routineReps,
    PlannedSetField.durationSeconds =>
      trackingType == ExerciseTrackingType.durationOptionalWeight
          ? strings.routineDurationSeconds
          : strings.routineCardioDuration,
    PlannedSetField.distanceMeters => strings.routineDistance,
  };
}

const _metersPerKilometer = 1000;

bool _usesMinutesSeconds(
  PlannedSetField field,
  ExerciseTrackingType trackingType,
) {
  return field == PlannedSetField.durationSeconds &&
      trackingType != ExerciseTrackingType.durationOptionalWeight;
}

num? _plannedDisplayValue(PlannedSetField field, num? value) {
  if (field == PlannedSetField.distanceMeters && value != null) {
    return value / _metersPerKilometer;
  }
  return value;
}

String formatRoutineSetValue({
  required PlannedSetField field,
  required ExerciseTrackingType trackingType,
  required num? value,
  required String locale,
}) {
  final displayValue = _plannedDisplayValue(field, value);
  if (displayValue == null) return '—';
  if (_usesMinutesSeconds(field, trackingType) && displayValue is int) {
    return AppDurationValueSheet.formatMinutesSeconds(
      totalSeconds: displayValue,
      locale: locale,
    );
  }
  final numbers = NumberFormat.decimalPattern(locale)
    ..maximumFractionDigits = 6;
  return numbers.format(displayValue);
}

class RoutineSetValueField extends StatelessWidget {
  const RoutineSetValueField({
    required this.field,
    required this.trackingType,
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final PlannedSetField field;
  final ExerciseTrackingType trackingType;
  final String label;
  final num? value;
  final ValueChanged<num?>? onChanged;

  bool get usesMinutesSeconds => _usesMinutesSeconds(field, trackingType);

  static const _maximumKilometers = double.maxFinite / _metersPerKilometer;

  Future<void> _editValue(BuildContext context) {
    final isDistance = field == PlannedSetField.distanceMeters;
    void changeValue(num? value) {
      if (!context.mounted) return;

      final storedValue = isDistance && value != null
          ? value * _metersPerKilometer
          : value;
      onChanged?.call(storedValue);
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        if (usesMinutesSeconds) {
          return AppDurationValueSheet(
            initialSeconds: value as int?,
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
          initialValue: _plannedDisplayValue(field, value),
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
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final displayValue = formatRoutineSetValue(
      field: field,
      trackingType: trackingType,
      value: value,
      locale: locale,
    );
    return Tooltip(
      message: label,
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: colors.surfaceContainerLow,
          disabledBackgroundColor: colors.surfaceContainerLow,
          foregroundColor: colors.onSurface,

          minimumSize: const Size(0, 36),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.textFieldRadius),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.relatedItemGap,
            vertical: 4,
          ),
        ),
        onPressed: onChanged == null ? null : () => _editValue(context),
        child: Text(
          displayValue,
          textAlign: TextAlign.center,
          textDirection: usesMinutesSeconds ? TextDirection.ltr : null,
          style: theme.textTheme.titleSmall,
        ),
      ),
    );
  }
}
