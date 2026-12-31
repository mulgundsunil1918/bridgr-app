import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/main.dart';
import 'package:bridgr/practice/practice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// Where a provider keeps their own listing in order.
void main() {
  setUpAll(fonts);

  Future<void> show(
    WidgetTester t,
    Store s,
    String at, [
    Size size = const Size(390, 3000),
  ]) async {
    t.view
      ..physicalSize = size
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

  test('days of work are said shortly', () {
    final p = (fresh()..enterProvider('d1')).me..hours.clear();
    expect(daysOf(p), 'Not set');
    for (final d in [1, 2, 3, 4, 5, 6]) {
      p.hours[d] = [600, 780];
    }
    expect(daysOf(p), 'Mon to Sat');
    p.hours.remove(3);
    expect(daysOf(p), 'Mon, Tue, Thu, Fri, Sat');
    p.hours[3] = [600, 780];
    p.hours[7] = [600, 780];
    expect(daysOf(p), 'Every day');
  });

  testWidgets('what is missing is listed until it is done', (t) async {
    final s = fresh()..enterProvider('d1');
    await show(t, s, '/p/practice');
    expect(find.text('Add a UPI ID'), findsOneWidget);
    expect(find.text('Set your working hours'), findsNothing);
    s.me.hours.clear();
    s.me.upi = 'name@bank';
    s.change(() {});
    await t.pumpAndSettle();
    expect(find.text('Add a UPI ID'), findsNothing);
    expect(find.text('Set your working hours'), findsOneWidget);
    await end(t);
  });

  testWidgets('one day is copied to the days of work, and back', (t) async {
    final s = fresh()..enterProvider('d1');
    final sat = [...s.me.hours[6]!];
    expect(sat, isNot(s.me.hours[1]));
    await show(t, s, '/p/hours');
    await tap(t, find.text('Copy Monday to the others'));
    expect(s.me.hours[6], s.me.hours[1]);
    expect(s.me.hours[7] ?? const [], isEmpty);
    expect(find.text('Copy Monday to the others'), findsNothing);
    // A change to one day must not reach the others.
    s.me.hours[6]!.clear();
    expect(s.me.hours[1], isNotEmpty);
    await tap(t, find.text('Undo'));
    expect(s.me.hours[6], sat);
    await end(t);
  });

  testWidgets('services say where they happen and what is kept', (t) async {
    final s = fresh()..enterProvider('d1');
    for (final size in const [Size(390, 2000), Size(1440, 1200)]) {
      await show(t, s, '/p/services', size);
      expect(find.byType(Item), findsNWidgets(s.me.services.length));
      expect(find.textContaining('You keep ₹540'), findsWidgets);
      expect(find.text('Add a service'), findsOneWidget);
      await end(t);
    }
  });

  testWidgets('reviews without an answer can be shown alone', (t) async {
    final s = fresh()..enterProvider('d1');
    final all = s.reviewsOf('d1').toList();
    all.first.reply = 'Thank you.';
    await show(t, s, '/p/reviews');
    await tap(t, find.text('Not answered, ${all.length - 1}'));
    expect(find.text('Reply'), findsNWidgets(all.length - 1));
    expect(find.text('Thank you.'), findsNothing);
    await end(t);
  });

  testWidgets('a clinic finds and adds someone', (t) async {
    final s = fresh();
    s.enterProvider(
      s.providers.firstWhere((p) => p.kind == ProviderKind.clinic).id,
    );
    await show(t, s, '/p/team');
    await t.enterText(find.byType(EditableText), 'sushma');
    await t.pumpAndSettle();
    await tap(t, find.text('Add'));
    final added = s.providers.firstWhere((p) => p.name == 'Sushma Desai');
    expect(added.clinicId, s.me.id);
    await end(t);
  });

  testWidgets('a doctor changes clinic from a short list', (t) async {
    final s = fresh()..enterProvider('d1');
    for (final size in const [Size(390, 3000), Size(1440, 1400)]) {
      s.me.clinicId = 'c1';
      await show(t, s, '/p/profile', size);
      await tap(t, find.text('Change'));
      await tap(t, find.text('None').last);
      await tap(t, find.text('Save'));
      expect(s.me.clinicId, isNull);
      await end(t);
    }
  });
}
