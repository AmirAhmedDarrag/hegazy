/// Why the ledger refused an operation. The screens put it into words.
enum MoneyProblem {
  notPositive,
  wrongAccount,
  accountClosed,
  noteMissing,
  nameMissing,
  duplicateName,
  customerUnknown,

  /// Several customers have this name; one has to be chosen.
  customerUnclear,
  moreThanOwed,

  /// It cannot be deleted while it holds money, or while they owe.
  hasBalance,
  notFound,
  alreadyCancelled,
  cannotCancel,
  openingExists,

  /// Goods of this sale were brought back; that is undone first.
  hasReturns,

  /// The repair it belongs to is finished; that is undone first.
  repairClosed,

  /// Something was recorded after the person looked at the day.
  dayChanged,
  nothingToClose,
}

class MoneyException implements Exception {
  const MoneyException(this.problem);
  final MoneyProblem problem;

  @override
  String toString() => 'MoneyException: ${problem.name}';
}
