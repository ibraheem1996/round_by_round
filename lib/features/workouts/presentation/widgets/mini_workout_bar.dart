import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/widgets/app_page_frame.dart';
import '../../../../shared/widgets/app_safe_area.dart';
import '../../domain/workout_session.dart';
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

  static const _radius = BorderRadius.all(
    Radius.circular(AppRadius.miniWorkoutBarRadius - 3),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final content = Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.relatedItemGap),
        child: Row(
          children: [
            _actionButton(
              tooltip: strings.activeWorkoutTitle,
              icon: Icons.keyboard_arrow_up,
              color: colors.primary,
              onPressed: onOpen,
            ),
            Expanded(
              child: InkWell(
                onTap: onOpen,
                borderRadius: _radius,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.relatedItemGap,
                    vertical: AppSpacing.compactItemGap,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTypography.routeHeaderTitle,
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.fiber_manual_record,
                            color: colors.primary,
                            size: 10,
                            applyTextScaling: false,
                          ),
                          const SizedBox(width: AppSpacing.compactItemGap),
                          Flexible(
                            child: WorkoutDuration(
                              session: session,
                              style: context.appTypography.buttonLabel.copyWith(
                                color: colors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _actionButton(
              tooltip: strings.activeWorkoutDiscard,
              icon: Icons.delete_outline,
              color: colors.error,
              onPressed: isWriting
                  ? null
                  : () => confirmDiscardWorkout(
                      context: context,
                      workoutId: session.id,
                    ),
            ),
          ],
        ),
      ),
    );

    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.6,
        child: AppSafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final insets = AppScreenInsets.resolve(constraints);
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: insets.horizontal - 6,
                  vertical: AppSpacing.relatedItemGap,
                ),
                child: Align(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: PlatformInfo.isIOS
                        ? AdaptiveBlurView(
                            borderRadius: _radius,
                            blurStyle: BlurStyle.systemMaterial,
                            child: content,
                          )
                        : Material(
                            color: colors.surfaceContainerHigh,
                            elevation: 3,
                            shadowColor: colors.shadow,
                            shape: RoundedRectangleBorder(
                              borderRadius: _radius,
                              side: BorderSide(
                                color: colors.primary.withValues(alpha: 0.45),
                              ),
                            ),
                            child: content,
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _actionButton({
    required String tooltip,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        height: 44,
        width: 50,
        child: AdaptiveButton.icon(
          onPressed: onPressed,
          icon: icon,
          iconColor: color,
          color: color,
          style: AdaptiveButtonStyle.glass,
          size: AdaptiveButtonSize.large,
          padding: EdgeInsets.zero,
          // useSmoothRectangleBorder: false,
        ),
      ),
    );
  }
}
