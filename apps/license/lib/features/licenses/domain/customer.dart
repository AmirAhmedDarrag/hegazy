import 'package:fonkhana_license_format/fonkhana_license_format.dart';

/// A license given to a customer, with the code that was sent.
class IssuedLicense {
  const IssuedLicense({required this.license, required this.code});

  final License license;
  final String code;
}

class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.licenses,
  });

  final String id;
  final String name;
  final String phone;

  /// Newest first.
  final List<IssuedLicense> licenses;

  License? get current => licenses.isEmpty ? null : licenses.first.license;
}

/// What is asked for when a license is made.
class LicenseRequest {
  const LicenseRequest({
    required this.name,
    required this.phone,
    required this.deviceCode,
    required this.type,
    this.customerId,
    this.trialDays = defaultTrialDays,
    this.endsOn,
  });

  static const int defaultTrialDays = 14;

  /// Null for a new customer.
  final String? customerId;
  final String name;
  final String phone;
  final String deviceCode;
  final LicenseType type;
  final int trialDays;

  /// The last day, for a custom license only.
  final DateTime? endsOn;
}
