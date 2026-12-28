import 'package:flutter/material.dart';
import 'package:fonkhana_license_format/fonkhana_license_format.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/widgets/app_app_bar.dart';

/// Reads a device code or a reset request from the computer's screen and gives
/// it back. The form that asked refuses the wrong one.
class ScanScreen extends StatelessWidget {
  /// Constructor & Data ########################################################
  const ScanScreen({super.key});

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppAppBar(options: ScreenOptions(title: l10n.licenseScan)),
    body: MobileScanner(onDetect: (capture) => _found(context, capture)),
  );

  /// Event Handlers & UI Logic #################################################
  static bool _reads(List<int> Function(String) decode, String text) {
    try {
      decode(text);
      return true;
    } on FormatException {
      return false;
    }
  }

  void _found(BuildContext context, BarcodeCapture capture) {
    // The camera may see the code again while the screen closes.
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    for (final barcode in capture.barcodes) {
      final text = barcode.rawValue ?? '';
      if (!_reads(DeviceCode.decode, text) &&
          !_reads(ResetRequest.decode, text)) {
        continue;
      }
      AppNavigation.pop(text);
      return;
    }
  }
}
