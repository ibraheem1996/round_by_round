import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/design_system/app_icon_sizes.dart';
import '../../shared/design_system/app_radius.dart';
import '../../shared/design_system/app_spacing.dart';
import '../../shared/widgets/app_safe_area.dart';
import '../theme/app_typography.dart';

class AndroidNavigationBar extends StatelessWidget {
  const AndroidNavigationBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onTap,
    super.key,
  });

  final List<AdaptiveNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.navigationBarRadius);

    return AppSafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.relatedItemGap,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: radius,
                border: Border.all(color: colors.outlineVariant),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: SegmentedButton<int>(
                expandedInsets: EdgeInsets.zero,
                showSelectedIcon: false,
                segments: [
                  for (final (index, destination) in destinations.indexed)
                    ButtonSegment(
                      value: index,
                      tooltip: destination.label,
                      label: _destination(
                        context,
                        destination: destination,
                        isSelected: index == selectedIndex,
                      ),
                    ),
                ],
                selected: {selectedIndex},
                onSelectionChanged: (selection) => onTap(selection.single),
                style: SegmentedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  selectedBackgroundColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                  alignment: Alignment.topCenter,
                  minimumSize: const Size(48, 56),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(borderRadius: radius),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _destination(
    BuildContext context, {
    required AdaptiveNavigationDestination destination,
    required bool isSelected,
  }) {
    final colors = Theme.of(context).colorScheme;
    final foreground = isSelected ? colors.onPrimary : colors.onSurfaceVariant;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.relatedItemGap),
      decoration: BoxDecoration(
        color: isSelected ? colors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(
          AppRadius.navigationDestinationRadius,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.compactItemGap,
        children: [
          Icon(
            destination.icon as IconData,
            size: AppIconSizes.navigationDestination(context),
            color: foreground,
            applyTextScaling: false,
          ),
          Text(
            destination.label,
            textAlign: TextAlign.center,
            style: context.appTypography.navigationLabel.copyWith(
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
