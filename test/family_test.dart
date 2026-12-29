import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/people.dart';
import 'package:bridgr/family/today.dart';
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
    Size size = const Size(390, 1800),
  ]) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }

  /// The row on the page, not the name in the desktop menu.
  Finder row(String x) => find.widgetWithText(Item, x);

  testWidgets('everyone is on the page once, with what comes next', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/family');
    for (final m in s.family.members) {
      expect(row(m.name), findsOneWidget);
      expect(comingUp(s, m), isNotEmpty);
      expect(find.text(comingUp(s, m)), findsOneWidget);
    }
    expect(find.text('Mother'), findsOneWidget);
    expect(find.text('Child'), findsOneWidget);
    expect(find.text('Shown now'), findsOneWidget);
    await end(t);
  });

  testWidgets('nobody without a child is called a mother', (t) async {
    final s = fresh()..enterFamily('f3');
    await show(t, s, '/f/family');
    expect(find.text('Mother'), findsNothing);
    expect(find.text('Women’s health'), findsOneWidget);
    await end(t);
  });

  testWidgets('a person opens to their pages and can be moved', (t) async {
    final s = fresh()..enterFamily('f1');
    final list = s.family.members, aarav = list.firstWhere((m) => m.isChild);
    list.add(
      Member(
        id: 'k2',
        name: 'Tara',
        role: MemberRole.child,
        dob: DateTime(2020, 5, 1),
      ),
    );
    await show(t, s, '/f/family');
    await tap(t, row('Tara'));
    await tap(t, find.text('Move above Aarav'));
    expect(list.indexWhere((m) => m.id == 'k2'), lessThan(list.indexOf(aarav)));
    await tap(t, row('Tara'));
    expect(find.textContaining('Move above'), findsNothing);
    await tap(t, find.text('Show Tara now'));
    expect(s.member.id, 'k2');
    expect(find.byType(TodayPage), findsOneWidget);
    await end(t);
  });

  testWidgets('the last profile stays', (t) async {
    final s = fresh()..enterFamily('f3');
    expect(s.family.members, hasLength(1));
    await show(t, s, '/f/family');
    final name = s.family.members.single.name;
    await tap(t, row(name));
    expect(t.widget<Btn>(find.widgetWithText(Btn, 'Remove $name')).onTap, null);
    await end(t);
  });

  testWidgets('add someone asks who, and opens the right form', (t) async {
    for (final (what, tone) in [
      ('A child', ToneName.child),
      ('A pregnancy', ToneName.mother),
      ('A woman', ToneName.cycle),
    ]) {
      await show(t, fresh()..enterFamily('f1'), '/f/family');
      await tap(t, find.text('Add someone'));
      await tap(t, find.text(what));
      expect(find.byType(AddMemberPage), findsOneWidget);
      expect(t.widget<Screen>(find.byType(Screen).last).tone, tone);
      await end(t);
    }
  });

  testWidgets('a helper can be added, changed, removed and brought back', (
    t,
  ) async {
    final s = fresh()..enterFamily('f1');
    final list = s.family.caregivers, n = list.length;
    await show(t, s, '/f/family');
    await tap(t, row('Savitri'));
    expect(find.text('Call Savitri'), findsOneWidget);
    // What was written before the fixed choices is kept.
    expect(t.widget<Pick>(find.widgetWithText(Pick, 'Grandmother')).on, isTrue);
    await tap(t, find.byType(Switch));
    await tap(t, find.text('Save'));
    expect(list, hasLength(n));
    expect(list[1].name, 'Savitri');
    expect(list[1].canBook, isTrue);
    expect(list[1].phone, '98450 00003');

    await tap(t, row('Rohan'));
    await tap(t, find.text('Remove Rohan'));
    expect(list, hasLength(n - 1));
    await tap(t, find.text('Undo'));
    expect(list.first.name, 'Rohan');

    await tap(t, find.text('Add'));
    await tap(t, find.text('Save'));
    expect(find.text('Enter a name'), findsOneWidget);
    await t.enterText(find.byType(EditableText).first, 'Asha');
    await tap(t, find.text('Save'));
    expect(list.last.name, 'Asha');
    await end(t);
  });

  testWidgets('a reminder can be changed and keeps what was ticked', (t) async {
    final s = fresh()..enterFamily('f1');
    Reminder q2() => s.reminders.firstWhere((r) => r.id == 'q2');
    final ticked = {...q2().taken}, n = s.reminders.length;
    expect(ticked, isNotEmpty);
    await show(t, s, '/f/reminders');
    expect(find.text('1 of 2 done today'), findsOneWidget);
    await tap(t, find.byTooltip('Change Calcium, after breakfast'));
    await t.enterText(find.byType(EditableText).first, 'Calcium, after lunch');
    await tap(t, find.text('Save'));
    expect(q2().title, 'Calcium, after lunch');
    expect(q2().minutes, 9 * 60);
    expect(q2().taken, ticked);
    expect(s.reminders, hasLength(n));

    await tap(t, find.byTooltip('Change Calcium, after lunch'));
    await tap(t, find.text('Remove'));
    expect(s.reminders, hasLength(n - 1));
    await tap(t, find.text('Undo'));
    expect(q2().title, 'Calcium, after lunch');
    await end(t);
  });

  testWidgets('the old address of the profiles page still works', (t) async {
    await show(t, fresh()..enterFamily('f1'), '/f/profiles');
    expect(find.byType(FamilyPage), findsOneWidget);
    await end(t);
  });

  testWidgets('on a desktop the headings stand level', (t) async {
    await show(
      t,
      fresh()..enterFamily('f1'),
      '/f/family',
      const Size(1440, 900),
    );
    expect(
      t.getCenter(find.text('Mother')).dy,
      closeTo(t.getCenter(find.text('People who help')).dy, 1),
    );
    await end(t);
  });
}
