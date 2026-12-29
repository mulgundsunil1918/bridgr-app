import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Whether Kannada and Hindi letters can be drawn yet. True unless [main] says
/// it will load them later, so tests and previews need not care.
final lettersReady = ValueNotifier(true);

/// Kannada and Hindi letters are more than half the size of all the fonts, and
/// most people read English, so they come after the first screen.
Future<void> loadLetters() async {
  try {
    await Future.wait([
      for (final name in ['AnekKannada', 'AnekDevanagari'])
        (FontLoader(name)
              ..addFont(rootBundle.load('assets/fonts/$name-400.ttf'))
              ..addFont(rootBundle.load('assets/fonts/$name-600.ttf')))
            .load(),
    ]);
  } catch (e) {
    // The letters then come from the phone or the browser.
    debugPrint('Letters did not load: $e');
  }
  lettersReady.value = true;
}
