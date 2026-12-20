import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/widgets.dart';

abstract final class AppBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    double heightFraction = 0.75,
    bool isDismissible = true,
    bool showDragHandle = true,
  }) {
    return AdaptiveBottomSheet.show<T>(
      context: context,
      builder: builder,
      detents: [AdaptiveSheetDetent.fraction(heightFraction)],
      isDismissible: isDismissible,
      showDragHandle: showDragHandle,
    );
  }
}
