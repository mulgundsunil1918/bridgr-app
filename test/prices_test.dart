import 'package:bridgr/domain/care_plan.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/prices.dart';
import 'package:bridgr/domain/vaccines.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

final now = DateTime(2026, 12, 25);
Member kid(int months, {Sex sex = Sex.girl, Map<String, DateTime>? done}) =>
    Member(
      id: 'k',
      name: 'K',
      role: MemberRole.child,
      dob: DateTime(now.year, now.month - months, now.day),
      sex: sex,
      extras: {for (final x in extraVaccines) x.id},
      done: done,
    );
PricePlan plan(
  Member m, {
  bool gov = false,
  Map<String, String> pick = const {},
  int fee = 0,
  int babies = 1,
}) =>
    PricePlan(m, now, government: gov, chosen: pick, fee: fee, babies: babies);

void main() {
  test('rupees are written the Indian way', () {
    expect(thousands(640), '640');
    expect(thousands(10850), '10,850');
    expect(thousands(123456), '1,23,456');
    expect(thousands(12345678), '1,23,45,678');
    expect(rupees(2190, 2190), 'about ₹2,190');
    expect(rupees(3800, 4180), '₹3,800 to ₹4,180');
  });

  test('every private vaccine on the plan has a price', () {
    for (final sex in Sex.values) {
      for (final i in CarePlan.forMember(kid(0, sex: sex), government: false)) {
        if (!i.id.startsWith('v.')) continue;
        final p = plan(kid(0, sex: sex));
        final v = p.coming.where((v) => v.item.id == i.id);
        expect(v, hasLength(1), reason: i.id);
        expect(v.first.cost.$1, greaterThan(0), reason: i.id);
      }
    }
    for (final s in shots) {
      expect(s.optionsFor(Sex.girl), isNotEmpty, reason: s.id);
      expect(vaccineOf(s.about!), isNotNull, reason: s.id);
    }
  });

  test('a picked brand sets the price, and its number of doses', () {
    final all = {for (final s in shots) s.id: s.optionsFor(Sex.girl).last.name};
    final p = plan(kid(0), pick: {...all, 'rota': 'Rotarix'});
    PriceVisit at(PricePlan p, String id) =>
        p.coming.firstWhere((v) => v.item.id == id);
    // Hexaxim, Rotarix and Prevenar 20, then no third rotavirus dose.
    expect(at(p, 'v.6w').cost, (4190 + 1770 + 5560, 4330 + 1770 + 5560));
    expect(at(p, 'v.14w').cost, (4190 + 5560, 4330 + 5560));
    // Brand by brand, the total is the sum of the visits.
    expect(
      p.total(p.coming),
      p.coming.fold((0, 0), (a, v) => (a.$1 + v.cost.$1, a.$2 + v.cost.$2)),
    );
    final live = plan(kid(0), pick: {'hepa': 'Biovac-A'});
    expect(live.left(shotOf('hepa')), (1, 1));
    expect(plan(kid(0)).left(shotOf('hepa')), (1, 2));
  });

  test('with no brand picked, any choice falls inside the range', () {
    final open = plan(kid(0));
    final (low, high) = open.total(open.coming);
    for (final first in [true, false]) {
      final p = plan(
        kid(0),
        pick: {
          for (final s in shots)
            s.id: first
                ? s.optionsFor(Sex.girl).first.name
                : s.optionsFor(Sex.girl).last.name,
        },
      );
      final t = p.total(p.coming);
      expect(t.$1, greaterThanOrEqualTo(low));
      expect(t.$2, lessThanOrEqualTo(high));
    }
  });

  test('the clinic’s fee and twins are counted', () {
    final a = plan(kid(0)), b = plan(kid(0), fee: 300, babies: 2);
    expect(
      b.total(b.coming).$1,
      2 * (a.total(a.coming).$1 + 300 * a.coming.length),
    );
  });

  test('given, late and out-of-date doses stay out of the total', () {
    final given = plan(kid(0, done: {'v.birth': now}));
    expect(given.coming.any((v) => v.item.id == 'v.birth'), isFalse);
    final late = plan(kid(24));
    expect(late.missed, isNotEmpty);
    for (final v in late.missed) {
      expect(v.item.to.isBefore(now), isTrue);
      expect(v.item.id.startsWith('v.flu'), isFalse);
      expect(v.shots.map((s) => s.id), isNot(contains('rota')));
      expect(late.coming.contains(v), isFalse);
    }
  });

  test('HPV follows age and sex', () {
    int doses(int months, Sex sex) => plan(
      kid(months, sex: sex),
      pick: {'hpv': 'Cervavac'},
    ).left(shotOf('hpv')).$1;
    expect(doses(120, Sex.girl), 1);
    expect(doses(120, Sex.boy), 2);
    expect(doses(180, Sex.girl), 3);
    expect(doses(180, Sex.boy), 3);
    expect(
      shotOf('hpv').optionsFor(Sex.boy).map((c) => c.name),
      isNot(contains('Gardasil')),
    );
  });

  test('government centres cost nothing; the rest is still counted', () {
    final p = plan(kid(0), gov: true);
    final centre = p.coming.where((v) => v.centre);
    expect(
      centre.map((v) => v.item.id),
      containsAll(['v.6w', 'v.9m', 'v.je1']),
    );
    expect(p.total(centre), (0, 0));
    expect(p.shotsIn(p.coming).map((s) => s.id).toSet(), {
      'flu',
      'tcv',
      'hepa',
      'var',
      'mcv',
      'ppsv',
      'cholera',
    });
  });

  testWidgets('a parent picks a brand and the choice is kept', (t) async {
    t.view
      ..physicalSize = const Size(412, 5200)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = fresh()..enterFamily('f1');
    await t.pumpWidget(BridgrApp(s, at: '/f/prices'));
    await t.pumpAndSettle();
    expect(find.text('Pick the brands'), findsOneWidget);
    await t.tap(find.text('Flu').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Fluarix'));
    await t.pumpAndSettle();
    expect(s.brands['flu'], 'Fluarix');
    expect(find.textContaining('Fluarix, '), findsWidgets);
    expect(s.toJson()['brands'], {'flu': 'Fluarix'});
    await t.tap(find.text('Clear'));
    await t.pumpAndSettle();
    expect(s.brands, isEmpty);
    await t.pump(const Duration(seconds: 6));
  });
}
