import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../design_system/app_icon_sizes.dart';
import '../design_system/app_aspect_ratios.dart';
import '../design_system/app_radius.dart';
import '../design_system/app_responsive_value.dart';
import '../design_system/app_text_scale_value.dart';

class AppExerciseThumbnail extends StatelessWidget {
  const AppExerciseThumbnail({
    required this.imageRef,
    required this.availableWidth,
    super.key,
  }) : _compact = false;

  const AppExerciseThumbnail.compact({
    required this.imageRef,
    required this.availableWidth,
    super.key,
  }) : _compact = true;

  final String? imageRef;
  final double availableWidth;
  final bool _compact;

  @override
  Widget build(BuildContext context) {
    final preferredWidth = _compact
        ? AppResponsiveValue.resolve(
            context,
            compact: 48.0,
            medium: 52.0,
            expanded: 56.0,
          )
        : AppResponsiveValue.resolve(
            context,
            compact: 88.0,
            medium: 96.0,
            expanded: 104.0,
          );
    final textScaleIncrease = _compact
        ? 0.0
        : AppTextScaleValue.resolve(
            context,
            normal: 0.0,
            large: 5.0,
            extraLarge: 7.0,
          );
    final width = math.min(
      preferredWidth + textScaleIncrease,
      availableWidth / 3,
    );
    final placeholder = Center(
      child: Icon(
        Icons.image_outlined,
        size: math.min(AppIconSizes.compactControl(context), width / 2),
        applyTextScaling: false,
      ),
    );
    final asset = imageRef;

    return ClipRRect(
      borderRadius: const BorderRadius.all(
        Radius.circular(AppRadius.thumbnailRadius),
      ),
      child: SizedBox(
        width: width,
        child: AspectRatio(
          aspectRatio: AppAspectRatios.cardThumbnail,
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainer,
            child: asset == null || width == 0
                ? placeholder
                : Image.asset(
                    asset,
                    excludeFromSemantics: true,
                    fit: BoxFit.cover,
                    cacheWidth: (width * MediaQuery.devicePixelRatioOf(context))
                        .ceil(),
                    errorBuilder: (_, _, _) => placeholder,
                  ),
          ),
        ),
      ),
    );
  }
}
