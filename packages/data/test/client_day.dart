import 'package:fonkhana_data/fonkhana_data.dart';

/// Records the client's own sheet for 28 December, row by row, on an empty
/// database: (moved, cash). Returns the accounts by name.
Future<Map<String, String>> recordClientDay(
  FonkhanaDatabase db,
  String admin, {
  DateTime Function()? clock,
}) async {
  int p(int pounds) => pounds * 100;
  final book = AccountBook(db, userId: admin);
  final ledger = Ledger(db, userId: admin, clock: clock);

  final line1 = await book.addLine(name: 'خط 1');
  final line2 = await book.addLine(name: 'خط 2');
  final fawry1 = await book.addMachine('فوري 1');
  final fawry2 = await book.addMachine('فوري 2');
  final opay = await book.addMachine('أوباي');
  final aman = await book.addMachine('أمان');
  const drawer = FonkhanaDatabase.drawerId;
  const instapay = FonkhanaDatabase.instapayId;

  for (final (account, pounds) in [
    (drawer, 28230),
    (line1, 12133),
    (line2, 23280),
    (instapay, 940),
    (fawry1, 13914),
    (fawry2, 6797),
    (opay, 4109),
    (aman, 3040),
  ]) {
    await ledger.opening(account, p(pounds));
  }

  for (final (received, paidOut) in [
    (10200, 10000),
    (660, 650),
    (1000, 985),
    (1000, 985),
    (190, 185),
    (300, 295),
    (1220, 1200),
    (995, 980),
  ]) {
    await ledger.walletIn(line2, received: p(received), paidOut: p(paidOut));
  }
  for (final (wallet, sent, charged) in [
    (line1, 200, 205),
    (line2, 2085, 2200),
    (line2, 3000, 3030),
    (line2, 450, 460),
    (line2, 1980, 2000),
    (line2, 5000, 5000),
    (instapay, 500, 510),
  ]) {
    await ledger.walletOut(wallet, sent: p(sent), charged: p(charged));
  }
  // The sheet has no cash against this one. Taken as credit until the client
  // says what it was.
  final unknown = await book.addCustomer(name: 'غير معروف');
  await ledger.walletOut(
    instapay,
    sent: p(135),
    charged: p(135),
    customerId: unknown,
  );

  for (final (machine, amount, charged) in [
    (fawry1, 12, 15),
    (fawry1, 195, 200),
    (fawry1, 30, 35),
    (fawry1, 101, 105),
    (fawry1, 500, 520),
    (fawry1, 172, 180),
    (fawry1, 1014, 1025),
    (fawry1, 23, 25),
    (fawry1, 590, 600),
    (fawry1, 490, 500),
    (fawry1, 30, 35),
    (fawry1, 126, 130),
    (fawry1, 94, 100),
    (fawry1, 340, 350),
    (fawry1, 13, 15),
    (opay, 100, 100),
    (opay, 100, 100),
    (opay, 171, 175),
    (opay, 48, 50),
    (opay, 48, 50),
    (opay, 145, 150),
  ]) {
    await ledger.machineService(
      machine,
      amount: p(amount),
      charged: p(charged),
    );
  }
  for (final (drawn, paidOut) in [(5050, 4950), (334, 320)]) {
    await ledger.cardWithdrawal(fawry1, drawn: p(drawn), paidOut: p(paidOut));
  }
  // Two agents. One filled Opay and was paid at once. Lashin was paid with no
  // fill that day, so he is taken to have been owed it from before.
  final filler = await book.addAgent(name: 'مندوب أوباي');
  await ledger.agentTopUp(filler, opay, p(5000));
  await ledger.agentPayment(filler, p(5000));
  final lashin = await book.addAgent(name: 'لاشين');
  await ledger.opening(lashin, p(5000));
  await ledger.agentPayment(lashin, p(5000));

  return {for (final a in await book.all()) a.name: a.id};
}
