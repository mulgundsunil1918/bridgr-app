import 'package:bridgr/domain/cycle.dart';
import 'package:bridgr/domain/lessons.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/names.dart';
import 'package:bridgr/domain/signs.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

void main() {
  test('names and signs are complete and not repeated', () {
    expect(babyNames.length, greaterThan(140));
    expect({for (final n in babyNames) n.name}.length, babyNames.length);
    for (final n in babyNames) {
      expect(n.means, isNotEmpty, reason: n.name);
      expect(['g', 'b', 'e'], contains(n.use), reason: n.name);
    }
    expect({for (final x in signs) x.$1}.length, signs.length);
    for (final i in [...cycleSigns, ...pregnancySigns, ...birthSigns]) {
      expect(signName(i), isNotEmpty);
    }
  });

  test('ending a pregnancy stops the plan and keeps what she wrote', () {
    final s = fresh()..enterFamily('f1');
    final m = s.family.mother!;
    final letters = s.keeps.where((k) => k.kind == KeepKind.letter).length;
    expect(s.planFor(m), isNotEmpty);
    s.endPregnancy(m, s.now);
    expect(m.isPregnant, isFalse);
    expect(s.grieving(m), isTrue);
    expect(s.planFor(m).where((i) => i.id.startsWith('p.')), isEmpty);
    expect(s.planFor(m).where((i) => i.id.startsWith('m.')), isEmpty);
    expect(s.keeps.where((k) => k.kind == KeepKind.letter).length, letters);
    expect(lessonsFor(s, m).first.id, 'after-loss');
    // Nobody else is ever shown this lesson.
    final other = fresh()..enterFamily('f1');
    expect(
      lessonsFor(other, other.family.mother!).map((l) => l.id),
      isNot(contains('after-loss')),
    );
    expect(cyclic(m, s.now), isTrue);
    expect(privateKinds, containsAll(['sign', 'water', 'strip', 'loss']));
  });

  /// Lets a sheet or a page finish moving.
  Future<void> still(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 600));
  }

  Future<void> open(WidgetTester t, s, String at) async {
    t.view.physicalSize = const Size(430, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at));
    await still(t);
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }

  testWidgets('a message with Undo goes away by itself', (t) async {
    final s = fresh()..enterFamily('f1');
    await open(t, s, '/f/medicines/m2');
    await t.tap(find.text('Write down a medicine'));
    await still(t);
    await t.enterText(find.byType(TextField), 'Iron');
    await t.tap(find.text('Save'));
    await still(t);
    expect(find.text('Undo'), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
    await still(t);
    expect(find.text('Undo'), findsNothing);
    await close(t);
  });

  testWidgets('a second dose within four hours is questioned', (t) async {
    final s = fresh()..enterFamily('f1');
    await open(t, s, '/f/medicines/m2');
    Iterable<Keep> given() => s.keeps.where((k) => k.kind == KeepKind.medicine);
    await t.tap(find.text('Write down a medicine'));
    await still(t);
    await t.enterText(find.byType(TextField), 'Fever syrup, 5 ml');
    await t.tap(find.text('Save'));
    await still(t);
    expect(given().single.text, 'Fever syrup, 5 ml');
    await t.tap(find.text('Given now'));
    await still(t);
    expect(given().length, 1);
    await t.tap(find.text('Go back'));
    await still(t);
    expect(given().length, 1);
    await close(t);
  });

  testWidgets('a food reaction tells the family what to do', (t) async {
    final s = fresh()..enterFamily('f1');
    await open(t, s, '/f/foods/m2');
    await t.tap(find.text('Groundnut paste'));
    await still(t);
    await t.tap(find.text('Had a reaction'));
    await still(t);
    expect(find.textContaining('trouble breathing'), findsOneWidget);
    await t.tap(find.text('Close'));
    await still(t);
    expect(find.textContaining('Do not give again'), findsOneWidget);
    await close(t);
  });

  testWidgets('names are kept, and money adds up', (t) async {
    final s = fresh()..enterFamily('f1');
    await open(t, s, '/f/names');
    await t.enterText(find.byType(TextField), 'lamp');
    await still(t);
    await t.tap(find.byTooltip('Keep Deepa'));
    await still(t);
    expect(
      s.keeps.where((k) => k.kind == KeepKind.name).map((k) => k.text),
      contains('Deepa'),
    );
    await close(t);

    await open(t, s, '/f/money');
    for (final (what, much) in [
      ('Medicines', '4000'),
      ('Tests and scans', '12500'),
    ]) {
      await t.tap(find.text(what));
      await still(t);
      await t.enterText(find.byType(TextField), much);
      await t.tap(find.text('Save'));
      await still(t);
    }
    expect(find.text('₹16,500'), findsOneWidget);
    await close(t);
  });

  testWidgets('signs can be ticked and unticked for a past day', (t) async {
    final s = fresh()..enterFamily('f1');
    await open(t, s, '/f/body');
    Iterable<Measure> noted() => s.measures.where((x) => x.kind == 'sign');
    await t.tap(find.text('Yesterday'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Heartburn'));
    await t.pump(const Duration(milliseconds: 300));
    expect(s.now.difference(noted().single.at).inHours, greaterThan(20));
    await t.tap(find.text('Heartburn').first);
    await t.pump(const Duration(milliseconds: 300));
    expect(noted(), isEmpty);
    await close(t);
  });
}
