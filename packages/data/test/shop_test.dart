import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('the settings are the admin\'s to change', () async {
    final db = FonkhanaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final admin = await addAdmin(db);
    final staff = await UserBook(
      db,
      hasher: quickHasher,
    ).add(by: admin, username: 'ahmed', name: 'أحمد', password: 'secret2');
    final shop = ShopBook(db);
    final first = await shop.watch().first;
    expect(
      (first.name, first.invoiceWidth, first.invoicePrinter),
      ('', 80, null),
    );
    final typed = ShopSettings(
      logo: Uint8List.fromList([1, 2, 250]),
      name: ' النور ',
      invoicePrinter: 'XP-80',
      invoiceWidth: 58,
      labelWidth: 38,
      labelHeight: 25,
      labelDriverPaper: true,
    );
    await expectLater(shop.save(typed, by: staff), denies(null));
    await shop.save(typed, by: admin);
    final kept = await shop.watch().first;
    expect(kept.name, 'النور');
    expect(kept.logo, [1, 2, 250]);
    expect(kept.invoicePrinter, 'XP-80');
    expect(kept.labelPrinter, null);
    expect(
      (kept.invoiceWidth, kept.labelWidth, kept.labelHeight),
      (58, 38, 25),
    );
    expect((kept.invoiceDriverPaper, kept.labelDriverPaper), (false, true));
    await shop.save(const ShopSettings(), by: admin);
    final cleared = await shop.watch().first;
    expect((cleared.invoicePrinter, cleared.logo), (null, null));
  });

  test('a code scanned while Windows types Arabic is the same code', () {
    // SN12ABC-9, as a scanner sends it with Shift and without.
    expect(cleanCode('سى12شلاؤ-9'), 'SN12ABC-9');
    expect(cleanCode('\u064Dآ12\u0650لآ{-9'), 'SN12ABC-9');
    expect(cleanCode('ق58م90بلغ'), 'R58L90FGY');
    expect(cleanCode(' ٣٥٦٠٠١ '), '356001');
    expect(cleanCode('sn12abc-9'), 'SN12ABC-9');
    // Words are left alone.
    expect(cleanCode('بدون رقم'), 'بدونرقم');
    expect(cleanCode('علبة1'), 'علبة1');
  });
}
