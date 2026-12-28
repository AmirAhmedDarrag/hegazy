import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../utils/date_time_manager.dart';
import 'app_text_field.dart';

/// Read-only text field that opens [AppDateTimeManager.pickDay] on tap.
///
/// Pass [first] / [last] as `null` to use the default picker range (wide past/future).
/// [initial] seeds the controller when it is empty.
class DatePickerFormField extends StatefulWidget {
  const DatePickerFormField({
    super.key,
    required this.controller,
    required this.hintText,
    this.labelText,
    this.first,
    this.last,
    this.initial,
    this.onDateChanged,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.enabled = true,
    this.maxLength,
    this.maxLines = 1,
    this.textAlign = TextAlign.start,
    this.prefix,
    this.suffix,
    this.inputFormatters,
    this.autovalidateMode,
    this.fillColor,
    this.borderColor,
    this.borderRadius,
    this.decoration,
    this.dateFormatPattern = 'dd MMM yyyy',
  });

  /// Birth date: selectable from [first] (default 1900) through [last] (default today).
  factory DatePickerFormField.birthday({
    Key? key,
    required TextEditingController controller,
    required String hintText,
    String? labelText,
    DateTime? first,
    DateTime? last,
    DateTime? initial,
    ValueChanged<DateTime>? onDateChanged,
    FormFieldValidator<String>? validator,
    FormFieldSetter<String>? onSaved,
    ValueChanged<String>? onChanged,
    bool enabled = true,
    int? maxLength,
    int maxLines = 1,
    TextAlign textAlign = TextAlign.start,
    AppTextFieldAffix? prefix,
    AppTextFieldAffix? suffix,
    List<TextInputFormatter>? inputFormatters,
    AutovalidateMode? autovalidateMode,
    Color? fillColor,
    Color? borderColor,
    double? borderRadius,
    InputDecoration? decoration,
    String dateFormatPattern = 'dd MMM yyyy',
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DatePickerFormField(
      key: key,
      controller: controller,
      hintText: hintText,
      labelText: labelText,
      first: first ?? DateTime(1900),
      last: last ?? today,
      initial: initial,
      onDateChanged: onDateChanged,
      validator: validator,
      onSaved: onSaved,
      onChanged: onChanged,
      enabled: enabled,
      maxLength: maxLength,
      maxLines: maxLines,
      textAlign: textAlign,
      prefix: prefix,
      suffix: suffix ?? const AppTextFieldAffix.icon(Icons.date_range),
      inputFormatters: inputFormatters,
      autovalidateMode: autovalidateMode,
      fillColor: fillColor,
      borderColor: borderColor,
      borderRadius: borderRadius,
      decoration: decoration,
      dateFormatPattern: dateFormatPattern,
    );
  }

  final TextEditingController controller;
  final String hintText;
  final String? labelText;
  final DateTime? first;
  final DateTime? last;
  final DateTime? initial;
  final ValueChanged<DateTime>? onDateChanged;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final int? maxLength;
  final int maxLines;
  final TextAlign textAlign;
  final AppTextFieldAffix? prefix;
  final AppTextFieldAffix? suffix;
  final List<TextInputFormatter>? inputFormatters;
  final AutovalidateMode? autovalidateMode;
  final Color? fillColor;
  final Color? borderColor;
  final double? borderRadius;
  final InputDecoration? decoration;
  final String dateFormatPattern;

  @override
  State<DatePickerFormField> createState() => _DatePickerFormFieldState();
}

class _DatePickerFormFieldState extends State<DatePickerFormField> {
  @override
  void initState() {
    super.initState();
    _applyInitialIfNeeded();
  }

  @override
  void didUpdateWidget(covariant DatePickerFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initial != widget.initial &&
        widget.initial != null &&
        widget.controller.text.isEmpty) {
      _applyInitialIfNeeded();
    }
  }

  void _applyInitialIfNeeded() {
    final initial = widget.initial;
    if (initial == null) return;
    if (widget.controller.text.isNotEmpty) return;
    widget.controller.text = AppDateTimeManager.format(
      initial,
      pattern: widget.dateFormatPattern,
    );
  }

  Future<void> _openPicker() async {
    if (!widget.enabled) return;
    final parsed = AppDateTimeManager.tryParse(
      widget.controller.text,
      pattern: widget.dateFormatPattern,
    );
    final initial = parsed ?? widget.initial ?? DateTime.now();
    final picked = await AppDateTimeManager.pickDay(
      context,
      initialDate: initial,
      firstDate: widget.first,
      lastDate: widget.last,
    );
    if (picked == null || !mounted) return;
    final formatted = AppDateTimeManager.format(
      picked,
      pattern: widget.dateFormatPattern,
    );
    widget.controller.text = formatted;
    widget.onDateChanged?.call(picked);
    widget.onChanged?.call(formatted);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: widget.controller,
      hintText: widget.hintText,
      labelText: widget.labelText,
      readOnly: true,
      enabled: widget.enabled,
      validator: widget.validator,
      onSaved: widget.onSaved,
      onChanged: widget.onChanged,
      maxLength: widget.maxLength,
      maxLines: widget.maxLines,
      textAlign: widget.textAlign,
      prefix: widget.prefix,
      suffix: widget.suffix ?? const AppTextFieldAffix.icon(Icons.date_range),
      inputFormatters: widget.inputFormatters,
      autovalidateMode: widget.autovalidateMode,
      fillColor: widget.fillColor,
      borderColor: widget.borderColor,
      borderRadius: widget.borderRadius,
      decoration: widget.decoration,
      onTap: _openPicker,
    );
  }
}
