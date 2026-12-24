import 'package:flutter/foundation.dart';

import '../cloud/live.dart';
import '../domain/store.dart';

/// Which world is on screen: a real account, or the sample preview that lives
/// only on this device. The two never mix.
class Session extends ChangeNotifier {
  Session(this.sample, [this.account]);
  final Store sample;

  /// Null when this build has no server (see lib/cloud/config.dart).
  final LiveStore? account;

  bool _look = false;
  Store get store => account == null || _look ? sample : account!;

  void look(bool on) {
    final from = store;
    _look = on;
    final to = store;
    to.change(() {
      to
        ..lang = from.lang
        ..shade = from.shade
        ..textSize = from.textSize
        ..role = Role.none;
    });
    notifyListeners();
  }
}
