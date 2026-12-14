import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_value.dart';
import '../../../../shared/widgets/app_numeric_value_sheet.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../domain/routine.dart';
import '../cubit/routine_editor_cubit.dart';

class RoutinePlannedSetRow extends StatelessWidget {
  const RoutinePlannedSetRow({
    required this.exerciseId,
    required this.trackingType,
    required this.set,
    required this.position,
    required this.isSaving,
    super.key,
  });

  final String exerciseId;
  final ExerciseTrackingType trackingType;
  final PlannedSet set;
  final int position;
  final bool isSaving;

  Future<void> _editValue(
    BuildContext context, {
    required PlannedSetField field,
    required String label,
  }) async {
    final editor = context.read<RoutineEditorCubit>();
    final allowsDecimal = field == PlannedSetField.weightKg;
    final itemCount = field == PlannedSetField.reps ? 201 : 601;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AppNumericValueSheet(
        label: label,
        initialValue: set.valueFor(field),
        allowsDecimal: allowsDecimal,
        wheelValues: [
          for (var index = 0; index < itemCount; index++)
            allowsDecimal ? index / 2 : index,
        ],
        onChanged: (value) {
          if (!context.mounted || editor.isClosed) return;

          editor.changeSetValue(
            exerciseId: exerciseId,
            setId: set.setId,
            field: field,
            value: value,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final numbers = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    )..maximumFractionDigits = 6;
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
      PlannedSetField.durationSeconds: strings.routineDurationSeconds,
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
      for (final field in trackingType.resistanceFields)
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
                switch (set.valueFor(field)) {
                  final value? => numbers.format(value),
                  null => '—',
                },
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
        ),
    ];
    final textScale = AppTextScaleValue.scaleFactor(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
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
            DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.surfaceContainerHigh,
                shape: const StadiumBorder(),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.badgeHorizontalPadding,
                  vertical: AppSpacing.compactItemGap,
                ),
                child: Text(
                  numbers.format(position),
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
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
              tooltip: strings.routineRemoveSet,
              color: colors.onSurfaceVariant,
              iconSize: AppIconSizes.compactControl(context),
              onPressed: isSaving
                  ? null
                  : () {
                      context.read<RoutineEditorCubit>().removeSet(
                        exerciseId: exerciseId,
                        setId: set.setId,
                      );
                    },
              icon: const Icon(Icons.close, applyTextScaling: false),
            ),
          ],
        ),
      ),
    );
  }
}
