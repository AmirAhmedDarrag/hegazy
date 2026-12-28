// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تفعيل حجازي';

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
}
