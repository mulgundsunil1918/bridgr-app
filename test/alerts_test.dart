import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/alerts.dart';
import 'package:bridgr/family/booking.dart';
import 'package:bridgr/family/chat.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

void main() {
  setUpAll(fonts);

  Future<void> settle(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
  }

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
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await settle(t);
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }

  /// The titles under a heading, in order.
  List<String> under(WidgetTester t, String heading) => [
    for (final i in t.widgetList<Item>(
      find.descendant(
        of: find.byWidgetPredicate((w) => w is Section && w.title == heading),
        matching: find.byType(Item),
      ),
    ))
      i.title,
  ];

  testWidgets('new ones come first and stay there until the page is left', (
    t,
  ) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/alerts');
    expect(under(t, 'New'), ['You have a referral']);
    expect(under(t, 'Earlier'), ['Payment received', 'Booking confirmed']);
    expect(s.myAlerts.every((a) => a.read), isTrue);
    // One that arrives while the page is open joins them.
    s.change(() => s.tell('f:f1', 'Order shipped', 'A belt', '/f/order/y8'));
    await settle(t);
    expect(under(t, 'New'), ['Order shipped', 'You have a referral']);
    expect(s.myAlerts.every((a) => a.read), isTrue);
    await show(t, s, '/f/alerts');
    expect(under(t, 'New'), ['Nothing new']);
    await end(t);
  });

  testWidgets('clearing leaves the new ones and can be undone', (t) async {
    final s = fresh()..enterFamily('f1');
    final others = s.alerts.where((a) => a.to != 'f:f1').length;
    await show(t, s, '/f/alerts');
    await tap(t, find.text('Clear'));
    expect(s.myAlerts.map((a) => a.title), ['You have a referral']);
    expect(find.text('Earlier'), findsNothing);
    await tap(t, find.text('Undo'));
    expect(under(t, 'Earlier'), ['Payment received', 'Booking confirmed']);
    expect(s.alerts.where((a) => a.to != 'f:f1').length, others);
    await end(t);
  });

  testWidgets('a long list can be narrowed to one kind', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/alerts');
    expect(find.byType(Pick), findsNothing);
    s.change(() {
      s.tell('f:f1', 'Order shipped', 'A belt', '/f/order/y8');
      s.tell('f:f1', 'Your refund is agreed', '₹600', '/f/booking/k1');
    });
    await settle(t);
    await tap(t, find.widgetWithText(Pick, 'Money'));
    expect(under(t, 'New'), ['Your refund is agreed']);
    expect(under(t, 'Earlier'), ['Payment received']);
    // Only what is shown is cleared.
    await tap(t, find.text('Clear'));
    expect(s.myAlerts.any((a) => a.title == 'Payment received'), isFalse);
    expect(s.myAlerts.any((a) => a.title == 'Booking confirmed'), isTrue);
    await tap(t, find.widgetWithText(Pick, 'All'));
    expect(under(t, 'New').length, 3);
    await end(t);
  });

  testWidgets('an alert opens what it is about, messages open the inbox', (
    t,
  ) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/alerts');
    await tap(t, find.text('Booking confirmed'));
    expect(find.byType(BookingPage), findsOneWidget);
    await show(t, s, '/f/alerts');
    expect(find.text('1'), findsWidgets, reason: 'one unread message');
    await tap(t, find.text('Messages').first);
    expect(find.byType(MessagesPage), findsOneWidget);
    await end(t);
  });

  testWidgets('the team shares one list, so nobody clears it', (t) async {
    final s = fresh()..enterOps();
    s.change(
      () => s.alerts.add(
        Alert('ops', 'Older', 'x', '/o/verify', s.now, read: true),
      ),
    );
    await show(t, s, '/o/alerts');
    expect(find.byType(AlertsPage), findsOneWidget);
    expect(under(t, 'Earlier'), ['Older']);
    expect(find.text('Clear'), findsNothing);
    await end(t);
  });
}
