// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Fonkhana Owner';

  @override
  String get appSubtitle => 'Shop overview';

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
  String get closeCounted => 'Counted';

  @override
  String get closeDifference => 'Difference';

  @override
  String get closeFromStart => 'Since the program started';

  @override
  String get closeNotCounted => 'Not counted';

  @override
  String get closeOldDays => 'Closed days';

  @override
  String closeSince(String time) {
    return 'Since the last closing: $time';
  }

  @override
  String get connectHint =>
      'Be on the shop\'s Wi-Fi with Fonkhana open on the computer. To follow from outside, the admin links Google Drive first.';

  @override
  String get connectSearching => 'Looking for the shop…';

  @override
  String get creditAll => 'Owed by all customers';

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
  String get linkBadCode =>
      'This is not an owner\'s pairing code from Fonkhana.';

  @override
  String get linkCancelled =>
      'The admin cancelled this phone, and what it kept was erased.';

  @override
  String get linkCodeExpired =>
      'This code was used or has expired. Make a new QR on the computer.';

  @override
  String get linkFailed => 'Something went wrong. Try again.';

  @override
  String get linkLocked =>
      'The program\'s licence has ended. Activate it on the computer.';

  @override
  String get linkOffline => 'There is no connection now. Try again shortly.';

  @override
  String get linkVersions =>
      'The app and the computer\'s program do not match. Update both.';

  @override
  String get moneyAccountIsClosed => 'Closed';

  @override
  String get moneyAllAgents => 'Left for all agents';

  @override
  String get moneyAllLines => 'All Vodafone Cash lines';

  @override
  String get moneyBalance => 'Balance';

  @override
  String get moneyClosedNote =>
      'This account is closed; nothing can be recorded on it.';

  @override
  String get moneyDrawer => 'Drawer';

  @override
  String get moneyLatest => 'Latest operations';

  @override
  String moneyLeftFor(String name) {
    return 'Left for $name';
  }

  @override
  String get moneyLeftForAgent => 'Left for the agent';

  @override
  String get moneyNoAccounts =>
      'No accounts here yet. The admin adds them in the computer\'s settings.';

  @override
  String get moneyNoOperations => 'No operations yet.';

  @override
  String get moneyProfit => 'Profit';

  @override
  String get moveNone => 'No operations here.';

  @override
  String get moveSearch => 'Search: name, note or amount';

  @override
  String get pairAgain => 'Pair with the shop again';

  @override
  String get pairAgainBody =>
      'What this phone kept is erased, and a new QR from the shop\'s computer is needed. The shop\'s own records are not touched.';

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
  String get pairStep1 =>
      '1. In the shop, connect the phone to the shop\'s Wi-Fi.';

  @override
  String get pairStep2 =>
      '2. On the computer the admin opens: Settings → Owner and Drive → pair the owner\'s phone.';

  @override
  String get pairStep3 =>
      '3. Scan the QR that appears. Just once; then follow from anywhere.';

  @override
  String get pairTitle => 'Pair the phone with the shop';

  @override
  String get pairUseCode => 'Pair with the code';

  @override
  String get payCard => 'Card';

  @override
  String get payCash => 'Cash';

  @override
  String get payCredit => 'Credit';

  @override
  String get phoneAndroid => 'Android';

  @override
  String get phoneIphone => 'iPhone';

  @override
  String get repairBecameReady => 'Now ready';

  @override
  String get repairCost => 'Cost';

  @override
  String get repairCostUnknown => 'Not set yet';

  @override
  String get repairCustomer => 'Customer';

  @override
  String get repairDelivered => 'Handed over';

  @override
  String get repairDevice => 'Device';

  @override
  String get repairFault => 'Fault';

  @override
  String get repairInShop => 'In the shop';

  @override
  String get repairLeft => 'Left';

  @override
  String get repairNoCode => 'No repair has this code';

  @override
  String get repairNone => 'No devices here.';

  @override
  String get repairNotFound => 'This repair does not exist';

  @override
  String repairNumber(String number) {
    return 'Repair $number';
  }

  @override
  String get repairPaid => 'Paid';

  @override
  String get repairReady => 'Ready';

  @override
  String get repairReceived => 'Taken in';

  @override
  String get repairSearch => 'Barcode, name or phone';

  @override
  String get repairSteps => 'What happened';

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
  String get saleHasReturn => 'Has a return';

  @override
  String get saleNone => 'No invoices here.';

  @override
  String saleNumber(String number) {
    return 'Invoice $number';
  }

  @override
  String get saleSearch => 'Invoice number, item or customer';

  @override
  String get saleTotal => 'Total';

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
  String get shopAll => 'All';

  @override
  String get shopBack => 'Back';

  @override
  String get shopCancelled => 'Cancelled';

  @override
  String shopNewestOnly(String count) {
    return 'These are the newest $count. Search to find older ones.';
  }

  @override
  String get shopNotWritten => 'Not written';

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
  String stockAvailable(String count) {
    return '$count available';
  }

  @override
  String get stockBarcode => 'Barcode';

  @override
  String stockBoughtFor(String amount) {
    return 'Bought for $amount';
  }

  @override
  String get stockCorrection => 'Correction';

  @override
  String get stockDevices => 'Available devices';

  @override
  String get stockHistory => 'Item history';

  @override
  String get stockKind => 'Kind';

  @override
  String get stockLastCost => 'Last purchase price';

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
  String get stockNotFound => 'This item does not exist';

  @override
  String get stockPaidFromDrawer => 'from the drawer';

  @override
  String get stockPrice => 'Selling price';

  @override
  String get stockQuantity => 'Available';

  @override
  String get stockReceived => 'Goods received';

  @override
  String get stockSearch => 'Barcode, serial or name';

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
  String get waitCancelledTitle => 'This phone was unpaired';

  @override
  String get waitLockedTitle => 'The program is locked';

  @override
  String get waitVersionsTitle => 'An update is needed';

  @override
  String get homeBalances => 'Balances';

  @override
  String get lockAgain => 'Type it once more';

  @override
  String get lockChange => 'Change the PIN';

  @override
  String get lockChoose => 'Choose a PIN for the app';

  @override
  String get lockChooseHint =>
      '4 digits. It is asked for whenever the app opens.';

  @override
  String get lockCurrent => 'Type the current PIN';

  @override
  String get lockDifferent => 'The two are not the same. Choose again.';

  @override
  String get lockEnter => 'Type your PIN';

  @override
  String get lockErase => 'Erase';

  @override
  String get lockForgot => 'Forgot the PIN?';

  @override
  String get lockForgotBody =>
      'The phone leaves the shop and what it kept is erased. Then pair it again in the shop and choose a new PIN. The shop\'s own records are not touched.';

  @override
  String get lockUnpair => 'Unpair this phone';

  @override
  String lockWait(String time) {
    return 'Too many wrong tries. Wait $time';
  }

  @override
  String get lockWrong => 'Wrong PIN';

  @override
  String watchDrive(String time) {
    return 'From Google Drive · updated $time';
  }

  @override
  String get watchFailed =>
      'A newer copy could not be brought. Try again shortly.';

  @override
  String get watchGone =>
      'The shared copy was replaced. Open the app once in the shop.';

  @override
  String watchKept(String time) {
    return 'Last copy on the phone · $time';
  }

  @override
  String get watchLive => 'Live from the shop · updated as it happens';

  @override
  String get watchNewer => 'The app needs an update to read the new copy.';

  @override
  String get watchNotSetUp =>
      'Following from outside is off: Google Drive is not linked on the shop\'s computer.';

  @override
  String get watchOffline => 'The phone has no internet now.';

  @override
  String get watchRefresh => 'Refresh now';
}
