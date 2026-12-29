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
  /// **'تفعيل فون خانة'**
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

  /// No description provided for @licenseSetupTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بملف المفتاح'**
  String get licenseSetupTitle;

  /// No description provided for @licenseSetupHint.
  ///
  /// In ar, this message translates to:
  /// **'ملف المفتاح هو اللي بيطلّع أكواد التفعيل. اختاره أو الصق محتواه مرة واحدة بس، ونفس الخطوة ترجّع نسخة احتياطية.'**
  String get licenseSetupHint;

  /// No description provided for @licenseChooseFile.
  ///
  /// In ar, this message translates to:
  /// **'اختار الملف'**
  String get licenseChooseFile;

  /// No description provided for @licenseKeyText.
  ///
  /// In ar, this message translates to:
  /// **'محتوى ملف المفتاح'**
  String get licenseKeyText;

  /// No description provided for @licenseFilePassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة سر الملف'**
  String get licenseFilePassword;

  /// No description provided for @licenseNewPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة سر جديدة للتطبيق'**
  String get licenseNewPassword;

  /// No description provided for @licenseStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get licenseStart;

  /// No description provided for @licenseUnlock.
  ///
  /// In ar, this message translates to:
  /// **'افتح'**
  String get licenseUnlock;

  /// No description provided for @licenseCustomers.
  ///
  /// In ar, this message translates to:
  /// **'العملاء'**
  String get licenseCustomers;

  /// No description provided for @licenseNoCustomers.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش عملاء. اعمل أول تفعيل.'**
  String get licenseNoCustomers;

  /// No description provided for @licenseNew.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل جديد'**
  String get licenseNew;

  /// No description provided for @licenseRenew.
  ///
  /// In ar, this message translates to:
  /// **'تجديد أو نقل لجهاز تاني'**
  String get licenseRenew;

  /// No description provided for @licenseBackup.
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية'**
  String get licenseBackup;

  /// No description provided for @licenseCustomerName.
  ///
  /// In ar, this message translates to:
  /// **'اسم العميل أو المحل'**
  String get licenseCustomerName;

  /// No description provided for @licenseDeviceCode.
  ///
  /// In ar, this message translates to:
  /// **'كود الجهاز'**
  String get licenseDeviceCode;

  /// No description provided for @licenseScan.
  ///
  /// In ar, this message translates to:
  /// **'صوّر الكود'**
  String get licenseScan;

  /// No description provided for @licenseDuration.
  ///
  /// In ar, this message translates to:
  /// **'المدة'**
  String get licenseDuration;

  /// No description provided for @licenseTrial.
  ///
  /// In ar, this message translates to:
  /// **'تجربة'**
  String get licenseTrial;

  /// No description provided for @licenseMonth.
  ///
  /// In ar, this message translates to:
  /// **'شهر'**
  String get licenseMonth;

  /// No description provided for @licenseQuarter.
  ///
  /// In ar, this message translates to:
  /// **'3 شهور'**
  String get licenseQuarter;

  /// No description provided for @licenseYear.
  ///
  /// In ar, this message translates to:
  /// **'سنة'**
  String get licenseYear;

  /// No description provided for @licenseCustom.
  ///
  /// In ar, this message translates to:
  /// **'لحد يوم'**
  String get licenseCustom;

  /// No description provided for @licenseLifetime.
  ///
  /// In ar, this message translates to:
  /// **'مدى الحياة'**
  String get licenseLifetime;

  /// No description provided for @licenseTrialDays.
  ///
  /// In ar, this message translates to:
  /// **'عدد أيام التجربة'**
  String get licenseTrialDays;

  /// No description provided for @licenseBadDays.
  ///
  /// In ar, this message translates to:
  /// **'اكتب من 1 لـ 365 يوم'**
  String get licenseBadDays;

  /// No description provided for @licensePickDay.
  ///
  /// In ar, this message translates to:
  /// **'اختار آخر يوم'**
  String get licensePickDay;

  /// No description provided for @licenseIssue.
  ///
  /// In ar, this message translates to:
  /// **'طلّع كود التفعيل'**
  String get licenseIssue;

  /// No description provided for @licenseAddsTime.
  ///
  /// In ar, this message translates to:
  /// **'المدة هتتضاف على اللي فاضل للعميل.'**
  String get licenseAddsTime;

  /// No description provided for @licenseCodeReady.
  ///
  /// In ar, this message translates to:
  /// **'كود التفعيل جاهز'**
  String get licenseCodeReady;

  /// No description provided for @licenseCopy.
  ///
  /// In ar, this message translates to:
  /// **'انسخ'**
  String get licenseCopy;

  /// No description provided for @licenseShare.
  ///
  /// In ar, this message translates to:
  /// **'ابعت'**
  String get licenseShare;

  /// No description provided for @licenseCopied.
  ///
  /// In ar, this message translates to:
  /// **'الكود اتنسخ'**
  String get licenseCopied;

  /// No description provided for @licenseHistory.
  ///
  /// In ar, this message translates to:
  /// **'كل الأكواد'**
  String get licenseHistory;

  /// No description provided for @licenseForever.
  ///
  /// In ar, this message translates to:
  /// **'من غير نهاية'**
  String get licenseForever;

  /// No description provided for @licenseEnded.
  ///
  /// In ar, this message translates to:
  /// **'خلصت'**
  String get licenseEnded;

  /// No description provided for @licenseWrongPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر غلط'**
  String get licenseWrongPassword;

  /// No description provided for @licenseBadKeyFile.
  ///
  /// In ar, this message translates to:
  /// **'ده مش ملف مفتاح فون خانة، أو ناقص'**
  String get licenseBadKeyFile;

  /// No description provided for @licenseKeyExists.
  ///
  /// In ar, this message translates to:
  /// **'المفتاح موجود على الموبايل ده بالفعل'**
  String get licenseKeyExists;

  /// No description provided for @licenseBadDeviceCode.
  ///
  /// In ar, this message translates to:
  /// **'كود الجهاز فيه غلطة. انسخه كله تاني'**
  String get licenseBadDeviceCode;

  /// No description provided for @licenseBadEnd.
  ///
  /// In ar, this message translates to:
  /// **'اختار يوم لسه ما جاش'**
  String get licenseBadEnd;

  /// No description provided for @licenseLocked.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق مقفول. افتحه بكلمة السر'**
  String get licenseLocked;

  /// No description provided for @licenseReset.
  ///
  /// In ar, this message translates to:
  /// **'رجوع بيانات دخول الأدمن'**
  String get licenseReset;

  /// No description provided for @licenseResetHint.
  ///
  /// In ar, this message translates to:
  /// **'العميل يدوس «نسيت اسم المستخدم أو كلمة السر» في البرنامج ويبعت لك الطلب. اتأكد الأول إن اللي بيكلمك هو صاحب المحل.'**
  String get licenseResetHint;

  /// No description provided for @licenseResetRequest.
  ///
  /// In ar, this message translates to:
  /// **'الطلب اللي بيبدأ بـ R'**
  String get licenseResetRequest;

  /// No description provided for @licenseResetMake.
  ///
  /// In ar, this message translates to:
  /// **'طلّع كود الرجوع'**
  String get licenseResetMake;

  /// No description provided for @licenseResetReady.
  ///
  /// In ar, this message translates to:
  /// **'كود الرجوع جاهز. بيشتغل مرة واحدة على الجهاز ده بس.'**
  String get licenseResetReady;

  /// No description provided for @licenseBadReset.
  ///
  /// In ar, this message translates to:
  /// **'الطلب فيه غلطة. انسخه كله تاني'**
  String get licenseBadReset;

  /// No description provided for @licenseForgot.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر؟ ادخل بملف المفتاح'**
  String get licenseForgot;

  /// No description provided for @licenseUntil.
  ///
  /// In ar, this message translates to:
  /// **'لحد {date}'**
  String licenseUntil(String date);

  /// No description provided for @licenseDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{فاضل يوم} =2{فاضل يومين} few{فاضل {count} أيام} other{فاضل {count} يوم}}'**
  String licenseDaysLeft(int count);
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
