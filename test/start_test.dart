import 'package:bridgr/app/start.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/design/kit.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

void main() {
  setUpAll(fonts);
  const phone = Size(390, 844), desk = Size(1440, 900);

  Future<void> show(
    WidgetTester t,
    Store s,
    String at, [
    Size size = phone,
  ]) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
  }

  ToneName tone(WidgetTester t) =>
      t.widget<Screen>(find.byType(Screen).last).tone;

  testWidgets('every way in is on the first screen of a phone', (t) async {
    await show(t, fresh(), '/');
    for (final x in [
      'Start with my family',
      'Just explore the app',
      'I give care or services',
      'Reset and start fresh',
    ]) {
      expect(find.text(x), findsOneWidget);
      expect(t.getBottomLeft(find.text(x)).dy, lessThan(phone.height));
    }
  });

  testWidgets('the card that was touched is already chosen', (t) async {
    for (final (label, now) in [
      ('Pregnancy', ToneName.mother),
      ('Women’s health', ToneName.cycle),
      ('Child', ToneName.child),
    ]) {
      for (final size in [phone, desk]) {
        await show(t, fresh(), '/', size);
        await tap(t, find.text(label));
        expect(find.byType(StartFamily), findsOneWidget);
        expect(tone(t), now);
        expect(
          t.widget<Btn>(find.widgetWithText(Btn, 'Continue')).onTap,
          isNotNull,
        );
      }
    }
  });

  testWidgets('nothing is chosen from the main button', (t) async {
    await show(t, fresh(), '/');
    await tap(t, find.text('Start with my family'));
    expect(t.widget<Btn>(find.widgetWithText(Btn, 'Continue')).onTap, isNull);
    await tap(t, find.text('I have a child'));
    expect(tone(t), ToneName.child);
    // Mother and child can both be chosen.
    await tap(t, find.text('I’m pregnant'));
    expect(tone(t), ToneName.mother);
    await tap(t, find.text('I’m pregnant'));
    expect(tone(t), ToneName.child);
  });

  testWidgets('someone who set up a family carries on in one tap', (t) async {
    final s = fresh();
    s.families.add(Family(id: 'mine', name: 'Isha Rao', phone: '', city: ''));
    await show(t, s, '/');
    expect(find.text('Carry on as Isha Rao'), findsOneWidget);
    expect(find.text('Start with my family'), findsOneWidget);
  });

  testWidgets('the other languages are at the top in their own letters', (
    t,
  ) async {
    final s = fresh();
    await show(t, s, '/');
    final other = find.descendant(
      of: find.byType(ListView),
      matching: find.byWidgetPredicate(
        (w) => w is Quiet && (w.label == 'ಕನ್ನಡ' || w.label == 'Kannada'),
      ),
    );
    await tap(t, other);
    expect(s.lang, 'kn');
    expect(
      find.byWidgetPredicate((w) => w is Quiet && w.label == 'English'),
      findsOneWidget,
    );
  });

  testWidgets(
    'a provider sees all kinds of work and the page takes its colour',
    (t) async {
      for (final size in [const Size(390, 2400), const Size(1440, 1400)]) {
        await show(t, fresh(), '/start/provider', size);
        await tap(t, find.text('Paediatrician'));
        expect(tone(t), ToneName.child);
        await tap(t, find.text('Fertility specialist'));
        expect(tone(t), ToneName.cycle);
        expect(find.byIcon(PhFill.checkCircle), findsOneWidget);
      }
    },
  );

  testWidgets('the start page is one light page, and names the colours next', (
    t,
  ) async {
    final s = fresh()..leave();
    await t.pumpWidget(BridgrApp(s));
    await t.pumpAndSettle();
    expect(find.byType(Doodle), findsNothing);
    expect(find.byType(FamilyScene), findsOneWidget);
    expect(find.text('Just explore the app'), findsOneWidget);
    expect(find.text('Reset and start fresh'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(BridgrApp(s, at: '/start/family'));
    await t.pumpAndSettle();
    for (final x in ['Pregnancy teal', 'Women’s magenta', 'Child blue']) {
      expect(find.text(x), findsOneWidget);
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });
}
