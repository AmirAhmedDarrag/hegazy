import 'package:fonkhana_license/core/utils/screen_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/extensions/context_extensions.dart';
import '../../theme/foundations/foundations.dart';
import '../../theme/tokens/app_color_filter.dart';

/// Leading or trailing slot: either [AppTextFieldAffix.icon] or [AppTextFieldAffix.svg].
@immutable
class AppTextFieldAffix {
  const AppTextFieldAffix.icon(this.icon)
    : svgAssetPath = null,
      assert(icon != null);

  AppTextFieldAffix.svg(String path) : icon = null, svgAssetPath = path {
    assert(
      path.isNotEmpty,
      'AppTextFieldAffix.svg requires a non-empty asset path.',
    );
  }

  final IconData? icon;
  final String? svgAssetPath;

  Widget build(BuildContext context, Color tint, {double size = 22}) {
    final s = size.fontSize;
    final i = icon;
    if (i != null) {
      return Icon(i, size: s, color: tint);
    }
    final path = svgAssetPath!;
    return SvgPicture.asset(
      path,
      width: s,
      height: s,
      colorFilter: AppColorFilter.tint(tint),
    );
  }
}

/// Application-wide text field: merges [InputDecorationTheme], optional
/// [decoration], and [AppTextStyles] field typography.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.hintText,
    this.labelText,
    this.initialValue,
    this.controller,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.keyboardType,
    this.obscureText = false,
    this.readOnly = false,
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
    this.onTap,
  }) : assert(
         controller == null || initialValue == null,
         'AppTextField: use either controller or initialValue, not both.',
       );

  final String hintText;
  final String? labelText;
  final String? initialValue;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final int? maxLength;
  final int maxLines;
  final TextAlign textAlign;

  /// Optional leading icon or SVG asset path.
  final AppTextFieldAffix? prefix;

  /// Optional trailing icon or SVG (ignored as sole suffix when [obscureText] adds visibility toggle).
  final AppTextFieldAffix? suffix;

  final List<TextInputFormatter>? inputFormatters;
  final AutovalidateMode? autovalidateMode;
  final Color? fillColor;
  final Color? borderColor;
  final double? borderRadius;

  /// Optional layer merged with [ThemeData.inputDecorationTheme] when building the field.
  final InputDecoration? decoration;

  /// Called when the field is tapped (e.g. read-only fields that open a picker).
  final VoidCallback? onTap;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  Widget? _buildPrefix(BuildContext context) {
    final p = widget.prefix;
    if (p == null) return null;
    final scheme = context.colorScheme;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.md,
        end: AppSpacing.xs,
      ),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        alignment: AlignmentDirectional.centerStart,
        child: p.build(context, scheme.onSurfaceVariant),
      ),
    );
  }

  Widget? _buildSuffix(BuildContext context) {
    final scheme = context.colorScheme;
    final tint = scheme.onSurfaceVariant;

    final visibilityToggle = widget.obscureText
        ? IconButton(
            icon: Icon(
              _obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: tint,
            ),
            onPressed: () => setState(() => _obscure = !_obscure),
          )
        : null;

    final s = widget.suffix;
    Widget? affixWidget;
    if (s != null) {
      affixWidget = Padding(
        padding: EdgeInsetsDirectional.only(end: AppSpacing.xs),
        child: s.build(context, tint),
      );
    }

    if (visibilityToggle != null && affixWidget != null) {
      return Row(mainAxisSize: .min, children: [affixWidget, visibilityToggle]);
    }
    return visibilityToggle ?? affixWidget;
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

    return d.copyWith(
      hintText: widget.hintText,
      labelText: widget.labelText,
      prefixIcon: _buildPrefix(context) ?? d.prefixIcon,
      suffixIcon: _buildSuffix(context) ?? d.suffixIcon,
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
    final merged = _mergedInputDecoration(context);

    return TextFormField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      validator: widget.validator,
      onSaved: widget.onSaved,
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      keyboardType: widget.keyboardType,
      obscureText: widget.obscureText && _obscure,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      maxLength: widget.maxLength,
      maxLines: widget.maxLines,
      textAlign: widget.textAlign,
      inputFormatters: widget.inputFormatters,
      autovalidateMode: widget.autovalidateMode,
      style: context.textTheme.bodyLarge,
      decoration: merged,
    );
  }
}
