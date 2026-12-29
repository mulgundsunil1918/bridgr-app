// The parts that make it a whole app: lock, report and block, refunds, bills,
// time away, notices and switches.
import 'dart:io';

import 'package:bridgr/app/info.dart';
import 'package:bridgr/app/lock.dart';
import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/desk.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/nudge.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/domain/team.dart';
import 'package:bridgr/family/guard.dart';
import 'package:bridgr/main.dart';
import 'package:bridgr/practice/practice.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'help.dart';

void main() {
  test('the version shown is the version built', () {
    final v = RegExp(
      r'^version: ([\d.]+)\+',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())![1];
    expect(appVersion, v);
  });

  group('the lock', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));
    test('asks again after a restart, and never keeps the PIN', () async {
      final prefs = await SharedPreferences.getInstance();
      final a = AppLock(prefs)..set('4826');
      expect((a.on, a.shut), (true, false));
      expect(prefs.getString('bridgr.lock'), isNot(contains('4826')));
      final b = AppLock(prefs);
      expect(b.shut, isTrue);
      expect(b.open('0000'), isFalse);
      expect(b.open('4826'), isTrue);
      b.clear();
      expect(AppLock(prefs).shut, isFalse);
    });

    test('five wrong tries make even the right PIN wait', () async {
      final prefs = await SharedPreferences.getInstance();
      AppLock(prefs).set('4826');
      final b = AppLock(prefs);
      for (var i = 0; i < 5; i++) {
        b.open('1111');
      }
      expect(b.open('4826'), isFalse);
    });

    test('a fingerprint opens it only when switched on', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      AppLock(prefs, body: _Yes()).set('4826');
      final a = AppLock(prefs, body: _Yes());
      await a.askBody();
      expect(a.shut, isTrue);
      a.useBody(true);
      final b = AppLock(prefs, body: _Yes());
      await b.askBody();
      expect(b.shut, isFalse);
      b.clear();
      expect(AppLock(prefs).byBody, isFalse);
    });
    test('a reminder can say nothing on a locked phone', () {
      final s = Store(clock: () => noon)
        ..start()
        ..enterFamily('f1')
        ..nudging = {...Nudging.values};
      final open = nudgesFor(s);
      expect(open, isNotEmpty);
      s.pickFor('quiet', '1');
      final shut = nudgesFor(s);
      expect(shut.length, open.length);
      expect({for (final n in shut) n.title}, {'Bridgr'});
      expect({for (final n in shut) n.body}.length, 1);
    });
    testWidgets('without a connection it says so and carries on', (t) async {
      await t.pumpWidget(
        MaterialApp(
          theme: buildTheme(Palette.day, Brightness.light),
          home: const OfflineBar(true, child: Scaffold(body: Text('A page'))),
        ),
      );
      expect(find.text('Offline. Saved on this phone'), findsOneWidget);
      expect(find.text('A page'), findsOneWidget);
    });
    testWidgets('hides everything until the PIN is typed', (t) async {
      final prefs = await SharedPreferences.getInstance();
      AppLock(prefs).set('4826');
      final s = Store(prefs: prefs, clock: () => noon)
        ..start()
        ..enterFamily('f1');
      await t.pumpWidget(BridgrApp(s, at: '/f/settings'));
      await t.pump(const Duration(seconds: 1));
      expect(find.text('Enter your PIN'), findsOneWidget);
      final sem = t.ensureSemantics();
      expect(find.semantics.byLabel('Settings'), findsNothing);
      sem.dispose();
      for (final d in ['4', '8', '2', '6']) {
        await t.tap(find.text(d).last);
        await t.pump();
      }
      await t.pump(const Duration(seconds: 1));
      expect(find.text('Enter your PIN'), findsNothing);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    });
  });

  testWidgets('the phone’s clock is dark on light pages and light at night', (
    t,
  ) async {
    for (final (at, shade) in [
      for (final at in ['/', '/f/today', '/f/journey', '/f/settings'])
        for (final shade in ['light', 'dark']) (at, shade),
    ]) {
      final s = fresh()..shade = shade;
      if (at != '/') s.enterFamily('f1');
      await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
      await t.pump(const Duration(seconds: 1));
      expect(
        SystemChrome.latestStyle?.statusBarIconBrightness,
        shade == 'light' ? Brightness.dark : Brightness.light,
        reason: '$at $shade',
      );
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    }
  });

  test('blocking stops messages and bookings until it is undone', () {
    final s = fresh()..enterFamily('f1');
    final p = s.provider('d1')!;
    expect(cannotBook(s, p), isNull);
    s.setBlock('f1', 'd1', true, family: true);
    expect(cannotBook(s, p), contains('You blocked'));
    expect(s.quiet('f1', 'd1'), isTrue);
    s.setBlock('f1', 'd1', false, family: true);
    expect(cannotBook(s, p), isNull);
    s.setBlock('f1', 'd1', true, family: false);
    expect(cannotBook(s, p), contains('is not taking'));
  });

  test('a hold or a switch stops new bookings and orders, with words', () {
    final s = fresh()..enterFamily('f1');
    s.config.shop = false;
    expect(cannotOrder(s), isNotNull);
    expect(cannotBook(s), isNull);
    s.config
      ..bookings = false
      ..note = 'Back at six.';
    expect(cannotBook(s), 'Back at six.');
    s.config = AppConfig();
    s.stops.add(Stop('f1', 'Three missed visits.', s.now));
    expect(cannotBook(s), contains('Three missed visits.'));
  });

  testWidgets('a family asks for a refund and the team sees it', (t) async {
    t.view
      ..physicalSize = const Size(420, 2600)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = fresh()..enterFamily('f1');
    final b = s.bookings.firstWhere(
      (b) =>
          b.familyId == 'f1' &&
          b.status == BookingStatus.completed &&
          s.canRefund(b) &&
          daysBetween(b.start, s.now) <= 60,
    );
    await t.pumpWidget(BridgrApp(s, at: '/f/booking/${b.id}'));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Ask for a refund'));
    await t.pumpAndSettle();
    await t.tap(find.text('I was charged twice'));
    await t.pump();
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    final r = s.reports.firstWhere((r) => r.about == 'b:${b.id}');
    expect((r.area, r.open, r.from), (Area.money, true, 'f:f1'));
    expect(find.text('Ask for a refund'), findsNothing);
    expect(find.textContaining('You asked for a refund'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('a provider says a bill is paid', (t) async {
    t.view
      ..physicalSize = const Size(420, 2600)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = fresh();
    final b = s.bills.firstWhere((b) => b.owes > 0)..state = BillState.due;
    s.enterProvider(b.providerId);
    await t.pumpWidget(BridgrApp(s, at: '/p/bill/${b.id}'));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('I have paid'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '512345678901');
    await t.pump();
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    expect((b.state, b.ref), (BillState.said, '512345678901'));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  test('time away joins days, forgets old ones, and closes them', () {
    final s = fresh()..enterProvider('d1');
    final from = addDays(day(s.now), 3);
    for (var i = 0; i < 4; i++) {
      s.me.blocked.add(dayKey(addDays(from, i)));
    }
    s.me.blocked
      ..add(dayKey(addDays(day(s.now), -9)))
      ..add(dayKey(addDays(from, 10)));
    final x = HoursPage.stretches(s.me.blocked, s.now);
    expect(x, [
      (from, addDays(from, 3)),
      (addDays(from, 10), addDays(from, 10)),
    ]);
    for (var i = 0; i < 4; i++) {
      expect(s.slots(s.me, addDays(from, i), 15), isEmpty);
    }
  });

  test('a notice reaches its side, and stays closed once closed', () {
    final s = fresh();
    s.notices = [
      Notice(
        id: 'n',
        title: 'Closed on Friday',
        text: 'Pongal.',
        to: 'families',
        at: s.now,
        until: addDays(s.now, 3),
      ),
    ];
    s.enterProvider('d1');
    expect(s.noticeNow, isNull);
    s.enterFamily('f1');
    expect(s.noticeNow?.id, 'n');
    s.closed.add('n');
    expect(s.noticeNow, isNull);
  });

  test('a photo of the report reaches the family’s records', () async {
    final s = fresh()..enterFamily('f1');
    final b = await bookFirst(s, 'l1');
    s
      ..accept(b)
      ..begin(b)
      ..complete(b, note: 'All normal', image: 'AAAA');
    expect(s.records.firstWhere((r) => r.id == 'r_${b.id}').image, 'AAAA');
  });
}

class _Yes extends BodyCheck {
  @override
  Future<bool> can() async => true;
  @override
  Future<bool> pass() async => true;
}
