import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_typography.dart';
import '../design_system/app_control_sizes.dart';
import '../design_system/app_radius.dart';
import '../design_system/app_spacing.dart';
import '../design_system/app_text_scale_value.dart';

class AppWheelPicker extends StatefulWidget {
  const AppWheelPicker({
    super.key,
    required this.controller,
    required this.itemExtent,
    required this.itemCount,
    required this.itemBuilder,
    required this.onSelectedItemChanged,
    this.visibleItemCount = 5,
    this.canEdit = true,
    this.enableHapticFeedback = true,
    this.enableSound = true,
  });

  final FixedExtentScrollController controller;
  final double itemExtent;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final ValueChanged<int> onSelectedItemChanged;
  final int visibleItemCount;
  final bool canEdit;
  final bool enableHapticFeedback;
  final bool enableSound;

  @override
  State<AppWheelPicker> createState() => _AppWheelPickerState();
}

class _AppWheelPickerState extends State<AppWheelPicker> {
  static const double _magnification = 1.15;
  static const double _squeeze = 1.40;
  static const double _diameterRatio = 1.35;
  static const double _unselectedOpacity = 0.3;

  late int _lastReportedIndex = widget.controller.initialItem;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: widget.itemExtent * widget.visibleItemCount,
      child: AbsorbPointer(
        absorbing: !widget.canEdit,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: double.infinity,
              height: widget.itemExtent * _magnification,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(
                  AppRadius.wheelSelectionRadius,
                ),
              ),
            ),
            NotificationListener<ScrollEndNotification>(
              onNotification: (notification) {
                if (!widget.canEdit) {
                  return false;
                }

                final index = widget.controller.selectedItem;

                if (index != _lastReportedIndex) {
                  _lastReportedIndex = index;
                  widget.onSelectedItemChanged(index);
                }

                return false;
              },
              child: ListWheelScrollView.useDelegate(
                controller: widget.controller,
                physics: const FixedExtentScrollPhysics(),
                itemExtent: widget.itemExtent,
                diameterRatio: _diameterRatio,
                squeeze: _squeeze,
                useMagnifier: true,
                magnification: _magnification,
                overAndUnderCenterOpacity: _unselectedOpacity,
                onSelectedItemChanged: (_) {
                  if (!widget.canEdit) return;

                  if (widget.enableHapticFeedback) {
                    HapticFeedback.selectionClick();
                  }

                  if (widget.enableSound) {
                    SystemSound.play(SystemSoundType.tick);
                  }
                },
                childDelegate: ListWheelChildBuilderDelegate(
                  childCount: widget.itemCount,
                  builder: widget.itemBuilder,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppLabeledWheel extends StatelessWidget {
  const AppLabeledWheel({
    required this.label,
    required this.controller,
    required this.itemCount,
    required this.labelAt,
    this.onSelectedItemChanged,
    super.key,
  });

  final String label;
  final FixedExtentScrollController controller;
  final int itemCount;
  final String Function(int index) labelAt;
  final ValueChanged<int>? onSelectedItemChanged;

  @override
  Widget build(BuildContext context) {
    final valueStyle = context.appTypography.wheelValue;
    final fontSize =
        valueStyle.fontSize ?? AppTextScaleValue.defaultBaseFontSize;
    final scaledTextHeight = MediaQuery.textScalerOf(context).scale(fontSize);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, textAlign: TextAlign.center),
        AppWheelPicker(
          controller: controller,
          itemExtent: (scaledTextHeight + AppSpacing.sectionGap).clamp(
            AppControlSizes.minimumTapTarget,
            double.infinity,
          ),
          itemCount: itemCount,
          visibleItemCount: 3,
          onSelectedItemChanged: (index) => onSelectedItemChanged?.call(index),
          itemBuilder: (context, index) => Center(
            child: Text(
              labelAt(index),
              style: valueStyle,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
