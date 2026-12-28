import 'package:fonkhana_staff/core/localization/app_message_key.dart';
import 'package:fonkhana_staff/core/localization/app_message_key_l10n.dart';
import 'package:fonkhana_staff/core/localization/app_message_key_mapper.dart';

import '../../features/shop/presentation/words/shop_words.dart';
import 'failure.dart';

/// Single place to turn a [Failure] into user-visible text (toasts, inline errors, dialogs).
String failureUserMessage(Failure failure) {
  return switch (failure) {
    NetworkFailure(:final messageKey) =>
      messageKey.toAppMessageKey().translated,
    ShopFailure(:final error) => wordsForProblem(error),
    NotFoundFailure() => AppMessageKey.notFound.translated,
    UnknownFailure(:final message) =>
      message.trim().isNotEmpty ? message : AppMessageKey.unknown.translated,
    ServerFailure(:final response) =>
      response.message ?? AppMessageKey.errorGeneric.translated,
    _ => AppMessageKey.errorGeneric.translated,
  };
}
