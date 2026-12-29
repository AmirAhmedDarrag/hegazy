import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_link/server.dart';

/// What the person is told when something they asked for was refused.
String wordsFor(Object error) => switch (error) {
  UserException(:final problem) => switch (problem) {
    UserProblem.nameMissing => 'اكتب الاسم',
    UserProblem.badUsername => 'اكتب اسم مستخدم من غير مسافات',
    UserProblem.shortPassword =>
      'كلمة السر لازم تكون $minPasswordLength حروف أو أرقام على الأقل',
    UserProblem.usernameTaken => 'اسم المستخدم ده موجود قبل كده',
    UserProblem.notFound => 'المستخدم مش موجود',
    UserProblem.adminExists => 'البرنامج له أدمن بالفعل',
    UserProblem.adminIsFixed => 'صلاحيات الأدمن ما بتتغيرش',
    UserProblem.wrongSignIn => 'اسم المستخدم أو كلمة السر غلط',
    UserProblem.stopped => 'الحساب ده موقوف. كلّم الأدمن',
    UserProblem.tooManyTries => 'محاولات كتير غلط. استنى نص دقيقة وجرّب تاني',
  },
  MoneyException(:final problem) => switch (problem) {
    MoneyProblem.notPositive => 'المبلغ لازم يكون أكبر من صفر',
    MoneyProblem.wrongAccount => 'الحساب ده ما ينفعش للعملية دي',
    MoneyProblem.accountClosed => 'الحساب ده مقفول',
    MoneyProblem.noteMissing => 'اكتب البيان',
    MoneyProblem.nameMissing => 'اكتب الاسم',
    MoneyProblem.duplicateName => 'الاسم ده موجود قبل كده',
    MoneyProblem.customerUnknown => 'اختار العميل',
    MoneyProblem.customerUnclear =>
      'فيه أكتر من عميل بالاسم ده. اختاره من القايمة أو اكتب رقمه',
    MoneyProblem.hasReturns => 'فيه مرتجع من الفاتورة دي. الغي المرتجع الأول',
    MoneyProblem.repairClosed =>
      'الجهاز اتسلّم خلاص. افتح الصيانة تاني من قسم الصيانة الأول',
    MoneyProblem.dayChanged =>
      'اتسجلت عملية جديدة وانت بتقفل. راجع الأرقام واقفل تاني',
    MoneyProblem.nothingToClose => 'مفيش عمليات من آخر تقفيل',
    MoneyProblem.moreThanOwed => 'المبلغ أكبر من الباقي',
    MoneyProblem.hasBalance =>
      'ما ينفعش يتمسح ورصيده مش صفر. صفّي الرصيد الأول',
    MoneyProblem.notFound => 'مش موجود',
    MoneyProblem.alreadyCancelled => 'العملية دي اتلغت قبل كده',
    MoneyProblem.cannotCancel =>
      'ما ينفعش تتعدّل أو تتلغي، لأن فيه دفع اتسجل بعدها',
    MoneyProblem.openingExists => 'رصيد أول المدة متسجل قبل كده',
  },
  StockException(:final problem, :final code, :final item) => switch (problem) {
    StockProblem.nameMissing => 'اكتب اسم الصنف',
    StockProblem.duplicateName =>
      'الصنف ده موجود قبل كده. افتحه وضيف عليه البضاعة',
    StockProblem.priceMissing => 'اكتب سعر البيع',
    StockProblem.costMissing => 'اكتب سعر الشراء',
    StockProblem.quantityMissing => 'اكتب الكمية بالأرقام',
    StockProblem.serialMissing => 'اكتب السيريال',
    StockProblem.serialRepeated => 'السيريال $code مكتوب مرتين',
    StockProblem.codeTaken => 'الرقم $code متسجل قبل كده على «$item»',
    StockProblem.reasonMissing => 'اكتب السبب',
    StockProblem.notFound => 'الصنف مش موجود',
    StockProblem.stopped => 'الصنف ده موقوف',
    StockProblem.stockLeft => 'لسه فيه كمية من الصنف ده، فما ينفعش يتوقف',
    StockProblem.quantityChanged => 'الكمية اتغيّرت وانت بتعدّ. راجعها تاني',
    StockProblem.edited =>
      'حد عدّل البيانات دي وانت فاتحها. اقفل النافذة وافتحها تاني',
    StockProblem.goodsGone => 'البضاعة دي مبقتش في المخزون',
    StockProblem.notEnough => 'الكمية دي أكتر من المتاح من «$item»',
  },
  RepairException(:final problem) => switch (problem) {
    RepairProblem.customerMissing => 'اكتب اسم العميل',
    RepairProblem.deviceMissing => 'اكتب الجهاز',
    RepairProblem.faultMissing => 'اكتب العطل',
    RepairProblem.costMissing => 'اكتب التكلفة المتفق عليها الأول',
    RepairProblem.notFound => 'الصيانة دي مش موجودة',
    RepairProblem.tooMuch => 'المبلغ أكتر من المسموح. راجع التكلفة والمدفوع',
    RepairProblem.costBelowPaid => 'التكلفة أقل من اللي العميل دفعه',
    RepairProblem.closed => 'الجهاز ده خرج من المحل خلاص',
    RepairProblem.changed => 'المتبقي اتغيّر. راجعه وجرّب تاني',
    RepairProblem.edited =>
      'حد عدّل البيانات دي وانت فاتحها. اقفل النافذة وافتحها تاني',
  },
  DriveException(:final problem) => wordsForDrive(problem),
  BackupException(:final problem) => switch (problem) {
    BackupProblem.notSaved =>
      'النسخة ما اتحفظتش. اتأكد إن المكان موصّل وفيه مساحة',
    BackupProblem.unreadable => 'الملف ما اتقراش. اتأكد إنه موجود وموصّل',
    BackupProblem.notABackup => 'الملف ده مش نسخة من برنامج فون خانة',
    BackupProblem.damaged => 'النسخة دي تالفة. جرّب نسخة تانية',
    BackupProblem.newer =>
      'النسخة دي من إصدار أحدث. حدّث البرنامج الأول وبعدها رجّعها',
  },
  AccessDenied() => 'مش مسموح لك تعمل العملية دي',
  NotSignedIn() => 'سجّل دخول الأول',
  _ => 'حصلت مشكلة، وما اتحفظش حاجة. جرّب تاني',
};

