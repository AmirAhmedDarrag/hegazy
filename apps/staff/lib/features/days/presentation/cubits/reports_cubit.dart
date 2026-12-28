import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';

enum ReportPeriod {
  openDay,
  week,
  month,
  lastMonth,
  chosen;

  String get label => switch (this) {
    openDay => l10n.dayOpen,
    week => l10n.reportWeek,
    month => l10n.reportMonth,
    lastMonth => l10n.reportLastMonth,
    chosen => l10n.reportChosen,
  };
}

/// What the shop earned over a time, and from what.
@injectable
class ReportsCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  ReportsCubit(super.shop) {
    choose(ReportPeriod.openDay);
  }

  late ShopReport report;
  ReportPeriod period = ReportPeriod.openDay;

  /// The first and the last day, both counted.
  DateTimeRange? days;

  /// APIs & Requests ###########################################################
  void choose(ReportPeriod period, [DateTimeRange? days]) {
    this.period = period;
    this.days = days;
    final now = DateTime.now();
    final (from, to) = switch (period) {
      ReportPeriod.openDay => (null, null),
      ReportPeriod.week => (DateTime(now.year, now.month, now.day - 6), null),
      ReportPeriod.month => (DateTime(now.year, now.month), null),
      ReportPeriod.lastMonth => (
        DateTime(now.year, now.month - 1),
        DateTime(now.year, now.month),
      ),
      ReportPeriod.chosen => (
        days!.start,
        DateTime(days.end.year, days.end.month, days.end.day + 1),
      ),
    };
    follow(
      'report',
      (s) => s.watchReport(from: from, to: to),
      (now) => report = now,
    );
    changed();
  }
}
