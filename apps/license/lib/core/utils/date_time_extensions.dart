import 'package:intl/intl.dart';

import '../di/injection.dart';
import '../localization/localization_service.dart';
import 'date_time_manager.dart';

/// Date/time helpers.
extension DateTimeX on DateTime {
  /// Format with a pattern.
  String formatted({String pattern = 'dd MMM yyyy'}) {
    final locale = getIt<LocalizationService>().getCurrentLocale();
    return DateFormat(pattern, locale.toString()).format(this);
  }

  /// "time ago" string.
  String timeAgo() {
    return AppDateTimeManager.smartLabel(this);
  }

  /// Format with time.
  String formattedWithTime() => formatted(pattern: 'dd MMM yyyy – hh:mm a');

  /// Time only.
  String formattedTime() => formatted(pattern: 'hh:mm a');
}
