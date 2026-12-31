import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/content.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/shared.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// The smaller pages: nothing out of reach, off centre or without its year.
void main() {
  setUpAll(fonts);

  const phone = Size(390, 5000), desk = Size(1440, 2000);

  Future<void> show(WidgetTester t, Store s, String at, Size size) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await t.pump(const Duration(seconds: 1));
  }

  testWidgets('every choice on Get help now is in sight on a desktop', (
    t,
  ) async {
    await show(t, fresh()..enterFamily('f1'), '/f/help', desk);
    for (final k in dangerSigns.keys) {
      final r = t.getRect(find.widgetWithText(Pick, k));
      expect(r.right, lessThan(1440), reason: k);
      expect(find.widgetWithText(Pick, k).hitTestable(), findsOneWidget);
    }
    await t.tap(find.text('Older child'));
    await t.pump();
    expect(find.text(dangerSigns['Older child']!.first.sign), findsOneWidget);
  });

  testWidgets('two columns on a desktop, one list on a phone', (t) async {
    final s = fresh()..enterFamily('f1');
    for (final (at, left, right) in const [
      (
        '/f/help',
        'Go to hospital now if you see any of these',
        'Other numbers',
      ),
      ('/f/bag', 'For you', 'For the baby'),
      ('/f/wishes', 'Pain relief', 'Feeding'),
      ('/f/fertility', 'Is it time to see a doctor?', 'Myth or fact?'),
    ]) {
      await show(t, s, at, desk);
      var a = t.getTopLeft(find.text(left)), b = t.getTopLeft(find.text(right));
      expect(b.dx, greaterThan(a.dx + 300), reason: at);
      await show(t, s, at, phone);
      a = t.getTopLeft(find.text(left));
      b = t.getTopLeft(find.text(right));
      expect(b.dx, closeTo(a.dx, 1), reason: at);
      expect(b.dy, greaterThan(a.dy), reason: at);
    }
  });

  testWidgets('the ring of teeth stands in the middle of its card', (t) async {
    final s = fresh()..enterFamily('f1');
    final kid = s.family.children.first.id;
    for (final size in const [phone, desk]) {
      await show(t, s, '/f/teeth/$kid', size);
      final word = find.text('Upper');
      final card = find.ancestor(of: word, matching: find.byType(Tile));
      expect(
        t.getCenter(word).dx,
        closeTo(t.getCenter(card.first).dx, 1),
        reason: '$size',
      );
    }
  });

  testWidgets('a date far away says its year', (t) async {
    final s = fresh()..enterFamily('f1');
    s.memberId = s.family.children.first.id;
    await show(t, s, '/f/calc/vaccines', phone);
    for (final e in find.byType(DateBlock).evaluate()) {
      final d = (e.widget as DateBlock).d;
      expect(
        find.descendant(
          of: find.byWidget(e.widget),
          matching: find.text('${d.year}'),
        ),
        daysBetween(s.now, d).abs() > 300 ? findsOneWidget : findsNothing,
      );
    }
    expect(find.text('2028'), findsWidgets);
  });
}
