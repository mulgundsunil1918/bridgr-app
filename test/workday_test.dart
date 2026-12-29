import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/main.dart';
import 'package:bridgr/practice/workday.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// The first page a provider sees.
void main() {
  setUpAll(fonts);
  const phone = Size(390, 2600), desk = Size(1440, 1600);

  Future<void> show(WidgetTester t, Store s, Size size) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: '/p/today', key: UniqueKey()));
    await t.pumpAndSettle();
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  }

  List<Booking> of(Store s, String p) =>
      s.bookings.where((b) => b.providerId == p).toList()
        ..sort((a, b) => a.start.compareTo(b.start));
  List<Booking> todays(Store s) => [
    for (final b in of(s, 'd1'))
      if (daysBetween(s.now, b.start) == 0 &&
          b.status == BookingStatus.confirmed)
        b,
  ];

  testWidgets('who is next comes first, then the day', (t) async {
    final s = fresh()..enterProvider('d1');
    final day = todays(s);
    for (final size in [phone, desk]) {
      await show(t, s, size);
      expect(find.textContaining('Next, in '), findsOneWidget);
      expect(find.text('Open visit'), findsOneWidget);
      expect(find.text('0 of ${day.length}'), findsOneWidget);
      final hero = t.getCenter(find.text('Open visit')).dy;
      expect(hero, lessThan(t.getCenter(find.text('Your day')).dy));
      expect(find.textContaining('Free until'), findsWidgets);
      await end(t);
    }

    // The first is seen, the second is in the room.
    day[0].status = BookingStatus.completed;
    day[1].status = BookingStatus.started;
    await show(t, s, phone);
    expect(find.text('With you now'), findsOneWidget);
    expect(find.text('Go on with the visit'), findsOneWidget);
    expect(find.text('1 of ${day.length}'), findsOneWidget);
    await end(t);
  });

  testWidgets('records open from the top only when they are shared', (t) async {
    final s = fresh()..enterProvider('d1');
    final b = todays(s).first;
    s.grants.removeWhere((g) => g.memberId == b.memberId);
    await show(t, s, phone);
    expect(find.widgetWithText(Btn, 'Records'), findsNothing);
    await end(t);
    s.grants.add(Grant(b.familyId, b.memberId, 'd1', addDays(s.now, 5)));
    await show(t, s, phone);
    expect(find.widgetWithText(Btn, 'Records'), findsOneWidget);
    await end(t);
  });

  testWidgets('a request is answered here and joins the day it is for', (
    t,
  ) async {
    final s = fresh()..enterProvider('d1');
    final ask = of(
      s,
      'd1',
    ).firstWhere((b) => b.status == BookingStatus.requested);
    await show(t, s, desk);
    expect(find.text('1 request to answer'), findsOneWidget);
    await t.tap(find.widgetWithText(Btn, 'Accept'));
    await t.pumpAndSettle();
    expect(s.booking(ask.id)!.status, BookingStatus.confirmed);
    expect(find.byType(RequestCard), findsNothing);
    // It was for tomorrow.
    expect(find.text('Nothing booked yet'), findsNothing);
    expect(find.byType(AgendaRow), findsOneWidget);
    await end(t);
  });

  testWidgets('a free day says so once and shows what is coming', (t) async {
    final s = fresh()..enterProvider('d1');
    s.bookings.removeWhere(
      (b) => b.providerId == 'd1' && daysBetween(s.now, b.start) == 0,
    );
    await show(t, s, phone);
    expect(find.text('Nothing booked today'), findsOneWidget);
    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Your day'), findsNothing);
    s.me.blocked.add(dayKey(s.now));
    await show(t, s, phone);
    expect(find.text('Off today'), findsOneWidget);
    await end(t);
  });

  testWidgets('the day is not over while a visit is still open', (t) async {
    final s = fresh()..enterProvider('d1');
    final day = todays(s);
    // Everyone's time has gone by, and only the first two were closed.
    for (final (i, b) in day.indexed) {
      b.start = s.now.subtract(Duration(minutes: 60 * (day.length - i) + 30));
      if (i < 2) b.status = BookingStatus.completed;
    }
    final left = day.length - 2;
    await show(t, s, phone);
    expect(find.text('That was everyone for today'), findsNothing);
    expect(find.text('$left visits still to finish'), findsOneWidget);
    expect(find.text('Notes still to write'), findsOneWidget);
    await end(t);

    for (final b in day) {
      b.status = BookingStatus.completed;
    }
    await show(t, s, phone);
    expect(find.text('That was everyone for today'), findsOneWidget);
    expect(find.text('Notes still to write'), findsNothing);
    await end(t);
  });

  testWidgets('a long name never runs under the buttons', (t) async {
    final s = fresh();
    s.enterProvider(
      s.providers.firstWhere((p) => p.kind == ProviderKind.clinic).id,
    );
    await show(t, s, phone);
    final name = t.getRect(find.textContaining(s.me.name).first);
    expect(name.right, lessThan(t.getRect(find.byTooltip('Messages')).left));
    await end(t);
  });
}