String wordsForKind(OperationKind kind) => switch (kind) {
  OperationKind.opening => 'رصيد أول المدة',
  OperationKind.walletIn => 'استقبال تحويل',
  OperationKind.walletOut => 'إرسال تحويل',
  OperationKind.machineService => 'خدمة',
  OperationKind.cardWithdrawal => 'سحب فيزا',
  OperationKind.machineTopUp => 'شحن من الدرج',
  OperationKind.agentTopUp => 'شحن من المندوب',
  OperationKind.agentPayment => 'دفع للمندوب',
  OperationKind.creditCollection => 'تحصيل آجل',
  OperationKind.cashIn => 'نقدية داخل',
  OperationKind.cashOut => 'نقدية خارج',
  OperationKind.goodsPurchase => 'شراء بضاعة',
  OperationKind.sale => 'بيع',
  OperationKind.saleReturn => 'مرتجع',
  OperationKind.repairPayment => 'دفعة صيانة',
  OperationKind.repairRefund => 'رد فلوس صيانة',
  OperationKind.adjustment => 'فرق تقفيل',
  OperationKind.cancellation => 'إلغاء',
};

String wordsForReason(StockReason reason) => switch (reason) {
  StockReason.received => 'بضاعة وصلت',
  StockReason.correction => 'تصحيح',
  StockReason.sold => 'بيع',
  StockReason.returned => 'مرتجع',
  StockReason.cancellation => 'إلغاء',
};

String wordsForStatus(RepairStatus status) => switch (status) {
  RepairStatus.received => 'مستلم',
  RepairStatus.ready => 'جاهز',
  RepairStatus.delivered => 'اتسلّم',
  RepairStatus.unrepaired => 'رجع من غير إصلاح',
};

String wordsForRepair(RepairEvent event) => switch (event) {
  RepairEvent.received => 'استلام',
  RepairEvent.costChanged => 'التكلفة اتغيّرت',
  RepairEvent.ready => 'بقى جاهز',
  RepairEvent.notReady => 'رجع للتصليح',
  RepairEvent.delivered => 'اتسلّم للعميل',
  RepairEvent.unrepaired => 'رجع من غير إصلاح',
  RepairEvent.reopened => 'اتفتح تاني',
};

String wordsForAction(UserAction action) => switch (action) {
  UserAction.signedIn => 'دخل البرنامج',
  UserAction.itemAdded => 'ضاف صنف',
  UserAction.itemEdited => 'عدّل صنف',
  UserAction.itemStopped => 'وقّف صنف',
  UserAction.itemResumed => 'رجّع صنف',
  UserAction.itemDeleted => 'مسح صنف',
  UserAction.repairEdited => 'عدّل صيانة',
  UserAction.repairDeleted => 'مسح صيانة',
  UserAction.accountAdded => 'ضاف حساب',
  UserAction.accountEdited => 'عدّل حساب',
  UserAction.accountClosed => 'قفل حساب',
  UserAction.accountOpened => 'فتح حساب',
  UserAction.accountDeleted => 'مسح حساب',
  UserAction.customerAdded => 'ضاف عميل',
  UserAction.customerEdited => 'عدّل عميل',
  UserAction.customerDeleted => 'مسح عميل',
  UserAction.userAdded => 'ضاف مستخدم',
  UserAction.userEdited => 'عدّل مستخدم',
  UserAction.userStopped => 'وقّف مستخدم',
  UserAction.userResumed => 'شغّل مستخدم',
  UserAction.userDeleted => 'مسح مستخدم',
  UserAction.permissionsChanged => 'غيّر صلاحيات',
  UserAction.passwordChanged => 'غيّر كلمة سر',
};

String wordsForDrive(DriveProblem problem) => switch (problem) {
  DriveProblem.notSetUp => 'النسخة دي من البرنامج لسه مش متجهزة لـGoogle Drive',
  DriveProblem.offline => 'مفيش إنترنت على الكمبيوتر',
  DriveProblem.refused =>
    'الربط ما تمش. جرّب تاني، ووافق على صلاحية الملفات في صفحة Google',
  DriveProblem.signedOut => 'Google لغى الربط. اربط الحساب تاني',
  DriveProblem.full => 'المساحة على Google Drive خلصت',
  DriveProblem.failed => 'Google Drive رفض الطلب. هنجرّب تاني لوحدنا',
  DriveProblem.wrongCode => 'رمز الاسترجاع غلط. راجعه حرف حرف',
};
