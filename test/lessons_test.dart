import 'package:bridgr/domain/care_plan.dart';
import 'package:bridgr/domain/feeding.dart';
import 'package:bridgr/domain/lessons.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/myths.dart';
import 'package:bridgr/domain/photos.dart';
import 'package:bridgr/family/keeps.dart';
import 'package:bridgr/family/learn.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every lesson and myth names a source that exists', () {
    expect({for (final l in lessons) l.id}.length, lessons.length);
    expect({for (final m in myths) m.id}.length, myths.length);
    for (final l in lessons) {
      expect(l.sources, isNotEmpty, reason: l.id);
      for (final k in l.sources) {
        expect(refs, contains(k), reason: l.id);
      }
      expect(topics, contains(l.stage), reason: l.id);
      expect(l.points, isNotEmpty, reason: l.id);
      expect(l.when, isNotEmpty, reason: l.id);
    }
    for (final m in myths) {
      for (final k in m.sources) {
        expect(refs, contains(k), reason: m.id);
      }
      expect(topics, contains(m.stage), reason: m.id);
      if (m.lesson != null) expect(lesson(m.lesson!), isNotNull, reason: m.id);
    }
    for (final r in refs.values) {
      expect(r.url.isEmpty || r.url.startsWith('https://'), isTrue);
    }
  });

  test('every lesson sits in exactly one group of its topic', () {
    for (final t in topics.keys) {
      expect(
        [for (final g in groups[t]!) ...g.$2]..sort(),
        [
          for (final l in lessons)
            if (l.stage == t) l.id,
        ]..sort(),
        reason: t,
      );
    }
  });

  test('a condition few children have is never put in front of a family', () {
    final s = fresh()..enterFamily('f1');
    for (final m in s.family.members) {
      expect(lessonsFor(s, m).where((l) => l.cond == Cond.known), isEmpty);
    }
    expect(lessons.where((l) => l.cond == Cond.known).length, greaterThan(25));
  });

  test('every chapter of the IAP guidelines for parents is used', () {
    final used = {
      for (final l in lessons)
        for (final k in l.sources) refs[k]!.url,
    };
    for (final e in refs.entries.where((e) => e.key.startsWith('iap'))) {
      expect(used, contains(e.value.url), reason: e.key);
    }
  });

  test('the twins lesson is only for twins', () {
    final s = fresh()..enterFamily('f1');
    final m = s.family.members.firstWhere((m) => m.isPregnant);
    bool has() => lessonsFor(s, m).any((l) => l.id == 'twins-preg');
    expect(has(), isFalse);
    m.babies = 2;
    expect(has(), isTrue);
  });

  test('every photo has a file, an author, a licence and a lesson', () async {
    for (final e in photos.entries) {
      expect(
        e.key.startsWith('dish-') ? dish(e.key.substring(5)) : lesson(e.key),
        isNotNull,
        reason: e.key,
      );
      final b = await rootBundle.load('assets/photos/${e.key}.jpg');
      expect(b.lengthInBytes, inInclusiveRange(8000, 260000), reason: e.key);
      final t = await rootBundle.load('assets/thumbs/${e.key}.webp');
      expect(
        t.lengthInBytes,
        inInclusiveRange(500, 40000),
        reason: '${e.key}: run python3 tool/thumbs.py',
      );
      expect(e.value.by, isNotEmpty);
      expect(e.value.alt, isNotEmpty);
      expect(
        e.value.licence,
        matches(RegExp(r'^(CC0|CC BY(-SA)? \d\.\d( \w+)?|Public domain)$')),
      );
      expect(
        e.value.page,
        startsWith('https://commons.wikimedia.org/wiki/File:'),
      );
    }
  });

  test('lessons follow the age, the week and the condition', () {
    final s = fresh()..enterFamily('f1');
    final baby = Member(
      id: 'x',
      name: 'Tara',
      role: MemberRole.child,
      dob: addDays(s.now, -9),
    );
    final ids = lessonsFor(s, baby).map((l) => l.id).toList();
    expect(ids, contains('vitamin-d'));
    expect(ids, contains('nappies'));
    expect(ids, isNot(contains('solids')));
    expect(ids, isNot(contains('early-baby')));
    baby.pretermWeeks = 31;
    expect(lessonsFor(s, baby).first.id, 'early-baby');
    for (final m in s.family.members) {
      expect(lessonsFor(s, m), isNotEmpty);
    }
  });

  test('the plan asks for an eye check only after an early birth', () {
    final m = Member(
      id: 'x',
      name: 'Tara',
      role: MemberRole.child,
      dob: DateTime(2026, 3, 1),
      sex: Sex.girl,
    );
    PlanItem? find(String id, {bool free = false}) => CarePlan.forMember(
      m,
      government: free,
    ).where((i) => i.id == id).firstOrNull;
    expect(find('n.rop'), isNull);
    m.pretermWeeks = 32;
    expect(find('n.rop')!.to, DateTime(2026, 3, 31));
    m.pretermWeeks = 27;
    expect(find('n.rop')!.to, DateTime(2026, 3, 24));
    expect(find('n.vitd'), isNotNull);
    expect(find('v.hpv', free: true)!.from, DateTime(2040, 3, 1));
    m.sex = Sex.boy;
    expect(find('v.hpv', free: true), isNull);
  });

  test('all 20 milk teeth have a name', () {
    final names = {
      for (final j in ['A', 'B'])
        for (var n = 1; n <= 10; n++) toothFacts('$j$n').$1,
    };
    expect(names.length, 20);
    expect(toothFacts('B1').$1, 'Lower right front tooth');
  });

  testWidgets('a myth is guessed, then explained', (t) async {
    final s = fresh()..enterFamily('f1');
    await t.pumpWidget(BridgrApp(s, at: '/f/myths'));
    await t.pump(const Duration(seconds: 1));
    final x = mythsFor(s, s.member).first;
    expect(find.text(x.why), findsNothing);
    await t.tap(find.text('Myth').first);
    await t.pump();
    expect(find.text(x.why), findsOneWidget);
    expect(
      find.textContaining(x.fact ? 'This is a fact' : 'This is a myth'),
      findsOneWidget,
    );
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('the bag, a question and a tooth are kept', (t) async {
    final s = fresh()..enterFamily('f1');
    Future<void> open(String at) async {
      await t.pumpWidget(BridgrApp(s, at: at, key: ValueKey(at)));
      await t.pump(const Duration(seconds: 1));
    }

    Iterable<Keep> of(KeepKind k) => keepsOf(s, k);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(f);
      await t.pump(const Duration(seconds: 1));
    }

    await open('/f/bag');
    await t.tap(find.text(bagList['For you']!.first));
    await t.pump();
    expect(of(KeepKind.bag).single.done, isTrue);
    expect(find.textContaining('1 of 18 packed'), findsOneWidget);

    await open('/f/ask');
    final n = of(KeepKind.ask).length;
    await t.tap(find.text('Add a question'));
    await t.pump(const Duration(seconds: 1));
    await t.enterText(find.byType(EditableText), 'May I fly?');
    await tap(find.text('Save'));
    expect(of(KeepKind.ask).length, n + 1);
    expect(find.text('May I fly?'), findsWidgets);

    final kid = s.family.children.first.id;
    await open('/f/teeth/$kid');
    final teeth = of(KeepKind.tooth).length;
    await tap(find.bySemanticsLabel(toothFacts('B9').$1));
    await tap(find.text('It is here'));
    expect(of(KeepKind.tooth).length, teeth + 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });
}
