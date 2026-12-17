import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../../shared/design_system/app_radius.dart';
import '../../../../../shared/design_system/app_spacing.dart';
import '../../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../../../shared/widgets/app_exercise_thumbnail.dart';
import '../../../domain/exercise_definition.dart';
import '../exercise_catalog_labels.dart';

class ExerciseCatalogCard extends StatefulWidget {
  const ExerciseCatalogCard({
    required this.exercise,
    required this.onTap,
    this.isAlreadyAdded = false,
    this.selectionNumber,
    this.showChevron = true,
    super.key,
  });
  final ExerciseDefinition exercise;
  final VoidCallback? onTap;
  final bool isAlreadyAdded;
  final int? selectionNumber;
  final bool showChevron;

  @override
  State<ExerciseCatalogCard> createState() => _ExerciseCatalogCardState();
}

class _ExerciseCatalogCardState extends State<ExerciseCatalogCard> {
  int _addedLabelPulse = 0;

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final selectionNumber = widget.selectionNumber;
    final isAlreadyAdded = widget.isAlreadyAdded;
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final name = exercise.displayName(
      Localizations.localeOf(context).languageCode,
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.contentCard,
      child: Card(
        shape: selectionNumber == null
            ? null
            : RoundedRectangleBorder(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadius.cardRadius),
                ),
                side: BorderSide(
                  color: colors.primary.withValues(alpha: .7),
                  width: 2,
                ),
              ),
        child: InkWell(
          onTap: isAlreadyAdded
              ? () => setState(() => _addedLabelPulse++)
              : widget.onTap,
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
                                TweenAnimationBuilder<double>(
                                  key: ValueKey(_addedLabelPulse),
                                  duration: const Duration(milliseconds: 600),
                                  curve: Curves.easeOut,
                                  tween: Tween(
                                    begin:
                                        _addedLabelPulse == 0 ||
                                            MediaQuery.disableAnimationsOf(
                                              context,
                                            )
                                        ? 1.0
                                        : 1.6,
                                    end: 1.0,
                                  ),
                                  builder: (_, scale, child) => Transform.scale(
                                    scale: scale,
                                    child: child,
                                  ),
                                  child: _CardLabel(
                                    l.exerciseAlreadyAdded,
                                    color: Theme.of(context).colorScheme.primary
                                        .withValues(alpha: 0.3),
                                  ),
                                ),
                              if (exercise.source == ExerciseSource.custom)
                                _CardLabel(l.customExerciseBadge),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (selectionNumber != null)
                      MediaQuery.withClampedTextScaling(
                        maxScaleFactor: AppTextScaleLimits.badge,
                        child: Badge(
                          label: Text('$selectionNumber'),
                          largeSize: 24,
                          backgroundColor: colors.primary.withValues(alpha: .8),
                          textColor: colors.onPrimary,
                        ),
                      )
                    else if (widget.showChevron && widget.onTap != null)
                      Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.chevron_left
                            : Icons.chevron_right,
                        color: colors.onSurfaceVariant,
                        size: AppIconSizes.compactControl(context),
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
  const _CardLabel(this.label, {this.color});
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: AppTextScaleLimits.badge,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? Theme.of(context).colorScheme.surfaceContainer,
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
    ),
  );
}
