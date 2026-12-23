import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../../shared/widgets/app_exercise_thumbnail.dart';
import '../../../../shared/widgets/app_superset_badge.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../domain/routine.dart';
import '../../../exercises/set_field_formatting.dart';

class RoutineDetailsExerciseCard extends StatelessWidget {
  const RoutineDetailsExerciseCard({
    required this.exercise,
    required this.definition,
    required this.supersetColor,
    super.key,
  });

  final PlannedExercise exercise;
  final ExerciseDefinition? definition;
  final Color? supersetColor;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final trackingType = definition?.trackingType;
    final numbers = NumberFormat.decimalPattern(locale.toString());
    final colors = Theme.of(context).colorScheme;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.contentCard,
      child: Card(
        color: colors.surfaceContainerLow,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: AppSpacing.relatedItemGap),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sectionGap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.relatedItemGap,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  return Row(
                    spacing: AppSpacing.relatedItemGap,
                    children: [
                      AppExerciseThumbnail.compact(
                        imageRef: definition?.imageRef,
                        availableWidth: constraints.maxWidth,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppSpacing.compactItemGap,
                          children: [
                            Text(
                              definition?.displayName(locale.languageCode) ??
                                  strings.routineExerciseUnavailable,
                              style: context.appTypography.routineCardTitle,
                            ),
                            if (definition?.source == ExerciseSource.custom ||
                                supersetColor != null)
                              Wrap(
                                spacing: AppSpacing.compactItemGap,
                                runSpacing: AppSpacing.compactItemGap,
                                children: [
                                  if (supersetColor case final color?)
                                    AppSupersetBadge(color: color),
                                  if (definition?.source ==
                                      ExerciseSource.custom)
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: colors.surfaceContainerHigh,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.badgeRadius,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal:
                                              AppSpacing.badgeHorizontalPadding,
                                          vertical:
                                              AppSpacing.badgeVerticalPadding,
                                        ),
                                        child:
                                            MediaQuery.withClampedTextScaling(
                                              maxScaleFactor:
                                                  AppTextScaleLimits.badge,
                                              child: Text(
                                                strings.customExerciseBadge,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: colors
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (trackingType != null)
                if (exercise.sets.isEmpty)
                  Text(strings.routineSetCount(0))
                else ...[
                  DefaultTextStyle(
                    style: context.appTypography.supportingBody,
                    textAlign: TextAlign.center,
                    child: _SetColumns(
                      children: [
                        Text(strings.routineDetailsSetColumn),
                        for (final field in trackingType.setFields)
                          Text(
                            setFieldLabel(
                              strings: strings,
                              trackingType: trackingType,
                              field: field,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (exercise.sets.isNotEmpty)
                    for (final (index, set) in exercise.sets.indexed) ...[
                      _SetValues(
                        label: numbers.format(index + 1),
                        trackingType: trackingType,
                        readValue: set.valueFor,
                      ),
                      for (final (dropIndex, drop) in set.drops.indexed)
                        _SetValues(
                          label: 'D${numbers.format(dropIndex + 1)}',
                          trackingType: trackingType,
                          readValue: drop.valueFor,
                          isDrop: true,
                        ),
                    ],
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SetValues extends StatelessWidget {
  const _SetValues({
    required this.label,
    required this.trackingType,
    required this.readValue,
    this.isDrop = false,
  });

  final String label;
  final ExerciseTrackingType trackingType;
  final num? Function(PlannedSetField) readValue;
  final bool isDrop;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDrop ? colors.surfaceContainerHigh : colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.cardRadius),
      ),
      child: _SetColumns(
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: isDrop ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
          for (final field in trackingType.setFields)
            Text(
              formatSetValue(
                field: field,
                trackingType: trackingType,
                value: readValue(field),
                locale: locale,
              ),
              style: theme.textTheme.titleSmall,
              textDirection: TextDirection.ltr,
            ),
        ],
      ),
    );
  }
}

class _SetColumns extends StatelessWidget {
  const _SetColumns({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.compactItemGap,
        vertical: AppSpacing.relatedItemGap,
      ),
      child: Row(
        spacing: AppSpacing.compactItemGap,
        children: [
          for (final child in children) Expanded(child: Center(child: child)),
        ],
      ),
    );
  }
}
