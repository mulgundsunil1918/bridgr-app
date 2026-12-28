import 'package:bridgr/domain/fertility.dart';
import 'package:bridgr/domain/lessons.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/design/kit.dart';
import 'package:bridgr/family/also.dart';
import 'package:bridgr/family/babies.dart';
import 'package:bridgr/family/visits.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// Asha at 11:59 pm and Dev two minutes later, on the next day.
(Store, Member, Member) midnight() {
  final s = fresh()..enterFamily('f1');
  final mum = s.family.mother!..edd = addDays(day(s.now), 40);
  final eve = addDays(day(s.now), -10);
  final b = s.recordBirths(
    mum,
    on: eve,
    babies: [
      const Newborn(name: 'Asha', sex: Sex.girl, kg: 2.4, at: 23 * 60 + 59),
      Newborn(name: 'Dev', sex: Sex.boy, on: addDays(eve, 1), at: 1),
    ],
  );
  return (s, b[0], b[1]);
}

void main() {
  setUpAll(fonts);

  Future<void> show(WidgetTester t, Store s, String at) async {
    t.view
      ..physicalSize = const Size(390, 1600)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(f);
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  }

  test('twins born either side of midnight keep their own birthdays', () {
    final (s, a, b) = midnight();
    expect(daysBetween(a.dob!, b.dob!), 1);
    expect(s.bornWith(a), [b]);
    expect(s.bornWith(b), [a]);
    expect(s.family.mother!.birthDate, b.dob);
    // One day more in the womb, and a plan that starts one day later.
    expect(
      (a.pretermWeeks! * 7 + a.pretermDays) + 1,
      b.pretermWeeks! * 7 + b.pretermDays,
    );
    final x = s.planFor(a).firstWhere((i) => i.id.startsWith('v.')),
        y = s.planFor(b).firstWhere((i) => i.id == x.id);
    expect(daysBetween(x.from, y.from), 1);
    final again = Member.of(b.toJson());
    expect(again.bornAt, 1);
    expect(again.birthId, a.birthId);
    // An older child is not a twin.
    expect(s.bornWith(s.family.children.last), isNot(contains(a)));
  });

  test('a baby born a day later may no longer count as early', () {
    expect(earlyBy(36, 6, 0), (36, 6));
    expect(earlyBy(36, 6, 1), isNull);
    expect(earlyBy(33, 6, 1), (34, 0));
    expect(earlyBy(null, 0, 1), isNull);
  });

  testWidgets('a time after midnight offers the next day', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/add?who=twins');
    final f = t.widget<BabiesFields>(find.byType(BabiesFields));
    final eve = addDays(day(s.now), -3);
    f.babies
      ..date = eve
      ..list[0].at = 23 * 60 + 59
      ..list[1].at = 1;
    f.onChange();
    await t.pump();
    expect(f.babies.pastMidnight(1), isTrue);
    await tap(t, find.textContaining('Yes, born on'));
    expect(daysBetween(eve, f.babies.dayOf(1)!), 1);
    expect(find.textContaining('Yes, born on'), findsNothing);
    f.babies.list[0].name.text = 'Asha';
    f.babies.list[1].name.text = 'Dev';
    f.onChange();
    await t.pump();
    await tap(t, find.text('Save'));
    final kids = s.family.children.where((m) => m.birthId != null).toList();
    expect(kids.map((m) => m.name), ['Asha', 'Dev']);
    expect(daysBetween(kids[0].dob!, kids[1].dob!), 1);
    await end(t);
  });

  testWidgets('one tick writes the diary for both', (t) async {
    final (s, a, b) = midnight();
    await show(t, s, '/f/diary/${a.id}');
    int of(Member m) => s.diary.where((e) => e.memberId == m.id).length;
    await tap(t, find.text('Wet'));
    expect((of(a), of(b)), (1, 0));
    await tap(t, find.text('Also for Dev'));
    await tap(t, find.text('Left'));
    expect((of(a), of(b)), (2, 1));
    expect(s.diary.last.detail, 'Right');
    await tap(t, find.text('Stop'));
    expect(
      s.diary.where((e) => e.kind == DiaryKind.feed && e.end == null),
      isEmpty,
    );
    expect(AlsoBar.of(s, a, 'diary'), [b]);
    await end(t);
  });

  testWidgets('a hospital visit goes to the records and the road', (t) async {
    final (s, a, b) = midnight();
    await show(t, s, '/f/visits/${a.id}');
    await tap(t, find.text('Add a hospital visit'));
    await tap(t, find.text('Admitted'));
    expect(find.text('Went home on'), findsOneWidget);
    await t.enterText(find.byType(EditableText).first, 'Jaundice');
    final next = t.widget<DateField>(find.byKey(const ValueKey('visit.next')));
    next.onPick(addDays(day(s.now), 7));
    await t.pump();
    await tap(t, find.text('Also for Dev'));
    await tap(t, find.text('Save'));
    expect(visitsOf(s, a).single.title, 'Jaundice');
    expect(visitsOf(s, b).single.kind, 'Admitted');
    final r = HealthRecord.of(visitsOf(s, a).single.toJson());
    expect(r.again, addDays(day(s.now), 7));
    expect(followUps(s, a), hasLength(1));
    s.memberId = a.id;
    await show(t, s, '/f/journey');
    expect(find.text('Jaundice'), findsWidgets);
    expect(find.text('Follow-up: Jaundice'), findsWidgets);
    // Going back closes the follow-up.
    s.records.add(
      HealthRecord(
        id: 'zz',
        memberId: a.id,
        type: RecordType.hospital,
        title: 'Seen again',
        date: addDays(day(s.now), 5),
      ),
    );
    expect(followUps(s, a), isEmpty);
    await end(t);
  });

  test('when to see a doctor about a baby that is taking time', () {
    expect(fertilityTurn(months: 3, age: 30), FertilityTurn.wait);
    expect(fertilityTurn(months: 10, age: 30), FertilityTurn.soon);
    expect(fertilityTurn(months: 12, age: 30), FertilityTurn.now);
    expect(fertilityTurn(months: 6, age: 36), FertilityTurn.now);
    expect(fertilityTurn(months: 0, age: 41), FertilityTurn.now);
    expect(fertilityTurn(months: 0, age: 25, reason: true), FertilityTurn.now);
    expect(semenLow({'volume': 1.4, 'count': 15}), ['Sperm in each mL']);
    expect(semenLow({'volume': 2, 'count': 40, 'motile': 42}), isEmpty);
  });

  testWidgets('the infertility page answers, and remembers ticks', (t) async {
    final s = fresh()..enterFamily('f3');
    await show(t, s, '/f/fertility');
    await tap(t, find.text('Yes, at least one'));
    expect(find.text('It is time to see a doctor'), findsOneWidget);
    await tap(t, find.text('Semen test'));
    expect(s.picks.keys.where((k) => k.startsWith('fert.')), hasLength(1));
    expect(lessons.where((l) => l.stage == 'fertility').length, 23);
    await show(t, s, '/f/semen');
    await t.enterText(find.byType(EditableText).at(1), '10');
    await t.pump();
    expect(find.textContaining('Below the usual'), findsOneWidget);
    await t.tap(find.text('The report says no sperm seen'));
    await t.pump();
    expect(find.text('No sperm were seen'), findsOneWidget);
    await end(t);
  });

  test('pregnancy, women and children each have their own colour', () {
    for (final p in [Palette.day, Palette.dusk]) {
      final x = {
        for (final n in [ToneName.child, ToneName.mother, ToneName.cycle])
          p.tone(n).solid,
      };
      expect(x, hasLength(3));
    }
    expect(Palette.day.tone(ToneName.cycle).solid, const Color(0xFF6C244C));
  });
}
