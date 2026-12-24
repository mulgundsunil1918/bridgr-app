// The printed page becomes a real PDF.
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

void main() {
  testWidgets('the summary prints as a PDF', (t) async {
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final asked = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('net.nfet.printing'),
      (c) async {
        asked.add(c.method);
        return 1;
      },
    );
    final s = fresh()..enterFamily('f1');
    await t.pumpWidget(BridgrApp(s, at: '/f/summary/m1'));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Print or save as PDF'));
    for (var i = 0; i < 12 && asked.isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 50));
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 120)),
      );
    }
    expect(asked, contains('printPdf'));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });
}
