import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/main.dart';
import 'package:bridgr/practice/dayline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// A provider's week, and the times families can book.
void main() {
  setUpAll(fonts);

  Future<void> show(
    WidgetTester t,
    Store s, [
    Size size = const Size(390, 2600),
  ]) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: '/p/calendar', key: UniqueKey()));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  }

  /// The cell of a day in the week strip.
  Finder cell(DateTime d) => find.text('${d.day}');

  testWidgets('a time closed here is gone for families', (t) async {
    final s = fresh()..enterProvider('d1');
    final least = s.me.services
        .map((x) => x.minutes)
        .reduce((a, b) => a < b ? a : b);
    List<DateTime> open() => s.slots(s.me, s.now, least);
    final first = open().first, label = '10:30 am';
    expect(slotKey(first), endsWith('T10:30'));
    await show(t, s);
    final was = open().length;
    await tap(t, find.text(label));
    expect(open(), isNot(contains(first)));
    // It stays on the page, so it can be opened again.
    await tap(t, find.text(label));
    expect(open().length, was);

    // A whole part of the day, and back with one tap.
    await tap(t, find.text('Close all').first);
    expect(open().where((x) => x.hour < 12), isEmpty);
    expect(open().where((x) => x.hour >= 12), isNotEmpty);
    expect(find.text('Open all'), findsOneWidget);
    await tap(t, find.text('Undo'));
    expect(open().length, was);
    await end(t);
  });

  testWidgets('undo keeps the times that were closed before', (t) async {
    final s = fresh()..enterProvider('d1');
    final d = day(s.now);
    final own = slotKey(d.add(const Duration(minutes: 645)));
    s.me.blocked.add(own);
    await show(t, s);
    await tap(t, find.text('Close all').first);
    expect(s.me.blocked.length, greaterThan(1));
    await tap(t, find.text('Undo'));
    expect(s.me.blocked, [own]);
    await end(t);
  });

  testWidgets('a day off keeps its visits and can be opened again', (t) async {
    final s = fresh()..enterProvider('d1');
    final booked = s.bookings.where((b) => b.status.isOpen).length;
    await show(t, s);
    await tap(t, find.text('Take this day off'));
    expect(s.me.blocked, contains(dayKey(s.now)));
    expect(find.textContaining('already booked stay'), findsOneWidget);
    expect(s.bookings.where((b) => b.status.isOpen).length, booked);
    expect(find.byType(DayLine), findsOneWidget);
    await tap(t, find.text('Open this day again'));
    expect(s.me.blocked, isNot(contains(dayKey(s.now))));
    expect(find.text('Morning'), findsOneWidget);
    await end(t);
  });

  testWidgets('a day that is over cannot be taken off', (t) async {
    final s = fresh(DateTime(2026, 11, 3, 22, 30))..enterProvider('d1');
    await show(t, s);
    expect(find.text('No open times are left.'), findsOneWidget);
    expect(find.text('Take this day off'), findsNothing);
    await tap(t, cell(addDays(day(s.now), 1)));
    expect(find.text('Take this day off'), findsOneWidget);
    await end(t);
  });

  testWidgets('days without hours and days gone by offer no times', (t) async {
    final s = fresh()..enterProvider('d1');
    final mon = addDays(day(s.now), 1 - s.now.weekday);
    s.me.hours.remove(DateTime.sunday);
    await show(t, s);
    await tap(t, cell(addDays(mon, 6)));
    expect(find.text('Not a working day'), findsOneWidget);
    expect(find.text('Take this day off'), findsNothing);
    expect(find.widgetWithText(Btn, 'Working hours'), findsOneWidget);

    await tap(t, find.byTooltip('Week before'));
    expect(find.text('Times families can book'), findsNothing);
    // One tap comes back to today.
    await tap(t, find.widgetWithText(Quiet, 'Today'));
    expect(find.textContaining('Today, '), findsOneWidget);
    expect(find.widgetWithText(Quiet, 'Today'), findsNothing);
    await end(t);
  });

  testWidgets('a clinic sees everyone, or one of its team', (t) async {
    final s = fresh();
    s.enterProvider(
      s.providers.firstWhere((p) => p.kind == ProviderKind.clinic).id,
    );
    for (final size in const [Size(390, 2600), Size(1440, 1600)]) {
      await show(t, s, size);
      int rows() => t.widget<DayLine>(find.byType(DayLine)).list.length;
      final all = rows();
      await tap(t, find.widgetWithText(Item, s.provider('d2')!.name));
      final line = t.widget<DayLine>(find.byType(DayLine));
      expect(line.list, isNotEmpty);
      expect(line.list.every((b) => b.providerId == 'd2'), isTrue);
      expect(rows(), lessThan(all));
      await tap(t, find.text('Everyone'));
      expect(rows(), all);
      // Each doctor keeps their own times.
      expect(find.text('Times families can book'), findsNothing);
      await end(t);
    }
  });
}
