import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_typography.dart';
import '../../l10n/app_localizations.dart';
import '../design_system/app_spacing.dart';
import '../design_system/app_text_scale_limits.dart';
import 'app_page_frame.dart';
import 'app_safe_area.dart';
import 'app_wheel_picker.dart';

class AppNumericValueSheet extends StatefulWidget {
  const AppNumericValueSheet({
    required this.label,
    required this.initialValue,
    required this.allowsDecimal,
    required this.wheelValues,
    required this.onChanged,
    super.key,
  });

  final String label;
  final num? initialValue;
  final bool allowsDecimal;

  /// Preset values in ascending order. The sheet adds an empty option.
  final List<num> wheelValues;
  final ValueChanged<num?> onChanged;

  @override
  State<AppNumericValueSheet> createState() => _AppNumericValueSheetState();
}

class _AppNumericValueSheetState extends State<AppNumericValueSheet> {
  late num? _value = widget.initialValue;
  late final _wheelValues = <num?>[null, ...widget.wheelValues];
  late final FixedExtentScrollController _wheel;

  @override
  void initState() {
    super.initState();
    _wheel = FixedExtentScrollController(initialItem: _indexForValue(_value));
  }

  @override
  void dispose() {
    _wheel.dispose();
    super.dispose();
  }

  int _indexForValue(num? value) {
    final index = _wheelValues.indexOf(value);
    if (value == null || index >= 0) return index;

    final nextIndex = _wheelValues.indexWhere(
      (option) => option != null && option > value,
    );
    final insertionIndex = nextIndex < 0 ? _wheelValues.length : nextIndex;
    _wheelValues.insert(insertionIndex, value);
    return insertionIndex;
  }

  void _changeValue(num? value) {
    if (value == _value) return;
    _value = value;
    widget.onChanged(value);
  }

  Future<void> _enterNumber(num? value) async {
    final previousValue = _value;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _NumericEntrySheet(
        label: widget.label,
        initialValue: value,
        allowsDecimal: widget.allowsDecimal,
        onChanged: _changeValue,
      ),
    );
    if (!mounted || previousValue == _value) return;

    final selectedIndex = _indexForValue(_value);
    setState(() {});
    // An exact value may add a new item to the wheel.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _wheel.hasClients) _wheel.jumpToItem(selectedIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    final numbers = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    )..maximumFractionDigits = 6;

    return _NumericSheetFrame(
      builder: (context, constraints) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.relatedItemGap,
        children: [
          Text(widget.label, style: context.appTypography.routeHeaderTitle),
          AppWheelPicker(
            controller: _wheel,
            itemExtent: kMinInteractiveDimension,
            visibleItemCount: constraints.maxHeight < 310 ? 3 : 5,
            itemCount: _wheelValues.length,
            enableSound: false,
            changeReportingBehavior: ChangeReportingBehavior.onScrollEnd,
            onSelectedItemChanged: (index) => _changeValue(_wheelValues[index]),
            itemBuilder: (context, index) {
              final value = _wheelValues[index];
              return Center(
                child: TextButton(
                  onPressed: () => _enterNumber(value),
                  child: Text(value == null ? '—' : numbers.format(value)),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NumericEntrySheet extends StatefulWidget {
  const _NumericEntrySheet({
    required this.label,
    required this.initialValue,
    required this.allowsDecimal,
    required this.onChanged,
  });

  final String label;
  final num? initialValue;
  final bool allowsDecimal;
  final ValueChanged<num> onChanged;

  @override
  State<_NumericEntrySheet> createState() => _NumericEntrySheetState();
}

class _NumericEntrySheetState extends State<_NumericEntrySheet> {
  late final TextEditingController _number;
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    final rawValue = widget.initialValue?.toString() ?? '';
    final text = rawValue.endsWith('.0')
        ? rawValue.substring(0, rawValue.length - 2)
        : rawValue;
    _number = TextEditingController.fromValue(
      TextEditingValue(
        text: text,
        selection: TextSelection(baseOffset: 0, extentOffset: text.length),
      ),
    );
  }

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _changeNumber(String text) {
    final normalized = text.trim().replaceAll('٫', '.').replaceAllMapped(
      RegExp(r'[٠-٩۰-۹]'),
      (match) {
        final code = match[0]!.codeUnitAt(0);
        return (code >= 0x06F0 ? code - 0x06F0 : code - 0x0660).toString();
      },
    );
    final value = widget.allowsDecimal
        ? double.tryParse(normalized)
        : int.tryParse(normalized, radix: 10);
    final isValid =
        value != null &&
        value.isFinite &&
        value >= 0 &&
        !normalized.startsWith('-');

    final invalid = normalized.isNotEmpty && !isValid;
    if (invalid != _invalid) setState(() => _invalid = invalid);
    if (isValid) widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return _NumericSheetFrame(
      builder: (context, _) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: AppTextScaleLimits.textField,
        child: TextField(
          controller: _number,
          autofocus: true,
          keyboardType: TextInputType.numberWithOptions(
            decimal: widget.allowsDecimal,
          ),
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: widget.label,
            errorText: _invalid ? strings.numericValueInvalid : null,
          ),
          onChanged: _changeNumber,
          onSubmitted: (_) {
            if (!_invalid) Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}

class _NumericSheetFrame extends StatelessWidget {
  const _NumericSheetFrame({required this.builder});

  final LayoutWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: AppSafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: SingleChildScrollView(
                padding: AppScreenInsets.resolve(constraints),
                child: builder(context, constraints),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
