import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// App-level haptics (does not depend on `app_swipe_refresh`).
class HapticFeedbackUtils {
  HapticFeedbackUtils._();

  static Future<void> mediumImpact() async {
    if (kIsWeb) return;
    try {
      if (defaultTargetPlatform == .android) {
        final has = await Vibration.hasVibrator();
        if (has == true) {
          await Vibration.vibrate(duration: 52);
          return;
        }
      }
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static void postFrame(Future<void> Function() fn) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      scheduleMicrotask(() async {
        try {
          await fn();
        } catch (_) {}
      });
    });
  }
}
