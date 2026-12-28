import 'package:fonkhana_license_format/fonkhana_license_format.dart';

import '../../../../core/localization/app_l10n.dart';

String licenseTypeName(LicenseType type) => switch (type) {
  LicenseType.trial => l10n.licenseTrial,
  LicenseType.month => l10n.licenseMonth,
  LicenseType.quarter => l10n.licenseQuarter,
  LicenseType.year => l10n.licenseYear,
  LicenseType.custom => l10n.licenseCustom,
  LicenseType.lifetime => l10n.licenseLifetime,
};

String licenseDay(DateTime day) {
  final local = day.toLocal();
  return '${local.day}/${local.month}/${local.year}';
}

String licenseEnd(License license) => switch (license.endsAt) {
  null => l10n.licenseForever,
  final end => l10n.licenseUntil(licenseDay(end)),
};

bool licenseIsOver(License license) =>
    license.endsAt?.isBefore(DateTime.now()) ?? false;

String licenseLeft(License license) {
  final end = license.endsAt;
  if (end == null) return l10n.licenseForever;
  if (licenseIsOver(license)) return l10n.licenseEnded;
  final left = end.difference(DateTime.now());
  return l10n.licenseDaysLeft((left.inMinutes / Duration.minutesPerDay).ceil());
}
