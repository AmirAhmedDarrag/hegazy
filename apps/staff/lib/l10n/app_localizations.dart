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
  /// **'فون خانة'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق الموظفين'**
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

  /// No description provided for @closeAsk.
  ///
  /// In ar, this message translates to:
  /// **'قفل اليوم؟'**
  String get closeAsk;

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

  /// No description provided for @closeDifferences.
  ///
  /// In ar, this message translates to:
  /// **'الفروق دي هتتسجل باسمك:'**
  String get closeDifferences;

  /// No description provided for @closeDo.
  ///
  /// In ar, this message translates to:
  /// **'قفل اليوم'**
  String get closeDo;

  /// No description provided for @closeDone.
  ///
  /// In ar, this message translates to:
  /// **'اليوم اتقفل'**
  String get closeDone;

  /// No description provided for @closeFinal.
  ///
  /// In ar, this message translates to:
  /// **'اليوم بعد ما يتقفل ما بيتعدلش.'**
  String get closeFinal;

  /// No description provided for @closeFromStart.
  ///
  /// In ar, this message translates to:
  /// **'من أول ما البرنامج اشتغل'**
  String get closeFromStart;

  /// No description provided for @closeMissed.
  ///
  /// In ar, this message translates to:
  /// **'ما اتعدّش: {names}'**
  String closeMissed(String names);

  /// No description provided for @closeNoDifference.
  ///
  /// In ar, this message translates to:
  /// **'مفيش فروق.'**
  String get closeNoDifference;

  /// No description provided for @closeNotCounted.
  ///
  /// In ar, this message translates to:
  /// **'ما اتعدّش'**
  String get closeNotCounted;

  /// No description provided for @closeNote.
  ///
  /// In ar, this message translates to:
  /// **'عدّ الفلوس واكتب الفعلي. اللي تسيبه فاضي هيتسجل إنه ما اتعدّش، ورصيده يكمّل زي ما هو.'**
  String get closeNote;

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
  /// **'اتأكد إن الموبايل على واي فاي المحل، وإن برنامج فون خانة مفتوح على الكمبيوتر.'**
  String get connectHint;

  /// No description provided for @connectLost.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اتصال بكمبيوتر المحل. مش هيتسجل حاجة لحد ما يرجع.'**
  String get connectLost;

  /// No description provided for @connectSearching.
  ///
  /// In ar, this message translates to:
  /// **'بدوّر على كمبيوتر المحل…'**
  String get connectSearching;

  /// No description provided for @creditAfter.
  ///
  /// In ar, this message translates to:
  /// **'الباقي عليه بعد التحصيل'**
  String get creditAfter;

  /// No description provided for @creditAll.
  ///
  /// In ar, this message translates to:
  /// **'الباقي على كل العملا'**
  String get creditAll;

  /// No description provided for @creditCollect.
  ///
  /// In ar, this message translates to:
  /// **'تحصيل'**
  String get creditCollect;

  /// No description provided for @creditCollectOf.
  ///
  /// In ar, this message translates to:
  /// **'تحصيل {amount} من {name}'**
  String creditCollectOf(String name, String amount);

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

  /// No description provided for @customerName.
  ///
  /// In ar, this message translates to:
  /// **'اسم العميل'**
  String get customerName;

  /// No description provided for @customerPhone.
  ///
  /// In ar, this message translates to:
  /// **'تليفون العميل'**
  String get customerPhone;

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
  /// **'الكود ده مش كود ربط من برنامج فون خانة.'**
  String get linkBadCode;

  /// No description provided for @linkCancelled.
  ///
  /// In ar, this message translates to:
  /// **'الأدمن لغى ربط الموبايل ده. اللي اتسجل منه محفوظ على الكمبيوتر.'**
  String get linkCancelled;

  /// No description provided for @linkCodeExpired.
  ///
  /// In ar, this message translates to:
  /// **'الكود ده اتستخدم أو وقته خلص. اعمل QR جديد من الكمبيوتر.'**
  String get linkCodeExpired;

  /// No description provided for @linkFailed.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة، وما اتسجلش حاجة. جرّب تاني.'**
  String get linkFailed;

  /// No description provided for @linkLocked.
  ///
  /// In ar, this message translates to:
  /// **'ترخيص البرنامج خلص. افتح برنامج الكمبيوتر وفعّله.'**
  String get linkLocked;

  /// No description provided for @linkNotRecorded.
  ///
  /// In ar, this message translates to:
  /// **'الاتصال فصل، والعملية ما اتسجلتش. سجّلها تاني.'**
  String get linkNotRecorded;

  /// No description provided for @linkOffline.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اتصال بكمبيوتر المحل، فما اتسجلش حاجة. اتأكد إنك على واي فاي المحل.'**
  String get linkOffline;

  /// No description provided for @linkUnsure.
  ///
  /// In ar, this message translates to:
  /// **'الاتصال فصل قبل ما الرد يوصل. ما تسجلهاش تاني: أول ما الاتصال يرجع هنقولك اتسجلت ولا لأ.'**
  String get linkUnsure;

  /// No description provided for @linkVersions.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق وبرنامج الكمبيوتر مش نفس الإصدار. حدّث الاتنين.'**
  String get linkVersions;

  /// No description provided for @moneyAccountClosed.
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده مقفول'**
  String get moneyAccountClosed;

  /// No description provided for @moneyAccountIsClosed.
  ///
  /// In ar, this message translates to:
  /// **'مقفول'**
  String get moneyAccountIsClosed;

  /// No description provided for @moneyAfter.
  ///
  /// In ar, this message translates to:
  /// **'{name} بعد العملية'**
  String moneyAfter(String name);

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

  /// No description provided for @moneyAlreadyCancelled.
  ///
  /// In ar, this message translates to:
  /// **'العملية دي اتلغت قبل كده'**
  String get moneyAlreadyCancelled;

  /// No description provided for @moneyAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get moneyAmount;

  /// No description provided for @moneyBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get moneyBalance;

  /// No description provided for @moneyBelowZero.
  ///
  /// In ar, this message translates to:
  /// **'خد بالك: فيه رصيد هيبقى تحت الصفر.'**
  String get moneyBelowZero;

  /// No description provided for @moneyCannotCancel.
  ///
  /// In ar, this message translates to:
  /// **'ما ينفعش تتلغي، لأن فيه دفع اتسجل بعدها'**
  String get moneyCannotCancel;

  /// No description provided for @moneyCardDrawn.
  ///
  /// In ar, this message translates to:
  /// **'اتسحب من الفيزا'**
  String get moneyCardDrawn;

  /// No description provided for @moneyClosedNote.
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده مقفول، وما بيتسجلش عليه.'**
  String get moneyClosedNote;

  /// No description provided for @moneyCustomerGot.
  ///
  /// In ar, this message translates to:
  /// **'العميل استلم'**
  String get moneyCustomerGot;

  /// No description provided for @moneyCustomerPaid.
  ///
  /// In ar, this message translates to:
  /// **'العميل دفع'**
  String get moneyCustomerPaid;

  /// No description provided for @moneyCustomerUnclear.
  ///
  /// In ar, this message translates to:
  /// **'فيه أكتر من عميل بالاسم ده. اختاره من القايمة أو اكتب رقمه'**
  String get moneyCustomerUnclear;

  /// No description provided for @moneyCustomerUnknown.
  ///
  /// In ar, this message translates to:
  /// **'اختار العميل'**
  String get moneyCustomerUnknown;

  /// No description provided for @moneyDayChanged.
  ///
  /// In ar, this message translates to:
  /// **'اتسجلت عملية جديدة وانت بتقفل. راجع الأرقام واقفل تاني'**
  String get moneyDayChanged;

  /// No description provided for @moneyDrawer.
  ///
  /// In ar, this message translates to:
  /// **'الدرج'**
  String get moneyDrawer;

  /// No description provided for @moneyDuplicateName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم ده موجود قبل كده'**
  String get moneyDuplicateName;

  /// No description provided for @moneyHasReturns.
  ///
  /// In ar, this message translates to:
  /// **'فيه مرتجع من الفاتورة دي. الغي المرتجع الأول'**
  String get moneyHasReturns;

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

  /// No description provided for @moneyLoss.
  ///
  /// In ar, this message translates to:
  /// **'خسارة'**
  String get moneyLoss;

  /// No description provided for @moneyMachine.
  ///
  /// In ar, this message translates to:
  /// **'المكنة'**
  String get moneyMachine;

  /// No description provided for @moneyMachineSent.
  ///
  /// In ar, this message translates to:
  /// **'خرج من المكنة'**
  String get moneyMachineSent;

  /// No description provided for @moneyMoreThanOwed.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أكبر من الباقي'**
  String get moneyMoreThanOwed;

  /// No description provided for @moneyNameMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الاسم'**
  String get moneyNameMissing;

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

  /// No description provided for @moneyNotFound.
  ///
  /// In ar, this message translates to:
  /// **'مش موجود'**
  String get moneyNotFound;

  /// No description provided for @moneyNotPositive.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ لازم يكون أكبر من صفر'**
  String get moneyNotPositive;

  /// No description provided for @moneyNoteMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب البيان'**
  String get moneyNoteMissing;

  /// No description provided for @moneyNothingToClose.
  ///
  /// In ar, this message translates to:
  /// **'مفيش عمليات من آخر تقفيل'**
  String get moneyNothingToClose;

  /// No description provided for @moneyOnCustomer.
  ///
  /// In ar, this message translates to:
  /// **'على العميل'**
  String get moneyOnCustomer;

  /// No description provided for @moneyOpeningExists.
  ///
  /// In ar, this message translates to:
  /// **'رصيد أول المدة متسجل قبل كده'**
  String get moneyOpeningExists;

  /// No description provided for @moneyPayLater.
  ///
  /// In ar, this message translates to:
  /// **'آجل: العميل هيدفع بعدين'**
  String get moneyPayLater;

  /// No description provided for @moneyPickMachine.
  ///
  /// In ar, this message translates to:
  /// **'اختار المكنة اللي اتشحنت'**
  String get moneyPickMachine;

  /// No description provided for @moneyProfit.
  ///
  /// In ar, this message translates to:
  /// **'الربح'**
  String get moneyProfit;

  /// No description provided for @moneyReason.
  ///
  /// In ar, this message translates to:
  /// **'البيان'**
  String get moneyReason;

  /// No description provided for @moneyRepairClosed.
  ///
  /// In ar, this message translates to:
  /// **'الجهاز اتسلّم خلاص. افتح الصيانة تاني من قسم الصيانة الأول'**
  String get moneyRepairClosed;

  /// No description provided for @moneyWalletGot.
  ///
  /// In ar, this message translates to:
  /// **'وصل المحفظة'**
  String get moneyWalletGot;

  /// No description provided for @moneyWalletSent.
  ///
  /// In ar, this message translates to:
  /// **'خرج من المحفظة'**
  String get moneyWalletSent;

  /// No description provided for @moneyWhichMachine.
  ///
  /// In ar, this message translates to:
  /// **'شحن أنهي مكنة؟'**
  String get moneyWhichMachine;

  /// No description provided for @moneyWrongAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده ما ينفعش للعملية دي'**
  String get moneyWrongAccount;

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
  /// **'اربط بالكمبيوتر من جديد'**
  String get pairAgain;

  /// No description provided for @pairAgainBody.
  ///
  /// In ar, this message translates to:
  /// **'الموبايل هينسى الكمبيوتر الحالي، وهتحتاج QR جديد من الأدمن.'**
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
  /// **'١. وصّل الموبايل بواي فاي المحل.'**
  String get pairStep1;

  /// No description provided for @pairStep2.
  ///
  /// In ar, this message translates to:
  /// **'٢. الأدمن يفتح على الكمبيوتر: الإعدادات ← الموبايلات ← ربط موبايل.'**
  String get pairStep2;

  /// No description provided for @pairStep3.
  ///
  /// In ar, this message translates to:
  /// **'٣. صوّر الـQR اللي هيظهر.'**
  String get pairStep3;

  /// No description provided for @pairTitle.
  ///
  /// In ar, this message translates to:
  /// **'اربط الموبايل بكمبيوتر المحل'**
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

  /// No description provided for @payWallet.
  ///
  /// In ar, this message translates to:
  /// **'محفظة'**
  String get payWallet;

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

  /// No description provided for @repairAgreed.
  ///
  /// In ar, this message translates to:
  /// **'التكلفة المتفق عليها'**
  String get repairAgreed;

  /// No description provided for @repairAllPaid.
  ///
  /// In ar, this message translates to:
  /// **'{name} دافع بالكامل.'**
  String repairAllPaid(String name);

  /// No description provided for @repairBackOf.
  ///
  /// In ar, this message translates to:
  /// **'رجوع {device} من غير إصلاح'**
  String repairBackOf(String device);

  /// No description provided for @repairBecameReady.
  ///
  /// In ar, this message translates to:
  /// **'بقى جاهز'**
  String get repairBecameReady;

  /// No description provided for @formEdited.
  ///
  /// In ar, this message translates to:
  /// **'حد عدّل البيانات دي وانت فاتحها. ارجع وافتحها تاني'**
  String get formEdited;

  /// No description provided for @repairChanged.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي اتغيّر. راجعه وجرّب تاني'**
  String get repairChanged;

  /// No description provided for @repairClosed.
  ///
  /// In ar, this message translates to:
  /// **'الجهاز ده خرج من المحل خلاص'**
  String get repairClosed;

  /// No description provided for @repairCollect.
  ///
  /// In ar, this message translates to:
  /// **'حصّل من {name}: {amount} جنيه، هتدخل الدرج.'**
  String repairCollect(String name, String amount);

  /// No description provided for @repairCost.
  ///
  /// In ar, this message translates to:
  /// **'التكلفة'**
  String get repairCost;

  /// No description provided for @repairCostBelowPaid.
  ///
  /// In ar, this message translates to:
  /// **'التكلفة أقل من اللي العميل دفعه'**
  String get repairCostBelowPaid;

  /// No description provided for @repairCostFirst.
  ///
  /// In ar, this message translates to:
  /// **'التكلفة لسه ما اتحددتش. اكتبها من «تعديل» الأول.'**
  String get repairCostFirst;

  /// No description provided for @repairCostLater.
  ///
  /// In ar, this message translates to:
  /// **'لو التكلفة لسه ما اتحددتش، سيبها فاضية.'**
  String get repairCostLater;

  /// No description provided for @repairCostMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب التكلفة المتفق عليها الأول'**
  String get repairCostMissing;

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

  /// No description provided for @repairCustomerMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم العميل'**
  String get repairCustomerMissing;

  /// No description provided for @repairDeliver.
  ///
  /// In ar, this message translates to:
  /// **'تسليم'**
  String get repairDeliver;

  /// No description provided for @repairDeliverAsk.
  ///
  /// In ar, this message translates to:
  /// **'تسليم {device}؟'**
  String repairDeliverAsk(String device);

  /// No description provided for @repairDeliverOf.
  ///
  /// In ar, this message translates to:
  /// **'تسليم {device}'**
  String repairDeliverOf(String device);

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

  /// No description provided for @repairDeviceMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الجهاز'**
  String get repairDeviceMissing;

  /// No description provided for @repairEditOf.
  ///
  /// In ar, this message translates to:
  /// **'تعديل صيانة {device}'**
  String repairEditOf(String device);

  /// No description provided for @repairFault.
  ///
  /// In ar, this message translates to:
  /// **'العطل'**
  String get repairFault;

  /// No description provided for @repairFaultMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب العطل'**
  String get repairFaultMissing;

  /// No description provided for @repairGiveBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع من غير إصلاح'**
  String get repairGiveBack;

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

  /// No description provided for @repairLeftIs.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي {amount}'**
  String repairLeftIs(String amount);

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

  /// No description provided for @repairNotReady.
  ///
  /// In ar, this message translates to:
  /// **'لسه مش جاهز'**
  String get repairNotReady;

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

  /// No description provided for @repairPaidNothing.
  ///
  /// In ar, this message translates to:
  /// **'العميل ما دفعش حاجة.'**
  String get repairPaidNothing;

  /// No description provided for @repairPaidSome.
  ///
  /// In ar, this message translates to:
  /// **'العميل دافع {amount}. اللي هيرجع له هيخرج من الدرج. قلّله لو هتاخد تمن كشف.'**
  String repairPaidSome(String amount);

  /// No description provided for @repairPayOf.
  ///
  /// In ar, this message translates to:
  /// **'دفعة {amount} على {device}'**
  String repairPayOf(String device, String amount);

  /// No description provided for @repairPayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة'**
  String get repairPayment;

  /// No description provided for @repairReady.
  ///
  /// In ar, this message translates to:
  /// **'جاهز'**
  String get repairReady;

  /// No description provided for @repairReceive.
  ///
  /// In ar, this message translates to:
  /// **'استلام جهاز'**
  String get repairReceive;

  /// No description provided for @repairReceiveOf.
  ///
  /// In ar, this message translates to:
  /// **'استلام {device}'**
  String repairReceiveOf(String device);

  /// No description provided for @repairReceived.
  ///
  /// In ar, this message translates to:
  /// **'مستلم'**
  String get repairReceived;

  /// No description provided for @repairReopen.
  ///
  /// In ar, this message translates to:
  /// **'اتسجل غلط؟ افتحها تاني'**
  String get repairReopen;

  /// No description provided for @repairReopenOf.
  ///
  /// In ar, this message translates to:
  /// **'فتح صيانة {device} تاني'**
  String repairReopenOf(String device);

  /// No description provided for @repairSearch.
  ///
  /// In ar, this message translates to:
  /// **'باركود، اسم، أو تليفون'**
  String get repairSearch;

  /// No description provided for @repairStateOf.
  ///
  /// In ar, this message translates to:
  /// **'{device}: {state}'**
  String repairStateOf(String device, String state);

  /// No description provided for @repairSteps.
  ///
  /// In ar, this message translates to:
  /// **'اللي حصل'**
  String get repairSteps;

  /// No description provided for @repairTooMuch.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أكتر من المسموح. راجع التكلفة والمدفوع'**
  String get repairTooMuch;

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

  /// No description provided for @returnCash.
  ///
  /// In ar, this message translates to:
  /// **'هيخرج كاش من الدرج.'**
  String get returnCash;

  /// No description provided for @returnDo.
  ///
  /// In ar, this message translates to:
  /// **'رجّع'**
  String get returnDo;

  /// No description provided for @returnFrom.
  ///
  /// In ar, this message translates to:
  /// **'من {account}'**
  String returnFrom(String account);

  /// No description provided for @returnFromDebt.
  ///
  /// In ar, this message translates to:
  /// **'هينقص من اللي عليه. لو المرتجع أكتر من اللي عليه، الفرق يخرج من الدرج.'**
  String get returnFromDebt;

  /// No description provided for @returnFromDrawer.
  ///
  /// In ar, this message translates to:
  /// **'كاش من الدرج'**
  String get returnFromDrawer;

  /// No description provided for @returnOf.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع من فاتورة {number}'**
  String returnOf(String number);

  /// No description provided for @returnPick.
  ///
  /// In ar, this message translates to:
  /// **'اختار اللي رجع'**
  String get returnPick;

  /// No description provided for @returnRefund.
  ///
  /// In ar, this message translates to:
  /// **'يرجع للعميل'**
  String get returnRefund;

  /// No description provided for @returnTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيه اللي رجع؟'**
  String get returnTitle;

  /// No description provided for @saleAlreadyIn.
  ///
  /// In ar, this message translates to:
  /// **'الجهاز ده موجود في الفاتورة'**
  String get saleAlreadyIn;

  /// No description provided for @saleDone.
  ///
  /// In ar, this message translates to:
  /// **'اتباع. فاتورة {number} بـ{amount}'**
  String saleDone(String number, String amount);

  /// No description provided for @saleFind.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الاسم أو السيريال'**
  String get saleFind;

  /// No description provided for @saleHasReturn.
  ///
  /// In ar, this message translates to:
  /// **'فيها مرتجع'**
  String get saleHasReturn;

  /// No description provided for @saleLeave.
  ///
  /// In ar, this message translates to:
  /// **'تسيب الفاتورة؟'**
  String get saleLeave;

  /// No description provided for @saleLeaveBody.
  ///
  /// In ar, this message translates to:
  /// **'الأصناف اللي ضفتها هتتمسح، وما اتباعش حاجة.'**
  String get saleLeaveBody;

  /// No description provided for @saleLeaveYes.
  ///
  /// In ar, this message translates to:
  /// **'سيبها'**
  String get saleLeaveYes;

  /// No description provided for @saleNew.
  ///
  /// In ar, this message translates to:
  /// **'بيع جديد'**
  String get saleNew;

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

  /// No description provided for @saleOf.
  ///
  /// In ar, this message translates to:
  /// **'بيع بـ{amount}'**
  String saleOf(String amount);

  /// No description provided for @salePayment.
  ///
  /// In ar, this message translates to:
  /// **'الدفع'**
  String get salePayment;

  /// No description provided for @salePickAccount.
  ///
  /// In ar, this message translates to:
  /// **'اختار الفلوس دخلت على أنهي حساب'**
  String get salePickAccount;

  /// No description provided for @saleSearch.
  ///
  /// In ar, this message translates to:
  /// **'رقم الفاتورة، صنف، أو عميل'**
  String get saleSearch;

  /// No description provided for @saleSell.
  ///
  /// In ar, this message translates to:
  /// **'بيع'**
  String get saleSell;

  /// No description provided for @saleStart.
  ///
  /// In ar, this message translates to:
  /// **'صوّر باركود أول صنف، أو دوّر عليه بالاسم.'**
  String get saleStart;

  /// No description provided for @saleTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get saleTotal;

  /// No description provided for @saleWhich.
  ///
  /// In ar, this message translates to:
  /// **'أنهي {name}؟'**
  String saleWhich(String name);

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

  /// No description provided for @settledNot.
  ///
  /// In ar, this message translates to:
  /// **'«{what}» ما اتسجلتش. سجّلها تاني.'**
  String settledNot(String what);

  /// No description provided for @settledRecorded.
  ///
  /// In ar, this message translates to:
  /// **'«{what}» اتسجلت. ما تسجلهاش تاني.'**
  String settledRecorded(String what);

  /// No description provided for @shopAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get shopAll;

  /// No description provided for @shopAllOfIt.
  ///
  /// In ar, this message translates to:
  /// **'الباقي كله: {amount}'**
  String shopAllOfIt(String amount);

  /// No description provided for @shopAmountMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب المبلغ بالأرقام، أكبر من صفر'**
  String get shopAmountMissing;

  /// No description provided for @shopBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get shopBack;

  /// No description provided for @shopBadAmount.
  ///
  /// In ar, this message translates to:
  /// **'اكتب {label} بالأرقام'**
  String shopBadAmount(String label);

  /// No description provided for @shopCancelBody.
  ///
  /// In ar, this message translates to:
  /// **'الأرصدة هترجع زي ما كانت، والعملية هتفضل في السجل.'**
  String get shopCancelBody;

  /// No description provided for @shopCancelConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء العملية'**
  String get shopCancelConfirm;

  /// No description provided for @shopCancelIt.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get shopCancelIt;

  /// No description provided for @shopCancelOf.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء {what}'**
  String shopCancelOf(String what);

  /// No description provided for @shopCancelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء العملية؟'**
  String get shopCancelTitle;

  /// No description provided for @shopCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغية'**
  String get shopCancelled;

  /// No description provided for @shopDone.
  ///
  /// In ar, this message translates to:
  /// **'{what}: اتسجلت'**
  String shopDone(String what);

  /// No description provided for @shopEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get shopEdit;

  /// No description provided for @shopLess.
  ///
  /// In ar, this message translates to:
  /// **'قلّل'**
  String get shopLess;

  /// No description provided for @shopMore.
  ///
  /// In ar, this message translates to:
  /// **'زوّد'**
  String get shopMore;

  /// No description provided for @shopNewestOnly.
  ///
  /// In ar, this message translates to:
  /// **'دي أحدث {count}. ابحث عشان تلاقي الأقدم.'**
  String shopNewestOnly(String count);

  /// No description provided for @shopNo.
  ///
  /// In ar, this message translates to:
  /// **'لأ'**
  String get shopNo;

  /// No description provided for @shopNotWritten.
  ///
  /// In ar, this message translates to:
  /// **'مش مكتوب'**
  String get shopNotWritten;

  /// No description provided for @shopNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (لو فيه)'**
  String get shopNote;

  /// No description provided for @shopPound.
  ///
  /// In ar, this message translates to:
  /// **'جنيه'**
  String get shopPound;

  /// No description provided for @shopRecord.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل'**
  String get shopRecord;

  /// No description provided for @shopRemove.
  ///
  /// In ar, this message translates to:
  /// **'شيل'**
  String get shopRemove;

  /// No description provided for @shopSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get shopSave;

  /// No description provided for @shopViewOnly.
  ///
  /// In ar, this message translates to:
  /// **'مسموح لك بالمشاهدة بس.'**
  String get shopViewOnly;

  /// No description provided for @signInEnter.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get signInEnter;

  /// No description provided for @signInHint.
  ///
  /// In ar, this message translates to:
  /// **'ادخل باسم المستخدم وكلمة السر بتوعك على البرنامج.'**
  String get signInHint;

  /// No description provided for @signInPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get signInPassword;

  /// No description provided for @signInUsername.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم'**
  String get signInUsername;

  /// No description provided for @sendAsk.
  ///
  /// In ar, this message translates to:
  /// **'ابعت البيانات'**
  String get sendAsk;

  /// No description provided for @sendBusy.
  ///
  /// In ar, this message translates to:
  /// **'بيتأكد من الكمبيوتر…'**
  String get sendBusy;

  /// No description provided for @sendDone.
  ///
  /// In ar, this message translates to:
  /// **'كل حاجة وصلت للكمبيوتر. مسجّل لك النهاردة: {count}، وآخرها الساعة {time}'**
  String sendDone(int count, String time);

  /// No description provided for @sendHint.
  ///
  /// In ar, this message translates to:
  /// **'اللي بتسجّله بيروح للكمبيوتر في ساعتها. اضغط لو عايز تتأكد'**
  String get sendHint;

  /// No description provided for @sendNone.
  ///
  /// In ar, this message translates to:
  /// **'الموبايل موصول بالكمبيوتر، ومفيش حاجة مسجّلة لك النهاردة'**
  String get sendNone;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get signOut;

  /// No description provided for @signOutBody.
  ///
  /// In ar, this message translates to:
  /// **'الموبايل هيفضل مربوط، وأي موظف يقدر يدخل منه.'**
  String get signOutBody;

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

  /// No description provided for @stockAdd.
  ///
  /// In ar, this message translates to:
  /// **'صنف جديد'**
  String get stockAdd;

  /// No description provided for @stockAddOf.
  ///
  /// In ar, this message translates to:
  /// **'إضافة {name}'**
  String stockAddOf(String name);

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

  /// No description provided for @stockBarcodeIfAny.
  ///
  /// In ar, this message translates to:
  /// **'الباركود (لو فيه)'**
  String get stockBarcodeIfAny;

  /// No description provided for @stockBoughtFor.
  ///
  /// In ar, this message translates to:
  /// **'اتشرى بـ{amount}'**
  String stockBoughtFor(String amount);

  /// No description provided for @stockCodeTaken.
  ///
  /// In ar, this message translates to:
  /// **'الرقم {code} متسجل قبل كده على «{item}»'**
  String stockCodeTaken(String code, String item);

  /// No description provided for @stockCorrection.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح'**
  String get stockCorrection;

  /// No description provided for @stockCost.
  ///
  /// In ar, this message translates to:
  /// **'سعر الشراء'**
  String get stockCost;

  /// No description provided for @stockCostMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سعر الشراء'**
  String get stockCostMissing;

  /// No description provided for @stockCount.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح الكمية'**
  String get stockCount;

  /// No description provided for @stockCountNote.
  ///
  /// In ar, this message translates to:
  /// **'المتسجل {count}. الفلوس ما بتتحركش مع التصحيح.'**
  String stockCountNote(String count);

  /// No description provided for @stockCountOf.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح كمية {name}'**
  String stockCountOf(String name);

  /// No description provided for @stockCounted.
  ///
  /// In ar, this message translates to:
  /// **'الموجود فعلًا'**
  String get stockCounted;

  /// No description provided for @stockDevices.
  ///
  /// In ar, this message translates to:
  /// **'الأجهزة المتاحة'**
  String get stockDevices;

  /// No description provided for @stockDuplicateName.
  ///
  /// In ar, this message translates to:
  /// **'الصنف ده موجود قبل كده. افتحه وضيف عليه البضاعة'**
  String get stockDuplicateName;

  /// No description provided for @stockEditOf.
  ///
  /// In ar, this message translates to:
  /// **'تعديل {name}'**
  String stockEditOf(String name);

  /// No description provided for @stockGoodsCount.
  ///
  /// In ar, this message translates to:
  /// **'العدد {count}'**
  String stockGoodsCount(String count);

  /// No description provided for @stockGoodsGone.
  ///
  /// In ar, this message translates to:
  /// **'البضاعة دي مبقتش في المخزون'**
  String get stockGoodsGone;

  /// No description provided for @stockGoodsPaid.
  ///
  /// In ar, this message translates to:
  /// **'هيخرج من الدرج {amount}'**
  String stockGoodsPaid(String amount);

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

  /// No description provided for @stockLeft.
  ///
  /// In ar, this message translates to:
  /// **'لسه فيه كمية من الصنف ده، فما ينفعش يتوقف'**
  String get stockLeft;

  /// No description provided for @stockMakeBarcode.
  ///
  /// In ar, this message translates to:
  /// **'اعمل باركود'**
  String get stockMakeBarcode;

  /// No description provided for @stockName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الصنف'**
  String get stockName;

  /// No description provided for @stockNameMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم الصنف'**
  String get stockNameMissing;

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

  /// No description provided for @stockNotEnough.
  ///
  /// In ar, this message translates to:
  /// **'الكمية دي أكتر من المتاح من «{item}»'**
  String stockNotEnough(String item);

  /// No description provided for @stockNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الصنف مش موجود'**
  String get stockNotFound;

  /// No description provided for @stockPaidAsk.
  ///
  /// In ar, this message translates to:
  /// **'التمن خرج من الدرج؟'**
  String get stockPaidAsk;

  /// No description provided for @stockPaidFromDrawer.
  ///
  /// In ar, this message translates to:
  /// **'من الدرج'**
  String get stockPaidFromDrawer;

  /// No description provided for @stockPaidYes.
  ///
  /// In ar, this message translates to:
  /// **'خرج من الدرج'**
  String get stockPaidYes;

  /// No description provided for @stockPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر البيع'**
  String get stockPrice;

  /// No description provided for @stockPriceMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سعر البيع'**
  String get stockPriceMissing;

  /// No description provided for @stockQuantity.
  ///
  /// In ar, this message translates to:
  /// **'المتاح'**
  String get stockQuantity;

  /// No description provided for @stockQuantityCame.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get stockQuantityCame;

  /// No description provided for @stockQuantityChanged.
  ///
  /// In ar, this message translates to:
  /// **'الكمية اتغيّرت وانت بتعدّ. راجعها تاني'**
  String get stockQuantityChanged;

  /// No description provided for @stockQuantityMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكمية بالأرقام'**
  String get stockQuantityMissing;

  /// No description provided for @stockReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get stockReason;

  /// No description provided for @stockReasonMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب السبب'**
  String get stockReasonMissing;

  /// No description provided for @stockReceiveOf.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة وصلت: {name}'**
  String stockReceiveOf(String name);

  /// No description provided for @stockReceived.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة وصلت'**
  String get stockReceived;

  /// No description provided for @stockRemoveNote.
  ///
  /// In ar, this message translates to:
  /// **'السيريال {serial}. لو اتشرى غلط ودفعت تمنه من الدرج، الغي عملية الشراء من الحركات عشان الفلوس ترجع.'**
  String stockRemoveNote(String serial);

  /// No description provided for @stockRemoveOf.
  ///
  /// In ar, this message translates to:
  /// **'شيل {serial} من المخزون'**
  String stockRemoveOf(String serial);

  /// No description provided for @stockRemovePiece.
  ///
  /// In ar, this message translates to:
  /// **'شيل الجهاز من المخزون'**
  String get stockRemovePiece;

  /// No description provided for @stockResume.
  ///
  /// In ar, this message translates to:
  /// **'رجّع الصنف'**
  String get stockResume;

  /// No description provided for @stockResumeOf.
  ///
  /// In ar, this message translates to:
  /// **'رجوع {name}'**
  String stockResumeOf(String name);

  /// No description provided for @stockSayPaid.
  ///
  /// In ar, this message translates to:
  /// **'اختار: التمن خرج من الدرج ولا لأ؟'**
  String get stockSayPaid;

  /// No description provided for @stockSearch.
  ///
  /// In ar, this message translates to:
  /// **'باركود، سيريال، أو اسم'**
  String get stockSearch;

  /// No description provided for @stockSerial.
  ///
  /// In ar, this message translates to:
  /// **'السيريال'**
  String get stockSerial;

  /// No description provided for @stockSerialAdd.
  ///
  /// In ar, this message translates to:
  /// **'ضيف السيريال'**
  String get stockSerialAdd;

  /// No description provided for @stockSerialEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل السيريال'**
  String get stockSerialEdit;

  /// No description provided for @stockSerialHint.
  ///
  /// In ar, this message translates to:
  /// **'صوّر أو اكتب سيريال كل جهاز، ودوس +'**
  String get stockSerialHint;

  /// No description provided for @stockSerialMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب السيريال'**
  String get stockSerialMissing;

  /// No description provided for @stockSerialRepeated.
  ///
  /// In ar, this message translates to:
  /// **'السيريال {code} مكتوب مرتين'**
  String stockSerialRepeated(String code);

  /// No description provided for @stockStop.
  ///
  /// In ar, this message translates to:
  /// **'وقف الصنف'**
  String get stockStop;

  /// No description provided for @stockStopOf.
  ///
  /// In ar, this message translates to:
  /// **'وقف {name}'**
  String stockStopOf(String name);

  /// No description provided for @stockStopped.
  ///
  /// In ar, this message translates to:
  /// **'الصنف ده موقوف'**
  String get stockStopped;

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

  /// No description provided for @userDenied.
  ///
  /// In ar, this message translates to:
  /// **'مش مسموح لك تعمل العملية دي'**
  String get userDenied;

  /// No description provided for @userSignInFirst.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخول الأول'**
  String get userSignInFirst;

  /// No description provided for @userStopped.
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده موقوف. كلّم الأدمن'**
  String get userStopped;

  /// No description provided for @userTooManyTries.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كتير غلط. استنى نص دقيقة وجرّب تاني'**
  String get userTooManyTries;

  /// No description provided for @userWrongSignIn.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم أو كلمة السر غلط'**
  String get userWrongSignIn;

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
