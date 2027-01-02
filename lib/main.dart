import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart'
    show ChangeNotifierProvider, MultiProvider;
import 'package:shared_preferences/shared_preferences.dart';

import 'app/l10n.dart';
import 'app/lock.dart';
import 'app/nudges.dart';
import 'app/push.dart';
import 'app/router.dart';
import 'app/scope.dart';
import 'app/scripts.dart';
import 'app/session.dart';
import 'cloud/fire.dart';
import 'cloud/live.dart';
import 'design/kit.dart';
import 'domain/store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  final prefs = await SharedPreferences.getInstance();
  final sample = Store(prefs: prefs)..start();
  LiveStore? account;
  try {
    final net = await Fire.start();
    if (net != null) account = LiveStore(net, prefs: prefs);
  } catch (e) {
    // Without a server the sample preview still works.
    debugPrint('Bridgr could not reach its server: $e');
  }
  // In Kannada or Hindi the first screen needs its letters. In English they
  // can wait until it is up.
  final wait = {sample.lang, ?account?.lang}.every((l) => l == 'en');
  lettersReady.value = false;
  if (!wait) await loadLetters();
  runApp(BridgrApp(sample, account: account));
  if (wait) {
    WidgetsBinding.instance.addPostFrameCallback((_) => loadLetters());
  }
}

class BridgrApp extends StatefulWidget {
  const BridgrApp(this.sample, {super.key, this.account, this.at, this.bell});
  final Store sample;
  final LiveStore? account;

  /// First page; tests use this to open any screen directly.
  final String? at;

  /// Tests ring this one.
  final Bell? bell;
  @override
  State<BridgrApp> createState() => _BridgrAppState();
}

class _BridgrAppState extends State<BridgrApp> {
  late final _session = Session(widget.sample, widget.account);
  late final _lock = AppLock(widget.sample.prefs);
  late final _push = Push(
    widget.sample.prefs,
    widget.account,
    widget.bell ?? Push.real(),
  );
  final _bar = GlobalKey<ScaffoldMessengerState>();
  late Store _store;
  late GoRouter _router;

  @override
  void initState() {
    super.initState();
    _use(widget.at);
    _session.addListener(_swap);
    widget.account?.addListener(_tell);
    Nudges.it.onOpen = (route, who) {
      if (_store.families.isNotEmpty &&
          _store.family.member(who ?? '') != null) {
        _store.change(() => _store.memberId = who!);
      }
      _router.push(route);
    };
    _push.onOpen = _news;
  }

  /// A push someone tapped: their account, on the side it belongs to.
  Future<void> _news(String route) async {
    final a = widget.account;
    if (a == null) return;
    if (_session.store != a) _session.look(false);
    if (await a.sideOf(route) && mounted) unawaited(_router.push(route));
  }

  void _use(String? at) {
    _store = _session.store;
    _router = buildRouter(_store, at);
    if (Nudges.possible) unawaited(Nudges.it.follow(_store));
  }

  void _swap() {
    if (_store != _session.store) setState(() => _use('/'));
  }

  /// Without the PIN the only way in is to clear what it protects.
  Future<void> _forgot(BuildContext context) async {
    final a = widget.account;
    final signedIn = a != null && a.uid != '';
    if (!await confirm(
      context,
      title: signedIn ? 'Sign out to remove the PIN?' : 'Reset to get in?',
      text: signedIn
          ? 'Your account is not deleted. Sign in again with your email and password.'
          : 'Everything you added on this device is deleted, and the app starts fresh. This cannot be undone.',
      yes: signedIn ? 'Sign out' : 'Reset everything',
      danger: true,
    )) {
      return;
    }
    if (signedIn) {
      if (!await a.signOut()) return;
    } else {
      widget.sample.reset();
    }
    _router.go('/');
    _lock.clear();
  }

  /// Says once what the server refused, wherever the person is.
  void _tell() {
    final s = widget.account!, x = s.problem;
    if (x == '') return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (s.problem != x) return;
        s.problem = '';
        _bar.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(x), duration: const Duration(seconds: 6)),
          );
      })
      ..scheduleFrame();
  }

  @override
  void dispose() {
    _session.removeListener(_swap);
    widget.account?.removeListener(_tell);
    _push.dispose();
    super.dispose();
  }

  /// The chosen size times the phone's own, but choosing larger here never
  /// pushes past what the screens can hold.
  TextScaler _words(BuildContext context, int size) {
    final phone = MediaQuery.textScalerOf(context).scale(16) / 16;
    final k = textSizes[size];
    return TextScaler.linear(
      k > 1 ? math.max(phone, math.min(phone * k, 1.8)) : phone * k,
    );
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider<Session>.value(value: _session),
      ChangeNotifierProvider<Store>.value(value: _store),
      ChangeNotifierProvider<AppLock>.value(value: _lock),
      ChangeNotifierProvider<Push>.value(value: _push),
    ],
    child: Builder(
      builder: (context) {
        final s = context.store;
        currentLang = s.lang;
        return MaterialApp.router(
          key: ObjectKey(_store),
          title: 'Bridgr',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: _bar,
          theme: buildTheme(Palette.day, Brightness.light),
          darkTheme: buildTheme(Palette.dusk, Brightness.dark),
          themeMode: switch (s.shade) {
            'dark' => ThemeMode.dark,
            'auto' => ThemeMode.system,
            _ => ThemeMode.light,
          },
          routerConfig: _router,
          // The page runs behind the phone's own bars, in the page's colours.
          builder: (context, page) {
            final dark = Theme.of(context).brightness == Brightness.dark;
            return AnnotatedRegion(
              value:
                  (dark
                          ? SystemUiOverlayStyle.light
                          : SystemUiOverlayStyle.dark)
                      .copyWith(
                        statusBarColor: Colors.transparent,
                        systemNavigationBarColor: Colors.transparent,
                        systemNavigationBarIconBrightness: dark
                            ? Brightness.light
                            : Brightness.dark,
                        systemNavigationBarContrastEnforced: false,
                      ),
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: _words(context, s.textSize),
                  boldText: s.picks['bold'] != null ? true : null,
                  disableAnimations: s.picks['calm'] != null ? true : null,
                ),
                child: LockGate(
                  _lock,
                  onForgot: _forgot,
                  child: OfflineBar(s.offline, child: page!),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
