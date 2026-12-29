import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_page_frame.dart';
import '../../../../shared/widgets/app_wheel_picker.dart';

class WorkoutStartDateSheet extends StatefulWidget {
  const WorkoutStartDateSheet({
    required this.startedAt,
    required this.onChanged,
    super.key,
  });

  final DateTime startedAt;
  final ValueChanged<DateTime> onChanged;

  @override
  State<WorkoutStartDateSheet> createState() => _WorkoutStartDateSheetState();
}

class _WorkoutStartDateSheetState extends State<WorkoutStartDateSheet> {
  late final _firstYear = widget.startedAt.year - 100;
  late int _year = widget.startedAt.year;
  late int _month = widget.startedAt.month;
  late final _dayWheel = FixedExtentScrollController(
    initialItem: widget.startedAt.day - 1,
  );
  late final _monthWheel = FixedExtentScrollController(initialItem: _month - 1);
  late final _yearWheel = FixedExtentScrollController(
    initialItem: _year - _firstYear,
  );

  int get _daysInMonth => DateUtils.getDaysInMonth(_year, _month);

  void _selectMonthOrYear({required int year, required int month}) {
    final days = DateUtils.getDaysInMonth(year, month);
    if (_dayWheel.selectedItem >= days) _dayWheel.jumpToItem(days - 1);

    setState(() {
      _year = year;
      _month = month;
    });
    widget.onChanged(_selectedDate());
  }

  DateTime _selectedDate() {
    final year = _firstYear + _yearWheel.selectedItem;
    final month = _monthWheel.selectedItem + 1;
    final days = DateUtils.getDaysInMonth(year, month);
    final day = (_dayWheel.selectedItem + 1).clamp(1, days);
    return widget.startedAt.copyWith(year: year, month: month, day: day);
  }

  @override
  void dispose() {
    _dayWheel.dispose();
    _monthWheel.dispose();
    _yearWheel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final numbers = NumberFormat('0', strings.localeName);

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
                  label: strings.workoutFinishDay,
                  controller: _dayWheel,
                  itemCount: _daysInMonth,
                  labelAt: (index) => numbers.format(index + 1),
                  onSelectedItemChanged: (_) =>
                      widget.onChanged(_selectedDate()),
                ),
              ),
              Expanded(
                child: AppLabeledWheel(
                  label: strings.workoutFinishMonth,
                  controller: _monthWheel,
                  itemCount: 12,
                  labelAt: (index) => numbers.format(index + 1),
                  onSelectedItemChanged: (index) =>
                      _selectMonthOrYear(year: _year, month: index + 1),
                ),
              ),
              Expanded(
                flex: 2,
                child: AppLabeledWheel(
                  label: strings.workoutFinishYear,
                  controller: _yearWheel,
                  itemCount: 201,
                  labelAt: (index) => numbers.format(_firstYear + index),
                  onSelectedItemChanged: (index) => _selectMonthOrYear(
                    year: _firstYear + index,
                    month: _month,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          AppButton.primary(
            label: strings.activeWorkoutDone,
            onPressed: () => Navigator.of(context).pop(_selectedDate()),
          ),
        ],
      ),
    );
  }
}
