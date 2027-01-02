import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/nudge.dart';
import '../domain/store.dart';

/// Hands the phone its list of reminders. The phone rings them by itself, so
/// they work without internet and nothing leaves the device.
class Nudges {
  Nudges._();
  static final it = Nudges._();

  final _phone = FlutterLocalNotificationsPlugin();

  /// The page, and the person it is about.
  void Function(String route, String? who)? onOpen;
  Store? _store;
  Timer? _wait;
  Future<void> _busy = Future.value();
  Future<bool>? _ready;
  String _last = '';

  /// Only the phone apps can ring; the web version cannot when it is closed.
  static bool get possible =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<bool> _start() => _ready ??= () async {
    try {
      await _phone.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_bridgr'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (r) => _open(r.payload),
      );
      return true;
    } catch (e) {
      debugPrint('Reminders are not available: $e');
      return false;
    }
  }();

  void _open(String? payload) {
    final [route, ...who] = (payload ?? '').split('|');
    if (route.startsWith('/')) onOpen?.call(route, who.firstOrNull);
  }

  /// Follows whichever store is on screen: the sample or an account.
  Future<void> follow(Store s) async {
    if (!possible || _store == s) return;
    _store?.removeListener(_soon);
    _store = s..addListener(_soon);
    if (await _start()) {
      final first = await _phone.getNotificationAppLaunchDetails();
      if (_last == '' && (first?.didNotificationLaunchApp ?? false)) {
        _open(first!.notificationResponse?.payload);
      }
      _soon();
    }
  }

  /// Asks the phone's own permission question. Only when someone switches a
  /// reminder on, never at the first start.
  Future<bool> ask() async {
    if (!possible || !await _start()) return false;
    try {
      final a = _phone
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (a != null) return await a.requestNotificationsPermission() ?? false;
      final i = _phone
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await i?.requestPermissions(alert: true, sound: true) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// The phone's own list of what may ring has a separate line for news.
  Future<void> newsChannel() async {
    if (!await _start()) return;
    await _phone
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'news',
            'News',
            description: 'Replies, messages and changes to visits',
            importance: Importance.high,
          ),
        );
  }

  void _soon() {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 900), () {
      _busy = _busy.then((_) => _set()).catchError((Object e) {
        debugPrint('Reminders could not be set: $e');
      });
    });
  }

  Future<void> _set() async {
    final s = _store;
    if (s == null || !s.settledIn) return;
    final list = nudgesFor(s), now = list.join('\n');
    if (now == _last) return;
    await _phone.cancelAllPendingNotifications();
    for (final (i, n) in list.indexed) {
      await _phone.zonedSchedule(
        id: i,
        title: n.title,
        body: n.body,
        payload: [n.route, ?n.memberId].join('|'),
        scheduledDate: tz.TZDateTime.from(n.at, tz.UTC),
        matchDateTimeComponents: n.daily ? DateTimeComponents.time : null,
        // Rings within a few minutes, and needs no special alarm permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'reminders',
            'Reminders',
            channelDescription: 'Vaccines, visits, memories and tablets',
            importance: Importance.high,
            priority: Priority.high,
            // A phone set to hide private notices hides these.
            visibility: NotificationVisibility.private,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    }
    _last = now;
  }
}
