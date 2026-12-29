// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Fonkhana';

  @override
  String get appSubtitle => 'Staff app';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Retry';

  @override
  String get noInternet => 'No internet connection';

  @override
  String get notFound => 'The requested resource was not found.';

  @override
  String get backOnline => 'Back online';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get login => 'Login';

  @override
  String get emailOrPhone => 'Email or phone';

  @override
  String get password => 'Password';

  @override
  String get loginFailed => 'Login failed';

  @override
  String get sessionExpired => 'Session expired. Please sign in again.';

  @override
  String get invalidCredentials => 'Invalid email or password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidEmail => 'Enter a valid email address';

  @override
  String get invalidPhone => 'Enter a valid phone number';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String validationMinChars(int min) {
    return 'Enter at least $min characters';
  }

  @override
  String get passwordMinLength => 'At least 8 characters';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get connectionTimeout => 'Connection timeout. Please try again.';

  @override
  String get requestCancelled => 'Request was cancelled.';

  @override
  String get invalidResponseFormat => 'Invalid response format.';

  @override
  String get unexpectedNetworkError => 'Unexpected network error.';

  @override
  String get unknownServerError => 'Unknown server error.';

  @override
  String get name => 'Name';

  @override
  String get phone => 'Phone';

  @override
  String get birthday => 'Birthday';

  @override
  String get otp => 'OTP';

  @override
  String get otpHint => 'Enter any 6-digit code';

  @override
  String get verify => 'Verify';

  @override
  String get home => 'Home';

  @override
  String get profile => 'Profile';

  @override
  String get refreshing => 'Refreshing...';

  @override
  String get toggleView => 'Toggle view';

  @override
  String get languageSwitchTooltip => 'Change language';

  @override
  String get themeSwitchTooltip => 'Change theme';

  @override
  String get connectivityConnectedSlowNetwork => 'Connected — slow network';

  @override
  String get connectivitySlowNetwork => 'Slow network connection';

  @override
  String get connectivitySpeedRestored => 'Connection speed restored';

  @override
  String get smartLabelNow => 'Now';

  @override
  String smartLabelMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String smartLabelHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String smartLabelDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String smartLabelMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String get closeOpened => 'Opened with';

  @override
  String get closeIn => 'In';

  @override
  String get closeOut => 'Out';

  @override
  String get closeExpected => 'Should be';

  @override
  String get closeAsk => 'Close the day?';

  @override
  String get closeCounted => 'Counted';

  @override
  String get closeDifference => 'Difference';

  @override
  String get closeDifferences =>
      'These differences are recorded under your name:';

  @override
  String get closeDo => 'Close the day';

  @override
  String get closeDone => 'The day is closed';

  @override
  String get closeFinal => 'A closed day cannot be changed.';

  @override
  String get closeFromStart => 'Since the program started';

  @override
  String closeMissed(String names) {
    return 'Not counted: $names';
  }

  @override
  String get closeNoDifference => 'No differences.';

  @override
  String get closeNotCounted => 'Not counted';

  @override
  String get closeNote =>
      'Count the money and type what is there. What you leave empty is recorded as not counted, and its balance goes on as it is.';

  @override
  String get closeOldDays => 'Closed days';

  @override
  String closeSince(String time) {
    return 'Since the last closing: $time';
  }

  @override
  String get connectHint =>
      'Make sure this phone is on the shop\'s Wi-Fi and Fonkhana is open on the computer.';

  @override
  String get connectLost =>
      'The shop\'s computer is not connected. Nothing is recorded until it is back.';

  @override
  String get connectSearching => 'Looking for the shop\'s computer…';

  @override
  String get creditAfter => 'Left after collecting';

  @override
  String get creditAll => 'Owed by all customers';

  @override
  String get creditCollect => 'Collect';

  @override
  String creditCollectOf(String name, String amount) {
    return 'Collecting $amount from $name';
  }

  @override
  String get creditNoMatch => 'No customer has this name or number.';

  @override
  String get creditNobody => 'Nobody owes anything.';

  @override
  String get creditNothing => 'Nothing is owed.';

  @override
  String get creditOwes => 'Owes';

  @override
  String get creditSearch => 'Search by name or phone';

  @override
  String get customerName => 'Customer\'s name';

  @override
  String get customerPhone => 'Customer\'s phone';

  @override
  String get dayAll => 'All days';

  @override
  String dayClosedAt(String time, String by) {
    return 'Closed $time · $by';
  }

  @override
  String get dayOpen => 'The open day';

  @override
  String get dayPick => 'Choose the day';

  @override
  String get groupCard => 'Cards';

  @override
  String get groupDrawer => 'Drawer';

  @override
  String get groupGoods => 'Goods';

  @override
  String get groupInstapay => 'InstaPay';

  @override
  String get groupVodafone => 'Vodafone Cash';

  @override
  String get kindAdjustment => 'Closing difference';

  @override
  String get kindAgentPayment => 'Payment to agent';

  @override
  String get kindAgentTopUp => 'Top-up from agent';

  @override
  String get kindCancellation => 'Cancellation';

  @override
  String get kindCard => 'Card withdrawal';

  @override
  String get kindCashIn => 'Cash in';

  @override
  String get kindCashOut => 'Cash out';

  @override
  String get kindCollection => 'Credit collection';

  @override
  String get kindMachineTopUp => 'Top-up from drawer';

  @override
  String get kindOpening => 'Opening balance';

  @override
  String get kindPurchase => 'Goods bought';

  @override
  String get kindRepairPayment => 'Repair payment';

  @override
  String get kindRepairRefund => 'Repair refund';

  @override
  String get kindReturn => 'Return';

  @override
  String get kindSale => 'Sale';

  @override
  String get kindService => 'Service';

  @override
  String get kindWalletIn => 'Transfer in';

  @override
  String get kindWalletOut => 'Transfer out';

  @override
  String get linkBadCode => 'This is not a pairing code from Fonkhana.';

  @override
  String get linkCancelled =>
      'The admin unpaired this phone. What it recorded is safe on the computer.';

  @override
  String get linkCodeExpired =>
      'This code was used or has expired. Make a new QR on the computer.';

  @override
  String get linkFailed =>
      'Something went wrong, and nothing was recorded. Try again.';

  @override
  String get linkLocked =>
      'The program\'s licence has ended. Activate it on the computer.';

  @override
  String get linkNotRecorded =>
      'The connection dropped and it was not recorded. Record it again.';

  @override
  String get linkOffline =>
      'The shop\'s computer is not reached, so nothing was recorded. Make sure you are on the shop\'s Wi-Fi.';

  @override
  String get linkUnsure =>
      'The connection dropped before the answer. Do not record it again: you will be told whether it was once the connection is back.';

  @override
  String get linkVersions =>
      'The app and the computer\'s program do not match. Update both.';

  @override
  String get moneyAccountClosed => 'This account is closed';

  @override
  String get moneyAccountIsClosed => 'Closed';

  @override
  String moneyAfter(String name) {
    return '$name afterwards';
  }

  @override
  String get moneyAllAgents => 'Left for all agents';

  @override
  String get moneyAllLines => 'All Vodafone Cash lines';

  @override
  String get moneyAlreadyCancelled => 'This was already cancelled';

  @override
  String get moneyAmount => 'Amount';

  @override
  String get moneyBalance => 'Balance';

  @override
  String get moneyBelowZero => 'Careful: a balance will go below zero.';

  @override
  String get moneyCannotCancel =>
      'It cannot be cancelled: a payment was recorded after it';

  @override
  String get moneyCardDrawn => 'Drawn from the card';

  @override
  String get moneyClosedNote =>
      'This account is closed; nothing can be recorded on it.';

  @override
  String get moneyCustomerGot => 'Customer received';

  @override
  String get moneyCustomerPaid => 'Customer paid';

  @override
  String get moneyCustomerUnclear =>
      'Several customers have this name. Choose one or type the number';

  @override
  String get moneyCustomerUnknown => 'Choose the customer';

  @override
  String get moneyDayChanged =>
      'Something was recorded while you were closing. Check the figures and close again';

  @override
  String get moneyDrawer => 'Drawer';

  @override
  String get moneyDuplicateName => 'This name is already used';

  @override
  String get moneyHasReturns =>
      'This invoice has a return. Cancel the return first';

  @override
  String get moneyLatest => 'Latest operations';

  @override
  String moneyLeftFor(String name) {
    return 'Left for $name';
  }

  @override
  String get moneyLeftForAgent => 'Left for the agent';

  @override
  String get moneyLoss => 'Loss';

  @override
  String get moneyMachine => 'Machine';

  @override
  String get moneyMachineSent => 'Left the machine';

  @override
  String get moneyMoreThanOwed => 'This is more than what is owed';

  @override
  String get moneyNameMissing => 'Type the name';

  @override
  String get moneyNoAccounts =>
      'No accounts here yet. The admin adds them in the computer\'s settings.';

  @override
  String get moneyNoOperations => 'No operations yet.';

  @override
  String get moneyNotFound => 'Not found';

  @override
  String get moneyNotPositive => 'The amount must be more than zero';

  @override
  String get moneyNoteMissing => 'Type what it is for';

  @override
  String get moneyNothingToClose =>
      'Nothing was recorded since the last closing';

  @override
  String get moneyOnCustomer => 'Customer\'s debt';

  @override
  String get moneyOpeningExists => 'The opening balance is already recorded';

  @override
  String get moneyPayLater => 'Credit: the customer pays later';

  @override
  String get moneyPickMachine => 'Choose the machine that was topped up';

  @override
  String get moneyProfit => 'Profit';

  @override
  String get moneyReason => 'What it is for';

  @override
  String get moneyRepairClosed =>
      'The device was handed over. Reopen the repair first';

  @override
  String get moneyWalletGot => 'Reached the wallet';

  @override
  String get moneyWalletSent => 'Left the wallet';

  @override
  String get moneyWhichMachine => 'Which machine was topped up?';

  @override
  String get moneyWrongAccount => 'This account does not fit this operation';

  @override
  String get moveNone => 'No operations here.';

  @override
  String get moveSearch => 'Search: name, note or amount';

  @override
  String get pairAgain => 'Pair with the computer again';

  @override
  String get pairAgainBody =>
      'This phone will forget the computer, and you will need a new QR from the admin.';

  @override
  String get pairCode => 'Pairing code';

  @override
  String get pairNoCamera => 'Camera not working?';

  @override
  String get pairPasteHint =>
      'On the computer\'s QR window press “Copy the code”, send it to yourself and paste it here.';

  @override
  String get pairScan => 'Scan the QR';

  @override
  String get pairStep1 => '1. Connect this phone to the shop\'s Wi-Fi.';

  @override
  String get pairStep2 =>
      '2. On the computer the admin opens Settings → Phones → Pair a phone.';

  @override
  String get pairStep3 => '3. Scan the QR that appears.';

  @override
  String get pairTitle => 'Pair with the shop\'s computer';

  @override
  String get pairUseCode => 'Pair with the code';

  @override
  String get payCard => 'Card';

  @override
  String get payCash => 'Cash';

  @override
  String get payCredit => 'Credit';

  @override
  String get payWallet => 'Wallet';

  @override
  String get phoneAndroid => 'Android';

  @override
  String get phoneIphone => 'iPhone';

  @override
  String get repairAgreed => 'Agreed cost';

  @override
  String repairAllPaid(String name) {
    return '$name has paid in full.';
  }

  @override
  String repairBackOf(String device) {
    return 'Giving back $device unrepaired';
  }

  @override
  String get repairBecameReady => 'Now ready';

  @override
  String get formEdited =>
      'Someone edited this while you had it open. Go back and open it again';

  @override
  String get repairChanged => 'What is left changed. Check it and try again';

  @override
  String get repairClosed => 'This device already left the shop';

  @override
  String repairCollect(String name, String amount) {
    return 'Collect $amount pounds from $name, into the drawer.';
  }

  @override
  String get repairCost => 'Cost';

  @override
  String get repairCostBelowPaid => 'The cost is less than what was paid';

  @override
  String get repairCostFirst =>
      'The cost is not set yet. Type it in “Edit” first.';

  @override
  String get repairCostLater => 'Leave the cost empty if it is not known yet.';

  @override
  String get repairCostMissing => 'Type the agreed cost first';

  @override
  String get repairCostUnknown => 'Not set yet';

  @override
  String get repairCustomer => 'Customer';

  @override
  String get repairCustomerMissing => 'Type the customer\'s name';

  @override
  String get repairDeliver => 'Hand over';

  @override
  String repairDeliverAsk(String device) {
    return 'Hand over $device?';
  }

  @override
  String repairDeliverOf(String device) {
    return 'Handing over $device';
  }

  @override
  String get repairDelivered => 'Handed over';

  @override
  String get repairDevice => 'Device';

  @override
  String get repairDeviceMissing => 'Type the device';

  @override
  String repairEditOf(String device) {
    return 'Editing the repair of $device';
  }

  @override
  String get repairFault => 'Fault';

  @override
  String get repairFaultMissing => 'Type the fault';

  @override
  String get repairGiveBack => 'Give back unrepaired';

  @override
  String get repairInShop => 'In the shop';

  @override
  String get repairLeft => 'Left';

  @override
  String repairLeftIs(String amount) {
    return '$amount left';
  }

  @override
  String get repairNoCode => 'No repair has this code';

  @override
  String get repairNone => 'No devices here.';

  @override
  String get repairNotFound => 'This repair does not exist';

  @override
  String get repairNotReady => 'Not ready yet';

  @override
  String repairNumber(String number) {
    return 'Repair $number';
  }

  @override
  String get repairPaid => 'Paid';

  @override
  String get repairPaidNothing => 'The customer paid nothing.';

  @override
  String repairPaidSome(String amount) {
    return 'The customer paid $amount. What is given back leaves the drawer. Lower it to keep an inspection fee.';
  }

  @override
  String repairPayOf(String device, String amount) {
    return 'Payment of $amount for $device';
  }

  @override
  String get repairPayment => 'Payment';

  @override
  String get repairReady => 'Ready';

  @override
  String get repairReceive => 'Take in a device';

  @override
  String repairReceiveOf(String device) {
    return 'Taking in $device';
  }

  @override
  String get repairReceived => 'Taken in';

  @override
  String get repairReopen => 'Recorded by mistake? Reopen it';

  @override
  String repairReopenOf(String device) {
    return 'Reopening the repair of $device';
  }

  @override
  String get repairSearch => 'Barcode, name or phone';

  @override
  String repairStateOf(String device, String state) {
    return '$device: $state';
  }

  @override
  String get repairSteps => 'What happened';

  @override
  String get repairTooMuch =>
      'This is too much. Check the cost and what was paid';

  @override
  String get repairUnrepaired => 'Given back unrepaired';

  @override
  String reportAccount(String name, String count) {
    return '$name · $count operations';
  }

  @override
  String get reportChosen => 'From day to day';

  @override
  String get reportDaily => 'Profit by day';

  @override
  String reportFromTo(String from, String to) {
    return '$from to $to';
  }

  @override
  String get reportGoods => 'Goods paid from the drawer';

  @override
  String get reportInvoices => 'Invoices';

  @override
  String get reportLastMonth => 'Last month';

  @override
  String get reportMonth => 'This month';

  @override
  String get reportOther => 'Moves not counted as profit';

  @override
  String get reportProfits => 'Profits';

  @override
  String get reportRepairsNote =>
      'Repairs are what customers paid, before the cost of spare parts.';

  @override
  String get reportSold => 'Sold';

  @override
  String get reportTransfers => 'Transfers and machines';

  @override
  String reportUnknownCost(String count) {
    return '$count pieces were sold without a known cost, so no profit is counted for them.';
  }

  @override
  String get reportWeek => 'Last 7 days';

  @override
  String returnCame(String count) {
    return '$count returned';
  }

  @override
  String get returnCash => 'It leaves the drawer in cash.';

  @override
  String get returnDo => 'Return';

  @override
  String returnFrom(String account) {
    return 'From $account';
  }

  @override
  String get returnFromDebt =>
      'It comes off the debt. If it is more than the debt, the rest leaves the drawer.';

  @override
  String get returnFromDrawer => 'Cash from the drawer';

  @override
  String returnOf(String number) {
    return 'Return from invoice $number';
  }

  @override
  String get returnPick => 'Choose what came back';

  @override
  String get returnRefund => 'Back to the customer';

  @override
  String get returnTitle => 'What came back?';

  @override
  String get saleAlreadyIn => 'This device is already in the sale';

  @override
  String saleDone(String number, String amount) {
    return 'Sold. Invoice $number for $amount';
  }

  @override
  String get saleFind => 'Type the name or serial';

  @override
  String get saleHasReturn => 'Has a return';

  @override
  String get saleLeave => 'Leave the sale?';

  @override
  String get saleLeaveBody =>
      'The items you added will be lost; nothing was sold.';

  @override
  String get saleLeaveYes => 'Leave';

  @override
  String get saleNew => 'New sale';

  @override
  String get saleNone => 'No invoices here.';

  @override
  String saleNumber(String number) {
    return 'Invoice $number';
  }

  @override
  String saleOf(String amount) {
    return 'Sale for $amount';
  }

  @override
  String get salePayment => 'Payment';

  @override
  String get salePickAccount => 'Choose which account the money went to';

  @override
  String get saleSearch => 'Invoice number, item or customer';

  @override
  String get saleSell => 'Sell';

  @override
  String get saleStart => 'Scan the first item, or search for it by name.';

  @override
  String get saleTotal => 'Total';

  @override
  String saleWhich(String name) {
    return 'Which $name?';
  }

  @override
  String get scanTitle => 'Scan a code';

  @override
  String get sectionAgents => 'Agents';

  @override
  String get sectionCash => 'Cash';

  @override
  String get sectionClosing => 'Closing the day';

  @override
  String get sectionCredit => 'Credit';

  @override
  String get sectionMachines => 'Machines';

  @override
  String get sectionMovements => 'Movements';

  @override
  String get sectionProducts => 'Products';

  @override
  String get sectionRepairs => 'Repairs';

  @override
  String get sectionReports => 'Profits';

  @override
  String get sectionSales => 'Sales';

  @override
  String get sectionWallets => 'Wallets';

  @override
  String settledNot(String what) {
    return '“$what” was not recorded. Record it again.';
  }

  @override
  String settledRecorded(String what) {
    return '“$what” was recorded. Do not record it again.';
  }

  @override
  String get shopAll => 'All';

  @override
  String shopAllOfIt(String amount) {
    return 'All of it: $amount';
  }

  @override
  String get shopAmountMissing => 'Type the amount in digits, more than zero';

  @override
  String get shopBack => 'Back';

  @override
  String shopBadAmount(String label) {
    return 'Type $label in digits';
  }

  @override
  String get shopCancelBody =>
      'The balances go back as they were, and the operation stays in the record.';

  @override
  String get shopCancelConfirm => 'Cancel it';

  @override
  String get shopCancelIt => 'Cancel';

  @override
  String shopCancelOf(String what) {
    return 'Cancelling $what';
  }

  @override
  String get shopCancelTitle => 'Cancel this operation?';

  @override
  String get shopCancelled => 'Cancelled';

  @override
  String shopDone(String what) {
    return '$what: recorded';
  }

  @override
  String get shopEdit => 'Edit';

  @override
  String get shopLess => 'Less';

  @override
  String get shopMore => 'More';

  @override
  String shopNewestOnly(String count) {
    return 'These are the newest $count. Search to find older ones.';
  }

  @override
  String get shopNo => 'No';

  @override
  String get shopNotWritten => 'Not written';

  @override
  String get shopNote => 'Note (if any)';

  @override
  String get shopPound => 'EGP';

  @override
  String get shopRecord => 'Record';

  @override
  String get shopRemove => 'Remove';

  @override
  String get shopSave => 'Save';

  @override
  String get shopViewOnly => 'You may only view this.';

  @override
  String get signInEnter => 'Sign in';

  @override
  String get signInHint =>
      'Use the same username and password as on the computer.';

  @override
  String get signInPassword => 'Password';

  @override
  String get signInUsername => 'Username';

  @override
  String get sendAsk => 'Send my data';

  @override
  String get sendBusy => 'Checking with the computer…';

  @override
  String sendDone(int count, String time) {
    return 'Everything reached the computer. Recorded by you today: $count, the last at $time';
  }

  @override
  String get sendHint =>
      'What you record goes to the computer at once. Tap to be sure';

  @override
  String get sendNone =>
      'The phone is connected to the computer, and nothing of yours is recorded today';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutBody =>
      'The phone stays paired, and any of the staff can sign in on it.';

  @override
  String get stepCostChanged => 'Cost changed';

  @override
  String get stepDelivered => 'Handed to the customer';

  @override
  String get stepNotReady => 'Back to repair';

  @override
  String get stepReceived => 'Taken in';

  @override
  String get stepReopened => 'Reopened';

  @override
  String get stockAccessories => 'Accessories';

  @override
  String get stockAccessory => 'Accessory';

  @override
  String get stockAdd => 'New item';

  @override
  String stockAddOf(String name) {
    return 'Adding $name';
  }

  @override
  String stockAvailable(String count) {
    return '$count available';
  }

  @override
  String get stockBarcode => 'Barcode';

  @override
  String get stockBarcodeIfAny => 'Barcode (if any)';

  @override
  String stockBoughtFor(String amount) {
    return 'Bought for $amount';
  }

  @override
  String stockCodeTaken(String code, String item) {
    return 'The code $code already belongs to “$item”';
  }

  @override
  String get stockCorrection => 'Correction';

  @override
  String get stockCost => 'Purchase price';

  @override
  String get stockCostMissing => 'Type the purchase price';

  @override
  String get stockCount => 'Correct the quantity';

  @override
  String stockCountNote(String count) {
    return '$count are recorded. Correcting does not move money.';
  }

  @override
  String stockCountOf(String name) {
    return 'Correcting the quantity of $name';
  }

  @override
  String get stockCounted => 'Really there';

  @override
  String get stockDevices => 'Available devices';

  @override
  String get stockDuplicateName =>
      'This item already exists. Open it and add the goods to it';

  @override
  String stockEditOf(String name) {
    return 'Editing $name';
  }

  @override
  String stockGoodsCount(String count) {
    return 'Count $count';
  }

  @override
  String get stockGoodsGone => 'These goods are no longer in stock';

  @override
  String stockGoodsPaid(String amount) {
    return '$amount leaves the drawer';
  }

  @override
  String get stockHistory => 'Item history';

  @override
  String get stockKind => 'Kind';

  @override
  String get stockLastCost => 'Last purchase price';

  @override
  String get stockLeft =>
      'There is still some of this item, so it cannot be stopped';

  @override
  String get stockMakeBarcode => 'Make a barcode';

  @override
  String get stockName => 'Item name';

  @override
  String get stockNameMissing => 'Type the item\'s name';

  @override
  String get stockNew => 'New device';

  @override
  String get stockNewDevices => 'New devices';

  @override
  String get stockNoCode => 'No item has this barcode or serial';

  @override
  String get stockNoHistory => 'No goods came in yet.';

  @override
  String get stockNoItems => 'No items here.';

  @override
  String get stockNone => 'Out of stock';

  @override
  String stockNotEnough(String item) {
    return 'This is more than what is available of “$item”';
  }

  @override
  String get stockNotFound => 'This item does not exist';

  @override
  String get stockPaidAsk => 'Was it paid from the drawer?';

  @override
  String get stockPaidFromDrawer => 'from the drawer';

  @override
  String get stockPaidYes => 'From the drawer';

  @override
  String get stockPrice => 'Selling price';

  @override
  String get stockPriceMissing => 'Type the selling price';

  @override
  String get stockQuantity => 'Available';

  @override
  String get stockQuantityCame => 'Quantity';

  @override
  String get stockQuantityChanged =>
      'The quantity changed while you were counting. Check it again';

  @override
  String get stockQuantityMissing => 'Type the quantity in digits';

  @override
  String get stockReason => 'Reason';

  @override
  String get stockReasonMissing => 'Type the reason';

  @override
  String stockReceiveOf(String name) {
    return 'Goods received: $name';
  }

  @override
  String get stockReceived => 'Goods received';

  @override
  String stockRemoveNote(String serial) {
    return 'Serial $serial. If it was bought by mistake and paid from the drawer, cancel the purchase in Movements so the money comes back.';
  }

  @override
  String stockRemoveOf(String serial) {
    return 'Removing $serial from stock';
  }

  @override
  String get stockRemovePiece => 'Remove the device from stock';

  @override
  String get stockResume => 'Bring the item back';

  @override
  String stockResumeOf(String name) {
    return 'Bringing back $name';
  }

  @override
  String get stockSayPaid => 'Choose: was it paid from the drawer or not?';

  @override
  String get stockSearch => 'Barcode, serial or name';

  @override
  String get stockSerial => 'Serial';

  @override
  String get stockSerialAdd => 'Add the serial';

  @override
  String get stockSerialEdit => 'Edit the serial';

  @override
  String get stockSerialHint =>
      'Scan or type each device\'s serial, and press +';

  @override
  String get stockSerialMissing => 'Type the serial';

  @override
  String stockSerialRepeated(String code) {
    return 'The serial $code is there twice';
  }

  @override
  String get stockStop => 'Stop the item';

  @override
  String stockStopOf(String name) {
    return 'Stopping $name';
  }

  @override
  String get stockStopped => 'This item is stopped';

  @override
  String stockStoppedName(String name) {
    return '$name (stopped)';
  }

  @override
  String get stockStoppedOnes => 'Stopped';

  @override
  String get stockUsed => 'Used device';

  @override
  String get stockUsedDevices => 'Used devices';

  @override
  String stockUsedName(String name) {
    return '$name (used)';
  }

  @override
  String get userDenied => 'You are not allowed to do this';

  @override
  String get userSignInFirst => 'Sign in first';

  @override
  String get userStopped => 'This account is stopped. Talk to the admin';

  @override
  String get userTooManyTries =>
      'Too many wrong tries. Wait half a minute and try again';

  @override
  String get userWrongSignIn => 'Wrong username or password';

  @override
  String get waitCancelledTitle => 'This phone was unpaired';

  @override
  String get waitLockedTitle => 'The program is locked';

  @override
  String get waitVersionsTitle => 'An update is needed';
}
