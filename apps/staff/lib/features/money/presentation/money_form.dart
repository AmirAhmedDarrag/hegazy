import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../core/localization/app_l10n.dart';
import '../../shop/presentation/words/shop_words.dart';

/// What can be recorded, by the kind of account it starts from. The signs say
/// how it moves the account and the drawer.
enum MoneyForm {
  walletIn(OperationKind.walletIn, 1, -1),
  walletOut(OperationKind.walletOut, -1, 1),
  service(OperationKind.machineService, -1, 1),
  card(OperationKind.cardWithdrawal, 1, -1),
  topUp(OperationKind.machineTopUp, 1, -1),
  cashIn(OperationKind.cashIn, 1, 0),
  cashOut(OperationKind.cashOut, -1, 0),
  agentTopUp(OperationKind.agentTopUp, -1, 0),
  agentPayment(OperationKind.agentPayment, 1, -1);

  const MoneyForm(this.kind, this.accountSign, this.drawerSign);

  final OperationKind kind;
  final int accountSign;
  final int drawerSign;

  String get label => wordsForKind(kind);

  String get first => switch (this) {
    walletIn => l10n.moneyWalletGot,
    walletOut => l10n.moneyWalletSent,
    service => l10n.moneyMachineSent,
    card => l10n.moneyCardDrawn,
    _ => l10n.moneyAmount,
  };

  /// The customer's side; null when the same amount moves on both.
  String? get second => switch (this) {
    walletIn || card => l10n.moneyCustomerGot,
    walletOut || service => l10n.moneyCustomerPaid,
    _ => null,
  };

  bool get needsNote => this == cashIn || this == cashOut;

  /// Whether the customer pays, and so may pay later.
  bool get canBeCredit => this == walletOut || this == service;

  static List<MoneyForm> of(AccountKind kind) => switch (kind) {
    AccountKind.line || AccountKind.instapay => const [walletIn, walletOut],
    AccountKind.machine => const [service, card, topUp],
    AccountKind.drawer => const [cashIn, cashOut],
    AccountKind.agent => const [agentTopUp, agentPayment],
    AccountKind.credit => const [],
  };
}
