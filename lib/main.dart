import 'package:flutter/material.dart';
import 'package:provider/provider.dart' show ChangeNotifierProvider;
import 'package:shared_preferences/shared_preferences.dart';

import 'app/l10n.dart';
import 'app/router.dart';
import 'app/scope.dart';
import 'design/tokens.dart';
import 'domain/store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = Store(prefs: await SharedPreferences.getInstance())..start();
  runApp(BridgrApp(store));
}

class BridgrApp extends StatefulWidget {
  const BridgrApp(this.store, {super.key, this.at});
  final Store store;

  /// First page; tests use this to open any screen directly.
  final String? at;
  @override
  State<BridgrApp> createState() => _BridgrAppState();
}

class _BridgrAppState extends State<BridgrApp> {
  late final _router = buildRouter(widget.store, widget.at);

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: widget.store,
    child: Builder(
      builder: (context) {
        final s = context.store;
        currentLang = s.lang;
        return MaterialApp.router(
          title: 'Bridgr',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Palette.day, Brightness.light),
          darkTheme: buildTheme(Palette.dusk, Brightness.dark),
          themeMode: s.dusk ? ThemeMode.dark : ThemeMode.light,
          routerConfig: _router,
        );
      },
    ),
  );
}
