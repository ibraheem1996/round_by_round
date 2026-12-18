import 'package:flutter/widgets.dart';

import '../design_system/app_text_scale_limits.dart';

/// Keeps titles readable within the height and available width of an app bar.
class AppToolbarTitle extends StatelessWidget {
  const AppToolbarTitle(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.toolbar,
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
