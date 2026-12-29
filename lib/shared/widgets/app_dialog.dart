import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/widgets.dart';

abstract final class AppDialog {
  static Future<void> alert({
    required BuildContext context,
    required String title,
    String? message,
    required String closeLabel,
  }) {
    return AdaptiveAlertDialog.show(
      context: context,
      title: title,
      message: message,
      actions: [AlertAction(title: closeLabel, onPressed: () {})],
    );
  }

  static Future<bool> confirm({
    required BuildContext context,
    required String title,
    required String message,
    required String cancelLabel,
    required String confirmLabel,
  }) async {
    final confirmed = await AdaptiveAlertDialog.showWithResult<bool>(
      context: context,
      title: title,
      message: message,
      actionsBuilder: (dialogContext) => [
        AlertAction(
          title: cancelLabel,
          style: AlertActionStyle.cancel,
          onPressed: () {},
        ),
        AlertAction(
          title: confirmLabel,
          style: AlertActionStyle.destructive,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    );
    return confirmed == true;
  }
}
