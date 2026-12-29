import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_link/fonkhana_link.dart';

import '../../../../core/localization/app_l10n.dart';

/// What the person is told when something they asked for was refused.
String wordsForProblem(Object error) => switch (error) {
  LinkException(:final problem) => switch (problem) {
    LinkProblem.offline => l10n.linkOffline,
    LinkProblem.notRecorded => l10n.linkNotRecorded,
    LinkProblem.unsure => l10n.linkUnsure,
    LinkProblem.codeExpired => l10n.linkCodeExpired,
    LinkProblem.cancelled => l10n.linkCancelled,
    LinkProblem.locked => l10n.linkLocked,
    LinkProblem.versions => l10n.linkVersions,
    LinkProblem.failed => l10n.linkFailed,
  },
  FormatException() => l10n.linkBadCode,
  UserException(:final problem) => switch (problem) {
    UserProblem.wrongSignIn => l10n.userWrongSignIn,
    UserProblem.stopped => l10n.userStopped,
    UserProblem.tooManyTries => l10n.userTooManyTries,
    // The rest belong to the users' page, which only the computer has.
    _ => l10n.linkFailed,
  },
  MoneyException(:final problem) => switch (problem) {
    MoneyProblem.notPositive => l10n.moneyNotPositive,
    MoneyProblem.wrongAccount => l10n.moneyWrongAccount,
    MoneyProblem.accountClosed => l10n.moneyAccountClosed,
    MoneyProblem.noteMissing => l10n.moneyNoteMissing,
    MoneyProblem.nameMissing => l10n.moneyNameMissing,
    MoneyProblem.duplicateName => l10n.moneyDuplicateName,
    MoneyProblem.customerUnknown => l10n.moneyCustomerUnknown,
    MoneyProblem.customerUnclear => l10n.moneyCustomerUnclear,
    MoneyProblem.hasReturns => l10n.moneyHasReturns,
    MoneyProblem.repairClosed => l10n.moneyRepairClosed,
    MoneyProblem.dayChanged => l10n.moneyDayChanged,
    MoneyProblem.nothingToClose => l10n.moneyNothingToClose,
    MoneyProblem.moreThanOwed => l10n.moneyMoreThanOwed,
    MoneyProblem.notFound => l10n.moneyNotFound,
    MoneyProblem.alreadyCancelled => l10n.moneyAlreadyCancelled,
    MoneyProblem.cannotCancel => l10n.moneyCannotCancel,
    MoneyProblem.openingExists => l10n.moneyOpeningExists,
    // Only the computer deletes.
    MoneyProblem.hasBalance => l10n.linkFailed,
  },
  StockException(:final problem, :final code, :final item) => switch (problem) {
    StockProblem.nameMissing => l10n.stockNameMissing,
    StockProblem.duplicateName => l10n.stockDuplicateName,
    StockProblem.priceMissing => l10n.stockPriceMissing,
    StockProblem.costMissing => l10n.stockCostMissing,
    StockProblem.quantityMissing => l10n.stockQuantityMissing,
    StockProblem.serialMissing => l10n.stockSerialMissing,
    StockProblem.serialRepeated => l10n.stockSerialRepeated(code ?? ''),
    StockProblem.codeTaken => l10n.stockCodeTaken(code ?? '', item ?? ''),
    StockProblem.reasonMissing => l10n.stockReasonMissing,
    StockProblem.notFound => l10n.stockNotFound,
    StockProblem.stopped => l10n.stockStopped,
    StockProblem.stockLeft => l10n.stockLeft,
    StockProblem.quantityChanged => l10n.stockQuantityChanged,
    StockProblem.edited => l10n.formEdited,
    StockProblem.goodsGone => l10n.stockGoodsGone,
    StockProblem.notEnough => l10n.stockNotEnough(item ?? ''),
  },
  RepairException(:final problem) => switch (problem) {
    RepairProblem.customerMissing => l10n.repairCustomerMissing,
    RepairProblem.deviceMissing => l10n.repairDeviceMissing,
    RepairProblem.faultMissing => l10n.repairFaultMissing,
    RepairProblem.costMissing => l10n.repairCostMissing,
    RepairProblem.notFound => l10n.repairNotFound,
    RepairProblem.tooMuch => l10n.repairTooMuch,
    RepairProblem.costBelowPaid => l10n.repairCostBelowPaid,
    RepairProblem.closed => l10n.repairClosed,
    RepairProblem.changed => l10n.repairChanged,
    RepairProblem.edited => l10n.formEdited,
  },
  AccessDenied() => l10n.userDenied,
  NotSignedIn() => l10n.userSignInFirst,
  _ => l10n.linkFailed,
};

