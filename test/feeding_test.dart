import 'dart:io';
import 'dart:ui' as ui;

import 'package:bridgr/domain/feeding.dart';
import 'package:bridgr/domain/lessons.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/care_plan.dart';
import 'package:bridgr/domain/signs.dart';
import 'package:bridgr/family/feeding.dart';
import 'package:bridgr/family/paper.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

void main() {
  test('every day has different dishes and enough food groups', () {
    for (final stage in feedStages) {
      for (var diet = 0; diet < diets.length; diet++) {
        for (var day = 1; day <= 7; day++) {
          final m = menuFor(stage, day, diet: diet);
          final why = '${stage.label}, diet $diet, day $day';
          expect(m.length, stage.slots.length, reason: why);
          expect(m.toSet().length, m.length, reason: why);
          expect(m.every((d) => d.diet <= diet), isTrue, reason: why);
          expect(m.every((d) => d.from < stage.from + 3), isTrue, reason: why);
          expect(
            groupsIn(m).length,
            greaterThanOrEqualTo(stage.from == 6 ? 3 : 4),
            reason: why,
          );
        }
      }
    }
  });

  test('a food that caused a reaction is left out', () {
    for (final stage in feedStages) {
      for (final food in ['Dal', 'Curd', 'Wheat', 'Egg', 'Banana', 'Peanut']) {
        for (var day = 1; day <= 7; day++) {
          final m = menuFor(stage, day, diet: 2, avoid: {food});
          expect(m, isNotEmpty);
          expect(m.where((d) => d.foods.contains(food)), isEmpty, reason: food);
        }
      }
    }
  });

  test('no recipe has salt, sugar, honey or packaged baby food', () {
    final bad = RegExp(
      r'\b(salt|sugar|honey|jaggery|biscuit|formula|bottle(?! gourd))',
      caseSensitive: false,
    );
    for (final d in dishes) {
      for (final (what, _) in d.needs) {
        expect(what, isNot(matches(bad)), reason: d.name);
      }
      expect(d.from, greaterThanOrEqualTo(6), reason: d.name);
      expect(d.steps.length, greaterThanOrEqualTo(3), reason: d.name);
      expect(d.right, isNotEmpty, reason: d.name);
      expect(d.groups, isNotEmpty, reason: d.name);
    }
    expect({for (final d in dishes) d.id}.length, dishes.length);
    for (final x in firstSteps) {
      expect(dish(x.$2), isNotNull, reason: x.$1);
      expect(dish(x.$2)!.foods, contains(x.$1));
    }
  });

  test('every food in a recipe can be ticked as tried', () {
    final all = {for (final g in firstFoods) ...g.$2};
    for (final d in dishes) {
      expect(all, containsAll(d.foods), reason: d.name);
    }
  });

  test('the roadmap starts meals at 6 months and moves on at 9 and 12', () {
    final m = Member(
      id: 'x',
      name: 'Tara',
      role: MemberRole.child,
      dob: DateTime(2026, 1, 10),
    );
    final plan = {
      for (final i in CarePlan.forMember(m, government: false)) i.id: i,
    };
    expect(plan['c.6m']!.from, DateTime(2026, 7, 10));
    expect(plan['c.9m.food']!.from, DateTime(2026, 10, 10));
    expect(plan['c.12m.food']!.from, DateTime(2027, 1, 10));
    for (final id in ['c.6m', 'c.9m.food', 'c.12m.food']) {
      expect(plan[id]!.kind, PlanKind.prepare);
    }
    expect(lesson('feed-ready'), isNotNull);
  });

  testWidgets('a meal can be eaten, swapped, and a new food noted', (t) async {
    final s = fresh()..enterFamily('f1');
    final baby = Member(
      id: 'tara',
      name: 'Tara',
      role: MemberRole.child,
      dob: addDays(s.now, -300),
    );
    s.family.members.add(baby);
    t.view.physicalSize = const Size(390, 5200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: '/f/meals/tara'));
    await t.pumpAndSettle();
    expect(find.text('Meal planner'), findsWidgets);
    expect(find.text('Today’s meals'), findsOneWidget);
    await t.tap(find.byTooltip('Eaten').first);
    await t.pumpAndSettle();
    expect(FeedPlan.of(s, 'tara').ate.length, 1);
    await t.tap(find.byTooltip('Swap').first);
    await t.pumpAndSettle();
    expect(find.textContaining('Something else for'), findsOneWidget);
    await t.tap(find.textContaining(' minutes').last);
    await t.pumpAndSettle();
    expect(FeedPlan.of(s, 'tara').swaps.length, 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('the week prints on A4, whatever the age and the food', (
    t,
  ) async {
    await t.runAsync(fonts);
    t.view
      ..physicalSize = const Size(900, 1300)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = fresh()..enterFamily('f1');
    final m = s.family.children.first;
    for (final stage in feedStages) {
      for (final diet in [0, 2]) {
        final p = FeedPlan.of(s, m.id)..diet = diet;
        final week = [for (var i = 0; i < 7; i++) addDays(day(s.now), i)];
        for (final (i, page) in mealPages(s, m, stage, p, week).indexed) {
          final key = GlobalKey();
          await t.pumpWidget(
            MaterialApp(
              home: SingleChildScrollView(
                child: RepaintBoundary(key: key, child: SheetOfPaper(page)),
              ),
            ),
          );
          expect(t.takeException(), isNull);
          expect(
            t.getSize(find.byType(SheetOfPaper)).height,
            1123,
            reason: '${stage.label} diet $diet page $i',
          );
          if (Platform.environment['OUT'] case final out?) {
            await t.runAsync(() async {
              final box =
                  key.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final im = await box.toImage(pixelRatio: 1);
              final b = await im.toByteData(format: ui.ImageByteFormat.png);
              File('$out/meals${stage.from}$diet$i.png')
                ..createSync(recursive: true)
                ..writeAsBytesSync(b!.buffer.asUint8List());
            });
          }
        }
      }
    }
  });
}
