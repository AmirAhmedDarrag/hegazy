import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'chucker_dio_interceptor.dart';
import 'chucker_store.dart';
import 'ui/chucker_list_screen.dart';

const String _channelId = 'app_chucker';
const int _notifId = 0x43484b43;
const String kAppChuckerOpenPayload = 'app_chucker_open';

/// Dev HTTP inspector: persistent notification + session Dio log + share.
///
/// Call [install] once from [main] when enabled, then add [dioInterceptor] to Dio.
final class AppChucker {
  AppChucker._();
  static final AppChucker instance = AppChucker._();

  final FlutterLocalNotificationsPlugin _fln =
      FlutterLocalNotificationsPlugin();
  final ChuckerStore store = ChuckerStore();

  ChuckerDioInterceptor? _interceptor;
  GlobalKey<NavigatorState>? _navigatorKey;
  bool _installed = false;
  Timer? _debounce;

  /// Add to Dio after auth, before heavy error handling if you want full traces.
  Interceptor? get dioInterceptor => _installed ? _interceptor : null;

  ChuckerStore get session => store;

  Future<void> install({
    required GlobalKey<NavigatorState> navigatorKey,
    bool enabled = true,
  }) async {
    if (kIsWeb || !enabled) return;
    _navigatorKey = navigatorKey;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: android,
      iOS: darwin,
      macOS: darwin,
    );

    await _fln.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    await _fln
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true);

    final androidImpl = _fln
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        'HTTP inspector',
        description: 'Live Dio traffic · tap to open',
        importance: Importance.low,
      ),
    );
    await androidImpl?.requestNotificationsPermission();

    _interceptor = ChuckerDioInterceptor(store);
    store.addListener(_scheduleNotificationRefresh);
    _installed = true;

    await _pushNotification();
  }

  /// Call from first [WidgetsBinding.instance.addPostFrameCallback] after [runApp].
  Future<void> handleColdStartNotificationTap() async {
    if (!_installed) return;
    final details = await _fln.getNotificationAppLaunchDetails();
    if ((details?.didNotificationLaunchApp ?? false) &&
        details!.notificationResponse?.payload == kAppChuckerOpenPayload) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future<void>.delayed(const Duration(milliseconds: 450), openListScreen);
      });
    }
  }

  void _onNotificationResponse(NotificationResponse response) {
    if (response.payload != kAppChuckerOpenPayload) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => openListScreen());
  }

  void openListScreen() {
    final nav = _navigatorKey?.currentState;
    if (nav == null || !nav.mounted) return;
    nav.push<void>(
      MaterialPageRoute<void>(builder: (_) => ChuckerListScreen(store: store)),
    );
  }

  void _scheduleNotificationRefresh() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), _pushNotification);
  }

  Future<void> _pushNotification() async {
    if (!_installed || kIsWeb) return;

    final latest = store.logs.isEmpty ? null : store.logs.first;
    final title = latest == null
        ? 'HTTP inspector'
        : (latest.oneLine.length > 72
              ? '${latest.oneLine.substring(0, 72)}…'
              : latest.oneLine);
    final body = '${store.count} request(s) this session · tap to open';

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        'HTTP inspector',
        channelDescription: 'Dio session log',
        importance: Importance.low,
        priority: Priority.low,
        styleInformation: latest != null
            ? BigTextStyleInformation(
                latest.loading
                    ? '${latest.method} ${latest.uri}\n… in flight'
                    : '${latest.method} ${latest.uri}\n'
                          '${latest.statusCode != null ? '← ${latest.statusCode}' : ''} '
                          '${latest.errorSummary ?? ''}',
              )
            : null,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: false,
      ),
      macOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: false,
      ),
    );

    try {
      await _fln.show(
        _notifId,
        title,
        body,
        details,
        payload: kAppChuckerOpenPayload,
      );
    } catch (_) {}
  }

  Future<void> uninstall() async {
    _debounce?.cancel();
    store.removeListener(_scheduleNotificationRefresh);
    if (_installed) {
      try {
        await _fln.cancel(_notifId);
      } catch (_) {}
    }
    _interceptor = null;
    _installed = false;
  }
}