String wordsForKind(OperationKind kind) => switch (kind) {
  OperationKind.opening => l10n.kindOpening,
  OperationKind.walletIn => l10n.kindWalletIn,
  OperationKind.walletOut => l10n.kindWalletOut,
  OperationKind.machineService => l10n.kindService,
  OperationKind.cardWithdrawal => l10n.kindCard,
  OperationKind.machineTopUp => l10n.kindMachineTopUp,
  OperationKind.agentTopUp => l10n.kindAgentTopUp,
  OperationKind.agentPayment => l10n.kindAgentPayment,
  OperationKind.creditCollection => l10n.kindCollection,
  OperationKind.cashIn => l10n.kindCashIn,
  OperationKind.cashOut => l10n.kindCashOut,
  OperationKind.goodsPurchase => l10n.kindPurchase,
  OperationKind.sale => l10n.kindSale,
  OperationKind.saleReturn => l10n.kindReturn,
  OperationKind.repairPayment => l10n.kindRepairPayment,
  OperationKind.repairRefund => l10n.kindRepairRefund,
  OperationKind.adjustment => l10n.kindAdjustment,
  OperationKind.cancellation => l10n.kindCancellation,
};

String wordsForReason(StockReason reason) => switch (reason) {
  StockReason.received => l10n.stockReceived,
  StockReason.correction => l10n.stockCorrection,
  StockReason.sold => l10n.kindSale,
  StockReason.returned => l10n.kindReturn,
  StockReason.cancellation => l10n.kindCancellation,
};

String wordsForStatus(RepairStatus status) => switch (status) {
  RepairStatus.received => l10n.repairReceived,
  RepairStatus.ready => l10n.repairReady,
  RepairStatus.delivered => l10n.repairDelivered,
  RepairStatus.unrepaired => l10n.repairUnrepaired,
};

String wordsForStep(RepairEvent event) => switch (event) {
  RepairEvent.received => l10n.stepReceived,
  RepairEvent.costChanged => l10n.stepCostChanged,
  RepairEvent.ready => l10n.repairBecameReady,
  RepairEvent.notReady => l10n.stepNotReady,
  RepairEvent.delivered => l10n.stepDelivered,
  RepairEvent.unrepaired => l10n.repairUnrepaired,
  RepairEvent.reopened => l10n.stepReopened,
};

String wordsForItem(StockItem item) =>
    item.used ? l10n.stockUsedName(item.name) : item.name;

String wordsForStock(StockItem item) => item.quantity == 0
    ? l10n.stockNone
    : l10n.stockAvailable('${item.quantity}');

String wordsForSection(ProductSection section, {required bool used}) =>
    switch (section) {
      ProductSection.accessory => l10n.stockAccessory,
      ProductSection.device => used ? l10n.stockUsed : l10n.stockNew,
    };

String wordsForPayment(Sale sale) => switch (sale.paidBy) {
  AccountKind.drawer => l10n.payCash,
  AccountKind.line => l10n.groupVodafone,
  AccountKind.instapay => l10n.groupInstapay,
  AccountKind.machine => l10n.payCard,
  AccountKind.credit => l10n.payCredit,
  AccountKind.agent => sale.account,
};

/// `28/12/2026 23:05`, or only the time for today.
String wordsForTime(DateTime at) {
  String two(int n) => '$n'.padLeft(2, '0');
  final time = '${two(at.hour)}:${two(at.minute)}';
  final now = DateTime.now();
  final today =
      at.year == now.year && at.month == now.month && at.day == now.day;
  return today ? time : '${wordsForDay(at)} $time';
}

String wordsForDay(DateTime day) => '${day.day}/${day.month}/${day.year}';

/// [parts] on one line. Each keeps its own direction, so a number next to
/// another, or to an English name, does not change places with it.
String wordsTogether(Iterable<String> parts) =>
    parts.map((p) => '\u2068$p\u2069').join(' · ');

/// An amount with its sign, inside a sentence.
String wordsForSigned(int piasters) =>
    '\u2066${piasters > 0 ? '+' : ''}${formatPounds(piasters)}\u2069';
