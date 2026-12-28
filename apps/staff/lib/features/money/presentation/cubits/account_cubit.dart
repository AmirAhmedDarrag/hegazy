import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../domain/money_group.dart';
import '../money_form.dart';

/// One account: recording on it, and its newest operations.
@injectable
class AccountCubit extends ShopCubit with CustomerChoice {
  /// Constructor & Data ########################################################
  AccountCubit(super.shop, @factoryParam this._ref) {
    follow('accounts', (s) => s.watchAccounts(), (all) {
      _accounts = all;
      _form ??= MoneyForm.of(account.kind).firstOrNull;
    });
    follow('balances', (s) => s.watchBalances(), (all) => balances = all);
    follow('latest', (s) => s.watchLatest(_ref.id), (all) => latest = all);
    if (mayCredit) followCustomers();
  }

  final AccountRef _ref;
  List<Account> _accounts = const [];
  Map<String, int> balances = const {};
  List<RecordedOperation> latest = const [];

  MoneyForm? _form;
  late final first = field();
  late final second = field();
  late final note = field();

  /// The machine an agent fills.
  String? machine;
  bool onCredit = false;

  Account get account => _accounts.firstWhere((a) => a.id == _ref.id);
  int get balance => balances[_ref.id] ?? 0;
  MoneyForm get form => _form!;
  bool get mayRecord =>
      account.active && can(Permission.recordOf(account.kind));
  bool get mayCredit => can(Permission.creditRecord);

  List<Account> get machines => [
    for (final a in _accounts)
      if (a.kind == AccountKind.machine && a.active) a,
  ];

  /// The balances as they will be, and the profit when the operation has one.
  ({List<(String, int)> after, int? profit})? get preview {
    final one = parsePounds(first.text);
    final two = form.second == null ? one : parsePounds(second.text);
    if (one == null || two == null) return null;
    final own = balance + form.accountSign * one;
    final isAgent = account.kind == AccountKind.agent;
    final drawer = balances[FonkhanaDatabase.drawerId];
    final filled = form == MoneyForm.agentTopUp ? balances[machine] : null;
    return (
      after: [
        if (isAgent) (l10n.moneyLeftForAgent, -own) else (account.name, own),
        if (filled != null) (l10n.moneyMachine, filled + one),
        // Hidden from who may not see the drawer.
        if (form.drawerSign != 0 && drawer != null && !onCredit)
          (l10n.moneyDrawer, drawer + form.drawerSign * two),
        if (onCredit) (l10n.moneyOnCustomer, (chosen?.owed ?? 0) + two),
      ],
      profit: form.kind.earns
          ? form.accountSign * one + form.drawerSign * two
          : null,
    );
  }

  /// Event Handlers ############################################################
  void choose(MoneyForm form) {
    _form = form;
    clear();
  }

  void chooseMachine(String id) {
    machine = id;
    changed();
  }

  void setCredit({required bool on}) {
    onCredit = on;
    changed();
  }

  void clear() {
    first.clear();
    second.clear();
    note.clear();
    clearCustomer();
    // Off again: the next customer pays unless told otherwise.
    onCredit = false;
    changed();
  }

  /// APIs & Requests ###########################################################
  Future<void> save() async {
    final one = parsePounds(first.text);
    final two = form.second == null ? one : parsePounds(second.text);
    if (one == null || two == null || one == 0 || two == 0) {
      return refuse(l10n.shopAmountMissing);
    }
    if (form == MoneyForm.agentTopUp && machine == null) {
      return refuse(l10n.moneyPickMachine);
    }
    final what = '${form.label} ${formatPounds(one)}';
    await record(
      what,
      (s) => s.recordMoney(
        form.kind,
        _ref.id,
        first: one,
        second: form.second == null ? null : two,
        note: note.text,
        machine: form == MoneyForm.agentTopUp ? machine : null,
        owes: onCredit ? owes : null,
        what: what,
      ),
    );
  }
}
