import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/book.dart';
import 'package:bridgr/family/memory.dart';
import 'package:bridgr/family/shared.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// The top of the overview, the album and the book made from it.
void main() {
  setUpAll(fonts);
  Future<void> show(WidgetTester t, Store s, String at, Size size) async {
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

  const phone = Size(390, 2600), desk = Size(1440, 1400);

  testWidgets('pages, search and people each have a row of their own', (
    t,
  ) async {
    final s = fresh()..enterFamily('f2');
    final diya = s.family.children.first;
    s.family.members.add(
      Member(id: 'dev', name: 'Dev', role: MemberRole.child, dob: diya.dob),
    );
    await show(t, s, '/f/today', phone);
    double y(Finder f) => t.getCenter(f.first).dy;
    double x(Finder f) => t.getCenter(f.first).dx;
    final people = find.byType(WhoRow);
    Finder who(String n) => find.descendant(of: people, matching: find.text(n));
    final search = y(find.text('What do you need?'));
    for (final p in ['Family', 'Messages', 'Alerts']) {
      // Waiting reminders add a number to the name: "Alerts, 3 new".
      expect(y(find.byTooltip(RegExp('^$p'))), lessThan(search), reason: p);
      expect(who(p), findsNothing);
    }
    expect(y(people), greaterThan(search));
    // The mother first, and the twins side by side.
    expect(x(who('Meera')), lessThan(x(who('Diya'))));
    expect(x(who('Diya')), lessThan(x(who('Dev'))));
    await t.tap(who('Dev'));
    await t.pumpAndSettle();
    expect(s.member.id, 'dev');
    expect(find.text('Dev is'), findsOneWidget);
    await end(t);

    // Nobody to choose between: no row.
    await show(t, fresh()..enterFamily('f3'), '/f/today', phone);
    expect(who('Nisha'), findsNothing);
    await end(t);
  });

  test('a memory belongs to a year of the child', () {
    final m = Member(
      id: 'a',
      name: 'Aarav',
      role: MemberRole.child,
      dob: DateTime(2024, 8, 6),
    );
    String on(int y, int mo, int d) => chapterOf(
      m,
      Keep('k', 'f1', 'a', KeepKind.moment, 'x', DateTime(y, mo, d)),
    );
    expect(on(2024, 8, 5), 'Before the birth');
    expect(on(2024, 8, 6), 'The first year');
    expect(on(2025, 8, 5), 'The first year');
    expect(on(2025, 8, 6), 'The second year');
    expect(on(2026, 8, 6), 'The third year');
    expect(on(2036, 8, 6), 'At 12 years');
  });

  testWidgets('the album offers only what is missing, and tells the story', (
    t,
  ) async {
    for (final size in [phone, desk]) {
      final s = fresh()..enterFamily('f1');
      await show(t, s, '/f/memories/m2', size);
      expect(find.text('Naming day'), findsOneWidget);
      // Kept already: in the story, and not offered again.
      expect(find.text('First steps'), findsOneWidget);
      expect(find.text('The second year'), findsOneWidget);
      expect(find.textContaining('Doctors never do'), findsOneWidget);
      await t.tap(find.text('Naming day'));
      await t.pumpAndSettle();
      expect(find.text('Add a memory'), findsWidgets);
      await t.tap(find.widgetWithText(Btn, 'Save').last);
      await t.pumpAndSettle();
      expect(
        memoriesOf(s, s.family.member('m2')!).map((k) => k.text),
        contains('Naming day'),
      );
      await end(t);
    }
  });

  testWidgets('the book is designed in three parts and remembers them', (
    t,
  ) async {
    final s = fresh()..enterFamily('f1');
    final m = s.family.member('m2')!;
    await show(t, s, '/f/memorybook/m2', desk);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f.first);
      await t.pumpAndSettle();
      await t.tap(f.first);
      await t.pumpAndSettle();
    }

    expect(find.text('Name on the cover'), findsWidgets);
    await tap(find.byTooltip('Next page'));
    expect(find.textContaining('Page 2 of'), findsOneWidget);
    await tap(find.widgetWithText(Pick, 'Pages'));
    expect(find.text('Colour'), findsNothing);
    await tap(find.widgetWithText(Pick, '1'));
    expect(planOf(s, m).each, 1);
    await tap(find.widgetWithText(Pick, 'Memories'));
    await tap(find.byType(Switch));
    expect(planOf(s, m).out.length, 1);
    await end(t);
  });
}
