import 'kinds.dart';

/// What a user may do. The stored value is the name, so names never change.
///
/// Users and settings are not here: they are the admin's alone.
enum Permission {
  salesView,
  salesRecord(needs: salesView),
  productsView,
  productsRecord(needs: productsView),

  /// The prices goods were bought at.
  costsView(needs: productsView),
  repairsView,
  repairsRecord(needs: repairsView),
  vodafoneView,
  vodafoneRecord(needs: vodafoneView),
  instapayView,
  instapayRecord(needs: instapayView),
  machinesView,
  machinesRecord(needs: machinesView),
  agentsView,
  agentsRecord(needs: agentsView),
  cashView,
  cashRecord(needs: cashView),
  creditView,
  creditRecord(needs: creditView),
  movementsView,
  closingView,
  closingRecord(needs: closingView),

  /// Undoing an operation the user could have recorded.
  cancel,
  profitView(byDefault: false);

  const Permission({this.needs, this.byDefault = true});

  /// What this one makes no sense without.
  final Permission? needs;

  /// Whether a new user has it.
  final bool byDefault;

  static final Set<Permission> defaults = {
    for (final p in values)
      if (p.byDefault) p,
  };

  /// Seeing everything and recording nothing.
  static final Set<Permission> viewing = {
    for (final p in values)
      if (p.name.endsWith('View')) p,
  };

  /// [chosen] with what each of them needs.
  static Set<Permission> complete(Iterable<Permission> chosen) => {
    for (final p in chosen) ...{p, ?p.needs},
  };

  /// [held] without [gone] and without what needs it.
  static Set<Permission> without(Set<Permission> held, Permission gone) => {
    for (final p in held)
      if (p != gone && p.needs != gone) p,
  };

  /// What recording, and so cancelling, an operation of [kind] on [accounts]
  /// needs. Null: the admin's alone.
  static Set<Permission>? toRecord(
    OperationKind kind,
    Iterable<AccountKind> accounts,
  ) => switch (kind) {
    OperationKind.opening ||
    OperationKind.adjustment ||
    OperationKind.cancellation => null,
    OperationKind.cashIn || OperationKind.cashOut => {cashRecord},
    OperationKind.goodsPurchase => {productsRecord},
    OperationKind.agentTopUp || OperationKind.agentPayment => {agentsRecord},
    OperationKind.creditCollection => {creditRecord},
    OperationKind.repairPayment ||
    OperationKind.repairRefund => {repairsRecord},
    OperationKind.sale || OperationKind.saleReturn => {
      salesRecord,
      for (final a in accounts)
        if (a != AccountKind.drawer) recordOf(a),
    },
    // The drawer moves with these without being asked about.
    OperationKind.walletIn ||
    OperationKind.walletOut ||
    OperationKind.machineService ||
    OperationKind.cardWithdrawal ||
    OperationKind.machineTopUp => {
      for (final a in accounts)
        if (a != AccountKind.drawer) recordOf(a),
    },
  };

  static Permission viewOf(AccountKind kind) => switch (kind) {
    AccountKind.drawer => cashView,
    AccountKind.line => vodafoneView,
    AccountKind.instapay => instapayView,
    AccountKind.machine => machinesView,
    AccountKind.credit => creditView,
    AccountKind.agent => agentsView,
  };

  static Permission recordOf(AccountKind kind) => switch (kind) {
    AccountKind.drawer => cashRecord,
    AccountKind.line => vodafoneRecord,
    AccountKind.instapay => instapayRecord,
    AccountKind.machine => machinesRecord,
    AccountKind.credit => creditRecord,
    AccountKind.agent => agentsRecord,
  };
}

/// Someone who has signed in, as they are now.
class SignedInUser {
  const SignedInUser({
    required this.id,
    required this.username,
    required this.name,
    required this.isAdmin,
    required this.permissions,
  });

  final String id, username, name;
  final bool isAdmin;
  final Set<Permission> permissions;

  bool can(Permission permission) =>
      isAdmin || permissions.contains(permission);
}

/// The user may not do this. [permission] is null for what only the admin may.
class AccessDenied implements Exception {
  const AccessDenied(this.permission);
  final Permission? permission;

  @override
  String toString() => 'AccessDenied: ${permission?.name ?? 'admin only'}';
}

/// The user was stopped or does not exist.
class NotSignedIn implements Exception {
  const NotSignedIn();
}
