import 'package:flutter/widgets.dart';

import 'app_text_scale_value.dart';
import 'app_window_class.dart';

abstract final class AppIconSizes {
  static double navigationDestination(BuildContext context) =>
      _responsive(context, compact: 24, medium: 25, expanded: 26);

  static double buttonAction(BuildContext context) =>
      _responsive(context, compact: 21, medium: 22, expanded: 23);

  static double summaryCard(BuildContext context) =>
      _responsive(context, compact: 20, medium: 23, expanded: 26);

  static double compactControl(BuildContext context) {
    final baseSize = _responsive(
      context,
      compact: 19,
      medium: 21,
      expanded: 23,
    );
    return _increaseSize(context, baseSize);
  }

  static double toolbarControl(BuildContext context) {
    final baseSize = _responsive(
      context,
      compact: 24,
      medium: 25,
      expanded: 26,
    );
    return _increaseSize(context, baseSize);
  }

  static double _responsive(
    BuildContext context, {
    required double compact,
    required double medium,
    required double expanded,
  }) {
    return switch (AppWindowClass.fromContext(context)) {
      AppWindowClass.compact => compact,
      AppWindowClass.medium => medium,
      AppWindowClass.expanded => expanded,
    };
  }

  static double _increaseSize(
    BuildContext context,
    double size, {
    double largeIncrease = 6,
    double extraLargeIncrease = 10,
  }) {
    return AppTextScaleValue.resolve<double>(
      context,
      normal: size,
      large: size + largeIncrease,
      extraLarge: size + extraLargeIncrease,
    );
  }
}
