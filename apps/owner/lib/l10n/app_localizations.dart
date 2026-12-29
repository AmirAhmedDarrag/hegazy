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
  /// **'فون خانة المالك'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'متابعة المحل'**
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

  /// No description provided for @closeOpened.
  ///
  /// In ar, this message translates to:
  /// **'بدأ'**
  String get closeOpened;

  /// No description provided for @closeIn.
  ///
  /// In ar, this message translates to:
  /// **'داخل'**
  String get closeIn;

  /// No description provided for @closeOut.
  ///
  /// In ar, this message translates to:
  /// **'خارج'**
  String get closeOut;

  /// No description provided for @closeExpected.
  ///
  /// In ar, this message translates to:
  /// **'ناهي'**
  String get closeExpected;

  /// No description provided for @closeCounted.
  ///
  /// In ar, this message translates to:
  /// **'الفعلي'**
  String get closeCounted;

  /// No description provided for @closeDifference.
  ///
  /// In ar, this message translates to:
  /// **'الفرق'**
  String get closeDifference;

  /// No description provided for @closeFromStart.
  ///
  /// In ar, this message translates to:
  /// **'من أول ما البرنامج اشتغل'**
  String get closeFromStart;

  /// No description provided for @closeNotCounted.
  ///
  /// In ar, this message translates to:
  /// **'ما اتعدّش'**
  String get closeNotCounted;

  /// No description provided for @closeOldDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام اتقفلت'**
  String get closeOldDays;

  /// No description provided for @closeSince.
  ///
  /// In ar, this message translates to:
  /// **'من آخر تقفيل: {time}'**
  String closeSince(String time);

  /// No description provided for @connectHint.
  ///
  /// In ar, this message translates to:
  /// **'كن على واي فاي المحل وبرنامج فون خانة مفتوح على الكمبيوتر. عشان تتابع من بره المحل، الأدمن يربط Google Drive الأول.'**
  String get connectHint;

  /// No description provided for @connectSearching.
  ///
  /// In ar, this message translates to:
  /// **'بدوّر على المحل…'**
  String get connectSearching;

  /// No description provided for @creditAll.
  ///
  /// In ar, this message translates to:
  /// **'الباقي على كل العملا'**
  String get creditAll;

  /// No description provided for @creditNoMatch.
  ///
  /// In ar, this message translates to:
  /// **'مفيش عميل بالاسم أو الرقم ده.'**
  String get creditNoMatch;

  /// No description provided for @creditNobody.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حد عليه فلوس.'**
  String get creditNobody;

  /// No description provided for @creditNothing.
  ///
  /// In ar, this message translates to:
  /// **'مفيش عليه حاجة.'**
  String get creditNothing;

  /// No description provided for @creditOwes.
  ///
  /// In ar, this message translates to:
  /// **'الباقي عليه'**
  String get creditOwes;

  /// No description provided for @creditSearch.
  ///
  /// In ar, this message translates to:
  /// **'بحث بالاسم أو التليفون'**
  String get creditSearch;

  /// No description provided for @dayAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الأيام'**
  String get dayAll;

  /// No description provided for @dayClosedAt.
  ///
  /// In ar, this message translates to:
  /// **'اتقفل {time} · {by}'**
  String dayClosedAt(String time, String by);

  /// No description provided for @dayOpen.
  ///
  /// In ar, this message translates to:
  /// **'اليوم المفتوح'**
  String get dayOpen;

  /// No description provided for @dayPick.
  ///
  /// In ar, this message translates to:
  /// **'اختار اليوم'**
  String get dayPick;

  /// No description provided for @groupCard.
  ///
  /// In ar, this message translates to:
  /// **'الفيزا'**
  String get groupCard;

  /// No description provided for @groupDrawer.
  ///
  /// In ar, this message translates to:
  /// **'الكاش'**
  String get groupDrawer;

  /// No description provided for @groupGoods.
  ///
  /// In ar, this message translates to:
  /// **'البضاعة'**
  String get groupGoods;

  /// No description provided for @groupInstapay.
  ///
  /// In ar, this message translates to:
  /// **'إنستا باي'**
  String get groupInstapay;

  /// No description provided for @groupVodafone.
  ///
  /// In ar, this message translates to:
  /// **'فودافون كاش'**
  String get groupVodafone;

  /// No description provided for @kindAdjustment.
  ///
  /// In ar, this message translates to:
  /// **'فرق تقفيل'**
  String get kindAdjustment;

  /// No description provided for @kindAgentPayment.
  ///
  /// In ar, this message translates to:
  /// **'دفع للمندوب'**
  String get kindAgentPayment;

  /// No description provided for @kindAgentTopUp.
  ///
  /// In ar, this message translates to:
  /// **'شحن من المندوب'**
  String get kindAgentTopUp;

  /// No description provided for @kindCancellation.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get kindCancellation;

  /// No description provided for @kindCard.
  ///
  /// In ar, this message translates to:
  /// **'سحب فيزا'**
  String get kindCard;

  /// No description provided for @kindCashIn.
  ///
  /// In ar, this message translates to:
  /// **'نقدية داخل'**
  String get kindCashIn;

  /// No description provided for @kindCashOut.
  ///
  /// In ar, this message translates to:
  /// **'نقدية خارج'**
  String get kindCashOut;

  /// No description provided for @kindCollection.
  ///
  /// In ar, this message translates to:
  /// **'تحصيل آجل'**
  String get kindCollection;

  /// No description provided for @kindMachineTopUp.
  ///
  /// In ar, this message translates to:
  /// **'شحن من الدرج'**
  String get kindMachineTopUp;

  /// No description provided for @kindOpening.
  ///
  /// In ar, this message translates to:
  /// **'رصيد أول المدة'**
  String get kindOpening;

  /// No description provided for @kindPurchase.
  ///
  /// In ar, this message translates to:
  /// **'شراء بضاعة'**
  String get kindPurchase;

  /// No description provided for @kindRepairPayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة صيانة'**
  String get kindRepairPayment;

  /// No description provided for @kindRepairRefund.
  ///
  /// In ar, this message translates to:
  /// **'رد فلوس صيانة'**
  String get kindRepairRefund;

  /// No description provided for @kindReturn.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع'**
  String get kindReturn;

  /// No description provided for @kindSale.
  ///
  /// In ar, this message translates to:
  /// **'بيع'**
  String get kindSale;

  /// No description provided for @kindService.
  ///
  /// In ar, this message translates to:
  /// **'خدمة'**
  String get kindService;

  /// No description provided for @kindWalletIn.
  ///
  /// In ar, this message translates to:
  /// **'استقبال تحويل'**
  String get kindWalletIn;

  /// No description provided for @kindWalletOut.
  ///
  /// In ar, this message translates to:
  /// **'إرسال تحويل'**
  String get kindWalletOut;

  /// No description provided for @linkBadCode.
  ///
  /// In ar, this message translates to:
  /// **'الكود ده مش كود ربط موبايل صاحب المحل من برنامج فون خانة.'**
  String get linkBadCode;

  /// No description provided for @linkCancelled.
  ///
  /// In ar, this message translates to:
  /// **'الأدمن لغى ربط الموبايل ده، واللي كان محفوظ عليه اتمسح.'**
  String get linkCancelled;

  /// No description provided for @linkCodeExpired.
  ///
  /// In ar, this message translates to:
  /// **'الكود ده اتستخدم أو وقته خلص. اعمل QR جديد من الكمبيوتر.'**
  String get linkCodeExpired;

  /// No description provided for @linkFailed.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة. جرّب تاني.'**
  String get linkFailed;

  /// No description provided for @linkLocked.
  ///
  /// In ar, this message translates to:
  /// **'ترخيص البرنامج خلص. افتح برنامج الكمبيوتر وفعّله.'**
  String get linkLocked;

  /// No description provided for @linkOffline.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اتصال دلوقتي. جرّب تاني بعد شوية.'**
  String get linkOffline;

  /// No description provided for @linkVersions.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق وبرنامج الكمبيوتر مش نفس الإصدار. حدّث الاتنين.'**
  String get linkVersions;

  /// No description provided for @moneyAccountIsClosed.
  ///
  /// In ar, this message translates to:
  /// **'مقفول'**
  String get moneyAccountIsClosed;

  /// No description provided for @moneyAllAgents.
  ///
  /// In ar, this message translates to:
  /// **'الباقي لكل المناديب'**
  String get moneyAllAgents;

  /// No description provided for @moneyAllLines.
  ///
  /// In ar, this message translates to:
  /// **'كل خطوط فودافون كاش'**
  String get moneyAllLines;

  /// No description provided for @moneyBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get moneyBalance;

  /// No description provided for @moneyClosedNote.
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده مقفول، وما بيتسجلش عليه.'**
  String get moneyClosedNote;

  /// No description provided for @moneyDrawer.
  ///
  /// In ar, this message translates to:
  /// **'الدرج'**
  String get moneyDrawer;

  /// No description provided for @moneyLatest.
  ///
  /// In ar, this message translates to:
  /// **'آخر العمليات'**
  String get moneyLatest;

  /// No description provided for @moneyLeftFor.
  ///
  /// In ar, this message translates to:
  /// **'الباقي ل{name}'**
  String moneyLeftFor(String name);

  /// No description provided for @moneyLeftForAgent.
  ///
  /// In ar, this message translates to:
  /// **'الباقي للمندوب'**
  String get moneyLeftForAgent;

  /// No description provided for @moneyNoAccounts.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حسابات هنا لسه. الأدمن يضيفها من إعدادات الكمبيوتر.'**
  String get moneyNoAccounts;

  /// No description provided for @moneyNoOperations.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش عمليات.'**
  String get moneyNoOperations;

  /// No description provided for @moneyProfit.
  ///
  /// In ar, this message translates to:
  /// **'الربح'**
  String get moneyProfit;

  /// No description provided for @moveNone.
  ///
  /// In ar, this message translates to:
  /// **'مفيش عمليات هنا.'**
  String get moveNone;

  /// No description provided for @moveSearch.
  ///
  /// In ar, this message translates to:
  /// **'بحث: اسم، بيان، أو مبلغ'**
  String get moveSearch;

  /// No description provided for @pairAgain.
  ///
  /// In ar, this message translates to:
  /// **'اربط بالمحل من جديد'**
  String get pairAgain;

  /// No description provided for @pairAgainBody.
  ///
  /// In ar, this message translates to:
  /// **'اللي محفوظ على الموبايل هيتمسح، وهتحتاج QR جديد من كمبيوتر المحل. بيانات المحل نفسها ما بتتأثرش.'**
  String get pairAgainBody;

  /// No description provided for @pairCode.
  ///
  /// In ar, this message translates to:
  /// **'كود الربط'**
  String get pairCode;

  /// No description provided for @pairNoCamera.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا مش شغالة؟'**
  String get pairNoCamera;

  /// No description provided for @pairPasteHint.
  ///
  /// In ar, this message translates to:
  /// **'من شاشة الـQR على الكمبيوتر دوس «انسخ الكود»، وابعته لنفسك والصقه هنا.'**
  String get pairPasteHint;

  /// No description provided for @pairScan.
  ///
  /// In ar, this message translates to:
  /// **'صوّر الـQR'**
  String get pairScan;

  /// No description provided for @pairStep1.
  ///
  /// In ar, this message translates to:
  /// **'١. وانت في المحل، وصّل الموبايل بواي فاي المحل.'**
  String get pairStep1;

  /// No description provided for @pairStep2.
  ///
  /// In ar, this message translates to:
  /// **'٢. الأدمن يفتح على الكمبيوتر: الإعدادات ← صاحب المحل وDrive ← ربط موبايل صاحب المحل.'**
  String get pairStep2;

  /// No description provided for @pairStep3.
  ///
  /// In ar, this message translates to:
  /// **'٣. صوّر الـQR اللي هيظهر. مرة واحدة بس، وبعدها تابع من أي مكان.'**
  String get pairStep3;

  /// No description provided for @pairTitle.
  ///
  /// In ar, this message translates to:
  /// **'اربط الموبايل بالمحل'**
  String get pairTitle;

  /// No description provided for @pairUseCode.
  ///
  /// In ar, this message translates to:
  /// **'اربط بالكود'**
  String get pairUseCode;

  /// No description provided for @payCard.
  ///
  /// In ar, this message translates to:
  /// **'فيزا'**
  String get payCard;

  /// No description provided for @payCash.
  ///
  /// In ar, this message translates to:
  /// **'كاش'**
  String get payCash;

  /// No description provided for @payCredit.
  ///
  /// In ar, this message translates to:
  /// **'آجل'**
  String get payCredit;

  /// No description provided for @phoneAndroid.
  ///
  /// In ar, this message translates to:
  /// **'أندرويد'**
  String get phoneAndroid;

  /// No description provided for @phoneIphone.
  ///
  /// In ar, this message translates to:
  /// **'آيفون'**
  String get phoneIphone;

  /// No description provided for @repairBecameReady.
  ///
  /// In ar, this message translates to:
  /// **'بقى جاهز'**
  String get repairBecameReady;

  /// No description provided for @repairCost.
  ///
  /// In ar, this message translates to:
  /// **'التكلفة'**
  String get repairCost;

  /// No description provided for @repairCostUnknown.
  ///
  /// In ar, this message translates to:
  /// **'لسه ما اتحددتش'**
  String get repairCostUnknown;

  /// No description provided for @repairCustomer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get repairCustomer;

  /// No description provided for @repairDelivered.
  ///
  /// In ar, this message translates to:
  /// **'اتسلّم'**
  String get repairDelivered;

  /// No description provided for @repairDevice.
  ///
  /// In ar, this message translates to:
  /// **'الجهاز'**
  String get repairDevice;

  /// No description provided for @repairFault.
  ///
  /// In ar, this message translates to:
  /// **'العطل'**
  String get repairFault;

  /// No description provided for @repairInShop.
  ///
  /// In ar, this message translates to:
  /// **'في المحل'**
  String get repairInShop;

  /// No description provided for @repairLeft.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get repairLeft;

  /// No description provided for @repairNoCode.
  ///
  /// In ar, this message translates to:
  /// **'مفيش صيانة بالكود ده'**
  String get repairNoCode;

  /// No description provided for @repairNone.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أجهزة هنا.'**
  String get repairNone;

  /// No description provided for @repairNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الصيانة دي مش موجودة'**
  String get repairNotFound;

  /// No description provided for @repairNumber.
  ///
  /// In ar, this message translates to:
  /// **'صيانة {number}'**
  String repairNumber(String number);

  /// No description provided for @repairPaid.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع'**
  String get repairPaid;

  /// No description provided for @repairReady.
  ///
  /// In ar, this message translates to:
  /// **'جاهز'**
  String get repairReady;

  /// No description provided for @repairReceived.
  ///
  /// In ar, this message translates to:
  /// **'مستلم'**
  String get repairReceived;

  /// No description provided for @repairSearch.
  ///
  /// In ar, this message translates to:
  /// **'باركود، اسم، أو تليفون'**
  String get repairSearch;

  /// No description provided for @repairSteps.
  ///
  /// In ar, this message translates to:
  /// **'اللي حصل'**
  String get repairSteps;

  /// No description provided for @repairUnrepaired.
  ///
  /// In ar, this message translates to:
  /// **'رجع من غير إصلاح'**
  String get repairUnrepaired;

  /// No description provided for @reportAccount.
  ///
  /// In ar, this message translates to:
  /// **'{name} · {count} عملية'**
  String reportAccount(String name, String count);

  /// No description provided for @reportChosen.
  ///
  /// In ar, this message translates to:
  /// **'من يوم ليوم'**
  String get reportChosen;

  /// No description provided for @reportDaily.
  ///
  /// In ar, this message translates to:
  /// **'الأرباح يوم بيوم'**
  String get reportDaily;

  /// No description provided for @reportFromTo.
  ///
  /// In ar, this message translates to:
  /// **'من {from} لـ {to}'**
  String reportFromTo(String from, String to);

  /// No description provided for @reportGoods.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة اتدفعت من الدرج'**
  String get reportGoods;

  /// No description provided for @reportInvoices.
  ///
  /// In ar, this message translates to:
  /// **'عدد الفواتير'**
  String get reportInvoices;

  /// No description provided for @reportLastMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر اللي فات'**
  String get reportLastMonth;

  /// No description provided for @reportMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر ده'**
  String get reportMonth;

  /// No description provided for @reportOther.
  ///
  /// In ar, this message translates to:
  /// **'حركة ما بتتحسبش في الأرباح'**
  String get reportOther;

  /// No description provided for @reportProfits.
  ///
  /// In ar, this message translates to:
  /// **'الأرباح'**
  String get reportProfits;

  /// No description provided for @reportRepairsNote.
  ///
  /// In ar, this message translates to:
  /// **'الصيانة هي اللي اتحصّل من العملاء، من غير خصم تمن قطع الغيار.'**
  String get reportRepairsNote;

  /// No description provided for @reportSold.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات'**
  String get reportSold;

  /// No description provided for @reportTransfers.
  ///
  /// In ar, this message translates to:
  /// **'التحويلات والمكن'**
  String get reportTransfers;

  /// No description provided for @reportUnknownCost.
  ///
  /// In ar, this message translates to:
  /// **'فيه {count} قطعة اتباعت من غير سعر شراء، فمش محسوب لها ربح.'**
  String reportUnknownCost(String count);

  /// No description provided for @reportWeek.
  ///
  /// In ar, this message translates to:
  /// **'آخر 7 أيام'**
  String get reportWeek;

  /// No description provided for @returnCame.
  ///
  /// In ar, this message translates to:
  /// **'رجع {count}'**
  String returnCame(String count);

  /// No description provided for @saleHasReturn.
  ///
  /// In ar, this message translates to:
  /// **'فيها مرتجع'**
  String get saleHasReturn;

  /// No description provided for @saleNone.
  ///
  /// In ar, this message translates to:
  /// **'مفيش فواتير هنا.'**
  String get saleNone;

  /// No description provided for @saleNumber.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة {number}'**
  String saleNumber(String number);

  /// No description provided for @saleSearch.
  ///
  /// In ar, this message translates to:
  /// **'رقم الفاتورة، صنف، أو عميل'**
  String get saleSearch;

  /// No description provided for @saleTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get saleTotal;

  /// No description provided for @scanTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصوير الكود'**
  String get scanTitle;

  /// No description provided for @sectionAgents.
  ///
  /// In ar, this message translates to:
  /// **'المناديب'**
  String get sectionAgents;

  /// No description provided for @sectionCash.
  ///
  /// In ar, this message translates to:
  /// **'النقدية'**
  String get sectionCash;

  /// No description provided for @sectionClosing.
  ///
  /// In ar, this message translates to:
  /// **'تقفيل اليوم'**
  String get sectionClosing;

  /// No description provided for @sectionCredit.
  ///
  /// In ar, this message translates to:
  /// **'الآجل'**
  String get sectionCredit;

  /// No description provided for @sectionMachines.
  ///
  /// In ar, this message translates to:
  /// **'المكن'**
  String get sectionMachines;

  /// No description provided for @sectionMovements.
  ///
  /// In ar, this message translates to:
  /// **'الحركات'**
  String get sectionMovements;

  /// No description provided for @sectionProducts.
  ///
  /// In ar, this message translates to:
  /// **'البضاعة'**
  String get sectionProducts;

  /// No description provided for @sectionRepairs.
  ///
  /// In ar, this message translates to:
  /// **'الصيانة'**
  String get sectionRepairs;

  /// No description provided for @sectionReports.
  ///
  /// In ar, this message translates to:
  /// **'الأرباح'**
  String get sectionReports;

  /// No description provided for @sectionSales.
  ///
  /// In ar, this message translates to:
  /// **'البيع'**
  String get sectionSales;

  /// No description provided for @sectionWallets.
  ///
  /// In ar, this message translates to:
  /// **'المحافظ'**
  String get sectionWallets;

  /// No description provided for @shopAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get shopAll;

  /// No description provided for @shopBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get shopBack;

  /// No description provided for @shopCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغية'**
  String get shopCancelled;

  /// No description provided for @shopNewestOnly.
  ///
  /// In ar, this message translates to:
  /// **'دي أحدث {count}. ابحث عشان تلاقي الأقدم.'**
  String shopNewestOnly(String count);

  /// No description provided for @shopNotWritten.
  ///
  /// In ar, this message translates to:
  /// **'مش مكتوب'**
  String get shopNotWritten;

  /// No description provided for @stepCostChanged.
  ///
  /// In ar, this message translates to:
  /// **'التكلفة اتغيّرت'**
  String get stepCostChanged;

  /// No description provided for @stepDelivered.
  ///
  /// In ar, this message translates to:
  /// **'اتسلّم للعميل'**
  String get stepDelivered;

  /// No description provided for @stepNotReady.
  ///
  /// In ar, this message translates to:
  /// **'رجع للتصليح'**
  String get stepNotReady;

  /// No description provided for @stepReceived.
  ///
  /// In ar, this message translates to:
  /// **'استلام'**
  String get stepReceived;

  /// No description provided for @stepReopened.
  ///
  /// In ar, this message translates to:
  /// **'اتفتح تاني'**
  String get stepReopened;

  /// No description provided for @stockAccessories.
  ///
  /// In ar, this message translates to:
  /// **'إكسسوارات'**
  String get stockAccessories;

  /// No description provided for @stockAccessory.
  ///
  /// In ar, this message translates to:
  /// **'إكسسوار'**
  String get stockAccessory;

  /// No description provided for @stockAvailable.
  ///
  /// In ar, this message translates to:
  /// **'المتاح {count}'**
  String stockAvailable(String count);

  /// No description provided for @stockBarcode.
  ///
  /// In ar, this message translates to:
  /// **'الباركود'**
  String get stockBarcode;

  /// No description provided for @stockBoughtFor.
  ///
  /// In ar, this message translates to:
  /// **'اتشرى بـ{amount}'**
  String stockBoughtFor(String amount);

  /// No description provided for @stockCorrection.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح'**
  String get stockCorrection;

  /// No description provided for @stockDevices.
  ///
  /// In ar, this message translates to:
  /// **'الأجهزة المتاحة'**
  String get stockDevices;

  /// No description provided for @stockHistory.
  ///
  /// In ar, this message translates to:
  /// **'حركة الصنف'**
  String get stockHistory;

  /// No description provided for @stockKind.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get stockKind;

  /// No description provided for @stockLastCost.
  ///
  /// In ar, this message translates to:
  /// **'آخر سعر شراء'**
  String get stockLastCost;

  /// No description provided for @stockNew.
  ///
  /// In ar, this message translates to:
  /// **'جهاز جديد'**
  String get stockNew;

  /// No description provided for @stockNewDevices.
  ///
  /// In ar, this message translates to:
  /// **'أجهزة جديدة'**
  String get stockNewDevices;

  /// No description provided for @stockNoCode.
  ///
  /// In ar, this message translates to:
  /// **'مفيش صنف بالباركود أو السيريال ده'**
  String get stockNoCode;

  /// No description provided for @stockNoHistory.
  ///
  /// In ar, this message translates to:
  /// **'لسه ما دخلش منه بضاعة.'**
  String get stockNoHistory;

  /// No description provided for @stockNoItems.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أصناف هنا.'**
  String get stockNoItems;

  /// No description provided for @stockNone.
  ///
  /// In ar, this message translates to:
  /// **'خلصان'**
  String get stockNone;

  /// No description provided for @stockNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الصنف مش موجود'**
  String get stockNotFound;

  /// No description provided for @stockPaidFromDrawer.
  ///
  /// In ar, this message translates to:
  /// **'من الدرج'**
  String get stockPaidFromDrawer;

  /// No description provided for @stockPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر البيع'**
  String get stockPrice;

  /// No description provided for @stockQuantity.
  ///
  /// In ar, this message translates to:
  /// **'المتاح'**
  String get stockQuantity;

  /// No description provided for @stockReceived.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة وصلت'**
  String get stockReceived;

  /// No description provided for @stockSearch.
  ///
  /// In ar, this message translates to:
  /// **'باركود، سيريال، أو اسم'**
  String get stockSearch;

  /// No description provided for @stockStoppedName.
  ///
  /// In ar, this message translates to:
  /// **'{name} (موقوف)'**
  String stockStoppedName(String name);

  /// No description provided for @stockStoppedOnes.
  ///
  /// In ar, this message translates to:
  /// **'الموقوف'**
  String get stockStoppedOnes;

  /// No description provided for @stockUsed.
  ///
  /// In ar, this message translates to:
  /// **'جهاز مستعمل'**
  String get stockUsed;

  /// No description provided for @stockUsedDevices.
  ///
  /// In ar, this message translates to:
  /// **'أجهزة مستعملة'**
  String get stockUsedDevices;

  /// No description provided for @stockUsedName.
  ///
  /// In ar, this message translates to:
  /// **'{name} (مستعمل)'**
  String stockUsedName(String name);

  /// No description provided for @waitCancelledTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموبايل ده اتلغى ربطه'**
  String get waitCancelledTitle;

  /// No description provided for @waitLockedTitle.
  ///
  /// In ar, this message translates to:
  /// **'البرنامج مقفول'**
  String get waitLockedTitle;

  /// No description provided for @waitVersionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'محتاج تحديث'**
  String get waitVersionsTitle;

  /// No description provided for @homeBalances.
  ///
  /// In ar, this message translates to:
  /// **'الأرصدة'**
  String get homeBalances;

  /// No description provided for @lockAgain.
  ///
  /// In ar, this message translates to:
  /// **'اكتبه مرة كمان'**
  String get lockAgain;

  /// No description provided for @lockChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الرقم السري'**
  String get lockChange;

  /// No description provided for @lockChoose.
  ///
  /// In ar, this message translates to:
  /// **'اختار رقم سري للتطبيق'**
  String get lockChoose;

  /// No description provided for @lockChooseHint.
  ///
  /// In ar, this message translates to:
  /// **'4 أرقام. هنسألك عليه كل ما تفتح التطبيق.'**
  String get lockChooseHint;

  /// No description provided for @lockCurrent.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الرقم السري الحالي'**
  String get lockCurrent;

  /// No description provided for @lockDifferent.
  ///
  /// In ar, this message translates to:
  /// **'الرقمين مش زي بعض. اختار من الأول.'**
  String get lockDifferent;

  /// No description provided for @lockEnter.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الرقم السري'**
  String get lockEnter;

  /// No description provided for @lockErase.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get lockErase;

  /// No description provided for @lockForgot.
  ///
  /// In ar, this message translates to:
  /// **'نسيت الرقم السري؟'**
  String get lockForgot;

  /// No description provided for @lockForgotBody.
  ///
  /// In ar, this message translates to:
  /// **'الموبايل هيتفك من المحل واللي محفوظ عليه هيتمسح. بعدها اربطه من جديد وانت في المحل، واختار رقم جديد. بيانات المحل نفسها ما بتتأثرش.'**
  String get lockForgotBody;

  /// No description provided for @lockUnpair.
  ///
  /// In ar, this message translates to:
  /// **'فك ربط الموبايل'**
  String get lockUnpair;

  /// No description provided for @lockWait.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كتير غلط. استنى {time}'**
  String lockWait(String time);

  /// No description provided for @lockWrong.
  ///
  /// In ar, this message translates to:
  /// **'الرقم غلط'**
  String get lockWrong;

  /// No description provided for @watchDrive.
  ///
  /// In ar, this message translates to:
  /// **'من Google Drive · آخر تحديث {time}'**
  String watchDrive(String time);

  /// No description provided for @watchFailed.
  ///
  /// In ar, this message translates to:
  /// **'ما عرفتش أجيب نسخة أحدث. جرّب تاني بعد شوية.'**
  String get watchFailed;

  /// No description provided for @watchGone.
  ///
  /// In ar, this message translates to:
  /// **'لينك المتابعة اتغيّر. افتح التطبيق مرة وانت في المحل.'**
  String get watchGone;

  /// No description provided for @watchKept.
  ///
  /// In ar, this message translates to:
  /// **'آخر نسخة على الموبايل · {time}'**
  String watchKept(String time);

  /// No description provided for @watchLive.
  ///
  /// In ar, this message translates to:
  /// **'مباشر من المحل · بيتحدّث لحظة بلحظة'**
  String get watchLive;

  /// No description provided for @watchNewer.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق محتاج تحديث عشان يقرا النسخة الجديدة.'**
  String get watchNewer;

  /// No description provided for @watchNotSetUp.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة من بره المحل واقفة: Google Drive مش مربوط على كمبيوتر المحل.'**
  String get watchNotSetUp;

  /// No description provided for @watchOffline.
  ///
  /// In ar, this message translates to:
  /// **'مفيش نت على الموبايل دلوقتي.'**
  String get watchOffline;

  /// No description provided for @watchRefresh.
  ///
  /// In ar, this message translates to:
  /// **'حدّث دلوقتي'**
  String get watchRefresh;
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
