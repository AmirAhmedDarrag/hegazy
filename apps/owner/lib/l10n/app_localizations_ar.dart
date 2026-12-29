// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'فون خانة المالك';

  @override
  String get appSubtitle => 'متابعة المحل';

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
  String get closeOpened => 'بدأ';

  @override
  String get closeIn => 'داخل';

  @override
  String get closeOut => 'خارج';

  @override
  String get closeExpected => 'ناهي';

  @override
  String get closeCounted => 'الفعلي';

  @override
  String get closeDifference => 'الفرق';

  @override
  String get closeFromStart => 'من أول ما البرنامج اشتغل';

  @override
  String get closeNotCounted => 'ما اتعدّش';

  @override
  String get closeOldDays => 'أيام اتقفلت';

  @override
  String closeSince(String time) {
    return 'من آخر تقفيل: $time';
  }

  @override
  String get connectHint =>
      'كن على واي فاي المحل وبرنامج فون خانة مفتوح على الكمبيوتر. عشان تتابع من بره المحل، الأدمن يربط Google Drive الأول.';

  @override
  String get connectSearching => 'بدوّر على المحل…';

  @override
  String get creditAll => 'الباقي على كل العملا';

  @override
  String get creditNoMatch => 'مفيش عميل بالاسم أو الرقم ده.';

  @override
  String get creditNobody => 'مفيش حد عليه فلوس.';

  @override
  String get creditNothing => 'مفيش عليه حاجة.';

  @override
  String get creditOwes => 'الباقي عليه';

  @override
  String get creditSearch => 'بحث بالاسم أو التليفون';

  @override
  String get dayAll => 'كل الأيام';

  @override
  String dayClosedAt(String time, String by) {
    return 'اتقفل $time · $by';
  }

  @override
  String get dayOpen => 'اليوم المفتوح';

  @override
  String get dayPick => 'اختار اليوم';

  @override
  String get groupCard => 'الفيزا';

  @override
  String get groupDrawer => 'الكاش';

  @override
  String get groupGoods => 'البضاعة';

  @override
  String get groupInstapay => 'إنستا باي';

  @override
  String get groupVodafone => 'فودافون كاش';

  @override
  String get kindAdjustment => 'فرق تقفيل';

  @override
  String get kindAgentPayment => 'دفع للمندوب';

  @override
  String get kindAgentTopUp => 'شحن من المندوب';

  @override
  String get kindCancellation => 'إلغاء';

  @override
  String get kindCard => 'سحب فيزا';

  @override
  String get kindCashIn => 'نقدية داخل';

  @override
  String get kindCashOut => 'نقدية خارج';

  @override
  String get kindCollection => 'تحصيل آجل';

  @override
  String get kindMachineTopUp => 'شحن من الدرج';

  @override
  String get kindOpening => 'رصيد أول المدة';

  @override
  String get kindPurchase => 'شراء بضاعة';

  @override
  String get kindRepairPayment => 'دفعة صيانة';

  @override
  String get kindRepairRefund => 'رد فلوس صيانة';

  @override
  String get kindReturn => 'مرتجع';

  @override
  String get kindSale => 'بيع';

  @override
  String get kindService => 'خدمة';

  @override
  String get kindWalletIn => 'استقبال تحويل';

  @override
  String get kindWalletOut => 'إرسال تحويل';

  @override
  String get linkBadCode =>
      'الكود ده مش كود ربط موبايل صاحب المحل من برنامج فون خانة.';

  @override
  String get linkCancelled =>
      'الأدمن لغى ربط الموبايل ده، واللي كان محفوظ عليه اتمسح.';

  @override
  String get linkCodeExpired =>
      'الكود ده اتستخدم أو وقته خلص. اعمل QR جديد من الكمبيوتر.';

  @override
  String get linkFailed => 'حصلت مشكلة. جرّب تاني.';

  @override
  String get linkLocked => 'ترخيص البرنامج خلص. افتح برنامج الكمبيوتر وفعّله.';

  @override
  String get linkOffline => 'مفيش اتصال دلوقتي. جرّب تاني بعد شوية.';

  @override
  String get linkVersions =>
      'التطبيق وبرنامج الكمبيوتر مش نفس الإصدار. حدّث الاتنين.';

  @override
  String get moneyAccountIsClosed => 'مقفول';

  @override
  String get moneyAllAgents => 'الباقي لكل المناديب';

  @override
  String get moneyAllLines => 'كل خطوط فودافون كاش';

  @override
  String get moneyBalance => 'الرصيد';

  @override
  String get moneyClosedNote => 'الحساب ده مقفول، وما بيتسجلش عليه.';

  @override
  String get moneyDrawer => 'الدرج';

  @override
  String get moneyLatest => 'آخر العمليات';

  @override
  String moneyLeftFor(String name) {
    return 'الباقي ل$name';
  }

  @override
  String get moneyLeftForAgent => 'الباقي للمندوب';

  @override
  String get moneyNoAccounts =>
      'مفيش حسابات هنا لسه. الأدمن يضيفها من إعدادات الكمبيوتر.';

  @override
  String get moneyNoOperations => 'لسه مفيش عمليات.';

  @override
  String get moneyProfit => 'الربح';

  @override
  String get moveNone => 'مفيش عمليات هنا.';

  @override
  String get moveSearch => 'بحث: اسم، بيان، أو مبلغ';

  @override
  String get pairAgain => 'اربط بالمحل من جديد';

  @override
  String get pairAgainBody =>
      'اللي محفوظ على الموبايل هيتمسح، وهتحتاج QR جديد من كمبيوتر المحل. بيانات المحل نفسها ما بتتأثرش.';

  @override
  String get pairCode => 'كود الربط';

  @override
  String get pairNoCamera => 'الكاميرا مش شغالة؟';

  @override
  String get pairPasteHint =>
      'من شاشة الـQR على الكمبيوتر دوس «انسخ الكود»، وابعته لنفسك والصقه هنا.';

  @override
  String get pairScan => 'صوّر الـQR';

  @override
  String get pairStep1 => '١. وانت في المحل، وصّل الموبايل بواي فاي المحل.';

  @override
  String get pairStep2 =>
      '٢. الأدمن يفتح على الكمبيوتر: الإعدادات ← صاحب المحل وDrive ← ربط موبايل صاحب المحل.';

  @override
  String get pairStep3 =>
      '٣. صوّر الـQR اللي هيظهر. مرة واحدة بس، وبعدها تابع من أي مكان.';

  @override
  String get pairTitle => 'اربط الموبايل بالمحل';

  @override
  String get pairUseCode => 'اربط بالكود';

  @override
  String get payCard => 'فيزا';

  @override
  String get payCash => 'كاش';

  @override
  String get payCredit => 'آجل';

  @override
  String get phoneAndroid => 'أندرويد';

  @override
  String get phoneIphone => 'آيفون';

  @override
  String get repairBecameReady => 'بقى جاهز';

  @override
  String get repairCost => 'التكلفة';

  @override
  String get repairCostUnknown => 'لسه ما اتحددتش';

  @override
  String get repairCustomer => 'العميل';

  @override
  String get repairDelivered => 'اتسلّم';

  @override
  String get repairDevice => 'الجهاز';

  @override
  String get repairFault => 'العطل';

  @override
  String get repairInShop => 'في المحل';

  @override
  String get repairLeft => 'المتبقي';

  @override
  String get repairNoCode => 'مفيش صيانة بالكود ده';

  @override
  String get repairNone => 'مفيش أجهزة هنا.';

  @override
  String get repairNotFound => 'الصيانة دي مش موجودة';

  @override
  String repairNumber(String number) {
    return 'صيانة $number';
  }

  @override
  String get repairPaid => 'المدفوع';

  @override
  String get repairReady => 'جاهز';

  @override
  String get repairReceived => 'مستلم';

  @override
  String get repairSearch => 'باركود، اسم، أو تليفون';

  @override
  String get repairSteps => 'اللي حصل';

  @override
  String get repairUnrepaired => 'رجع من غير إصلاح';

  @override
  String reportAccount(String name, String count) {
    return '$name · $count عملية';
  }

  @override
  String get reportChosen => 'من يوم ليوم';

  @override
  String get reportDaily => 'الأرباح يوم بيوم';

  @override
  String reportFromTo(String from, String to) {
    return 'من $from لـ $to';
  }

  @override
  String get reportGoods => 'بضاعة اتدفعت من الدرج';

  @override
  String get reportInvoices => 'عدد الفواتير';

  @override
  String get reportLastMonth => 'الشهر اللي فات';

  @override
  String get reportMonth => 'الشهر ده';

  @override
  String get reportOther => 'حركة ما بتتحسبش في الأرباح';

  @override
  String get reportProfits => 'الأرباح';

  @override
  String get reportRepairsNote =>
      'الصيانة هي اللي اتحصّل من العملاء، من غير خصم تمن قطع الغيار.';

  @override
  String get reportSold => 'المبيعات';

  @override
  String get reportTransfers => 'التحويلات والمكن';

  @override
  String reportUnknownCost(String count) {
    return 'فيه $count قطعة اتباعت من غير سعر شراء، فمش محسوب لها ربح.';
  }

  @override
  String get reportWeek => 'آخر 7 أيام';

  @override
  String returnCame(String count) {
    return 'رجع $count';
  }

  @override
  String get saleHasReturn => 'فيها مرتجع';

  @override
  String get saleNone => 'مفيش فواتير هنا.';

  @override
  String saleNumber(String number) {
    return 'فاتورة $number';
  }

  @override
  String get saleSearch => 'رقم الفاتورة، صنف، أو عميل';

  @override
  String get saleTotal => 'الإجمالي';

  @override
  String get scanTitle => 'تصوير الكود';

  @override
  String get sectionAgents => 'المناديب';

  @override
  String get sectionCash => 'النقدية';

  @override
  String get sectionClosing => 'تقفيل اليوم';

  @override
  String get sectionCredit => 'الآجل';

  @override
  String get sectionMachines => 'المكن';

  @override
  String get sectionMovements => 'الحركات';

  @override
  String get sectionProducts => 'البضاعة';

  @override
  String get sectionRepairs => 'الصيانة';

  @override
  String get sectionReports => 'الأرباح';

  @override
  String get sectionSales => 'البيع';

  @override
  String get sectionWallets => 'المحافظ';

  @override
  String get shopAll => 'الكل';

  @override
  String get shopBack => 'رجوع';

  @override
  String get shopCancelled => 'ملغية';

  @override
  String shopNewestOnly(String count) {
    return 'دي أحدث $count. ابحث عشان تلاقي الأقدم.';
  }

  @override
  String get shopNotWritten => 'مش مكتوب';

  @override
  String get stepCostChanged => 'التكلفة اتغيّرت';

  @override
  String get stepDelivered => 'اتسلّم للعميل';

  @override
  String get stepNotReady => 'رجع للتصليح';

  @override
  String get stepReceived => 'استلام';

  @override
  String get stepReopened => 'اتفتح تاني';

  @override
  String get stockAccessories => 'إكسسوارات';

  @override
  String get stockAccessory => 'إكسسوار';

  @override
  String stockAvailable(String count) {
    return 'المتاح $count';
  }

  @override
  String get stockBarcode => 'الباركود';

  @override
  String stockBoughtFor(String amount) {
    return 'اتشرى بـ$amount';
  }

  @override
  String get stockCorrection => 'تصحيح';

  @override
  String get stockDevices => 'الأجهزة المتاحة';

  @override
  String get stockHistory => 'حركة الصنف';

  @override
  String get stockKind => 'النوع';

  @override
  String get stockLastCost => 'آخر سعر شراء';

  @override
  String get stockNew => 'جهاز جديد';

  @override
  String get stockNewDevices => 'أجهزة جديدة';

  @override
  String get stockNoCode => 'مفيش صنف بالباركود أو السيريال ده';

  @override
  String get stockNoHistory => 'لسه ما دخلش منه بضاعة.';

  @override
  String get stockNoItems => 'مفيش أصناف هنا.';

  @override
  String get stockNone => 'خلصان';

  @override
  String get stockNotFound => 'الصنف مش موجود';

  @override
  String get stockPaidFromDrawer => 'من الدرج';

  @override
  String get stockPrice => 'سعر البيع';

  @override
  String get stockQuantity => 'المتاح';

  @override
  String get stockReceived => 'بضاعة وصلت';

  @override
  String get stockSearch => 'باركود، سيريال، أو اسم';

  @override
  String stockStoppedName(String name) {
    return '$name (موقوف)';
  }

  @override
  String get stockStoppedOnes => 'الموقوف';

  @override
  String get stockUsed => 'جهاز مستعمل';

  @override
  String get stockUsedDevices => 'أجهزة مستعملة';

  @override
  String stockUsedName(String name) {
    return '$name (مستعمل)';
  }

  @override
  String get waitCancelledTitle => 'الموبايل ده اتلغى ربطه';

  @override
  String get waitLockedTitle => 'البرنامج مقفول';

  @override
  String get waitVersionsTitle => 'محتاج تحديث';

  @override
  String get homeBalances => 'الأرصدة';

  @override
  String get lockAgain => 'اكتبه مرة كمان';

  @override
  String get lockChange => 'تغيير الرقم السري';

  @override
  String get lockChoose => 'اختار رقم سري للتطبيق';

  @override
  String get lockChooseHint => '4 أرقام. هنسألك عليه كل ما تفتح التطبيق.';

  @override
  String get lockCurrent => 'اكتب الرقم السري الحالي';

  @override
  String get lockDifferent => 'الرقمين مش زي بعض. اختار من الأول.';

  @override
  String get lockEnter => 'اكتب الرقم السري';

  @override
  String get lockErase => 'مسح';

  @override
  String get lockForgot => 'نسيت الرقم السري؟';

  @override
  String get lockForgotBody =>
      'الموبايل هيتفك من المحل واللي محفوظ عليه هيتمسح. بعدها اربطه من جديد وانت في المحل، واختار رقم جديد. بيانات المحل نفسها ما بتتأثرش.';

  @override
  String get lockUnpair => 'فك ربط الموبايل';

  @override
  String lockWait(String time) {
    return 'محاولات كتير غلط. استنى $time';
  }

  @override
  String get lockWrong => 'الرقم غلط';

  @override
  String watchDrive(String time) {
    return 'من Google Drive · آخر تحديث $time';
  }

  @override
  String get watchFailed => 'ما عرفتش أجيب نسخة أحدث. جرّب تاني بعد شوية.';

  @override
  String get watchGone =>
      'لينك المتابعة اتغيّر. افتح التطبيق مرة وانت في المحل.';

  @override
  String watchKept(String time) {
    return 'آخر نسخة على الموبايل · $time';
  }

  @override
  String get watchLive => 'مباشر من المحل · بيتحدّث لحظة بلحظة';

  @override
  String get watchNewer => 'التطبيق محتاج تحديث عشان يقرا النسخة الجديدة.';

  @override
  String get watchNotSetUp =>
      'المتابعة من بره المحل واقفة: Google Drive مش مربوط على كمبيوتر المحل.';

  @override
  String get watchOffline => 'مفيش نت على الموبايل دلوقتي.';

  @override
  String get watchRefresh => 'حدّث دلوقتي';
}
