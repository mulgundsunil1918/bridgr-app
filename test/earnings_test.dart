import 'package:bridgr/app/scope.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/booking.dart';
import 'package:bridgr/main.dart';
import 'package:bridgr/practice/money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// What a provider earns, and whether it adds up.
void main() {
  setUpAll(fonts);

  Future<void> show(WidgetTester t, Store s, [Size? size]) async {
    t.view
      ..physicalSize = size ?? const Size(390, 3200)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: '/p/earnings', key: UniqueKey()));
    await t.pumpAndSettle();
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  }

  int row(WidgetTester t, String k) => t
      .widgetList<MoneyRow>(find.byType(MoneyRow))
      .firstWhere((x) => x.k == k)
      .v;
  int shown(WidgetTester t) {
    final bars = t.widget<WeekBars>(find.byType(WeekBars));
    return bars.weeks[bars.on].$2;
  }

  testWidgets('it opens on a week with earnings, and every week adds up', (
    t,
  ) async {
    for (final id in ['d1', 'x1']) {
      final s = fresh()..enterProvider(id);
      await show(t, s);
      expect(shown(t), greaterThan(0));
      for (var i = 0; i < 8; i++) {
        t.widget<WeekBars>(find.byType(WeekBars)).onPick(i);
        await t.pumpAndSettle();
        if (shown(t) == 0) continue;
        expect(row(t, 'You keep'), shown(t));
        expect(
          row(t, 'Charged to families') - row(t, 'Bridgr’s share'),
          shown(t),
        );
      }
      await end(t);
    }
  });

  testWidgets('money given back is not counted as earned', (t) async {
    final s = fresh()..enterProvider('d1');
    final monday = addDays(day(s.now), 1 - s.now.weekday);
    final b = s.earned('d1').where((b) => b.start.isBefore(monday)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    b.last
      ..back = 100
      ..refunded = true;
    await show(t, s);
    expect(row(t, 'Given back'), 100);
    expect(row(t, 'You keep'), shown(t));
    expect(
      row(t, 'Charged to families') - 100 - row(t, 'Bridgr’s share'),
      shown(t),
    );
    await end(t);
  });

  testWidgets('a clinic sees who earned what', (t) async {
    final s = fresh();
    s.enterProvider(
      s.providers.firstWhere((p) => p.kind == ProviderKind.clinic).id,
    );
    await show(t, s, const Size(1440, 2000));
    expect(find.text('By person'), findsOneWidget);
    expect(find.text(money(shown(t))), findsWidgets);
    await end(t);
  });

  testWidgets('someone new sees zero and no empty lists', (t) async {
    final s = fresh()..enterProvider('d1');
    s.bookings.removeWhere((b) => b.providerId == 'd1');
    await show(t, s);
    expect(find.text('This week so far'), findsOneWidget);
    expect(find.text('No visits finished that week.'), findsOneWidget);
    expect(find.text('Visits that week'), findsNothing);
    await end(t);
  });
}
