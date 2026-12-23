import 'package:intl/intl.dart' show NumberFormat;

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_numeric_value_sheet.dart';
import 'domain/exercise_definition.dart';

String setFieldLabel({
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

const metersPerKilometer = 1000;

bool usesSetMinutesSeconds({
  required PlannedSetField field,
  required ExerciseTrackingType trackingType,
}) {
  return field == PlannedSetField.durationSeconds &&
      trackingType != ExerciseTrackingType.durationOptionalWeight;
}

num? setDisplayValue({required PlannedSetField field, required num? value}) {
  if (field == PlannedSetField.distanceMeters && value != null) {
    return value / metersPerKilometer;
  }
  return value;
}

String formatSetValue({
  required PlannedSetField field,
  required ExerciseTrackingType trackingType,
  required num? value,
  required String locale,
}) {
  final displayValue = setDisplayValue(field: field, value: value);
  if (displayValue == null) return '—';
  if (usesSetMinutesSeconds(field: field, trackingType: trackingType) &&
      displayValue is int) {
    return AppDurationValueSheet.formatMinutesSeconds(
      totalSeconds: displayValue,
      locale: locale,
    );
  }
  final numbers = NumberFormat.decimalPattern(locale)
    ..maximumFractionDigits = 6;
  return numbers.format(displayValue);
}
