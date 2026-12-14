import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/design_system/app_radius.dart';
import '../../../../../shared/design_system/app_spacing.dart';
import '../../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../../../shared/widgets/app_exercise_thumbnail.dart';
import '../../../domain/exercise_definition.dart';
import '../exercise_catalog_labels.dart';

class ExerciseCatalogCard extends StatelessWidget {
  const ExerciseCatalogCard({
    required this.exercise,
    required this.onTap,
    this.isAlreadyAdded = false,
    this.isSelected,
    super.key,
  });
  final ExerciseDefinition exercise;
  final VoidCallback? onTap;
  final bool isAlreadyAdded;
  final bool? isSelected;

  @override
  Widget build(BuildContext context) {
    final selected = isSelected == true;
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final name = exercise.displayName(
      Localizations.localeOf(context).languageCode,
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.contentCard,
      child: Card(
        color: selected
            ? Color.alphaBlend(
                colors.primary.withValues(alpha: 0.12),
                colors.surfaceContainerLow,
              )
            : null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.relatedItemGap),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Row(
                  children: [
                    AppExerciseThumbnail(
                      imageRef: exercise.imageRef,
                      availableWidth: constraints.maxWidth,
                    ),
                    const SizedBox(width: AppSpacing.titleToBodyGap),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.compactItemGap,
                        children: [
                          Text(
                            name,
                            style: context.appTypography.catalogCardTitle,
                          ),
                          Wrap(
                            spacing: AppSpacing.relatedItemGap,
                            runSpacing: AppSpacing.compactItemGap,
                            children: [
                              _CardLabel(groupLabel(l, exercise.group)),
                              if (exercise.equipment case final value?)
                                _CardLabel(equipmentLabel(l, value)),
                              if (isAlreadyAdded)
                                _CardLabel(l.exerciseAlreadyAdded),
                              if (exercise.source == ExerciseSource.custom)
                                _CardLabel(l.customExerciseBadge),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      Icon(
                        Icons.check,
                        color: colors.primary,
                        applyTextScaling: false,
                      )
                    else if (isSelected == null && onTap != null)
                      Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.chevron_left
                            : Icons.chevron_right,
                        color: colors.onSurfaceVariant,
                        applyTextScaling: false,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CardLabel extends StatelessWidget {
  const _CardLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: const BorderRadius.all(
        Radius.circular(AppRadius.badgeRadius),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.badgeHorizontalPadding,
        vertical: AppSpacing.badgeVerticalPadding,
      ),
      child: Text(
        label,
        style: context.appTypography.catalogCardLabel.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}
