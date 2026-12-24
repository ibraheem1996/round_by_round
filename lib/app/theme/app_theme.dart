import 'package:material_ui/material_ui.dart';

import '../../shared/design_system/app_icon_sizes.dart';
import '../../shared/design_system/app_radius.dart';
import '../../shared/design_system/app_spacing.dart';
import 'app_typography.dart';

final lightTheme = _buildAppTheme(ThemeData.light());
final darkTheme = _buildAppTheme(ThemeData.dark());

ThemeData _buildAppTheme(ThemeData defaults) {
  final dark = defaults.brightness == Brightness.dark;
  final scheme = defaults.colorScheme.copyWith(
    primary: const Color(0xFFEA580C),
    onPrimary: const Color(0xFF0E1013),
    tertiary: dark ? const Color(0xFF10B981) : const Color(0xFF059669),
    onTertiary: const Color(0xFF0E1013),
    error: dark ? const Color(0xFFF45151) : const Color(0xFFDC2626),
    onError: dark ? const Color(0xFF0E1013) : Colors.white,

    surface: dark ? const Color(0xFF0E1013) : const Color(0xFFFAF8F5),
    onSurface: dark ? const Color(0xFFF9FAFB) : const Color(0xFF111827),

    surfaceContainerLow: dark ? const Color(0xFF16181D) : Colors.white,

    surfaceContainer: dark ? const Color(0xFF1E2229) : const Color(0xFFF3F4F6),

    surfaceContainerHigh: dark
        ? const Color(0xFF262B34)
        : const Color(0xFFEDEFF2),

    outlineVariant: dark ? const Color(0xFF262930) : const Color(0xFFE5E7EB),

    onSurfaceVariant: dark ? const Color(0xFFA3A3A3) : const Color(0xFF4B5563),
  );
  const primaryButtonStyle = ButtonStyle(
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(AppRadius.primaryButtonRadius),
        ),
      ),
    ),
  );
  return defaults.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarThemeData(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleSpacing: AppSpacing.relatedItemGap,
      iconTheme: IconThemeData(
        color: scheme.onSurfaceVariant,
        applyTextScaling: false,
      ),
    ),
    popupMenuTheme: defaults.popupMenuTheme.copyWith(
      iconColor: scheme.onSurfaceVariant,
    ),
    filledButtonTheme: const FilledButtonThemeData(style: primaryButtonStyle),
    outlinedButtonTheme: const OutlinedButtonThemeData(
      style: primaryButtonStyle,
    ),
    cardTheme: defaults.cardTheme.copyWith(
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(
          Radius.circular(AppRadius.cardRadius),
        ),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerLow,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    iconTheme: IconThemeData(applyTextScaling: true),
  );
}

Widget buildResponsiveAppBarTheme(BuildContext context, Widget? child) {
  final appBarTheme = AppBarTheme.of(context);
  final iconTheme = appBarTheme.iconTheme?.copyWith(
    size: AppIconSizes.toolbarControl(context),
  );
  return AppBarTheme(
    data: appBarTheme.copyWith(
      titleTextStyle: context.appTypography.appBarTitle,
      iconTheme: iconTheme,
      actionsIconTheme: iconTheme,
    ),
    child: child ?? const SizedBox.shrink(),
  );
}
