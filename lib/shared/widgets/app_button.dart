import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_typography.dart';
import '../design_system/app_icon_sizes.dart';
import '../design_system/app_spacing.dart';
import '../design_system/app_text_scale_limits.dart';
import '../design_system/app_text_scale_value.dart';

enum _AppButtonRole { primary, toolbar, destructive, back, minimize }

class AppButton extends StatelessWidget {
  const AppButton.primary({
    required String this.label,
    required this.onPressed,
    super.key,
  }) : _role = _AppButtonRole.primary,
       icon = null;

  const AppButton.toolbar({
    required String this.label,
    required this.onPressed,
    this.icon,
    super.key,
  }) : _role = _AppButtonRole.toolbar;

  const AppButton.destructive({
    required String this.label,
    required this.onPressed,
    super.key,
  }) : _role = _AppButtonRole.destructive,
       icon = null;

  const AppButton.back({required this.onPressed, super.key})
    : _role = _AppButtonRole.back,
      label = null,
      icon = Icons.arrow_back;

  const AppButton.minimize({
    required String this.label,
    required this.onPressed,
    super.key,
  }) : _role = _AppButtonRole.minimize,
       icon = Icons.keyboard_double_arrow_down_sharp;

  final _AppButtonRole _role;
  final String? label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    switch (_role) {
      case _AppButtonRole.back:
      case _AppButtonRole.minimize:
      case _AppButtonRole.toolbar:
        return _buildToolbarButton(context);
      case _AppButtonRole.primary:
      case _AppButtonRole.destructive:
        return MediaQuery.withClampedTextScaling(
          maxScaleFactor: AppTextScaleLimits.primaryButton,
          child: AdaptiveButton(
            useNative: !AppTextScaleValue.isLargeOrHigher(context),

            label: label!,
            enabled: onPressed != null,
            onPressed: onPressed,
            color: _role == _AppButtonRole.destructive
                ? colors.error
                : colors.primary,
            style: _role == _AppButtonRole.destructive
                ? AdaptiveButtonStyle.bordered
                : AdaptiveButtonStyle.prominentGlass,
          ),
        );
    }
  }

  Widget _buildToolbarButton(BuildContext context) {
    final label =
        this.label ?? MaterialLocalizations.of(context).backButtonTooltip;
    final icon = this.icon;
    final isAction = _role == _AppButtonRole.toolbar;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.toolbar,
      child: Builder(
        builder: (context) {
          final colors = Theme.of(context).colorScheme;

          final button = AdaptiveButton.child(
            enabled: onPressed != null,
            onPressed: onPressed,
            color: isAction ? colors.primary : null,
            style: isAction
                ? AdaptiveButtonStyle.prominentGlass
                : AdaptiveButtonStyle.glass,
            size: AdaptiveButtonSize.medium,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.buttonHorizontalPadding,
            ),
            child: icon == null
                ? Text(label, style: context.appTypography.toolbarActionLabel)
                : Icon(
                    icon,
                    size: AppIconSizes.compactControl(context),
                    applyTextScaling: false,
                  ),
          );

          return icon == null ? button : Tooltip(message: label, child: button);
        },
      ),
    );
  }
}
