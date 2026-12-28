import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/widgets/app_app_bar.dart';

/// Reads one code with the camera and gives it back.
class ScanScreen extends StatelessWidget {
  /// Constructor & Data ########################################################
  const ScanScreen({super.key});

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppAppBar(options: ScreenOptions(title: l10n.scanTitle)),
    body: MobileScanner(onDetect: (capture) => _found(context, capture)),
  );

  /// Event Handlers & UI Logic #################################################
  void _found(BuildContext context, BarcodeCapture capture) {
    // The camera may see the code again while the screen closes.
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    for (final barcode in capture.barcodes) {
      final text = barcode.rawValue?.trim() ?? '';
      if (text.isEmpty) continue;
      AppNavigation.pop(text);
      return;
    }
  }
}
