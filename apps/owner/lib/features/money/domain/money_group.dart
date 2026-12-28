import 'package:fonkhana_data/fonkhana_data.dart';

/// Accounts that are shown together.
enum MoneyGroup {
  wallets({AccountKind.line, AccountKind.instapay}),
  machines({AccountKind.machine}),
  agents({AccountKind.agent});

  const MoneyGroup(this.kinds);
  final Set<AccountKind> kinds;
}

/// Which account a screen is about, and what it is called.
typedef AccountRef = ({String id, String name});
