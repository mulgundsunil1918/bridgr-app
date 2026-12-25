/// What a browser needs before it can be told of news. Empty in the phone apps.
library;

export 'browser_none.dart' if (dart.library.js_interop) 'browser_web.dart';
