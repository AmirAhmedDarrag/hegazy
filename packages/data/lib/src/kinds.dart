/// Where money can be.
enum AccountKind {
  drawer,

  /// One Vodafone Cash line.
  line,
  instapay,

  /// One payment machine: Fawry, Aman, Opay.
  machine,

  /// What customers owe the shop. One account; its entries name the customer.
  credit,

  /// One agent who fills machines. Its balance is negative while the shop owes
  /// them.
  agent;

  bool get isWallet => this == line || this == instapay;
}

/// What happened. The stored value is the name, so names never change.
enum OperationKind {
  /// Money the shop had when it began using the program.
  opening,

  /// A customer's transfer arrives in a wallet; the shop gives cash.
  walletIn(earns: true),

  /// The shop transfers from a wallet; the customer pays.
  walletOut(earns: true),

  /// A bill or top-up paid through a machine; the customer pays.
  machineService(earns: true),

  /// A card drawn on a machine; the shop gives cash.
  cardWithdrawal(earns: true),

  /// Cash from the drawer turned into a machine's balance.
  machineTopUp,

  /// An agent fills a machine, to be paid now or later.
  agentTopUp,
  agentPayment,

  /// A customer pays what they owe.
  creditCollection,

  cashIn,
  cashOut,

  /// Goods paid for from the drawer.
  goodsPurchase,

  /// Goods sold, for cash, into a wallet or a machine, or on credit.
  sale,

  /// Sold goods brought back, and their price given back.
  saleReturn,

  /// A customer pays all or part of a repair.
  repairPayment,

  /// Given back for a device that was not repaired.
  repairRefund,

  /// What was counted at closing differs from what was recorded.
  adjustment,

  /// Undoes another operation.
  cancellation;

  const OperationKind({this.earns = false});

  /// Whether the sum of its entries is the shop's profit.
  final bool earns;
}

/// Devices are followed one by one, each with its serial; accessories by
/// quantity.
enum ProductSection { device, accessory }

/// Why the stock changed. The stored value is the name, so names never change.
enum StockReason {
  received,
  sold,
  returned,

  /// The shelf differs from what was recorded.
  correction,

  /// The money operation it moved with was cancelled.
  cancellation,
}

/// Where a device in repair is. The stored value is the name.
enum RepairStatus {
  received,
  ready,
  delivered,

  /// Taken back by the customer without being repaired.
  unrepaired;

  /// Whether the device has left the shop.
  bool get isClosed => this == delivered || this == unrepaired;
}

/// What happened to a repair, apart from money. The stored value is the name.
enum RepairEvent {
  received,
  costChanged,
  ready,
  notReady,
  delivered,
  unrepaired,
  reopened,
}

/// What a user did that moved neither money nor goods. The stored value is the
/// name.
enum UserAction {
  signedIn,
  itemAdded,
  itemEdited,
  itemStopped,
  itemResumed,
  itemDeleted,
  repairEdited,
  repairDeleted,
  accountAdded,
  accountEdited,
  accountClosed,
  accountOpened,
  accountDeleted,
  customerAdded,
  customerEdited,
  customerDeleted,
  userAdded,
  userEdited,
  userStopped,
  userResumed,
  userDeleted,
  permissionsChanged,
  passwordChanged,
}
