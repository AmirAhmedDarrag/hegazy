import '../localization/app_l10n.dart';
import 'package:fonkhana_license/core/localization/app_message_key.dart';
import 'package:fonkhana_license/core/localization/app_message_key_l10n.dart';
import 'package:fonkhana_license/core/localization/app_message_key_mapper.dart';

import 'failure.dart';

/// Single place to turn a [Failure] into user-visible text (toasts, inline errors, dialogs).
String failureUserMessage(Failure failure) {
  return switch (failure) {
    NetworkFailure(:final messageKey) =>
      messageKey.toAppMessageKey().translated,
    LocalFailure(:final problem) => switch (problem) {
      LocalProblem.wrongPassword => l10n.licenseWrongPassword,
      LocalProblem.badKeyFile => l10n.licenseBadKeyFile,
      LocalProblem.keyExists => l10n.licenseKeyExists,
      LocalProblem.badDeviceCode => l10n.licenseBadDeviceCode,
      LocalProblem.badResetRequest => l10n.licenseBadReset,
      LocalProblem.badEnd => l10n.licenseBadEnd,
      LocalProblem.locked => l10n.licenseLocked,
    },
    NotFoundFailure() => AppMessageKey.notFound.translated,
    UnknownFailure(:final message) =>
      message.trim().isNotEmpty ? message : AppMessageKey.unknown.translated,
    ServerFailure(:final response) =>
      response.message ?? AppMessageKey.errorGeneric.translated,
    _ => AppMessageKey.errorGeneric.translated,
  };
}
