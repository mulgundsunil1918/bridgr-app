import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart'
    show ChangeNotifierProvider, MultiProvider;
import 'package:shared_preferences/shared_preferences.dart';

import 'app/l10n.dart';
import 'app/router.dart';
import 'app/scope.dart';
import 'app/session.dart';
import 'cloud/fire.dart';
import 'cloud/live.dart';
import 'design/tokens.dart';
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
  runApp(BridgrApp(sample, account: account));
}

class BridgrApp extends StatefulWidget {
  const BridgrApp(this.sample, {super.key, this.account, this.at});
  final Store sample;
  final LiveStore? account;

  /// First page; tests use this to open any screen directly.
  final String? at;
  @override
  State<BridgrApp> createState() => _BridgrAppState();
}

class _BridgrAppState extends State<BridgrApp> {
  late final _session = Session(widget.sample, widget.account);
  final _bar = GlobalKey<ScaffoldMessengerState>();
  late Store _store;
  late GoRouter _router;

  @override
  void initState() {
    super.initState();
    _use(widget.at);
    _session.addListener(_swap);
    widget.account?.addListener(_tell);
  }

  void _use(String? at) {
    _store = _session.store;
    _router = buildRouter(_store, at);
  }

  void _swap() {
    if (_store != _session.store) setState(() => _use('/'));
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider<Session>.value(value: _session),
      ChangeNotifierProvider<Store>.value(value: _store),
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
          themeMode: s.dusk ? ThemeMode.dark : ThemeMode.light,
          routerConfig: _router,
          // The page runs behind the phone's own bars, in the page's colours.
          builder: (_, page) => AnnotatedRegion(
            value:
                (s.dusk
                        ? SystemUiOverlayStyle.light
                        : SystemUiOverlayStyle.dark)
                    .copyWith(
                      statusBarColor: Colors.transparent,
                      systemNavigationBarColor: Colors.transparent,
                      systemNavigationBarIconBrightness: s.dusk
                          ? Brightness.light
                          : Brightness.dark,
                      systemNavigationBarContrastEnforced: false,
                    ),
            child: page!,
          ),
        );
      },
    ),
  );
}
