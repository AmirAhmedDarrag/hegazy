import 'package:flutter/material.dart';

import '../../theme/extensions/context_extensions.dart';
import '../../theme/foundations/foundations.dart';
import 'app_text_field.dart';

/// Form dropdown with internal state, generic items, and customizable item UI.
class AppDropdown<T> extends StatefulWidget {
  const AppDropdown({
    super.key,
    this.labelText,
    this.hintText,
    this.initialValue,
    required this.items,
    this.itemLabelBuilder,
    this.itemIconBuilder,
    this.itemTextStyle,
    this.itemPadding,
    this.selectedItemPadding,
    this.onChanged,
    this.validator,
    this.borderRadius,
    this.borderColor,
    this.fillColor,
    this.decoration,
    this.autovalidateMode,
    this.enabled = true,
    this.prefix,
    this.dropdownIcon,
  });

  final String? labelText;
  final String? hintText;
  final T? initialValue;
  final List<T> items;
  final String Function(T item)? itemLabelBuilder;
  final Widget Function(T item)? itemIconBuilder;
  final TextStyle? itemTextStyle;
  final EdgeInsetsGeometry? itemPadding;
  final EdgeInsetsGeometry? selectedItemPadding;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;
  final double? borderRadius;
  final Color? borderColor;
  final Color? fillColor;
  final InputDecoration? decoration;
  final AutovalidateMode? autovalidateMode;
  final bool enabled;
  final AppTextFieldAffix? prefix;
  final Widget? dropdownIcon;

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  T? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant AppDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      _selected = widget.initialValue;
    }
  }

  InputDecoration _mergedInputDecoration(BuildContext context) {
    final scheme = context.colorScheme;
    final styles = context.textStyles;
    final themeDec = context.theme.inputDecorationTheme;
    final r = widget.borderRadius ?? AppRadius.md;
    final outlineColor = widget.borderColor ?? scheme.outline;

    OutlineInputBorder outlineBorder(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(r),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final d = (widget.decoration ?? const InputDecoration()).applyDefaults(
      themeDec,
    );

    final prefixIcon = widget.prefix == null
        ? d.prefixIcon
        : Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.md,
              end: AppSpacing.sm,
            ),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              alignment: AlignmentDirectional.centerStart,
              child: widget.prefix!.build(context, scheme.onSurfaceVariant),
            ),
          );

    return d.copyWith(
      hintText: widget.hintText ?? d.hintText,
      labelText: widget.labelText ?? d.labelText,
      prefixIcon: prefixIcon,
      filled: d.filled ?? true,
      fillColor: widget.fillColor ?? d.fillColor ?? scheme.surface,
      hintStyle: context.textTheme.bodyLarge
          ?.copyWith(color: scheme.onSurfaceVariant)
          .merge(d.hintStyle ?? const TextStyle()),
      labelStyle: context.textTheme.bodyLarge
          ?.copyWith(color: scheme.onSurfaceVariant)
          .merge(d.labelStyle ?? const TextStyle()),
      errorStyle: styles.bodySmallError.merge(
        d.errorStyle ?? const TextStyle(),
      ),
      border: outlineBorder(outlineColor),
      enabledBorder: outlineBorder(outlineColor),
      focusedBorder: outlineBorder(scheme.primary, width: 2),
      errorBorder: outlineBorder(scheme.error),
      focusedErrorBorder: outlineBorder(scheme.error, width: 2),
      disabledBorder: outlineBorder(outlineColor.withValues(alpha: 0.38)),
      contentPadding:
          d.contentPadding ??
          EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final r = widget.borderRadius ?? AppRadius.md;

    final dec = _mergedInputDecoration(context);
    final menuTextStyle = widget.itemTextStyle ?? context.textTheme.bodyLarge;
    final effectiveItemPadding =
        widget.itemPadding ??
        EdgeInsetsDirectional.only(start: AppSpacing.xl, end: AppSpacing.xl);
    final menuItems = widget.items
        .map(
          (item) => DropdownMenuItem<T>(
            value: item,
            child: Padding(
              padding: effectiveItemPadding,
              child: Row(
                children: [
                  if (widget.itemIconBuilder != null) ...[
                    widget.itemIconBuilder!(item),
                    SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      widget.itemLabelBuilder?.call(item) ?? item.toString(),
                      style: menuTextStyle,
                      textAlign: TextAlign.start,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .toList();
    final selectedItems = widget.items
        .map(
          (item) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: widget.selectedItemPadding ?? EdgeInsets.zero,
              child: Text(
                widget.itemLabelBuilder?.call(item) ?? item.toString(),
                style: menuTextStyle,
                textAlign: TextAlign.start,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        )
        .toList();

    return DropdownButtonFormField<T>(
      initialValue: _selected,
      items: menuItems,
      selectedItemBuilder: (_) => selectedItems,
      onChanged: widget.enabled
          ? (v) {
              setState(() => _selected = v);
              widget.onChanged?.call(v);
            }
          : null,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      isExpanded: true,
      style: context.textTheme.bodyLarge,
      decoration: dec,
      dropdownColor: scheme.surface,
      borderRadius: BorderRadius.circular(r),
      icon: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child:
            widget.dropdownIcon ??
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: scheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
