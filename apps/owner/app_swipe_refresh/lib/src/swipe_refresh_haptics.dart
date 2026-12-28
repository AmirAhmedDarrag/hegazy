import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Haptics used only inside [AppSwipeRefresh] (not exported).
class SwipeRefreshHaptics {
  SwipeRefreshHaptics._();

  static Future<void> selectionClick() async {
    if (kIsWeb) return;
    try {
      if (defaultTargetPlatform == .android) {
        final has = await Vibration.hasVibrator();
        if (has == true) {
          await Vibration.vibrate(duration: 22);
          return;
        }
      }
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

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

  static Future<void> lightImpact() async {
    if (kIsWeb) return;
    try {
      if (defaultTargetPlatform == .android) {
        final has = await Vibration.hasVibrator();
        if (has == true) {
          await Vibration.vibrate(duration: 18);
          return;
        }
      }
      await HapticFeedback.lightImpact();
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
