import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/memory.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

void main() {
  setUpAll(fonts);

  Future<void> show(WidgetTester t, Store s) async {
    t.view
      ..physicalSize = const Size(390, 3200)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: '/f/today', key: UniqueKey()));
    await t.pump(const Duration(seconds: 1));
  }

  Store newborn() {
    final s = fresh()..enterFamily('f1');
    final mum = s.family.mother!..edd = addDays(day(s.now), 40);
    final b = s.recordBirths(
      mum,
      on: addDays(day(s.now), -9),
      babies: [const Newborn(name: 'Dev', sex: Sex.boy, kg: 2.9)],
    );
    return s..memberId = b.single.id;
  }

  testWidgets('the picture and the list name the same next thing', (t) async {
    await show(t, newborn());
    expect(find.text('Birth vaccines: overdue'), findsOneWidget);
    expect(find.text('Birth vaccines'), findsWidgets);
  });

  testWidgets('the road never calls a finished visit the next step', (t) async {
    final s = fresh()..enterFamily('f1');
    s.memberId = s.family.children.first.id;
    await show(t, s);
    expect(find.text('Open the roadmap'), findsOneWidget);
    expect(find.text('Vaccination visit'), findsNothing);
  });

  testWidgets('a step months away is not in the list to do', (t) async {
    final s = fresh()..enterFamily('f1');
    final m = s.family.children.first;
    s.memberId = m.id;
    // Everything opened so far is ticked, so only later steps are left.
    for (final i in s.planFor(m)) {
      if (i.isOpen && !i.from.isAfter(addDays(day(s.now), 30))) {
        s.setDone(m, i.id, day(s.now));
      }
    }
    await show(t, s);
    expect(find.text('Mark as done'), findsNothing);
    // On the list and on the road, five days ahead.
    expect(find.text('Follow-up: Fever and cough'), findsNWidgets(2));
  });

  test('a memory from the first day reads as a sentence', () {
    final s = newborn(), m = s.member;
    Keep on(DateTime at) =>
        Keep('k', 'f1', m.id, KeepKind.values.first, 'x', at);
    expect(whenOf(m, on(m.dob!)), 'The day of birth');
    expect(whenOf(m, on(addDays(m.dob!, 3))), 'At 3 days');
  });
}
