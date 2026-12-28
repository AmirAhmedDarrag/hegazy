import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_owner/core/di/injection.dart';
import 'package:fonkhana_owner/features/lock/presentation/cubits/lock_cubit.dart';
import 'package:fonkhana_owner/features/lock/presentation/widgets/lock_panel.dart';
import 'package:fonkhana_owner/features/shop/domain/shop_repository.dart';

import 'support.dart';

/// A shop with something of everything.
Future<void> _fill() async {
  final accounts = AccountBook(db, userId: admin);
  final line = await accounts.addLine(name: 'خط 1');
  await accounts.addMachine('مكنة فوري');
  await accounts.addAgent(name: 'لاشين');
  final ledger = Ledger(db, userId: admin);
  await ledger.cashIn(pounds(5000), note: 'أول النهار');
  await ledger.walletIn(line, received: pounds(1000), paidOut: pounds(990));
  final stock = StockBook(db, userId: admin);
  await stock.add(
    section: ProductSection.accessory,
    name: 'شاحن سريع',
    price: pounds(150),
    first: Arrival(cost: pounds(90), quantity: 5, fromDrawer: false),
  );
  await stock.add(
    section: ProductSection.device,
    name: 'سامسونج A15',
    price: pounds(7000),
    first: Arrival(
      cost: pounds(6200),
      serials: const ['351111111111111'],
      fromDrawer: false,
    ),
  );
  final charger = (await stock.watchItems().first).firstWhere(
    (i) => i.name == 'شاحن سريع',
  );
  await SaleBook(
    db,
    userId: admin,
  ).sell([SaleLine(productId: charger.id, quantity: 2, price: pounds(150))]);
  await RepairBook(db, userId: admin).receive(
    RepairDetails(
      customer: 'محمود علي',
      phone: '01000000000',
      device: 'آيفون 11',
      fault: 'الشاشة مكسورة',
      cost: pounds(900),
    ),
    paid: pounds(200),
  );
}

void main() {
  testWidgets('the owner sees every section, and can record in none', (
    tester,
  ) async {
    await start(tester, before: _fill);
    await enter(tester);
    await until(tester, find.textContaining('مباشر من المحل'));
    await until(tester, find.text('الأرصدة'));
    await picture(tester, 'home');

    Future<void> look(String section, String shows, [String? inside]) async {
      await press(tester, find.text(section));
      await until(tester, find.textContaining(shows));
      await picture(tester, section);
      if (inside != null) {
        await press(tester, find.textContaining(shows));
        await until(tester, find.textContaining(inside));
        await picture(tester, '$section inside');
        expect(find.byType(FilledButton), findsNothing);
        await back(tester);
      }
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.text('إلغاء'), findsNothing);
      expect(find.textContaining('مباشر من المحل'), findsOneWidget);
      await back(tester);
    }

    await look('البيع', '1 · ', 'الإجمالي');
    await look('المحافظ', 'خط 1', 'آخر العمليات');
    await look('المكن', 'مكنة فوري', 'آخر العمليات');
    await look('المناديب', 'لاشين', 'آخر العمليات');
    await look('النقدية', 'آخر العمليات');
    await look('الآجل', 'مفيش حد عليه فلوس');
    await look('البضاعة', 'شاحن سريع', 'آخر سعر شراء');
    await look('الصيانة', 'آيفون 11', 'اللي حصل');
    await look('الحركات', 'أول النهار');
    await look('تقفيل اليوم', 'من أول ما البرنامج اشتغل');
    await look('الأرباح', 'المبيعات');

    // What the computer records is there at once.
    await press(tester, find.text('النقدية'));
    await real(
      tester,
      () => Ledger(db, userId: admin).cashIn(pounds(77), note: 'من الكمبيوتر'),
    );
    await until(tester, find.textContaining('من الكمبيوتر'));
  });

  testWidgets('away it shows the copy and its time, then the last one kept', (
    tester,
  ) async {
    await start(tester, before: _fill);
    await real(tester, () => keeper.connect(browser: google.browser));
    await enter(tester);
    await real(tester, keeper.sendNow);
    // The phone has to hear of the copy while it is in the shop.
    final watch = getIt<ShopRepository>();
    await untilTrue(tester, () => watch.state.copyAt != null);
    final port = server.port;
    await real(tester, server.stop);
    await tester.pump(const Duration(seconds: 5));
    await until(tester, find.textContaining('من Google Drive'));
    await picture(tester, 'drive');
    await press(tester, find.text('البضاعة'));
    await until(tester, find.text('شاحن سريع'));
    await back(tester);

    // No internet, and the app opened again.
    google.down = true;
    await close(tester);
    await open(tester);
    await until(tester, find.text('اكتب الرقم السري'));
    await digits(tester, '2580');
    await until(tester, find.textContaining('مفيش نت'));
    expect(find.textContaining('آخر نسخة على الموبايل'), findsOneWidget);
    await until(tester, find.text('الأرصدة'));
    await picture(tester, 'kept');

    // Back in the shop.
    google.down = false;
    await real(tester, () => serve(port));
    await comeBack(tester);
    await until(tester, find.textContaining('مباشر من المحل'));

    // The admin cancels the phone: nothing of the shop is left on it.
    final phones = await real(
      tester,
      () => PhoneBook(db).watchAll(by: admin).first,
    );
    await real(tester, () => PhoneBook(db).cancel(phones.single.id, by: admin));
    await until(tester, find.text('الموبايل ده اتلغى ربطه'));
    await settle(tester);
    await picture(tester, 'cancelled');
    expect(find.text('الأرصدة'), findsNothing);
    await press(tester, find.text('اربط بالمحل من جديد'));
    await until(tester, find.text('الكاميرا مش شغالة؟'));
  });

  testWidgets('the number is asked for, and wrong ones have to wait', (
    tester,
  ) async {
    await start(tester, before: _fill);
    await enter(tester);

    // Left for a moment only.
    await leave(tester);
    await comeBack(tester);
    expect(find.byType(LockPanel), findsNothing);

    // Changed, after the present one.
    await press(tester, find.byTooltip('تغيير الرقم السري'));
    await until(tester, find.text('اكتب الرقم السري الحالي'));
    await digits(tester, '2580');
    await digits(tester, '1111');
    await digits(tester, '2222');
    await until(tester, find.textContaining('مش زي بعض'));
    await digits(tester, '1397');
    await digits(tester, '1397');
    expect(find.byType(LockPanel), findsNothing);

    await close(tester);
    await open(tester);
    await until(tester, find.text('اكتب الرقم السري'));
    // The back button does not go behind it.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(LockPanel), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await digits(tester, '2580');
    }
    await until(tester, find.textContaining('محاولات كتير غلط'));
    await picture(tester, 'locked');
    await digits(tester, '1397');
    expect(find.byType(LockPanel), findsOneWidget);

    // Opening the app again does not end the wait.
    await close(tester);
    await open(tester);
    await until(tester, find.textContaining('محاولات كتير غلط'));

    // Forgotten: the phone leaves the shop.
    await press(tester, find.text('نسيت الرقم السري؟'));
    await picture(tester, 'forgot');
    await press(tester, find.text('فك ربط الموبايل'));
    await until(tester, find.text('الكاميرا مش شغالة؟'));
    expect(find.byType(LockPanel), findsNothing);
    expect(LockCubit.patience, const Duration(minutes: 1));
  });
}
