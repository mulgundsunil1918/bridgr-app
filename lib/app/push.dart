import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cloud/config.dart';
import '../cloud/live.dart';
import 'browser.dart';
import 'nudges.dart';

/// The phone's side of pushes. Firebase in the app, a stand-in in tests.
abstract class Bell {
  /// The phone's own permission question.
  Future<bool> ask();

  /// This phone's address, or null when it cannot have one.
  Future<String?> address();
  Stream<String> get moved;

  /// Gives the address up, so nothing can reach this phone.
  Future<void> forget();

  /// The page of a push someone tapped, also the one that started the app.
  Stream<String> get tapped;
  Future<String?> first();
}

/// News while Bridgr is closed: a reply, a message, a new time. Off until
/// someone switches it on. The push only says that there is something to read;
/// server/functions/news.js holds the words.
class Push extends ChangeNotifier {
  Push(this.prefs, this.account, this.bell) {
    final a = account, b = bell;
    if (a == null || b == null) return;
    a.leaving = _off;
    a.addListener(_look);
    _subs
      ..add(b.moved.listen((t) => _keep(t)))
      ..add(b.tapped.listen(_open));
    unawaited(b.first().then(_open));
    _look();
  }

  static const _who = 'bridgr.push', _what = 'bridgr.push.id';

  final SharedPreferences? prefs;
  final LiveStore? account;
  final Bell? bell;
  final _subs = <StreamSubscription<void>>[];
  void Function(String route)? _onOpen;
  String? _waiting;
  String _seen = '-';
  bool busy = false;

  static Bell? real() {
    if (!Config.on || Config.emulator != '') return null;
    final can = kIsWeb
        ? Config.webPush != '' && browserCanRing
        : Nudges.possible;
    return can ? _Fire() : null;
  }

  /// An iPhone's browser can ring only from the Home Screen.
  static bool get needsHomeScreen =>
      kIsWeb &&
      Config.on &&
      Config.webPush != '' &&
      defaultTargetPlatform == TargetPlatform.iOS &&
      !browserCanRing;

  /// Only for a real account, on a phone or in a browser that can ring.
  bool get possible => bell != null && (account?.uid ?? '') != '';
  bool get on => possible && prefs?.getString(_who) == account!.uid;

  set onOpen(void Function(String route) f) {
    _onOpen = f;
    final w = _waiting;
    _waiting = null;
    if (w != null) f(w);
  }

  void _open(String? route) {
    if (route == null || !RegExp(r'^/[fpo]/').hasMatch(route)) return;
    _onOpen == null ? _waiting = route : _onOpen!(route);
  }

  /// Someone signed in or out, here or because their account ended elsewhere.
  void _look() {
    final uid = account!.uid;
    if (uid == _seen) return;
    _seen = uid;
    final was = prefs?.getString(_who);
    if (was == null) return;
    if (uid == was) {
      unawaited(bell!.address().then((t) => t == null ? null : _keep(t)));
    } else {
      // Signed out, or the phone belongs to someone else now.
      unawaited(_clear());
    }
    notifyListeners();
  }

  static String _id(String token) =>
      sha256.convert(utf8.encode(token)).toString().substring(0, 32);

  Future<void> _keep(String token) async {
    final uid = account!.uid;
    if (uid == '' || prefs?.getString(_who) != uid) return;
    try {
      final id = _id(token), old = prefs?.getString(_what);
      await account!.addPhone(id, token);
      if (old != null && old != id) await account!.dropPhone(old);
      await prefs?.setString(_what, id);
    } catch (e) {
      debugPrint('Bridgr could not save where to send news: $e');
    }
  }

  /// False when the phone said no, or there is no connection.
  Future<bool> set(bool want) async {
    if (!possible || busy) return false;
    busy = true;
    notifyListeners();
    try {
      if (!want) {
        await _off();
        return true;
      }
      if (!await bell!.ask()) return false;
      final t = await bell!.address();
      if (t == null) throw StateError('no address');
      await account!.addPhone(_id(t), t);
      await prefs?.setString(_who, account!.uid);
      await prefs?.setString(_what, _id(t));
      return true;
    } catch (e) {
      debugPrint('Bridgr could not switch news on: $e');
      // Starts clean next time: an address is only given out once.
      if (want) unawaited(bell!.forget().catchError((Object _) {}));
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _off() async {
    final id = prefs?.getString(_what);
    try {
      if (id != null && on) await account!.dropPhone(id);
    } catch (e) {
      debugPrint('Bridgr could not remove this phone: $e');
    }
    await _clear();
  }

  Future<void> _clear() async {
    if (prefs?.getString(_who) == null) return;
    await prefs?.remove(_who);
    await prefs?.remove(_what);
    try {
      await bell!.forget();
    } catch (e) {
      debugPrint('Bridgr could not give up its address: $e');
    }
  }

  @override
  void dispose() {
    account?.removeListener(_look);
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}

/// The page in the address that web/push/worker.js opens: `…/#/?news=/f/alerts`.
String? newsIn(Uri address) =>
    Uri.tryParse(address.fragment)?.queryParameters['news'];

class _Fire implements Bell {
  final _m = FirebaseMessaging.instance;
  static const _worker = 'push/worker.js';

  @override
  Future<bool> ask() async {
    if (!kIsWeb) await Nudges.it.newsChannel();
    final a = await _m.requestPermission();
    return a.authorizationStatus == AuthorizationStatus.authorized ||
        a.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> address() async {
    try {
      final got = moved.first.timeout(const Duration(seconds: 20));
      await _m.setAutoInitEnabled(true);
      if (kIsWeb) {
        await startWorker(_worker);
        await _m.register(
          vapidKey: Config.webPush,
          serviceWorkerScriptPath: _worker,
        );
      } else {
        await _m.register();
      }
      return await got;
    } catch (e) {
      debugPrint('This phone has no address for news: $e');
      return null;
    }
  }

  @override
  late final Stream<String> moved = _m.onRegistered.asBroadcastStream();

  @override
  Future<void> forget() async {
    await _m.setAutoInitEnabled(false);
    await _m.unregister();
  }

  static String _page(RemoteMessage? m) => '${m?.data['route'] ?? ''}';
  @override
  Stream<String> get tapped =>
      kIsWeb ? workerNews : FirebaseMessaging.onMessageOpenedApp.map(_page);
  @override
  Future<String?> first() async {
    if (kIsWeb) return newsIn(Uri.base);
    try {
      return _page(await _m.getInitialMessage());
    } catch (_) {
      return null;
    }
  }
}
