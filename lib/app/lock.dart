import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../design/kit.dart';

/// The phone's own fingerprint or face check. Bridgr never sees either one, it
/// is only told yes or no.
class BodyCheck {
  const BodyCheck();
  Future<bool> can() async {
    if (kIsWeb) return false;
    try {
      return (await LocalAuthentication().getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> pass() async {
    try {
      return await LocalAuthentication().authenticate(
        localizedReason: 'Open Bridgr',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}

/// A four-digit PIN asked for when Bridgr opens, so someone else holding the
/// phone cannot look inside. It stays on this phone.
class AppLock extends ChangeNotifier {
  AppLock(this._prefs, {this.body = const BodyCheck()})
    : _saved = _prefs?.getString(_key),
      byBody = _prefs?.getBool(_bodyKey) ?? false {
    shut = on;
  }
  static const _key = 'bridgr.lock', _bodyKey = 'bridgr.lock.body';
  final BodyCheck body;

  /// Whether a fingerprint or face may open it instead of the PIN.
  bool byBody;
  bool _asking = false;

  void useBody(bool v) {
    byBody = v;
    unawaited(_prefs?.setBool(_bodyKey, v));
    notifyListeners();
  }

  /// Shows the phone's own question. The PIN always works too.
  Future<void> askBody() async {
    if (!shut || !byBody || _asking) return;
    _asking = true;
    final yes = await body.pass();
    _asking = false;
    if (!yes) return;
    shut = false;
    wrong = 0;
    waitUntil = null;
    notifyListeners();
  }

  /// How long someone may look at another app and come back.
  static const grace = Duration(minutes: 1);
  final SharedPreferences? _prefs;
  String? _saved;
  bool shut = false;
  int wrong = 0;
  DateTime? _left, waitUntil;
  bool get on => _saved != null;

  static String _hash(String pin, String salt) {
    var x = utf8.encode('$salt/$pin');
    for (var i = 0; i < 2000; i++) {
      x = Uint8List.fromList(sha256.convert(x).bytes);
    }
    return base64Encode(x);
  }

  void set(String pin) {
    final r = math.Random.secure();
    final salt = base64Encode(List.generate(12, (_) => r.nextInt(256)));
    _saved = '$salt:${_hash(pin, salt)}';
    unawaited(_prefs?.setString(_key, _saved!));
    notifyListeners();
  }

  void clear() {
    _saved = null;
    byBody = false;
    unawaited(_prefs?.remove(_bodyKey));
    shut = false;
    wrong = 0;
    waitUntil = null;
    unawaited(_prefs?.remove(_key));
    notifyListeners();
  }

  bool matches(String pin) {
    final p = _saved?.split(':');
    return p != null && _hash(pin, p.first) == p.last;
  }

  /// Five wrong tries in a row mean a wait of half a minute.
  bool open(String pin) {
    if (waitUntil?.isAfter(DateTime.now()) ?? false) return false;
    if (matches(pin)) {
      shut = false;
      wrong = 0;
      waitUntil = null;
    } else if (++wrong % 5 == 0) {
      waitUntil = DateTime.now().add(const Duration(seconds: 30));
    }
    notifyListeners();
    return !shut;
  }

  void left() => _left ??= DateTime.now();
  void back() {
    final x = _left;
    _left = null;
    if (on && x != null && DateTime.now().difference(x) > grace) {
      shut = true;
      notifyListeners();
    }
  }
}

/// Stands in front of the whole app while it is locked.
class LockGate extends StatefulWidget {
  const LockGate(
    this.lock, {
    super.key,
    required this.onForgot,
    required this.child,
  });
  final AppLock lock;

  /// Lets someone in without the PIN by first removing what is inside.
  final Future<void> Function(BuildContext context) onForgot;
  final Widget child;
  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
      ..addObserver(this)
      ..addPostFrameCallback((_) => widget.lock.askBody());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.lock.back();
      unawaited(widget.lock.askBody());
    } else if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      widget.lock.left();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.lock,
    builder: (context, _) => Stack(
      children: [
        // Kept alive underneath, so nothing half-written is lost.
        ExcludeSemantics(
          excluding: widget.lock.shut,
          child: ExcludeFocus(
            excluding: widget.lock.shut,
            child: TickerMode(enabled: !widget.lock.shut, child: widget.child),
          ),
        ),
        if (widget.lock.shut)
          Positioned.fill(
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (context) => Scaffold(
                  body: SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Wordmark(size: 28),
                            gap(20),
                            PinPad(
                              title: 'Enter your PIN',
                              onPin: (p) {
                                if (widget.lock.open(p)) return null;
                                return widget.lock.wrong % 5 == 0
                                    ? 'Too many tries. Wait half a minute.'
                                    : 'That is not the PIN.';
                              },
                            ),
                            gap(8),
                            if (widget.lock.byBody)
                              Quiet(
                                'Use fingerprint or face',
                                widget.lock.askBody,
                              ),
                            Quiet(
                              'I forgot my PIN',
                              () => widget.onForgot(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Four dots and ten keys.
class PinPad extends StatefulWidget {
  const PinPad({super.key, required this.title, required this.onPin});
  final String title;

  /// Returns what is wrong, or null when it was right.
  final String? Function(String pin) onPin;
  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String pin = '';
  String? problem;

  void _add(String d) {
    if (pin.length == 4) return;
    setState(() {
      pin += d;
      problem = null;
    });
    if (pin.length < 4) return;
    final x = widget.onPin(pin);
    if (!mounted) return;
    setState(() {
      pin = '';
      problem = x;
    });
  }

  KeyEventResult _typed(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    if (e.logicalKey == LogicalKeyboardKey.backspace && pin.isNotEmpty) {
      setState(() => pin = pin.substring(0, pin.length - 1));
      return KeyEventResult.handled;
    }
    final d = e.character;
    if (d == null || !RegExp(r'^\d$').hasMatch(d)) {
      return KeyEventResult.ignored;
    }
    _add(d);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget key(String d) => Semantics(
      button: true,
      label: d,
      excludeSemantics: true,
      child: Material(
        color: c.surface,
        shape: CircleBorder(side: BorderSide(color: c.line, width: 1.4)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _add(d),
          child: SizedBox.square(
            dimension: 66,
            child: Center(
              child: Text(
                d,
                textScaler: TextScaler.noScaling,
                style: T.title.copyWith(color: c.ink),
              ),
            ),
          ),
        ),
      ),
    );
    Widget row(List<Widget> x) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, w) in x.indexed) ...[if (i > 0) gap(16), w],
        ],
      ),
    );
    return Focus(
      autofocus: true,
      onKeyEvent: _typed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: T.head.copyWith(color: c.ink),
          ),
          gap(16),
          Semantics(
            label: '${pin.length} of 4 numbers entered',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 4; i++)
                  Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < pin.length ? c.ink : null,
                      border: Border.all(color: c.ink, width: 1.6),
                    ),
                  ),
              ],
            ),
          ),
          gap(8),
          Semantics(
            liveRegion: true,
            child: Text(
              problem ?? ' ',
              textAlign: TextAlign.center,
              style: T.small.copyWith(color: c.danger),
            ),
          ),
          for (final r in ['123', '456', '789'])
            row([for (final d in r.split('')) key(d)]),
          row([
            const SizedBox.square(dimension: 66),
            key('0'),
            SizedBox.square(
              dimension: 66,
              child: Center(
                child: IconAct(
                  Ph.arrowLeft,
                  'Remove the last number',
                  pin.isEmpty
                      ? null
                      : () => setState(
                          () => pin = pin.substring(0, pin.length - 1),
                        ),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

/// Chooses a new PIN by typing it twice.
void pinSheet(BuildContext context, AppLock lock) {
  String? first;
  sheet(
    context,
    title: 'Lock Bridgr',
    body: (ctx, set) => Center(
      child: PinPad(
        key: ValueKey(first),
        title: first == null ? 'Choose a PIN' : 'Type it once more',
        onPin: (p) {
          if (first == null) {
            set(() => first = p);
            return null;
          }
          if (p != first) {
            set(() => first = null);
            say(context, 'The two did not match. Choose again.');
            return null;
          }
          lock.set(p);
          Navigator.pop(ctx);
          say(context, 'Locked. Bridgr asks for the PIN when it opens.');
          return null;
        },
      ),
    ),
  );
}
