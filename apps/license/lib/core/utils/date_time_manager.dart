import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../di/injection.dart';
import '../localization/app_l10n.dart';
import '../localization/localization_service.dart';

class AppTimeRange {
  const AppTimeRange({required this.start, required this.end});

  final TimeOfDay start;
  final TimeOfDay end;
}

class AppDateTimeRange {
  const AppDateTimeRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

class DateTimePickerStyle {
  const DateTimePickerStyle({this.theme, this.colorScheme});

  final ThemeData? theme;
  final ColorScheme? colorScheme;

  ThemeData apply(BuildContext context) {
    final base = theme ?? Theme.of(context);
    if (colorScheme == null) return base;
    return base.copyWith(colorScheme: colorScheme);
  }
}

/// DateTime parsing, formatting, relative-labels and pickers.
class AppDateTimeManager {
  AppDateTimeManager._();

  static Locale _locale() {
    final locale = getIt<LocalizationService>().getCurrentLocale();
    return Locale(locale.languageCode);
  }

  static DateTime? parseAny(Object? source, {String? pattern}) {
    if (source == null) return null;
    if (source is DateTime) return source;
    if (source is int) {
      return DateTime.fromMillisecondsSinceEpoch(source);
    }
    if (source is String) {
      final text = source.trim();
      if (text.isEmpty) return null;
      try {
        return DateTime.parse(text);
      } catch (_) {}
      if (pattern != null) {
        try {
          return DateFormat(pattern, _locale().toLanguageTag()).parse(text);
        } catch (_) {}
      }
    }
    return null;
  }

  static DateTime? tryParse(String source, {String? pattern}) {
    return parseAny(source, pattern: pattern);
  }

  static String format(
    Object? source, {
    String pattern = 'dd MMM yyyy',
    String fallback = '',
  }) {
    final dt = parseAny(source);
    if (dt == null) return fallback;
    return DateFormat(pattern, _locale().toLanguageTag()).format(dt);
  }

  static String smartLabel(Object? source, {DateTime? now}) {
    final dt = parseAny(source);
    if (dt == null) return '';
    final current = now ?? DateTime.now();
    final diff = current.difference(dt);

    if (diff.inSeconds.abs() < 60) {
      return l10n.smartLabelNow;
    }
    if (diff.inMinutes.abs() < 60) {
      final m = diff.inMinutes.abs();
      return l10n.smartLabelMinutesAgo(m);
    }
    if (diff.inHours.abs() < 24) {
      final h = diff.inHours.abs();
      return l10n.smartLabelHoursAgo(h);
    }
    if (diff.inDays.abs() < 30) {
      final d = diff.inDays.abs();
      return l10n.smartLabelDaysAgo(d);
    }
    if (diff.inDays.abs() < 365) {
      final mo = (diff.inDays.abs() / 30).floor();
      return l10n.smartLabelMonthsAgo(mo);
    }
    return format(dt, pattern: 'dd-MMM hh:mma');
  }

  static Future<DateTime?> pickDay(
    BuildContext context, {
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    DateTimePickerStyle? style,
  }) {
    final current = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: initialDate ?? current,
      firstDate: firstDate ?? DateTime(current.year - 100),
      lastDate: lastDate ?? DateTime(current.year + 100),
      builder: (context, child) => Theme(
        data: (style ?? const DateTimePickerStyle()).apply(context),
        child: child!,
      ),
    );
  }

  static Future<TimeOfDay?> pickTime(
    BuildContext context, {
    TimeOfDay? initialTime,
    DateTimePickerStyle? style,
  }) {
    return showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: (style ?? const DateTimePickerStyle()).apply(context),
        child: child!,
      ),
    );
  }

  static Future<DateTime?> pickDateTime(
    BuildContext context, {
    DateTime? initialDateTime,
    DateTime? firstDate,
    DateTime? lastDate,
    DateTimePickerStyle? style,
  }) async {
    final date = await pickDay(
      context,
      initialDate: initialDateTime,
      firstDate: firstDate,
      lastDate: lastDate,
      style: style,
    );
    if (date == null) return null;
    if (!context.mounted) return null;
    final time = await pickTime(
      context,
      initialTime: initialDateTime == null
          ? null
          : TimeOfDay.fromDateTime(initialDateTime),
      style: style,
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  static Future<DateTimeRange?> pickDateRange(
    BuildContext context, {
    DateTimeRange? initialDateRange,
    DateTime? firstDate,
    DateTime? lastDate,
    DateTimePickerStyle? style,
  }) {
    final current = DateTime.now();
    return showDateRangePicker(
      context: context,
      firstDate: firstDate ?? DateTime(current.year - 100),
      lastDate: lastDate ?? DateTime(current.year + 100),
      initialDateRange: initialDateRange,
      builder: (context, child) => Theme(
        data: (style ?? const DateTimePickerStyle()).apply(context),
        child: child!,
      ),
    );
  }

  static Future<AppTimeRange?> pickTimeRange(
    BuildContext context, {
    TimeOfDay? startInitial,
    TimeOfDay? endInitial,
    DateTimePickerStyle? style,
  }) async {
    final start = await pickTime(
      context,
      initialTime: startInitial,
      style: style,
    );
    if (start == null) return null;
    if (!context.mounted) return null;
    final end = await pickTime(
      context,
      initialTime: endInitial ?? start,
      style: style,
    );
    if (end == null) return null;
    return AppTimeRange(start: start, end: end);
  }

  static Future<AppDateTimeRange?> pickDateTimeRange(
    BuildContext context, {
    DateTime? startInitial,
    DateTime? endInitial,
    DateTime? firstDate,
    DateTime? lastDate,
    DateTimePickerStyle? style,
  }) async {
    final dates = await pickDateRange(
      context,
      initialDateRange: (startInitial != null && endInitial != null)
          ? DateTimeRange(start: startInitial, end: endInitial)
          : null,
      firstDate: firstDate,
      lastDate: lastDate,
      style: style,
    );
    if (dates == null) return null;
    if (!context.mounted) return null;

    final times = await pickTimeRange(
      context,
      startInitial: startInitial == null
          ? null
          : TimeOfDay.fromDateTime(startInitial),
      endInitial: endInitial == null
          ? null
          : TimeOfDay.fromDateTime(endInitial),
      style: style,
    );
    if (times == null) return null;

    return AppDateTimeRange(
      start: DateTime(
        dates.start.year,
        dates.start.month,
        dates.start.day,
        times.start.hour,
        times.start.minute,
      ),
      end: DateTime(
        dates.end.year,
        dates.end.month,
        dates.end.day,
        times.end.hour,
        times.end.minute,
      ),
    );
  }
}
