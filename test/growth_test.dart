import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:bridgr/domain/fenton.dart';
import 'package:bridgr/domain/growth.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/growth_chart.dart';
import 'package:bridgr/family/paper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

void main() {
  /// Born at 30 weeks and 4 days, ten weeks ago, and weighed every week.
  Member early(Store s, {int back = 70, Sex sex = Sex.girl}) {
    s.enterFamily('f1');
    final m = Member(
      id: 'e1',
      name: 'Tara',
      role: MemberRole.child,
      dob: addDays(day(s.now), -back),
      sex: sex,
      pretermWeeks: 30,
      pretermDays: 4,
    );
    s.family.members.add(m);
    s.memberId = m.id;
    for (var w = 0; w <= back ~/ 7; w++) {
      final at = addDays(m.dob!, w * 7), x = 30.57 + w;
      if (x < 50) {
        final kg = Growth.fenton('weight', sex, x)![1] * 1.05;
        s.measures.add(
          Measure('e1', 'weight', at, double.parse(kg.toStringAsFixed(2))),
        );
        if (w.isEven) {
          for (final k in ['length', 'head']) {
            final v = Growth.fenton(k, sex, x)![2];
            s.measures.add(
              Measure('e1', k, at, double.parse(v.toStringAsFixed(1))),
            );
          }
        }
      }
    }
    return m;
  }

  test('Fenton lines rise with every week and never cross', () {
    expect(fentonLines, hasLength(6));
    for (final t in fentonLines.values) {
      for (var i = 0; i < t.length; i++) {
        final r = t[i];
        expect(r, hasLength(6));
        for (var k = 2; k < 6; k++) {
          expect(r[k], greaterThan(r[k - 1]));
        }
        if (i > 0) {
          expect(r[0], t[i - 1][0] + 1);
          expect(r[3], greaterThan(t[i - 1][3]));
        }
      }
      expect(t.last[0], 50);
    }
    // Anchors from the published chart.
    expect(Growth.fenton('weight', Sex.boy, 22)![2], .455);
    expect(Growth.fenton('weight', Sex.girl, 50)![2], 5.273);
    expect(Growth.fenton('weight', Sex.unset, 30), isNull);
    expect(Growth.fenton('weight', Sex.boy, 51), isNull);
  });

  test('early babies are read on Fenton to 50 weeks, then on WHO', () {
    final s = fresh(), m = early(s);
    expect(Growth.weeksOf(m, m.dob!), closeTo(30 + 4 / 7, 1e-9));
    expect(Growth.onFenton(m, s.now), isTrue);
    expect(Growth.onFenton(m, addDays(m.dob!, 19 * 7)), isTrue);
    expect(Growth.onFenton(m, addDays(m.dob!, 20 * 7)), isFalse);
    // The due date is age zero on the WHO chart.
    expect(Growth.ageOf(m, addDays(m.dob!, 280 - 214)), closeTo(0, 1e-9));
    final mid = Growth.fenton('weight', m.sex, 30 + 4 / 7)!;
    expect(Growth.read('weight', m, m.dob!, mid[2])!.chart, 'Fenton');
    expect(Growth.read('weight', m, m.dob!, mid[2])!.alert, isFalse);
    expect(Growth.read('weight', m, m.dob!, mid[0] * .95)!.alert, isTrue);
    expect(Growth.rank('weight', m, m.dob!, mid[0] * .95), 'below 3rd');
    expect(Growth.rank('weight', m, m.dob!, mid[4] * 1.05), 'above 97th');
    expect(Growth.read('weight', m, addDays(m.dob!, 200), 6)!.chart, 'WHO');
    // A baby born on time never sees it.
    m.pretermWeeks = null;
    expect(Growth.onFenton(m, s.now), isFalse);
  });

  test('ordinals', () {
    expect([1, 2, 3, 4, 11, 12, 13, 21, 50, 93].map(Growth.ordinal), [
      '1st',
      '2nd',
      '3rd',
      '4th',
      '11th',
      '12th',
      '13th',
      '21st',
      '50th',
      '93rd',
    ]);
  });

  test('triplets each get a page, and the mother moves on once', () {
    final s = fresh()..enterFamily('f1');
    final mum = s.family.mother!..babies = 3;
    final on = addDays(day(s.now), 0);
    final n = s.family.members.length;
    final b = s.recordBirths(
      mum,
      on: on,
      babies: [
        Newborn(name: 'Asha', sex: Sex.girl, kg: .7),
        Newborn(name: '', sex: Sex.boy, kg: null),
        Newborn(name: ' ', sex: Sex.unset, kg: .66),
      ],
    );
    expect(b.map((x) => x.name), ['Asha', 'Baby 2', 'Baby 3']);
    expect(b.map((x) => x.id).toSet(), hasLength(3));
    expect(s.family.members, hasLength(n + 3));
    expect(s.family.members.skip(1).take(3), b);
    expect(mum.isPregnant, isFalse);
    expect(mum.babies, 1);
    expect(s.bornWith(b.first), [b[1], b[2]]);
    expect(b.first.pretermWeeks, 25);
    expect(b.first.pretermDays, inInclusiveRange(0, 6));
    expect(s.measures.where((x) => x.memberId == b[2].id).single.value, .66);
    expect(s.planFor(b[1]), isNotEmpty);
  });

  test('twins and days born early survive being saved', () {
    final m = Member(
      id: 'a',
      name: 'A',
      role: MemberRole.mother,
      edd: DateTime(2027),
      babies: 2,
      pretermWeeks: 33,
      pretermDays: 5,
    );
    final b = Member.of(jsonDecode(jsonEncode(m.toJson())));
    expect((b.babies, b.pretermWeeks, b.pretermDays), (2, 33, 5));
    // Saved before either existed.
    final old = m.toJson()
      ..remove('babies')
      ..remove('pretermDays');
    expect((Member.of(old).babies, Member.of(old).pretermDays), (1, 0));
  });

  testWidgets('the growth PDF: every chart, every measurement, A4 pages', (
    t,
  ) async {
    await t.runAsync(fonts);
    t.view
      ..physicalSize = const Size(900, 1300)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<List<List<Widget>>> look(Store s, Member m, String name) async {
      late List<List<Widget>> pages;
      for (var i = 0; i == 0 || i < pages.length; i++) {
        final key = GlobalKey();
        await t.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (_) {
                pages = growthPages(s, m);
                return SingleChildScrollView(
                  child: RepaintBoundary(
                    key: key,
                    child: SheetOfPaper(pages[i]),
                  ),
                );
              },
            ),
          ),
        );
        expect(t.takeException(), isNull);
        // Taller than the paper would be shrunk to fit.
        expect(t.getSize(find.byType(SheetOfPaper)).height, 1123);
        expect(find.textContaining('${m.name}’s growth'), findsOneWidget);
        expect(
          find.textContaining('Page ${i + 1} of ${pages.length}'),
          findsOneWidget,
        );
        if (Platform.environment['OUT'] case final out?) {
          await t.runAsync(() async {
            final box =
                key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final im = await box.toImage(pixelRatio: 1);
            final b = await im.toByteData(format: ui.ImageByteFormat.png);
            File('$out/$name$i.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync(b!.buffer.asUint8List());
          });
        }
      }
      return pages;
    }

    final s = fresh(), m = early(s);
    // Two pages of Fenton, one of WHO after the due date, one table.
    final a = await look(s, m, 'early');
    expect(a.length, greaterThanOrEqualTo(3));
    final s2 = fresh()..enterFamily('f1');
    final kid = s2.family.children.first;
    for (var i = 0; i < 40; i++) {
      s2.measures.add(
        Measure(kid.id, 'weight', addDays(kid.dob!, i * 15), 3.2 + i * .2),
      );
    }
    final b = await look(s2, kid, 'kid');
    expect(b.length, greaterThanOrEqualTo(4));
  });
}
