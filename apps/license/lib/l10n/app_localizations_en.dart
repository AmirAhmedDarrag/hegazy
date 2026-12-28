// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Fonkhana License';

  @override
  String get appSubtitle => 'Program activation';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Retry';

  @override
  String get noInternet => 'No internet connection';

  @override
  String get notFound => 'The requested resource was not found.';

  @override
  String get backOnline => 'Back online';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get login => 'Login';

  @override
  String get emailOrPhone => 'Email or phone';

  @override
  String get password => 'Password';

  @override
  String get loginFailed => 'Login failed';

  @override
  String get sessionExpired => 'Session expired. Please sign in again.';

  @override
  String get invalidCredentials => 'Invalid email or password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidEmail => 'Enter a valid email address';

  @override
  String get invalidPhone => 'Enter a valid phone number';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String validationMinChars(int min) {
    return 'Enter at least $min characters';
  }

  @override
  String get passwordMinLength => 'At least 8 characters';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get connectionTimeout => 'Connection timeout. Please try again.';

  @override
  String get requestCancelled => 'Request was cancelled.';

  @override
  String get invalidResponseFormat => 'Invalid response format.';

  @override
  String get unexpectedNetworkError => 'Unexpected network error.';

  @override
  String get unknownServerError => 'Unknown server error.';

  @override
  String get name => 'Name';

  @override
  String get phone => 'Phone';

  @override
  String get birthday => 'Birthday';

  @override
  String get otp => 'OTP';

  @override
  String get otpHint => 'Enter any 6-digit code';

  @override
  String get verify => 'Verify';

  @override
  String get home => 'Home';

  @override
  String get profile => 'Profile';

  @override
  String get refreshing => 'Refreshing...';

  @override
  String get toggleView => 'Toggle view';

  @override
  String get languageSwitchTooltip => 'Change language';

  @override
  String get themeSwitchTooltip => 'Change theme';

  @override
  String get connectivityConnectedSlowNetwork => 'Connected — slow network';

  @override
  String get connectivitySlowNetwork => 'Slow network connection';

  @override
  String get connectivitySpeedRestored => 'Connection speed restored';

  @override
  String get smartLabelNow => 'Now';

  @override
  String smartLabelMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String smartLabelHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String smartLabelDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String smartLabelMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String get licenseSetupTitle => 'Start with the key file';

  @override
  String get licenseSetupHint =>
      'The key file makes the activation codes. Choose it or paste its text once. A backup is restored the same way.';

  @override
  String get licenseChooseFile => 'Choose the file';

  @override
  String get licenseKeyText => 'Key file text';

  @override
  String get licenseFilePassword => 'File password';

  @override
  String get licenseNewPassword => 'New app password';

  @override
  String get licenseStart => 'Start';

  @override
  String get licenseUnlock => 'Unlock';

  @override
  String get licenseCustomers => 'Customers';

  @override
  String get licenseNoCustomers => 'No customers yet. Make the first license.';

  @override
  String get licenseNew => 'New license';

  @override
  String get licenseRenew => 'Renew or move to another computer';

  @override
  String get licenseBackup => 'Backup';

  @override
  String get licenseCustomerName => 'Customer or shop name';

  @override
  String get licenseDeviceCode => 'Device code';

  @override
  String get licenseScan => 'Scan the code';

  @override
  String get licenseDuration => 'Duration';

  @override
  String get licenseTrial => 'Trial';

  @override
  String get licenseMonth => 'Month';

  @override
  String get licenseQuarter => '3 months';

  @override
  String get licenseYear => 'Year';

  @override
  String get licenseCustom => 'Until a day';

  @override
  String get licenseLifetime => 'Lifetime';

  @override
  String get licenseTrialDays => 'Trial days';

  @override
  String get licenseBadDays => 'Enter 1 to 365 days';

  @override
  String get licensePickDay => 'Choose the last day';

  @override
  String get licenseIssue => 'Make the activation code';

  @override
  String get licenseAddsTime =>
      'The time is added to what the customer has left.';

  @override
  String get licenseCodeReady => 'The activation code is ready';

  @override
  String get licenseCopy => 'Copy';

  @override
  String get licenseShare => 'Send';

  @override
  String get licenseCopied => 'Code copied';

  @override
  String get licenseHistory => 'All codes';

  @override
  String get licenseForever => 'No end';

  @override
  String get licenseEnded => 'Ended';

  @override
  String get licenseWrongPassword => 'Wrong password';

  @override
  String get licenseBadKeyFile =>
      'Not a Fonkhana key file, or part of it is missing';

  @override
  String get licenseKeyExists => 'The key is already on this phone';

  @override
  String get licenseBadDeviceCode =>
      'The device code has a mistake. Copy all of it again';

  @override
  String get licenseBadEnd => 'Choose a day in the future';

  @override
  String get licenseLocked => 'The app is locked. Open it with the password';

  @override
  String get licenseReset => 'Admin sign-in reset';

  @override
  String get licenseResetHint =>
      'The customer presses the forgotten sign-in button in the program and sends you the request. First make sure it is the owner of the shop.';

  @override
  String get licenseResetRequest => 'The request that begins with R';

  @override
  String get licenseResetMake => 'Make the reset code';

  @override
  String get licenseResetReady =>
      'The reset code is ready. It works once, on that computer only.';

  @override
  String get licenseBadReset =>
      'The request has a mistake. Copy all of it again';

  @override
  String get licenseForgot => 'Forgot the password? Use the key file';

  @override
  String licenseUntil(String date) {
    return 'Until $date';
  }

  @override
  String licenseDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }
}
