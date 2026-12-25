import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart';

/// An iPhone has these only once Bridgr is on the Home Screen.
bool get browserCanRing =>
    window.isSecureContext &&
    window.navigator.has('serviceWorker') &&
    globalContext.has('PushManager') &&
    globalContext.has('Notification');

/// Starts web/push/worker.js and waits until it runs: a browser gives out an
/// address only for a worker that is already running.
Future<void> startWorker(String path) async {
  final r = await window.navigator.serviceWorker.register(path.toJS).toDart;
  for (var i = 0; i < 100 && r.active == null; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  if (r.active == null) throw StateError('The worker did not start');
}

/// The page of a push someone clicked while Bridgr was open.
Stream<String> get workerNews {
  final out = StreamController<String>.broadcast();
  window.navigator.serviceWorker.addEventListener(
    'message',
    (MessageEvent e) {
      final x = e.data;
      if (!x.isA<JSObject>()) return;
      final r = (x as JSObject)['bridgrNews'];
      if (r.isA<JSString>()) out.add((r as JSString).toDart);
    }.toJS,
  );
  window.navigator.serviceWorker.startMessages();
  return out.stream;
}
