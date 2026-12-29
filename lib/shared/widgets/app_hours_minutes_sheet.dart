import 'dart:math';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../design_system/app_spacing.dart';
import 'app_button.dart';
import 'app_page_frame.dart';
import 'app_wheel_picker.dart';

class AppHoursMinutesSheet extends StatefulWidget {
  const AppHoursMinutesSheet({
    required this.initialDuration,
    required this.confirmLabel,
    required this.onChanged,
    super.key,
  });

  final Duration initialDuration;
  final String confirmLabel;
  final ValueChanged<Duration> onChanged;

  @override
  State<AppHoursMinutesSheet> createState() => _AppHoursMinutesSheetState();
}

class _AppHoursMinutesSheetState extends State<AppHoursMinutesSheet> {
  late final _hoursWheel = FixedExtentScrollController(
    initialItem: widget.initialDuration.inHours,
  );
  late final _minutesWheel = FixedExtentScrollController(
    initialItem: widget.initialDuration.inMinutes % 60,
  );

  @override
  void dispose() {
    _hoursWheel.dispose();
    _minutesWheel.dispose();
    super.dispose();
  }

  Duration _selectedDuration() {
    final duration = Duration(
      hours: _hoursWheel.selectedItem,
      minutes: _minutesWheel.selectedItem,
    );
    return duration.inMinutes == widget.initialDuration.inMinutes
        ? widget.initialDuration
        : duration;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final numbers = NumberFormat.decimalPattern(strings.localeName);

    return AppPageFrame(
      maxContentWidth: 440,
      child: ListView(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: AppSpacing.relatedItemGap,
            children: [
              Expanded(
                child: AppLabeledWheel(
                  label: strings.durationHours,
                  controller: _hoursWheel,
                  itemCount: max(24, widget.initialDuration.inHours + 1),
                  labelAt: numbers.format,
                  onSelectedItemChanged: (_) =>
                      widget.onChanged(_selectedDuration()),
                ),
              ),
              Expanded(
                child: AppLabeledWheel(
                  label: strings.durationMinutes,
                  controller: _minutesWheel,
                  itemCount: 60,
                  labelAt: numbers.format,
                  onSelectedItemChanged: (_) =>
                      widget.onChanged(_selectedDuration()),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          AppButton.primary(
            label: widget.confirmLabel,
            onPressed: () => Navigator.of(context).pop(_selectedDuration()),
          ),
        ],
      ),
    );
  }
}
