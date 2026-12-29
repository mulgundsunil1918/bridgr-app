import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/shared.dart';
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
    Size size = const Size(390, 2600),
  ]) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await t.pump(const Duration(seconds: 1));
  }

  Store kavya() => fresh()..enterFamily('f1');

  List<Provider> ask(Store s, String text) => s.search(text: text);

  test('a search knows the words families use', () {
    final s = kavya();
    for (final x in ['child doctor', 'pediatrician', 'Child Doctor']) {
      final who = ask(s, x);
      expect(who, isNotEmpty, reason: x);
      expect(
        who.every((p) => p.specialty == 'paediatrician'),
        isTrue,
        reason: '$x: ${who.map((p) => p.specialty).toSet()}',
      );
    }
    for (final x in ["women's doctor", 'women’s doctor', 'gynac']) {
      expect(ask(s, x).map((p) => p.specialty), contains('obgyn'), reason: x);
    }
    expect(ask(s, 'Ananya').map((p) => p.id), contains('d1'));
    expect(ask(s, 'nanya').map((p) => p.id), contains('d1'));
    expect(ask(s, 'zzz'), isEmpty);
  });

  test('the price is for what was asked', () {
    final s = kavya(), p = s.provider('d1')!;
    expect(Store.priceFor(p, null), p.fromPrice);
    expect(Store.priceFor(p, 'scan'), 1400);
    final list = s.search(need: 'scan', sort: 'price');
    final cost = list.map((p) => Store.priceFor(p, 'scan')).toList();
    expect(cost, [...cost]..sort());
  });

  testWidgets('a visit to the child doctor is for the child', (t) async {
    final s = kavya();
    await show(t, s, '/f/book/d2');
    expect(find.text('Share Aarav’s records'), findsOneWidget);
    expect(find.text('Kavya'), findsNothing);
    // And the pregnancy doctor’s is for her, whoever is on screen.
    s.memberId = s.family.children.first.id;
    await show(t, s, '/f/book/d1');
    expect(find.text('Share Kavya’s records'), findsOneWidget);
  });

  testWidgets('a step of the plan keeps the person it belongs to', (t) async {
    await show(t, kavya(), '/f/book/d2?plan=p.flu');
    expect(find.text('Share Kavya’s records'), findsOneWidget);
  });

  testWidgets('no test is ticked for you', (t) async {
    await show(t, kavya(), '/f/book/l1');
    expect(find.text('Choose a test'), findsOneWidget);
    await show(t, kavya(), '/f/book/l1?plan=p.ogtt');
    expect(find.text('Choose a time'), findsOneWidget);
    expect(find.text('₹250'), findsNWidgets(2));
  });

  testWidgets('looking for a scan opens the scan', (t) async {
    await show(t, kavya(), '/f/book/d1?need=scan');
    // Once in the list, once as the total.
    expect(find.text('₹1,400'), findsNWidgets(2));
  });

  testWidgets('Services says what is due and when the next visit is', (
    t,
  ) async {
    final s = kavya();
    await show(t, s, '/f/care');
    expect(find.text('Due for Kavya'), findsOneWidget);
    expect(find.text('Sugar test'), findsOneWidget);
    expect(find.textContaining('11:20'), findsOneWidget);
    expect(find.text('Nanny or manny'), findsOneWidget);
    // Nobody small at home, so childcare waits inside a fold.
    await show(t, fresh()..enterFamily('f3'), '/f/care');
    expect(find.text('Nanny or manny'), findsNothing);
  });

  testWidgets('the order of the list is chosen, not cycled', (t) async {
    await show(t, kavya(), '/f/find?need=paediatrician');
    await t.tap(find.text('Sort: soonest'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Lowest price'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Sort: lowest price'), findsOneWidget);
    final cost = t
        .widgetList<ProviderRow>(find.byType(ProviderRow))
        .where((r) => !r.away)
        .map((r) => Store.priceFor(r.p, r.need))
        .take(4)
        .toList();
    expect(cost, [...cost]..sort());
  });

  testWidgets('the shop suits the person', (t) async {
    await show(t, fresh()..enterFamily('f3'), '/f/shop');
    expect(find.text('Useful for Nisha now'), findsOneWidget);
    final useful = t.getTopLeft(find.text('Cloth period pads, 5')).dy;
    expect(useful, lessThan(t.getTopLeft(find.text('Mother care').last).dy));
    // A bundle once, not twice.
    await show(t, kavya(), '/f/shop');
    expect(find.text('Hospital bag'), findsOneWidget);
  });
}
