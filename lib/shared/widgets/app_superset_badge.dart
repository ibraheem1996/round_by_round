import 'package:material_ui/material_ui.dart';

import '../design_system/app_radius.dart';
import '../design_system/app_spacing.dart';
import '../design_system/app_text_scale_limits.dart';

class AppSupersetBadge extends StatelessWidget {
  const AppSupersetBadge({required this.color, super.key});

  final Color color;

  static Map<int, Color> colorsFor({
    required Iterable<int> supersetIds,
    required Brightness brightness,
  }) {
    final orderedIds = supersetIds.toSet().toList()..sort();
    final usedColors = <int>{};
    final colors = <int, Color>{};
    for (final supersetId in orderedIds) {
      final hue = (supersetId * 137.508) % 360;
      final preferredColor = HSLColor.fromAHSL(
        1,
        hue,
        0.65,
        brightness == Brightness.dark ? 0.4 : 0.78,
      ).toColor();
      var rgb = preferredColor.toARGB32() & 0xffffff;
      while (!usedColors.add(rgb)) {
        rgb = (rgb + 1) & 0xffffff;
      }
      colors[supersetId] = Color(0xff000000 | rgb);
    }
    return colors;
  }

  @override
  Widget build(BuildContext context) {
    final foreground = color.computeLuminance() >= 0.179
        ? Colors.black
        : Colors.white;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.badgeRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.badgeHorizontalPadding,
          vertical: AppSpacing.badgeVerticalPadding,
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: AppTextScaleLimits.badge,
          child: Text(
            'Superset',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}
