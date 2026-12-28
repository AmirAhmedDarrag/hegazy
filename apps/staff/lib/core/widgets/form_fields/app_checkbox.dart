import 'package:flutter/material.dart';

import '../../theme/extensions/context_extensions.dart';
import '../../theme/foundations/foundations.dart';

class AppCheckBox extends StatefulWidget {
  const AppCheckBox({
    super.key,
    this.initialValue = false,
    this.label,
    this.onChanged,
    this.enabled = true,
    this.activeColor,
    this.validator,
  });

  final bool initialValue;
  final Widget? label;
  final ValueChanged<bool>? onChanged;
  final bool enabled;
  final Color? activeColor;
  final FormFieldValidator<bool>? validator;

  @override
  State<AppCheckBox> createState() => _AppCheckBoxState();
}

class _AppCheckBoxState extends State<AppCheckBox> {
  late bool _checked;
  final GlobalKey<FormFieldState<bool>> _fieldKey =
      GlobalKey<FormFieldState<bool>>();

  @override
  void initState() {
    super.initState();
    _checked = widget.initialValue;
  }

  void _setValue(bool value) {
    if (!widget.enabled) return;
    setState(() => _checked = value);
    _fieldKey.currentState?.didChange(value);
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final activeColor = widget.activeColor ?? scheme.primary;

    return FormField<bool>(
      key: _fieldKey,
      initialValue: _checked,
      validator: widget.validator,
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: widget.enabled ? () => _setValue(!_checked) : null,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    value: _checked,
                    onChanged: widget.enabled
                        ? (v) => _setValue(v ?? false)
                        : null,
                    activeColor: activeColor,
                    side: BorderSide(color: scheme.outline),
                  ),
                  if (widget.label != null) Flexible(child: widget.label!),
                ],
              ),
            ),
            if (state.hasError)
              Padding(
                padding: EdgeInsetsDirectional.only(start: AppSpacing.lg),
                child: Text(
                  state.errorText!,
                  style: context.textStyles.bodySmallError,
                ),
              ),
          ],
        );
      },
    );
  }
}
