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

  bool get usesMinutesSeconds =>
      field == PlannedSetField.durationSeconds &&
      trackingType != ExerciseTrackingType.durationOptionalWeight;

  static const _metersPerKilometer = 1000;
  static const _maximumKilometers = double.maxFinite / _metersPerKilometer;

  num? _displayValue() {
    final storedValue = value;
    if (field == PlannedSetField.distanceMeters && storedValue != null) {
      return storedValue / _metersPerKilometer;
    }
    return storedValue;
  }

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
          initialValue: _displayValue(),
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
    final numbers = NumberFormat.decimalPattern(locale)
      ..maximumFractionDigits = 6;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final displayValue = switch (_displayValue()) {
      final int seconds when usesMinutesSeconds =>
        AppDurationValueSheet.formatMinutesSeconds(
          totalSeconds: seconds,
          locale: locale,
        ),
      final value? => numbers.format(value),
      null => '—',
    };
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
