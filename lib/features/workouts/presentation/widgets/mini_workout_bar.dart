import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/widgets/app_page_frame.dart';
import '../../../../shared/widgets/app_safe_area.dart';
import '../../domain/workout_session.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../discard_workout.dart';
import 'workout_duration.dart';

class MiniWorkoutBar extends StatelessWidget {
  const MiniWorkoutBar({
    required this.session,
    required this.isWriting,
    required this.onOpen,
    super.key,
  });

  final WorkoutSession session;
  final bool isWriting;

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.contentCard,
      child: Material(
        color: colors.surfaceContainerHigh,
        child: AppSafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final insets = AppScreenInsets.resolve(constraints);
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: insets.horizontal / 2,
                  vertical: AppSpacing.compactItemGap,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: onOpen,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.compactItemGap,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                session.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.appTypography.routeHeaderTitle,
                              ),
                              WorkoutDuration(
                                startedAt: session.startedAt,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(color: colors.primary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: !isWriting
                          ? () => confirmDiscardWorkout(
                              context: context,
                              workoutId: session.id,
                            )
                          : null,
                      tooltip: strings.activeWorkoutDiscard,
                      color: colors.error,
                      icon: Icon(
                        Icons.delete_outline,
                        size: AppIconSizes.toolbarControl(context),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
