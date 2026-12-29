// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تفعيل فون خانة';

  @override
  String get appSubtitle => 'تفعيل البرنامج';

  @override
  String get loading => 'جاري التحميل…';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get noInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get notFound => 'المورد المطلوب غير موجود.';

  @override
  String get backOnline => 'تم الاتصال بالانترنت';

  @override
  String get ok => 'حسنًا';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get emailOrPhone => 'البريد أو الجوال';

  @override
  String get password => 'كلمة المرور';

  @override
  String get loginFailed => 'فشل تسجيل الدخول';

  @override
  String get sessionExpired => 'انتهت الجلسة. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get invalidCredentials => 'البريد أو كلمة المرور غير صحيحة';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get invalidEmail => 'أدخل بريدًا إلكترونيًا صالحًا';

  @override
  String get invalidPhone => 'أدخل رقم هاتف صالحًا';

  @override
  String get invalidNumber => 'أدخل رقمًا صالحًا';

  @override
  String validationMinChars(int min) {
    return 'أدخل $min أحرف على الأقل';
  }

  @override
  String get passwordMinLength => 'ثمانية أحرف على الأقل';

  @override
  String get errorGeneric => 'حدث خطأ. يرجى المحاولة مرة أخرى.';

  @override
  String get connectionTimeout => 'انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى.';

  @override
  String get requestCancelled => 'تم إلغاء الطلب.';

  @override
  String get invalidResponseFormat => 'صيغة الاستجابة غير صالحة.';

  @override
  String get unexpectedNetworkError => 'خطأ غير متوقع في الشبكة.';

  @override
  String get unknownServerError => 'خطأ في الخادم.';

  @override
  String get name => 'الاسم';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get birthday => 'تاريخ الميلاد';

  @override
  String get otp => 'رمز التحقق';

  @override
  String get otpHint => 'أدخل أي كود من 6 أرقام';

  @override
  String get verify => 'تأكيد';

  @override
  String get home => 'الرئيسية';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get refreshing => 'جارٍ التحديث...';

  @override
  String get toggleView => 'تبديل العرض';

  @override
  String get languageSwitchTooltip => 'تغيير اللغة';

  @override
  String get themeSwitchTooltip => 'تغيير المظهر';

  @override
  String get connectivityConnectedSlowNetwork =>
      'متصل — سرعة الانترنت غير مستقرة';

  @override
  String get connectivitySlowNetwork => 'سرعة الانترنت غير مستقرة';

  @override
  String get connectivitySpeedRestored => 'عادت سرعة الاتصال';

  @override
  String get smartLabelNow => 'الآن';

  @override
  String smartLabelMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقائق',
      one: 'منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String smartLabelHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعات',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String smartLabelDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count أيام',
      one: 'منذ يوم',
    );
    return '$_temp0';
  }

  @override
  String smartLabelMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count شهور',
      one: 'منذ شهر',
    );
    return '$_temp0';
  }

  @override
  String get licenseSetupTitle => 'ابدأ بملف المفتاح';

  @override
  String get licenseSetupHint =>
      'ملف المفتاح هو اللي بيطلّع أكواد التفعيل. اختاره أو الصق محتواه مرة واحدة بس، ونفس الخطوة ترجّع نسخة احتياطية.';

  @override
  String get licenseChooseFile => 'اختار الملف';

  @override
  String get licenseKeyText => 'محتوى ملف المفتاح';

  @override
  String get licenseFilePassword => 'كلمة سر الملف';

  @override
  String get licenseNewPassword => 'كلمة سر جديدة للتطبيق';

  @override
  String get licenseStart => 'ابدأ';

  @override
  String get licenseUnlock => 'افتح';

  @override
  String get licenseCustomers => 'العملاء';

  @override
  String get licenseNoCustomers => 'لسه مفيش عملاء. اعمل أول تفعيل.';

  @override
  String get licenseNew => 'تفعيل جديد';

  @override
  String get licenseRenew => 'تجديد أو نقل لجهاز تاني';

  @override
  String get licenseBackup => 'نسخة احتياطية';

  @override
  String get licenseCustomerName => 'اسم العميل أو المحل';

  @override
  String get licenseDeviceCode => 'كود الجهاز';

  @override
  String get licenseScan => 'صوّر الكود';

  @override
  String get licenseDuration => 'المدة';

  @override
  String get licenseTrial => 'تجربة';

  @override
  String get licenseMonth => 'شهر';

  @override
  String get licenseQuarter => '3 شهور';

  @override
  String get licenseYear => 'سنة';

  @override
  String get licenseCustom => 'لحد يوم';

  @override
  String get licenseLifetime => 'مدى الحياة';

  @override
  String get licenseTrialDays => 'عدد أيام التجربة';

  @override
  String get licenseBadDays => 'اكتب من 1 لـ 365 يوم';

  @override
  String get licensePickDay => 'اختار آخر يوم';

  @override
  String get licenseIssue => 'طلّع كود التفعيل';

  @override
  String get licenseAddsTime => 'المدة هتتضاف على اللي فاضل للعميل.';

  @override
  String get licenseCodeReady => 'كود التفعيل جاهز';

  @override
  String get licenseCopy => 'انسخ';

  @override
  String get licenseShare => 'ابعت';

  @override
  String get licenseCopied => 'الكود اتنسخ';

  @override
  String get licenseHistory => 'كل الأكواد';

  @override
  String get licenseForever => 'من غير نهاية';

  @override
  String get licenseEnded => 'خلصت';

  @override
  String get licenseWrongPassword => 'كلمة السر غلط';

  @override
  String get licenseBadKeyFile => 'ده مش ملف مفتاح فون خانة، أو ناقص';

  @override
  String get licenseKeyExists => 'المفتاح موجود على الموبايل ده بالفعل';

  @override
  String get licenseBadDeviceCode => 'كود الجهاز فيه غلطة. انسخه كله تاني';

  @override
  String get licenseBadEnd => 'اختار يوم لسه ما جاش';

  @override
  String get licenseLocked => 'التطبيق مقفول. افتحه بكلمة السر';

  @override
  String get licenseReset => 'رجوع بيانات دخول الأدمن';

  @override
  String get licenseResetHint =>
      'العميل يدوس «نسيت اسم المستخدم أو كلمة السر» في البرنامج ويبعت لك الطلب. اتأكد الأول إن اللي بيكلمك هو صاحب المحل.';

  @override
  String get licenseResetRequest => 'الطلب اللي بيبدأ بـ R';

  @override
  String get licenseResetMake => 'طلّع كود الرجوع';

  @override
  String get licenseResetReady =>
      'كود الرجوع جاهز. بيشتغل مرة واحدة على الجهاز ده بس.';

  @override
  String get licenseBadReset => 'الطلب فيه غلطة. انسخه كله تاني';

  @override
  String get licenseForgot => 'نسيت كلمة السر؟ ادخل بملف المفتاح';

  @override
  String licenseUntil(String date) {
    return 'لحد $date';
  }

  @override
  String licenseDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $count يوم',
      few: 'فاضل $count أيام',
      two: 'فاضل يومين',
      one: 'فاضل يوم',
    );
    return '$_temp0';
  }
}
