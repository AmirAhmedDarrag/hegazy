// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'فون خانة';

  @override
  String get appSubtitle => 'تطبيق الموظفين';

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
  String get closeAsk => 'قفل اليوم؟';

  @override
  String get closeCounted => 'الفعلي';

  @override
  String get closeDifference => 'الفرق';

  @override
  String get closeDifferences => 'الفروق دي هتتسجل باسمك:';

  @override
  String get closeDo => 'قفل اليوم';

  @override
  String get closeDone => 'اليوم اتقفل';

  @override
  String get closeFinal => 'اليوم بعد ما يتقفل ما بيتعدلش.';

  @override
  String get closeFromStart => 'من أول ما البرنامج اشتغل';

  @override
  String closeMissed(String names) {
    return 'ما اتعدّش: $names';
  }

  @override
  String get closeNoDifference => 'مفيش فروق.';

  @override
  String get closeNotCounted => 'ما اتعدّش';

  @override
  String get closeNote =>
      'عدّ الفلوس واكتب الفعلي. اللي تسيبه فاضي هيتسجل إنه ما اتعدّش، ورصيده يكمّل زي ما هو.';

  @override
  String get closeOldDays => 'أيام اتقفلت';

  @override
  String closeSince(String time) {
    return 'من آخر تقفيل: $time';
  }

  @override
  String get connectHint =>
      'اتأكد إن الموبايل على واي فاي المحل، وإن برنامج فون خانة مفتوح على الكمبيوتر.';

  @override
  String get connectLost =>
      'مفيش اتصال بكمبيوتر المحل. مش هيتسجل حاجة لحد ما يرجع.';

  @override
  String get connectSearching => 'بدوّر على كمبيوتر المحل…';

  @override
  String get creditAfter => 'الباقي عليه بعد التحصيل';

  @override
  String get creditAll => 'الباقي على كل العملا';

  @override
  String get creditCollect => 'تحصيل';

  @override
  String creditCollectOf(String name, String amount) {
    return 'تحصيل $amount من $name';
  }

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
  String get customerName => 'اسم العميل';

  @override
  String get customerPhone => 'تليفون العميل';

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
  String get linkBadCode => 'الكود ده مش كود ربط من برنامج فون خانة.';

  @override
  String get linkCancelled =>
      'الأدمن لغى ربط الموبايل ده. اللي اتسجل منه محفوظ على الكمبيوتر.';

  @override
  String get linkCodeExpired =>
      'الكود ده اتستخدم أو وقته خلص. اعمل QR جديد من الكمبيوتر.';

  @override
  String get linkFailed => 'حصلت مشكلة، وما اتسجلش حاجة. جرّب تاني.';

  @override
  String get linkLocked => 'ترخيص البرنامج خلص. افتح برنامج الكمبيوتر وفعّله.';

  @override
  String get linkNotRecorded =>
      'الاتصال فصل، والعملية ما اتسجلتش. سجّلها تاني.';

  @override
  String get linkOffline =>
      'مفيش اتصال بكمبيوتر المحل، فما اتسجلش حاجة. اتأكد إنك على واي فاي المحل.';

  @override
  String get linkUnsure =>
      'الاتصال فصل قبل ما الرد يوصل. ما تسجلهاش تاني: أول ما الاتصال يرجع هنقولك اتسجلت ولا لأ.';

  @override
  String get linkVersions =>
      'التطبيق وبرنامج الكمبيوتر مش نفس الإصدار. حدّث الاتنين.';

  @override
  String get moneyAccountClosed => 'الحساب ده مقفول';

  @override
  String get moneyAccountIsClosed => 'مقفول';

  @override
  String moneyAfter(String name) {
    return '$name بعد العملية';
  }

  @override
  String get moneyAllAgents => 'الباقي لكل المناديب';

  @override
  String get moneyAllLines => 'كل خطوط فودافون كاش';

  @override
  String get moneyAlreadyCancelled => 'العملية دي اتلغت قبل كده';

  @override
  String get moneyAmount => 'المبلغ';

  @override
  String get moneyBalance => 'الرصيد';

  @override
  String get moneyBelowZero => 'خد بالك: فيه رصيد هيبقى تحت الصفر.';

  @override
  String get moneyCannotCancel => 'ما ينفعش تتلغي، لأن فيه دفع اتسجل بعدها';

  @override
  String get moneyCardDrawn => 'اتسحب من الفيزا';

  @override
  String get moneyClosedNote => 'الحساب ده مقفول، وما بيتسجلش عليه.';

  @override
  String get moneyCustomerGot => 'العميل استلم';

  @override
  String get moneyCustomerPaid => 'العميل دفع';

  @override
  String get moneyCustomerUnclear =>
      'فيه أكتر من عميل بالاسم ده. اختاره من القايمة أو اكتب رقمه';

  @override
  String get moneyCustomerUnknown => 'اختار العميل';

  @override
  String get moneyDayChanged =>
      'اتسجلت عملية جديدة وانت بتقفل. راجع الأرقام واقفل تاني';

  @override
  String get moneyDrawer => 'الدرج';

  @override
  String get moneyDuplicateName => 'الاسم ده موجود قبل كده';

  @override
  String get moneyHasReturns => 'فيه مرتجع من الفاتورة دي. الغي المرتجع الأول';

  @override
  String get moneyLatest => 'آخر العمليات';

  @override
  String moneyLeftFor(String name) {
    return 'الباقي ل$name';
  }

  @override
  String get moneyLeftForAgent => 'الباقي للمندوب';

  @override
  String get moneyLoss => 'خسارة';

  @override
  String get moneyMachine => 'المكنة';

  @override
  String get moneyMachineSent => 'خرج من المكنة';

  @override
  String get moneyMoreThanOwed => 'المبلغ أكبر من الباقي';

  @override
  String get moneyNameMissing => 'اكتب الاسم';

  @override
  String get moneyNoAccounts =>
      'مفيش حسابات هنا لسه. الأدمن يضيفها من إعدادات الكمبيوتر.';

  @override
  String get moneyNoOperations => 'لسه مفيش عمليات.';

  @override
  String get moneyNotFound => 'مش موجود';

  @override
  String get moneyNotPositive => 'المبلغ لازم يكون أكبر من صفر';

  @override
  String get moneyNoteMissing => 'اكتب البيان';

  @override
  String get moneyNothingToClose => 'مفيش عمليات من آخر تقفيل';

  @override
  String get moneyOnCustomer => 'على العميل';

  @override
  String get moneyOpeningExists => 'رصيد أول المدة متسجل قبل كده';

  @override
  String get moneyPayLater => 'آجل: العميل هيدفع بعدين';

  @override
  String get moneyPickMachine => 'اختار المكنة اللي اتشحنت';

  @override
  String get moneyProfit => 'الربح';

  @override
  String get moneyReason => 'البيان';

  @override
  String get moneyRepairClosed =>
      'الجهاز اتسلّم خلاص. افتح الصيانة تاني من قسم الصيانة الأول';

  @override
  String get moneyWalletGot => 'وصل المحفظة';

  @override
  String get moneyWalletSent => 'خرج من المحفظة';

  @override
  String get moneyWhichMachine => 'شحن أنهي مكنة؟';

  @override
  String get moneyWrongAccount => 'الحساب ده ما ينفعش للعملية دي';

  @override
  String get moveNone => 'مفيش عمليات هنا.';

  @override
  String get moveSearch => 'بحث: اسم، بيان، أو مبلغ';

  @override
  String get pairAgain => 'اربط بالكمبيوتر من جديد';

  @override
  String get pairAgainBody =>
      'الموبايل هينسى الكمبيوتر الحالي، وهتحتاج QR جديد من الأدمن.';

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
  String get pairStep1 => '١. وصّل الموبايل بواي فاي المحل.';

  @override
  String get pairStep2 =>
      '٢. الأدمن يفتح على الكمبيوتر: الإعدادات ← الموبايلات ← ربط موبايل.';

  @override
  String get pairStep3 => '٣. صوّر الـQR اللي هيظهر.';

  @override
  String get pairTitle => 'اربط الموبايل بكمبيوتر المحل';

  @override
  String get pairUseCode => 'اربط بالكود';

  @override
  String get payCard => 'فيزا';

  @override
  String get payCash => 'كاش';

  @override
  String get payCredit => 'آجل';

  @override
  String get payWallet => 'محفظة';

  @override
  String get phoneAndroid => 'أندرويد';

  @override
  String get phoneIphone => 'آيفون';

  @override
  String get repairAgreed => 'التكلفة المتفق عليها';

  @override
  String repairAllPaid(String name) {
    return '$name دافع بالكامل.';
  }

  @override
  String repairBackOf(String device) {
    return 'رجوع $device من غير إصلاح';
  }

  @override
  String get repairBecameReady => 'بقى جاهز';

  @override
  String get formEdited => 'حد عدّل البيانات دي وانت فاتحها. ارجع وافتحها تاني';

  @override
  String get repairChanged => 'المتبقي اتغيّر. راجعه وجرّب تاني';

  @override
  String get repairClosed => 'الجهاز ده خرج من المحل خلاص';

  @override
  String repairCollect(String name, String amount) {
    return 'حصّل من $name: $amount جنيه، هتدخل الدرج.';
  }

  @override
  String get repairCost => 'التكلفة';

  @override
  String get repairCostBelowPaid => 'التكلفة أقل من اللي العميل دفعه';

  @override
  String get repairCostFirst =>
      'التكلفة لسه ما اتحددتش. اكتبها من «تعديل» الأول.';

  @override
  String get repairCostLater => 'لو التكلفة لسه ما اتحددتش، سيبها فاضية.';

  @override
  String get repairCostMissing => 'اكتب التكلفة المتفق عليها الأول';

  @override
  String get repairCostUnknown => 'لسه ما اتحددتش';

  @override
  String get repairCustomer => 'العميل';

  @override
  String get repairCustomerMissing => 'اكتب اسم العميل';

  @override
  String get repairDeliver => 'تسليم';

  @override
  String repairDeliverAsk(String device) {
    return 'تسليم $device؟';
  }

  @override
  String repairDeliverOf(String device) {
    return 'تسليم $device';
  }

  @override
  String get repairDelivered => 'اتسلّم';

  @override
  String get repairDevice => 'الجهاز';

  @override
  String get repairDeviceMissing => 'اكتب الجهاز';

  @override
  String repairEditOf(String device) {
    return 'تعديل صيانة $device';
  }

  @override
  String get repairFault => 'العطل';

  @override
  String get repairFaultMissing => 'اكتب العطل';

  @override
  String get repairGiveBack => 'رجوع من غير إصلاح';

  @override
  String get repairInShop => 'في المحل';

  @override
  String get repairLeft => 'المتبقي';

  @override
  String repairLeftIs(String amount) {
    return 'المتبقي $amount';
  }

  @override
  String get repairNoCode => 'مفيش صيانة بالكود ده';

  @override
  String get repairNone => 'مفيش أجهزة هنا.';

  @override
  String get repairNotFound => 'الصيانة دي مش موجودة';

  @override
  String get repairNotReady => 'لسه مش جاهز';

  @override
  String repairNumber(String number) {
    return 'صيانة $number';
  }

  @override
  String get repairPaid => 'المدفوع';

  @override
  String get repairPaidNothing => 'العميل ما دفعش حاجة.';

  @override
  String repairPaidSome(String amount) {
    return 'العميل دافع $amount. اللي هيرجع له هيخرج من الدرج. قلّله لو هتاخد تمن كشف.';
  }

  @override
  String repairPayOf(String device, String amount) {
    return 'دفعة $amount على $device';
  }

  @override
  String get repairPayment => 'دفعة';

  @override
  String get repairReady => 'جاهز';

  @override
  String get repairReceive => 'استلام جهاز';

  @override
  String repairReceiveOf(String device) {
    return 'استلام $device';
  }

  @override
  String get repairReceived => 'مستلم';

  @override
  String get repairReopen => 'اتسجل غلط؟ افتحها تاني';

  @override
  String repairReopenOf(String device) {
    return 'فتح صيانة $device تاني';
  }

  @override
  String get repairSearch => 'باركود، اسم، أو تليفون';

  @override
  String repairStateOf(String device, String state) {
    return '$device: $state';
  }

  @override
  String get repairSteps => 'اللي حصل';

  @override
  String get repairTooMuch => 'المبلغ أكتر من المسموح. راجع التكلفة والمدفوع';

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
  String get returnCash => 'هيخرج كاش من الدرج.';

  @override
  String get returnDo => 'رجّع';

  @override
  String returnFrom(String account) {
    return 'من $account';
  }

  @override
  String get returnFromDebt =>
      'هينقص من اللي عليه. لو المرتجع أكتر من اللي عليه، الفرق يخرج من الدرج.';

  @override
  String get returnFromDrawer => 'كاش من الدرج';

  @override
  String returnOf(String number) {
    return 'مرتجع من فاتورة $number';
  }

  @override
  String get returnPick => 'اختار اللي رجع';

  @override
  String get returnRefund => 'يرجع للعميل';

  @override
  String get returnTitle => 'إيه اللي رجع؟';

  @override
  String get saleAlreadyIn => 'الجهاز ده موجود في الفاتورة';

  @override
  String saleDone(String number, String amount) {
    return 'اتباع. فاتورة $number بـ$amount';
  }

  @override
  String get saleFind => 'اكتب الاسم أو السيريال';

  @override
  String get saleHasReturn => 'فيها مرتجع';

  @override
  String get saleLeave => 'تسيب الفاتورة؟';

  @override
  String get saleLeaveBody => 'الأصناف اللي ضفتها هتتمسح، وما اتباعش حاجة.';

  @override
  String get saleLeaveYes => 'سيبها';

  @override
  String get saleNew => 'بيع جديد';

  @override
  String get saleNone => 'مفيش فواتير هنا.';

  @override
  String saleNumber(String number) {
    return 'فاتورة $number';
  }

  @override
  String saleOf(String amount) {
    return 'بيع بـ$amount';
  }

  @override
  String get salePayment => 'الدفع';

  @override
  String get salePickAccount => 'اختار الفلوس دخلت على أنهي حساب';

  @override
  String get saleSearch => 'رقم الفاتورة، صنف، أو عميل';

  @override
  String get saleSell => 'بيع';

  @override
  String get saleStart => 'صوّر باركود أول صنف، أو دوّر عليه بالاسم.';

  @override
  String get saleTotal => 'الإجمالي';

  @override
  String saleWhich(String name) {
    return 'أنهي $name؟';
  }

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
  String settledNot(String what) {
    return '«$what» ما اتسجلتش. سجّلها تاني.';
  }

  @override
  String settledRecorded(String what) {
    return '«$what» اتسجلت. ما تسجلهاش تاني.';
  }

  @override
  String get shopAll => 'الكل';

  @override
  String shopAllOfIt(String amount) {
    return 'الباقي كله: $amount';
  }

  @override
  String get shopAmountMissing => 'اكتب المبلغ بالأرقام، أكبر من صفر';

  @override
  String get shopBack => 'رجوع';

  @override
  String shopBadAmount(String label) {
    return 'اكتب $label بالأرقام';
  }

  @override
  String get shopCancelBody =>
      'الأرصدة هترجع زي ما كانت، والعملية هتفضل في السجل.';

  @override
  String get shopCancelConfirm => 'إلغاء العملية';

  @override
  String get shopCancelIt => 'إلغاء';

  @override
  String shopCancelOf(String what) {
    return 'إلغاء $what';
  }

  @override
  String get shopCancelTitle => 'إلغاء العملية؟';

  @override
  String get shopCancelled => 'ملغية';

  @override
  String shopDone(String what) {
    return '$what: اتسجلت';
  }

  @override
  String get shopEdit => 'تعديل';

  @override
  String get shopLess => 'قلّل';

  @override
  String get shopMore => 'زوّد';

  @override
  String shopNewestOnly(String count) {
    return 'دي أحدث $count. ابحث عشان تلاقي الأقدم.';
  }

  @override
  String get shopNo => 'لأ';

  @override
  String get shopNotWritten => 'مش مكتوب';

  @override
  String get shopNote => 'ملاحظة (لو فيه)';

  @override
  String get shopPound => 'جنيه';

  @override
  String get shopRecord => 'تسجيل';

  @override
  String get shopRemove => 'شيل';

  @override
  String get shopSave => 'حفظ';

  @override
  String get shopViewOnly => 'مسموح لك بالمشاهدة بس.';

  @override
  String get signInEnter => 'دخول';

  @override
  String get signInHint => 'ادخل باسم المستخدم وكلمة السر بتوعك على البرنامج.';

  @override
  String get signInPassword => 'كلمة السر';

  @override
  String get signInUsername => 'اسم المستخدم';

  @override
  String get sendAsk => 'ابعت البيانات';

  @override
  String get sendBusy => 'بيتأكد من الكمبيوتر…';

  @override
  String sendDone(int count, String time) {
    return 'كل حاجة وصلت للكمبيوتر. مسجّل لك النهاردة: $count، وآخرها الساعة $time';
  }

  @override
  String get sendHint =>
      'اللي بتسجّله بيروح للكمبيوتر في ساعتها. اضغط لو عايز تتأكد';

  @override
  String get sendNone =>
      'الموبايل موصول بالكمبيوتر، ومفيش حاجة مسجّلة لك النهاردة';

  @override
  String get signOut => 'خروج';

  @override
  String get signOutBody => 'الموبايل هيفضل مربوط، وأي موظف يقدر يدخل منه.';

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
  String get stockAdd => 'صنف جديد';

  @override
  String stockAddOf(String name) {
    return 'إضافة $name';
  }

  @override
  String stockAvailable(String count) {
    return 'المتاح $count';
  }

  @override
  String get stockBarcode => 'الباركود';

  @override
  String get stockBarcodeIfAny => 'الباركود (لو فيه)';

  @override
  String stockBoughtFor(String amount) {
    return 'اتشرى بـ$amount';
  }

  @override
  String stockCodeTaken(String code, String item) {
    return 'الرقم $code متسجل قبل كده على «$item»';
  }

  @override
  String get stockCorrection => 'تصحيح';

  @override
  String get stockCost => 'سعر الشراء';

  @override
  String get stockCostMissing => 'اكتب سعر الشراء';

  @override
  String get stockCount => 'تصحيح الكمية';

  @override
  String stockCountNote(String count) {
    return 'المتسجل $count. الفلوس ما بتتحركش مع التصحيح.';
  }

  @override
  String stockCountOf(String name) {
    return 'تصحيح كمية $name';
  }

  @override
  String get stockCounted => 'الموجود فعلًا';

  @override
  String get stockDevices => 'الأجهزة المتاحة';

  @override
  String get stockDuplicateName =>
      'الصنف ده موجود قبل كده. افتحه وضيف عليه البضاعة';

  @override
  String stockEditOf(String name) {
    return 'تعديل $name';
  }

  @override
  String stockGoodsCount(String count) {
    return 'العدد $count';
  }

  @override
  String get stockGoodsGone => 'البضاعة دي مبقتش في المخزون';

  @override
  String stockGoodsPaid(String amount) {
    return 'هيخرج من الدرج $amount';
  }

  @override
  String get stockHistory => 'حركة الصنف';

  @override
  String get stockKind => 'النوع';

  @override
  String get stockLastCost => 'آخر سعر شراء';

  @override
  String get stockLeft => 'لسه فيه كمية من الصنف ده، فما ينفعش يتوقف';

  @override
  String get stockMakeBarcode => 'اعمل باركود';

  @override
  String get stockName => 'اسم الصنف';

  @override
  String get stockNameMissing => 'اكتب اسم الصنف';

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
  String stockNotEnough(String item) {
    return 'الكمية دي أكتر من المتاح من «$item»';
  }

  @override
  String get stockNotFound => 'الصنف مش موجود';

  @override
  String get stockPaidAsk => 'التمن خرج من الدرج؟';

  @override
  String get stockPaidFromDrawer => 'من الدرج';

  @override
  String get stockPaidYes => 'خرج من الدرج';

  @override
  String get stockPrice => 'سعر البيع';

  @override
  String get stockPriceMissing => 'اكتب سعر البيع';

  @override
  String get stockQuantity => 'المتاح';

  @override
  String get stockQuantityCame => 'الكمية';

  @override
  String get stockQuantityChanged => 'الكمية اتغيّرت وانت بتعدّ. راجعها تاني';

  @override
  String get stockQuantityMissing => 'اكتب الكمية بالأرقام';

  @override
  String get stockReason => 'السبب';

  @override
  String get stockReasonMissing => 'اكتب السبب';

  @override
  String stockReceiveOf(String name) {
    return 'بضاعة وصلت: $name';
  }

  @override
  String get stockReceived => 'بضاعة وصلت';

  @override
  String stockRemoveNote(String serial) {
    return 'السيريال $serial. لو اتشرى غلط ودفعت تمنه من الدرج، الغي عملية الشراء من الحركات عشان الفلوس ترجع.';
  }

  @override
  String stockRemoveOf(String serial) {
    return 'شيل $serial من المخزون';
  }

  @override
  String get stockRemovePiece => 'شيل الجهاز من المخزون';

  @override
  String get stockResume => 'رجّع الصنف';

  @override
  String stockResumeOf(String name) {
    return 'رجوع $name';
  }

  @override
  String get stockSayPaid => 'اختار: التمن خرج من الدرج ولا لأ؟';

  @override
  String get stockSearch => 'باركود، سيريال، أو اسم';

  @override
  String get stockSerial => 'السيريال';

  @override
  String get stockSerialAdd => 'ضيف السيريال';

  @override
  String get stockSerialEdit => 'تعديل السيريال';

  @override
  String get stockSerialHint => 'صوّر أو اكتب سيريال كل جهاز، ودوس +';

  @override
  String get stockSerialMissing => 'اكتب السيريال';

  @override
  String stockSerialRepeated(String code) {
    return 'السيريال $code مكتوب مرتين';
  }

  @override
  String get stockStop => 'وقف الصنف';

  @override
  String stockStopOf(String name) {
    return 'وقف $name';
  }

  @override
  String get stockStopped => 'الصنف ده موقوف';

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
  String get userDenied => 'مش مسموح لك تعمل العملية دي';

  @override
  String get userSignInFirst => 'سجّل دخول الأول';

  @override
  String get userStopped => 'الحساب ده موقوف. كلّم الأدمن';

  @override
  String get userTooManyTries => 'محاولات كتير غلط. استنى نص دقيقة وجرّب تاني';

  @override
  String get userWrongSignIn => 'اسم المستخدم أو كلمة السر غلط';

  @override
  String get waitCancelledTitle => 'الموبايل ده اتلغى ربطه';

  @override
  String get waitLockedTitle => 'البرنامج مقفول';

  @override
  String get waitVersionsTitle => 'محتاج تحديث';
}
