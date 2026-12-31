import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/main.dart';
import 'package:bridgr/practice/patients.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// Everyone a practice sees, and the page of one of them.
void main() {
  setUpAll(fonts);

  Future<void> show(
    WidgetTester t,
    Store s,
    String at, [
    Size size = const Size(390, 2600),
  ]) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await t.pumpAndSettle();
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  }

  Seen of(Store s, String id) => seenBy(s).firstWhere((x) => x.member.id == id);

  test('due back means asked back, soon, and nothing booked', () {
    final s = fresh()..enterProvider('d1');
    final x = of(s, 'z5a');
    expect(x.due(s.now), isTrue);
    // Far ahead is not due yet.
    x.last!.followUp = addDays(s.now, 40);
    expect(of(s, 'z5a').due(s.now), isFalse);
    x.last!.followUp = addDays(s.now, -4);
    // A new booking settles it, a cancelled one does not.
    final again = Booking(
      id: 'again',
      familyId: 'z5',
      memberId: 'z5a',
      providerId: 'd1',
      lines: x.last!.lines,
      start: s.now.add(const Duration(days: 2)),
      minutes: 15,
      mode: Mode.clinic,
      createdAt: s.now,
      status: BookingStatus.cancelled,
    );
    s.bookings.add(again);
    expect(of(s, 'z5a').due(s.now), isTrue);
    expect(of(s, 'z5a').next, isNull);
    again.status = BookingStatus.confirmed;
    expect(of(s, 'z5a').due(s.now), isFalse);
    expect(of(s, 'z5a').next, again);
  });

  testWidgets('everyone is listed once, under what matters most', (t) async {
    for (final id in ['d1', 'd2']) {
      final s = fresh()..enterProvider(id);
      final all = seenBy(s);
      expect(all, isNotEmpty);
      await show(t, s, '/p/patients', const Size(390, 5000));
      expect(find.byType(Item), findsNWidgets(all.length));
      for (final x in all) {
        expect(find.widgetWithText(Item, x.name), findsWidgets);
      }
      await end(t);
    }
  });

  testWidgets('search finds a name, a parent, or says nobody', (t) async {
    final s = fresh()..enterProvider('d2');
    await show(t, s, '/p/patients');
    final box = find.byType(EditableText);
    await t.enterText(box, 'zoya');
    await t.pumpAndSettle();
    expect(find.text('1 found'), findsOneWidget);
    expect(find.widgetWithText(Item, 'Zara'), findsOneWidget);
    await t.enterText(box, 'nobody here');
    await t.pumpAndSettle();
    expect(find.text('Nobody found'), findsOneWidget);
    await t.tap(find.text('Clear the search'));
    await t.pumpAndSettle();
    expect(find.text('Coming up'), findsOneWidget);
    await end(t);
  });

  testWidgets('health details show only while they are shared', (t) async {
    final s = fresh()..enterProvider('d1');
    expect(sharedUntil(s, 'm1'), isNotNull);
    await show(t, s, '/p/patients');
    expect(find.textContaining('25 weeks pregnant'), findsOneWidget);
    await show(t, s, '/p/patient/m1');
    expect(find.text('Allergic to Penicillin'), findsOneWidget);
    expect(find.textContaining('The family shares this'), findsOneWidget);
    s.grants.clear();
    await show(t, s, '/p/patients');
    expect(find.textContaining('weeks pregnant'), findsNothing);
    await show(t, s, '/p/patient/m1');
    expect(find.textContaining('Allergic'), findsNothing);
    expect(find.textContaining('weeks pregnant'), findsNothing);
    expect(find.text('Next visit'), findsOneWidget);
    await end(t);
  });

  testWidgets('a reminder is written, and sent only by the doctor', (t) async {
    final s = fresh()..enterProvider('d1');
    final was = s.thread('z5', 'd1').length;
    await show(t, s, '/p/patient/z5a');
    await t.tap(find.text('Remind the family'));
    await t.pumpAndSettle();
    expect(find.textContaining('You are due back with us'), findsOneWidget);
    expect(s.thread('z5', 'd1').length, was);
    await end(t);
  });

  testWidgets('someone never booked here has no page', (t) async {
    final s = fresh()..enterProvider('d1');
    expect(seenBy(s).any((x) => x.member.id == 'm4'), isFalse);
    await show(t, s, '/p/patient/m4');
    expect(find.text('Records'), findsNothing);
    expect(find.text('Visits with you'), findsNothing);
    await end(t);
  });
}
