import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/domain/team.dart';
import 'package:bridgr/main.dart';
import 'package:bridgr/family/shared.dart';
import 'package:bridgr/ops/parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// The Bridgr team's own pages.
void main() {
  setUpAll(fonts);
  const phone = Size(390, 3000), desk = Size(1440, 1400);

  Future<void> show(WidgetTester t, Store s, String at, [Size? size]) async {
    t.view
      ..physicalSize = size ?? phone
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  }

  testWidgets('the overview counts what waits, and opens it', (t) async {
    final s = fresh()..enterOps();
    await show(t, s, '/o/overview');
    final row = find.widgetWithText(Item, 'Providers to check');
    expect(
      find.descendant(
        of: row,
        matching: find.text('${waiting(s, '/o/onboard')}'),
      ),
      findsOneWidget,
    );
    await tap(t, row);
    expect(find.text('Add someone to contact'), findsOneWidget);
    await end(t);
  });

  testWidgets('a past visit nobody closed is counted everywhere', (t) async {
    final s = fresh()..enterOps();
    final before = waiting(s, '/o/bookings');
    s.bookings.firstWhere((b) => b.status == BookingStatus.completed).status =
        BookingStatus.confirmed;
    expect(waiting(s, '/o/bookings'), before + 1);
    await show(t, s, '/o/overview');
    await tap(t, find.text('Past visits not closed'));
    expect(find.text('Needs you ${before + 1}'), findsOneWidget);
    await end(t);
  });

  testWidgets('appointments can be narrowed to one city, and back', (t) async {
    final s = fresh()..enterOps();
    for (final size in [phone, desk]) {
      await show(t, s, '/o/bookings', size);
      await tap(t, find.textContaining('Cancelled '));
      final all = find.byType(DateBlock).evaluate().length;
      final city = s.provider('d1')!.city;
      final there = s.bookings
          .where(
            (b) =>
                (b.status == BookingStatus.cancelled ||
                    b.status == BookingStatus.declined) &&
                s.provider(b.providerId)?.city == city,
          )
          .length;
      expect(there, inExclusiveRange(0, all));
      await tap(t, find.text('Every city'));
      await tap(t, find.widgetWithText(Item, city));
      expect(find.byType(DateBlock), findsNWidgets(there));
      await tap(t, find.widgetWithText(Pick, city));
      await tap(t, find.widgetWithText(Item, 'Every city'));
      expect(find.byType(DateBlock), findsNWidgets(all));
      await end(t);
    }
  });

  testWidgets('another month of bills is one choice away', (t) async {
    final s = fresh()..enterOps();
    await show(t, s, '/o/money?tab=bills', desk);
    expect(find.text('October 2026'), findsOneWidget);
    await tap(t, find.text('October 2026'));
    await tap(t, find.text('May 2026'));
    expect(find.widgetWithText(Pick, 'May 2026'), findsOneWidget);
    await end(t);
  });

  testWidgets('the log can be read by person and by part', (t) async {
    final s = fresh()..enterOps();
    await show(t, s, '/o/log');
    final by = s.log.first;
    await tap(t, find.text('Everyone'));
    await tap(t, find.widgetWithText(Item, by.name));
    final n = s.log.where((l) => l.by == by.by).length;
    expect(find.textContaining('${by.name}, '), findsNWidgets(n));
    await end(t);
  });

  testWidgets('finished work is everyone’s, not only mine', (t) async {
    final s = fresh()..enterOps();
    final other = s.cases.firstWhere((x) => x.who != s.staffId)
      ..state = CaseState.done;
    await show(t, s, '/o/work');
    expect(find.text(other.title), findsNothing);
    await tap(t, find.text('Finished'));
    expect(find.text(other.title), findsOneWidget);
    await tap(t, find.text('Mine'));
    expect(find.text(other.title), findsNothing);
    await end(t);
  });

  testWidgets('a provider is approved only after every check', (t) async {
    for (final size in [phone, desk]) {
      final s = fresh()..enterOps();
      await show(t, s, '/o/provider/q1', size);
      Btn approve() => t.widget<Btn>(find.widgetWithText(Btn, 'Approve'));
      expect(find.widgetWithText(Btn, 'Approve'), findsOneWidget);
      expect(approve().onTap, isNull);
      for (final x in find.byType(CheckboxListTile).evaluate().toList()) {
        await tap(t, find.byWidget((x.widget as CheckboxListTile).title!));
      }
      expect(approve().onTap, isNotNull);
      await tap(t, find.widgetWithText(Btn, 'Approve'));
      expect(s.provider('q1')!.isLive, isTrue);
      await end(t);
    }
  });

  testWidgets('a task is finished from its page', (t) async {
    for (final size in [phone, desk]) {
      final s = fresh()..enterOps();
      await show(t, s, '/o/task/task_1', size);
      expect(find.text('Mark as done'), findsOneWidget);
      await tap(t, find.text('Mark as done'));
      expect(s.cases.firstWhere((x) => x.id == 'task_1').state, CaseState.done);
      expect(find.text('Open it again'), findsOneWidget);
      await end(t);
    }
  });
}
