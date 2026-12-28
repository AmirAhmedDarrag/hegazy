import '../localization/app_l10n.dart';

/// Shared [FormFieldValidator] helpers (uses global [l10n]).
///
/// Each method returns `null` when valid, or a localized error [String].
abstract final class ValidationUtils {
  ValidationUtils._();

  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w.-]+\.\w{2,}$');

  /// E.164-style: optional `+`, then 8–15 digits (spaces, dashes, parens stripped).
  static final RegExp _phoneCompact = RegExp(r'^\+?[0-9]{8,15}$');

  static String? validateEmail(String? value) {
    final t = value?.trim() ?? '';
    if (t.isEmpty) return l10n.fieldRequired;
    if (!_emailRegex.hasMatch(t)) return l10n.invalidEmail;
    return null;
  }

  static String? validatePhone(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return l10n.fieldRequired;
    final compact = raw.replaceAll(RegExp(r'[\s\-().]'), '');
    if (!_phoneCompact.hasMatch(compact)) return l10n.invalidPhone;
    return null;
  }

  static String? validatePassword(String? value) {
    final t = value ?? '';
    if (t.isEmpty) return l10n.fieldRequired;
    if (t.length < 8) return l10n.passwordMinLength;
    return null;
  }

  /// Non-empty trimmed string with minimum length (default 3).
  static String? validateString(String? value, {int minLength = 3}) {
    final t = value?.trim() ?? '';
    if (t.isEmpty) return l10n.fieldRequired;
    if (t.length < minLength) return l10n.validationMinChars(minLength);
    return null;
  }

  /// Accepts integers and decimals via [num.tryParse].
  static String? validateNumber(String? value) {
    final t = value?.trim() ?? '';
    if (t.isEmpty) return l10n.fieldRequired;
    if (num.tryParse(t) == null) return l10n.invalidNumber;
    return null;
  }

  /// If value looks like an email (contains `@`), validates as email; otherwise as phone.
  static String? validateEmailOrPhone(String? value) {
    final t = value?.trim() ?? '';
    if (t.isEmpty) return l10n.fieldRequired;
    if (t.contains('@')) return validateEmail(value);
    return validatePhone(value);
  }
}
