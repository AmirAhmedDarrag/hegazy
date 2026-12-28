// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hegazy License';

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
}
