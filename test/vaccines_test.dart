import 'package:bridgr/domain/care_plan.dart';
import 'package:bridgr/domain/lessons.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/places.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/domain/vaccines.dart';
import 'package:bridgr/design/kit.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

Member kid(DateTime dob, {Sex sex = Sex.girl, Set<String>? extras}) => Member(
  id: 'k',
  name: 'K',
  role: MemberRole.child,
  dob: dob,
  sex: sex,
  extras: extras,
);

void main() {
  group('the vaccine lists', () {
    List<PlanItem> plan(bool gov, {Sex sex = Sex.girl, Set<String>? extras}) =>
        CarePlan.forMember(
          kid(DateTime(2026, 1, 1), sex: sex, extras: extras),
          government: gov,
        );

    test('flu comes twice in the first year, then every year to 5', () {
      final flu = plan(false).where((i) => i.title.contains('lu vaccine'));
      expect(flu.length, 6);
      final yearly = flu.where((i) => i.id.startsWith('v.flu')).toList();
      for (var i = 1; i < yearly.length; i++) {
        final gap = daysBetween(yearly[i - 1].from, yearly[i].from);
        expect(gap, inInclusiveRange(360, 370));
      }
    });

    test('the government list has every line', () {
      final all = plan(true, extras: {'je'});
      final ids = {for (final i in all) i.id};
      expect(
        ids,
        containsAll([
          'v.birth', 'v.6w', 'v.10w', 'v.14w', 'v.9m', 'v.16m', 'v.5y', //
          'v.10y', 'v.16y', 'v.hpv', 'v.je1', 'v.je2',
          for (var i = 3; i <= 9; i++) 'c.vita$i',
        ]),
      );
      final text = all.map((i) => '${i.title} ${i.why}').join(' ');
      for (final x in [
        'BCG', 'OPV', 'Hepatitis B', 'Pentavalent', 'Rotavirus', 'PCV', //
        'fIPV', 'MR', 'DPT', 'Td', 'HPV', 'itamin A',
      ]) {
        expect(text, contains(x), reason: x);
      }
    });

    test('the government gives HPV to girls, the IAP to boys as well', () {
      bool hpv(bool gov, Sex x) =>
          plan(gov, sex: x).any((i) => i.id.startsWith('v.hpv'));
      expect(hpv(true, Sex.girl), isTrue);
      expect(hpv(true, Sex.boy), isFalse);
      expect(hpv(false, Sex.girl), isTrue);
      expect(hpv(false, Sex.boy), isTrue);
    });

    test('JE and meningococcal join only when switched on', () {
      expect(plan(false).any((i) => i.id.startsWith('v.mcv')), isFalse);
      final on = {
        for (final i in plan(false, extras: {'mcv', 'je'})) i.id,
      };
      expect(on, containsAll(['v.mcv1', 'v.mcv2', 'v.je1', 'v.je2']));
    });

    test('skipping is kept apart from done, and can be undone', () {
      final s = fresh()..enterFamily('f1');
      final m = s.family.children.first;
      final i = s.planFor(m).firstWhere((i) => i.isOpen);
      PlanItem now() => s.planFor(m).firstWhere((x) => x.id == i.id);
      s.setSkipped(m, i.id, true);
      expect(now().stateAt(s.now), PlanState.skipped);
      expect(now().doneOn, isNull);
      expect(CarePlan.risk(i), isNotEmpty);
      s.setDone(m, i.id, s.now);
      expect(now().stateAt(s.now), PlanState.done);
      s.setDone(m, i.id, null);
      expect(now().isOpen, isTrue);
    });
  });

  group('a page about each vaccine', () {
    test('is complete and names its sources', () {
      expect({for (final v in vaccineInfo) v.id}.length, vaccineInfo.length);
      for (final v in vaccineInfo) {
        for (final x in [v.why, v.where, v.expect, v.fever, v.safe, v.wait]) {
          expect(x.trim(), isNotEmpty, reason: v.id);
        }
        expect(v.sources, isNotEmpty, reason: v.id);
        for (final k in v.sources) {
          expect(refs, contains(k), reason: v.id);
        }
        // A price needs a place it came from; no price needs a reason.
        if (v.brands.isEmpty) {
          expect(v.cost, isNotEmpty, reason: v.id);
        } else {
          expect(v.sources.any((k) => k.startsWith('price')), isTrue);
          for (final b in v.brands) {
            expect(b.low, inInclusiveRange(10, b.high), reason: b.name);
          }
        }
      }
    });

    test('exists for every vaccine in every plan', () {
      for (final gov in [true, false]) {
        for (final sex in [Sex.girl, Sex.boy]) {
          final p = CarePlan.forMember(
            kid(
              DateTime(2026),
              sex: sex,
              extras: {for (final x in extraVaccines) x.id},
            ),
            government: gov,
          );
          for (final i in p.where((i) => i.id.startsWith('v.'))) {
            expect(vaccinesIn(i, government: gov), isNotEmpty, reason: i.id);
          }
        }
      }
      for (final x in extraVaccines) {
        expect(vaccineOf(x.id), isNotNull, reason: x.id);
      }
    });
  });

  group('paracetamol', () {
    test('is 15 mg for each kg, in the right millilitres', () {
      ({int mg, double ml})? d(double kg, Strength s) =>
          Paracetamol.dose(kg, s);
      // 6 kg is 90 mg.
      expect(d(6, Strength.drops), (mg: 90, ml: .9));
      expect(d(6, Strength.syrup120), (mg: 84, ml: 3.5));
      expect(d(6, Strength.syrup125), (mg: 88, ml: 3.5));
      expect(d(6, Strength.syrup250), (mg: 90, ml: 1.8));
      // 10 kg is 150 mg.
      expect(d(10, Strength.drops), (mg: 150, ml: 1.5));
      expect(d(10, Strength.syrup125), (mg: 150, ml: 6.0));
      expect(d(10, Strength.syrup250), (mg: 150, ml: 3.0));
    });

    test('never goes over 15 mg a kg or 500 mg, nor under 10', () {
      for (final s in Strength.values) {
        for (var g = 2000; g <= 60000; g += 50) {
          final kg = g / 1000, d = Paracetamol.dose(kg, s)!;
          final mg = d.ml * s.mg / s.ml;
          expect(mg, lessThanOrEqualTo(kg * 15 + 1e-6), reason: '$kg $s');
          expect(mg, lessThanOrEqualTo(500 + 1e-6));
          if (kg <= 33) {
            expect(mg, greaterThanOrEqualTo(kg * 10), reason: '$kg $s');
          }
        }
      }
    });

    test('has no answer below 2 kg or above 60', () {
      expect(Paracetamol.dose(1.99, Strength.drops), isNull);
      expect(Paracetamol.dose(61, Strength.drops), isNull);
      expect(Paracetamol.dose(double.nan, Strength.drops), isNull);
    });

    test('waits 4 hours, and stops at 4 doses in a day', () {
      DateTime ago(int minutes) => noon.subtract(Duration(minutes: minutes));
      expect(Paracetamol.hold([], noon), isNull);
      expect(Paracetamol.hold([ago(239)], noon), contains('4 hours'));
      expect(Paracetamol.hold([ago(240)], noon), isNull);
      expect(Paracetamol.hold([ago(300), ago(600), ago(900)], noon), isNull);
      expect(
        Paracetamol.hold([ago(300), ago(600), ago(900), ago(1400)], noon),
        contains('Four doses'),
      );
      expect(
        Paracetamol.hold([ago(300), ago(600), ago(900), ago(1441)], noon),
        isNull,
      );
    });

    test('knows its other names', () {
      for (final x in ['Calpol 5 ml', 'crocin drops', 'Dolo 250', 'P-250']) {
        expect(Paracetamol.isIn(x), isTrue, reason: x);
      }
      expect(Paracetamol.isIn('Iron syrup'), isFalse);
      expect(Paracetamol.isIn('Zinc 20'), isFalse);
    });

    Future<Store> open(WidgetTester t, int daysOld, {double? kg}) async {
      t.view
        ..physicalSize = const Size(390, 1600)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final s = fresh()..enterFamily('f1');
      final m = s.family.children.first
        ..dob = addDays(s.now, -daysOld)
        ..pretermWeeks = null;
      s.measures.removeWhere((x) => x.memberId == m.id);
      if (kg != null) {
        s.measures.add(Measure(m.id, 'weight', day(s.now), kg));
      }
      s.memberId = m.id;
      await t.pumpWidget(BridgrApp(s, at: '/f/calc/fever', key: UniqueKey()));
      await t.pump(const Duration(milliseconds: 500));
      return s;
    }

    Future<void> tap(WidgetTester t, String x) async {
      await t.ensureVisible(find.text(x));
      await t.tap(find.text(x));
      await t.pump(const Duration(milliseconds: 500));
    }

    Future<void> close(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    }

    testWidgets('no dose for a baby under 6 weeks', (t) async {
      await open(t, 30, kg: 4);
      expect(find.text('Call your doctor now'), findsOneWidget);
      expect(find.text(Strength.drops.label), findsNothing);
      expect(find.textContaining(' ml'), findsNothing);
      await close(t);
    });

    testWidgets('under 3 months the doctor comes first', (t) async {
      await open(t, 60, kg: 5);
      await tap(t, Strength.drops.label);
      expect(find.text('0.7 ml'), findsOneWidget);
      expect(find.textContaining('Under 3 months: call'), findsOneWidget);
      await close(t);
    });

    testWidgets('a slip in the weight is asked again', (t) async {
      await open(t, 300);
      await t.enterText(find.byType(EditableText), '85');
      await t.pump();
      await tap(t, Strength.drops.label);
      expect(find.byType(Btn), findsOneWidget); // Only the doctor button.
      await t.enterText(find.byType(EditableText), '28');
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('28 kg?'), findsOneWidget);
      expect(find.text('4.2 ml'), findsNothing);
      await t.enterText(find.byType(EditableText), '8.5');
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('1.2 ml'), findsOneWidget);
      await close(t);
    });

    testWidgets('writing a dose down stops the next one', (t) async {
      final s = await open(t, 300, kg: 8.5);
      await tap(t, Strength.syrup125.label);
      expect(find.text('5 ml'), findsOneWidget);
      await tap(t, 'Given now, write it down');
      expect(
        s.keeps.where((k) => k.kind == KeepKind.medicine).single.text,
        startsWith('Paracetamol, 5 ml'),
      );
      expect(find.text('Wait'), findsOneWidget);
      expect(find.text('5 ml'), findsNothing);
      await close(t);
    });
  });

  group('places', () {
    test('every state and union territory, each with a city', () {
      expect(places.length, 36);
      for (final e in places.entries) {
        expect(e.value, isNotEmpty, reason: e.key);
        expect(e.value.toSet().length, e.value.length, reason: e.key);
      }
    });
    test('a city is found by an old name, or any part', () {
      expect(findPlaces('bangalore').first.city, 'Bengaluru');
      expect(findPlaces('nagp').first, (city: 'Nagpur', state: 'Maharashtra'));
      expect(stateOf('Mangaluru'), 'Karnataka');
      expect(tidyPlace('mangalore', 'Karnataka'), 'Mangaluru');
      // Two towns with one name are two places.
      expect(
        sameCity('Aurangabad', 'Bihar', 'Aurangabad', 'Maharashtra'),
        isFalse,
      );
    });
    test('most towns are listed, each with the big city nearest to it', () {
      final all = places.values.fold(0, (a, b) => a + b.length);
      expect(all, greaterThan(6000));
      for (final (town, state, city) in [
        ('Medchal', 'Telangana', 'Hyderabad'),
        ('Sullia', 'Karnataka', 'Mangaluru'),
        ('Kavali', 'Andhra Pradesh', 'Nellore'),
        ('Baramati', 'Maharashtra', 'Pune'),
      ]) {
        expect(places[state], contains(town));
        expect(nearestCity(town, state)?.city, city, reason: town);
      }
      // Every big city named is itself listed, in the state it is said to be.
      for (final e in places.entries) {
        expect(bigCities(e.key), isNotEmpty, reason: e.key);
        for (final x in e.value) {
          if (nearestCity(x, e.key) case final n?) {
            expect(places[n.state], contains(n.city), reason: '$x, ${e.key}');
          }
        }
      }
    });
    test('someone in a small town also sees who works in the big city', () {
      final s = fresh()..enterFamily('f1');
      final city = s.search(city: 'Mangaluru', state: 'Karnataka');
      final here = {
        for (final p in city)
          if (Store.inPlace(p, 'Mangaluru', 'Karnataka')) p.id,
      };
      for (final home in [
        'Sullia',
        'Near Mangaluru',
        'Kolti, near Mangaluru',
      ]) {
        final list = s.search(city: home, state: 'Karnataka');
        expect({for (final p in list) p.id}.containsAll(here), isTrue);
        // They come before anyone who can only be met by video.
        expect(
          here.contains(list.first.id) || list.first.city == home,
          isTrue,
          reason: home,
        );
      }
    });
    test('far away providers show only if they see people by video', () {
      final s = fresh()..enterFamily('f1');
      final near = s.search(city: 'Mangaluru', state: 'Karnataka');
      final far = s.search(city: 'Shillong', state: 'Meghalaya');
      expect(near, isNotEmpty);
      expect(far.every((p) => p.modes.contains(Mode.video)), isTrue);
      expect(Store.inPlace(near.first, 'Mangaluru', 'Karnataka'), isTrue);
    });
  });
}
