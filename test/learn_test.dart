import 'package:bridgr/domain/lessons.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/learn.dart';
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
  Store aarav() {
    final s = kavya();
    return s..memberId = s.family.children.first.id;
  }

  test('a search puts lessons about it before those that mention it', () {
    final s = aarav();
    final (top, rest) = lessonHits('fever', s, s.member);
    expect(top.map((l) => l.id), contains('fever'));
    expect(top.length, lessThan(8));
    expect(top.map((l) => l.id), isNot(contains('pads')));
    expect(rest.map((l) => l.id), contains('pads'));
    // Nobody is left with an empty first list when something was found.
    final (near, _) = lessonHits('papaya', s, s.member);
    final (none, more) = lessonHits('zzz', s, s.member);
    expect(near.length, lessThanOrEqualTo(5));
    expect([...none, ...more], isEmpty);
  });

  test('a small baby is not suggested to every pregnancy', () {
    final s = kavya();
    final ids = lessonsFor(s, s.member).map((l) => l.id);
    expect(ids, isNot(contains('small-baby')));
    expect(ids.take(3), contains('movements'));
  });

  test('what to read next is near, and never about a loss', () {
    for (final l in lessons) {
      final next = readNext(l.id).map((x) => x.id);
      expect(next, isNot(contains(l.id)));
      for (final quiet in ['after-loss', 'abortion', 'comfort-care']) {
        expect(next, isNot(contains(quiet)), reason: l.id);
      }
      expect(next.toSet().length, next.length, reason: l.id);
    }
    expect(readNext('after-loss'), isEmpty);
    expect(readNext('fever').map((l) => l.id), contains('cough'));
  });

  testWidgets('a saved lesson waits in Learn until it is removed', (t) async {
    final s = aarav();
    await show(t, s, '/f/learn/burns');
    await t.tap(find.byTooltip('Save'));
    await t.pump();
    await show(t, s, '/f/learn');
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Burns and scalds'), findsOneWidget);
    await show(t, s, '/f/learn/burns');
    await t.tap(find.byTooltip('Remove from saved'));
    await t.pump();
    await show(t, s, '/f/learn');
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('a worrying search shows where help is', (t) async {
    await show(t, aarav(), '/f/learn');
    await t.enterText(find.byType(TextField).first, 'burn');
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Danger signs, and who to call'), findsOneWidget);
    expect(find.text('Burns and scalds'), findsOneWidget);
  });

  testWidgets('one myth after another', (t) async {
    await show(t, aarav(), '/f/learn');
    final before = t.widget<MythCard>(find.byType(MythCard)).m.id;
    expect(find.text('Another one'), findsNothing);
    await t.tap(find.text('Myth'));
    await t.pump();
    await t.tap(find.text('Another one'));
    await t.pump();
    expect(t.widget<MythCard>(find.byType(MythCard)).m.id, isNot(before));
    expect(find.text('Another one'), findsNothing);
  });

  testWidgets('a topic: closed parts on a phone, side by side on a desktop', (
    t,
  ) async {
    await show(t, aarav(), '/f/topic/childhood');
    expect(find.text('Staying safe'), findsOneWidget);
    expect(find.byType(LessonRow), findsNothing);
    await t.tap(find.text('First aid'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Choking: what to do'), findsOneWidget);

    final s = kavya();
    s.family.members.add(
      Member(
        id: 'six',
        name: 'Tara',
        role: MemberRole.child,
        dob: addDays(s.now, -190),
      ),
    );
    s.memberId = 'six';
    await show(t, s, '/f/topic/childhood', const Size(1440, 2000));
    // Opens on what she needs soonest.
    expect(find.text('Is my baby ready for food?'), findsOneWidget);
    await t.tap(find.text('First aid'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Is my baby ready for food?'), findsNothing);
    expect(find.text('Choking: what to do'), findsOneWidget);
  });
}
