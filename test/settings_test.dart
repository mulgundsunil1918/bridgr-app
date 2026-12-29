import 'dart:io';

import 'package:bridgr/app/settings.dart';
import 'package:bridgr/app/welcome.dart';
import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/search.dart';
import 'package:bridgr/family/shared.dart' show Missing;
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

void main() {
  setUpAll(fonts);

  Future<void> show(
    WidgetTester t,
    Store s,
    String at, [
    Size size = const Size(390, 2000),
  ]) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }

  testWidgets('each part opens from the card and goes back', (t) async {
    for (final (enter, home) in <(void Function(Store), String)>[
      ((s) => s.enterFamily('f1'), '/f/settings'),
      ((s) => s.enterProvider('d1'), '/p/settings'),
      ((s) => s.enterOps(), '/o/me'),
    ]) {
      final s = fresh();
      enter(s);
      await show(t, s, home);
      for (final (card, title) in [
        ('Look and language', 'Look and language'),
        ('Alerts', 'Alerts and reminders'),
        ('Privacy', 'Privacy and safety'),
      ]) {
        await tap(t, find.text(card).last);
        expect(find.byType(SettingsPart), findsOneWidget, reason: home);
        expect(t.widget<Screen>(find.byType(Screen).last).title, title);
        await tap(t, find.byTooltip('Back').last);
        expect(find.byType(SettingsPart), findsNothing);
      }
      await end(t);
    }
  });

  testWidgets('nothing a family had in Settings is lost', (t) async {
    final s = fresh()..enterFamily('f1');
    final seen = <String>{};
    for (final at in ['', '/look', '/alerts', '/privacy']) {
      await show(t, s, '/f/settings$at', const Size(390, 4000));
      seen.addAll([
        for (final e in find.byType(Text).evaluate())
          (e.widget as Text).data ?? '',
      ]);
      await end(t);
    }
    expect(
      seen,
      containsAll([
        'Family', 'Profile photos', 'Reminders', 'Alerts', 'Vaccine schedule',
        'Vaccine prices', 'Bookings', 'Orders', 'Money for the birth',
        'Language', 'Text size', 'Light or dark', 'Thicker words',
        'Less movement', 'Colour guide', 'Lock Bridgr with a PIN',
        'Hide details in reminders', 'Who can see records', 'Blocked',
        'Emergency numbers', 'Get a copy of my data', 'Where your data is',
        'Ask Bridgr', 'Share Bridgr', 'Terms of use', 'Privacy policy',
        'About this app', 'Back to the start page', 'Reset and start fresh',
        'Erase my family', //
      ]),
    );
  });

  testWidgets('the vaccine schedule is changed in a sheet', (t) async {
    final s = fresh()..enterFamily('f1');
    expect(s.family.governmentSchedule, isFalse);
    await show(t, s, '/f/settings');
    await tap(t, find.text('Vaccine schedule'));
    await tap(t, find.text('Government (NIS)'));
    expect(s.family.governmentSchedule, isTrue);
    expect(find.text('Government (NIS)'), findsOneWidget);
    await end(t);
  });

  testWidgets('no child and no pregnancy means no vaccines or birth money', (
    t,
  ) async {
    await show(t, fresh()..enterFamily('f3'), '/f/settings');
    expect(find.text('Vaccine schedule'), findsNothing);
    expect(find.text('Money for the birth'), findsNothing);
    expect(find.text('Bookings'), findsOneWidget);
    await end(t);
  });

  testWidgets('starting fresh and erasing both ask first', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/settings');
    await tap(t, find.text('Erase my family'));
    expect(find.text('Erase everything'), findsOneWidget);
    expect(s.familyBy('f1'), isNotNull);
    await t.tapAt(const Offset(5, 5));
    await t.pump(const Duration(seconds: 1));
    await show(t, s, '/f/settings');
    await tap(t, find.text('Reset and start fresh'));
    await tap(t, find.text('Reset everything'));
    expect(find.byType(Welcome), findsOneWidget);
    await end(t);
  });

  testWidgets('an address with a part that does not exist says so', (t) async {
    await show(t, fresh()..enterFamily('f1'), '/f/settings/zzz');
    expect(find.byType(Missing), findsOneWidget);
    await end(t);
  });

  testWidgets('searching for dark mode leads to it', (t) async {
    await show(t, fresh()..enterFamily('f1'), '/f/search');
    expect(find.byType(SearchPage), findsOneWidget);
    await t.enterText(find.byType(EditableText).first, 'dark');
    await t.pump(const Duration(seconds: 1));
    await tap(t, find.text('Text size, dark mode and language'));
    expect(find.byType(SettingsPart), findsOneWidget);
    await end(t);
  });

  test('every corner uses one of the two shared sizes', () {
    final big = RegExp(r'Radius\.circular\(\s*(\d+)');
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('design/art.dart')) continue; // drawings
      final t = f.readAsStringSync();
      expect(t.contains('StadiumBorder'), isFalse, reason: f.path);
      for (final m in big.allMatches(t)) {
        expect(int.parse(m[1]!), lessThan(R.md), reason: f.path);
      }
    }
  });
}
