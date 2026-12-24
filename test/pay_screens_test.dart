// The payment and reminder screens, tapped the way people would.
import 'package:bridgr/main.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/pay.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

void main() {
  late Store s;
  setUp(() => s = fresh()..enterFamily('f1'));

  Future<void> open(WidgetTester t, String at) async {
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: ValueKey('$at${s.role}')));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester t, String text) async {
    final f = find.text(text);
    await t.ensureVisible(f.first);
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(f.first);
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }

  Future<void> flip(WidgetTester t) async {
    final sw = find.byType(Switch).first;
    await t.ensureVisible(sw);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(sw);
    await t.pump(const Duration(seconds: 1));
  }

  // First, because the phone is asked only once per run.
  testWidgets('a phone that blocks reminders says so', (t) async {
    await open(t, '/f/reminders');
    final n = s.nudging.length;
    await flip(t);
    expect(s.nudging.length, n);
    expect(find.textContaining('Your phone is blocking'), findsOneWidget);
    await close(t);
  });

  testWidgets('a family pays, the doctor confirms', (t) async {
    final b = await t.runAsync(
      () => bookFirst(s, 'd1', pay: PayWith.atVisit, from: 2),
    );
    await open(t, '/f/booking/${b!.id}');
    expect(find.textContaining('by UPI'), findsNothing);
    await close(t);

    s.accept(b);
    await open(t, '/f/booking/${b.id}');
    await tap(t, 'Pay ₹${b.total} by UPI');
    expect(find.byType(QrPicture), findsOneWidget);
    expect(find.textContaining('Nothing can be paid with it'), findsOneWidget);
    expect(find.text('Open my UPI app'), findsNothing);
    await tap(t, 'Pretend I have paid');
    expect(b.told, isTrue);
    expect(b.paid, isFalse);
    expect(find.text('Pay ₹${b.total} by UPI'), findsNothing);
    await close(t);

    s.enterProvider('d1');
    await open(t, '/p/booking/${b.id}');
    await tap(t, 'It has not arrived');
    expect(b.told, isFalse);
    await close(t);
    s.enterFamily('f1');
    s.sayPaid(b);
    s.enterProvider('d1');
    await open(t, '/p/booking/${b.id}');
    await tap(t, 'Money received');
    expect(b.paid, isTrue);
    expect(find.text('Money received'), findsNothing);
    await close(t);
  });

  testWidgets('a wrong UPI ID is pointed out', (t) async {
    s.enterProvider('d1');
    await open(t, '/p/profile');
    final box = find.widgetWithText(TextField, 'name@bank');
    await t.ensureVisible(box);
    await t.enterText(box, 'not an id');
    await t.pump();
    expect(find.text('It should look like name@bank'), findsOneWidget);
    await t.enterText(box, 'asha.k@okbank');
    await t.pump();
    expect(find.text('It should look like name@bank'), findsNothing);
    await close(t);
  });

  test('the payment link carries the right person and amount', () async {
    final b = await bookFirst(s, 'd1', pay: PayWith.atVisit, from: 2);
    final p = s.provider('d1')!..upi = 'asha.k@okbank';
    final q = upiLink(p, b);
    expect(q.scheme, 'upi');
    expect(q.queryParameters['pa'], 'asha.k@okbank');
    expect(q.queryParameters['pn'], p.name);
    expect(q.queryParameters['am'], '${b.total}.00');
    expect(q.queryParameters['cu'], 'INR');
  });

  testWidgets('a reminder switch is kept', (t) async {
    // Where nothing can ring, the choice is still kept.
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    await open(t, '/f/reminders');
    final n = s.nudging.length;
    await flip(t);
    expect(s.nudging.length, n + 1);
    await flip(t);
    expect(s.nudging.length, n);
    await close(t);
    debugDefaultTargetPlatformOverride = null;
  });
}
