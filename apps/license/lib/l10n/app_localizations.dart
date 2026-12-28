import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل حجازي'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل البرنامج'**
  String get appSubtitle;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @noInternet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت'**
  String get noInternet;

  /// No description provided for @notFound.
  ///
  /// In ar, this message translates to:
  /// **'المورد المطلوب غير موجود.'**
  String get notFound;

  /// No description provided for @backOnline.
  ///
  /// In ar, this message translates to:
  /// **'تم الاتصال بالانترنت'**
  String get backOnline;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get login;

  /// No description provided for @emailOrPhone.
  ///
  /// In ar, this message translates to:
  /// **'البريد أو الجوال'**
  String get emailOrPhone;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @loginFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل تسجيل الدخول'**
  String get loginFailed;

  /// No description provided for @sessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة. يرجى تسجيل الدخول مرة أخرى.'**
  String get sessionExpired;

  /// No description provided for @invalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد أو كلمة المرور غير صحيحة'**
  String get invalidCredentials;

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get forgotPassword;

  /// No description provided for @fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدًا إلكترونيًا صالحًا'**
  String get invalidEmail;

  /// No description provided for @invalidPhone.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتف صالحًا'**
  String get invalidPhone;

  /// No description provided for @invalidNumber.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقمًا صالحًا'**
  String get invalidNumber;

  /// No description provided for @validationMinChars.
  ///
  /// In ar, this message translates to:
  /// **'أدخل {min} أحرف على الأقل'**
  String validationMinChars(int min);

  /// No description provided for @passwordMinLength.
  ///
  /// In ar, this message translates to:
  /// **'ثمانية أحرف على الأقل'**
  String get passwordMinLength;

  /// No description provided for @errorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ. يرجى المحاولة مرة أخرى.'**
  String get errorGeneric;

  /// No description provided for @connectionTimeout.
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى.'**
  String get connectionTimeout;

  /// No description provided for @requestCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الطلب.'**
  String get requestCancelled;

  /// No description provided for @invalidResponseFormat.
  ///
  /// In ar, this message translates to:
  /// **'صيغة الاستجابة غير صالحة.'**
  String get invalidResponseFormat;

  /// No description provided for @unexpectedNetworkError.
  ///
  /// In ar, this message translates to:
  /// **'خطأ غير متوقع في الشبكة.'**
  String get unexpectedNetworkError;

  /// No description provided for @unknownServerError.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في الخادم.'**
  String get unknownServerError;

  /// No description provided for @name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phone;

  /// No description provided for @birthday.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get birthday;

  /// No description provided for @otp.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق'**
  String get otp;

  /// No description provided for @otpHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل أي كود من 6 أرقام'**
  String get otpHint;

  /// No description provided for @verify.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get verify;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @profile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profile;

  /// No description provided for @refreshing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحديث...'**
  String get refreshing;

  /// No description provided for @toggleView.
  ///
  /// In ar, this message translates to:
  /// **'تبديل العرض'**
  String get toggleView;

  /// No description provided for @languageSwitchTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تغيير اللغة'**
  String get languageSwitchTooltip;

  /// No description provided for @themeSwitchTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تغيير المظهر'**
  String get themeSwitchTooltip;

  /// No description provided for @connectivityConnectedSlowNetwork.
  ///
  /// In ar, this message translates to:
  /// **'متصل — سرعة الانترنت غير مستقرة'**
  String get connectivityConnectedSlowNetwork;

  /// No description provided for @connectivitySlowNetwork.
  ///
  /// In ar, this message translates to:
  /// **'سرعة الانترنت غير مستقرة'**
  String get connectivitySlowNetwork;

  /// No description provided for @connectivitySpeedRestored.
  ///
  /// In ar, this message translates to:
  /// **'عادت سرعة الاتصال'**
  String get connectivitySpeedRestored;

  /// No description provided for @smartLabelNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get smartLabelNow;

  /// No description provided for @smartLabelMinutesAgo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{منذ دقيقة} other{منذ {count} دقائق}}'**
  String smartLabelMinutesAgo(int count);

  /// No description provided for @smartLabelHoursAgo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{منذ ساعة} other{منذ {count} ساعات}}'**
  String smartLabelHoursAgo(int count);

  /// No description provided for @smartLabelDaysAgo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{منذ يوم} other{منذ {count} أيام}}'**
  String smartLabelDaysAgo(int count);

  /// No description provided for @smartLabelMonthsAgo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{منذ شهر} other{منذ {count} شهور}}'**
  String smartLabelMonthsAgo(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
