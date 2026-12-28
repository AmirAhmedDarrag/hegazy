import 'package:flutter_test/flutter_test.dart';
import 'package:fonkhana_desktop/src/phones_page.dart';
import 'package:fonkhana_desktop/src/qr.dart';
import 'package:fonkhana_link/server.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  testWidgets('pairing shows a QR, and the same code to copy', (tester) async {
    await start(tester);
    late PhoneServer server;
    await tester.runAsync(() async {
      server = PhoneServer(
        db,
        users: users,
        certificate: await ServerCertificate.make(),
        isOpen: () => true,
      );
      await server.start(at: 0);
    });
    addTearDown(() => tester.runAsync(server.stop));
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    showDialog<void>(
      context: tester.element(find.byType(TextField).first),
      builder: (_) => PairDialog(server: server),
    );
    await settle(tester);
    // A machine with no network has nothing for a phone to reach.
    if ((await real(tester, PhoneServer.addresses)).isEmpty) {
      expect(find.text('QR جديد'), findsOneWidget);
      return;
    }
    expect(find.byType(QrBox), findsOneWidget);
    await picture(tester, 'pair_dialog');
    await press(tester, find.text('انسخ الكود'));
    expect(find.text('الكود اتنسخ'), findsOneWidget);
    expect(PairingCode.decode(copied!).port, server.port);
    await press(tester, find.text('قفل'));
    expect(find.byType(QrBox), findsNothing);
  });
}
