// Reminders: what comes, when, for whom, and what the phone is told.
import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/care_plan.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/nudge.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/memory.dart';
import 'package:bridgr/family/remind.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// A family of one child, so nothing else gets in the way.
(Store, Member) child(DateTime born, {DateTime? at}) {
  final s = fresh(at)..enterFamily('f1');
  s.records.clear();
  s.bookings.clear();
  s.keeps.clear();
  s.measures.clear();
  s.reminders.clear();
  final m = Member(id: 'kid', name: 'Tara', role: MemberRole.child, dob: born);
  s.family.members
    ..clear()
    ..add(m);
  s.memberId = m.id;
  return (s, m);
}

List<Nudge> of(List<Nudge> x, Nudging k) =>
    x.where((n) => n.kind == k).toList();

void main() {
  group('who is reminded of what', () {
    test('only what fits each person', () {
      final s = fresh()..enterFamily('f1');
      final mum = kindsFor(s, s.family.members.first);
      expect(mum, contains(Nudging.memories));
      expect(mum, isNot(contains(Nudging.growth)));
      expect(mum, isNot(contains(Nudging.period)));
      final kid = kindsFor(s, s.family.children.first);
      expect(
        kid,
        containsAll([Nudging.vaccines, Nudging.growth, Nudging.milestones]),
      );
      s.enterFamily('f3');
      expect(kindsFor(s, s.family.members.single), [
        Nudging.visits,
        Nudging.period,
        Nudging.daily,
      ]);
    });

    test('a loss stops memories, pregnancy checks and period reminders', () {
      final s = fresh()..enterFamily('f1');
      final m = s.family.members.first;
      expect(dueNow(s, m), isNotEmpty);
      s.endPregnancy(m, s.now);
      expect(
        kindsFor(s, m).toSet().intersection({
          Nudging.memories,
          Nudging.period,
          Nudging.checks,
          Nudging.vaccines,
        }),
        isEmpty,
      );
      for (final n in [...dueNow(s, m), ...laterOn(s, m)]) {
        expect(n.kind, anyOf(Nudging.visits, Nudging.daily));
      }
    });

    test('switching one kind off for one person leaves the others', () {
      final s = fresh()..enterFamily('f1');
      final [mum, kid] = s.family.members.toList();
      setNudge(s, kid, [Nudging.memories], false);
      expect(of(laterOn(s, kid), Nudging.memories), isEmpty);
      expect(of(dueNow(s, kid), Nudging.memories), isEmpty);
      expect(of(laterOn(s, mum), Nudging.memories), isNotEmpty);
      final t = fresh()..fromJson(s.toJson());
      expect(nudgeOn(t, t.family.member(kid.id)!, Nudging.memories), isFalse);
      setNudge(s, kid, kindsFor(s, kid), true);
      expect(nudgeLine(s, kid), 'Everything on');
      expect(s.picks.keys.where((k) => k.startsWith('rem.off')), isEmpty);
    });
  });

  group('vaccines and check-ups', () {
    final born = DateTime(2026, 9, 25);
    test('come before the day and on it, as one line', () {
      final (s, m) = child(born);
      final first = s
          .planFor(m)
          .where((i) => i.kind == PlanKind.vaccine && i.from.isAfter(s.now))
          .first
          .from;
      final days = of(laterOn(s), Nudging.vaccines).map((n) => day(n.at));
      expect(days, containsAll([first, addDays(first, -3)]));
      expect(days.toSet().length, days.length, reason: 'one line a day');
      NudgeTimes(s).before = 7;
      expect(
        of(laterOn(s), Nudging.vaccines).map((n) => day(n.at)),
        allOf(contains(first), isNot(contains(addDays(first, -3)))),
      );
      NudgeTimes(s).at = 18 * 60 + 30;
      expect(
        of(laterOn(s), Nudging.vaccines).every((n) => n.at.hour == 18),
        isTrue,
      );
    });

    test('stop when ticked, skipped or booked', () async {
      final (s, m) = child(born);
      for (final i in s.planFor(m)) {
        if (i.kind == PlanKind.vaccine) s.setDone(m, i.id, s.now);
      }
      expect(of(laterOn(s), Nudging.vaccines), isEmpty);
      expect(of(dueNow(s), Nudging.vaccines), isEmpty);

      final (u, k) = child(born);
      String all() => [...dueNow(u), ...laterOn(u)].join();
      final i = u.planFor(k).firstWhere((i) => i.id == 'c.6w');
      expect(all(), contains(i.title));
      await bookFirst(u, 'd1', plan: i.id);
      expect(all(), isNot(contains(i.title)));
    });

    test('a missed vaccine is asked about again, but not for ever daily', () {
      final (s, _) = child(DateTime(2023, 1, 10));
      final now = of(dueNow(s), Nudging.vaccines).single;
      expect(now.late, isTrue);
      expect(now.title, contains('vaccines for Tara'));
      final later = of(laterOn(s), Nudging.vaccines);
      expect(later, isNotEmpty);
      expect(later.take(20).every((n) => n.at.isAfter(s.now)), isTrue);
      final month = later.where((n) => daysBetween(s.now, n.at) < 30);
      expect(month.length, lessThan(7));
      NudgeTimes(s).again = 0;
      expect(of(laterOn(s), Nudging.vaccines).where((n) => n.late), isEmpty);
    });
  });

  group('memories, growth and milestones', () {
    test('weekly for a new baby, then monthly, then twice a year', () {
      List<int> gaps(DateTime born) {
        final (s, _) = child(born);
        final d = of(laterOn(s), Nudging.memories).map((n) => n.at).toList();
        return [for (var i = 1; i < d.length; i++) daysBetween(d[i - 1], d[i])];
      }

      expect(gaps(DateTime(2026, 10, 20)).take(3), everyElement(7));
      expect(
        gaps(DateTime(2025, 6, 10)),
        everyElement(inInclusiveRange(28, 31)),
      );
      expect(gaps(DateTime(2018, 12, 10)), everyElement(greaterThan(170)));
    });

    test('a birthday is named', () {
      final (s, _) = child(DateTime(2024, 11, 20));
      expect(of(laterOn(s), Nudging.memories).first.title, 'Tara turns 2');
    });

    test('the choice of how often is kept', () {
      final (s, _) = child(DateTime(2022, 5, 4));
      for (final (how, gap) in [('week', 7), ('two', 14)]) {
        NudgeTimes(s).memory = how;
        final d = of(laterOn(s), Nudging.memories);
        expect(daysBetween(d[0].at, d[1].at), gap);
      }
      NudgeTimes(s).memory = 'month';
      final d = of(laterOn(s), Nudging.memories);
      expect(daysBetween(d[0].at, d[1].at), inInclusiveRange(28, 31));
    });

    test('adding one, weighing or ticking a step answers it', () {
      // Six months old two days ago.
      final (s, m) = child(DateTime(2026, 5, 1));
      const three = [Nudging.growth, Nudging.milestones, Nudging.memories];
      for (final k in three) {
        expect(of(dueNow(s), k).length, 1, reason: k.name);
      }
      s.change(() {
        s.keeps.add(Keep('z', 'f1', m.id, KeepKind.moment, 'Laughed', s.now));
        s.measures.add(Measure(m.id, 'weight', s.now, 7.2));
        s.reached.add('${m.id}/6a');
      });
      for (final k in three) {
        expect(of(dueNow(s), k), isEmpty, reason: k.name);
      }
    });

    test('a baby born early is given until the corrected age', () {
      final (s, m) = child(DateTime(2026, 5, 1));
      m.pretermWeeks = 32;
      expect(
        of(dueNow(s), Nudging.milestones).map((n) => n.body).join(),
        isNot(contains('6 months')),
      );
    });
  });

  test('a follow-up after a hospital visit is not forgotten', () {
    final (s, m) = child(DateTime(2024, 3, 3));
    s.records.add(
      HealthRecord(
        id: 'h1',
        memberId: m.id,
        type: RecordType.hospital,
        title: 'Fever',
        date: addDays(s.now, -7),
        again: addDays(s.now, 5),
      ),
    );
    final d = of(
      laterOn(s),
      Nudging.visits,
    ).map((n) => daysBetween(s.now, n.at));
    expect(d, [2, 5]);
  });

  group('on the phone', () {
    test('nothing rings until it is switched on', () {
      final s = fresh()..enterFamily('f1');
      expect(nudgesFor(s), isEmpty);
      s.rings = true;
      expect(nudgesFor(s), isNotEmpty);
      expect((fresh()..fromJson(s.toJson())).rings, isTrue);
    });

    test('the same minute rings once', () {
      final (s, _) = child(DateTime(2026, 9, 25));
      s.rings = true;
      final all = nudgesFor(s).map((n) => n.at);
      expect(all.toSet().length, all.length);
      expect(nudgesFor(s).any((n) => n.route == '/f/alerts'), isTrue);
    });

    test('a daily reminder ticked today rings tomorrow', () {
      final s = fresh()..enterFamily('f1');
      s.rings = true;
      final r = s.reminders.firstWhere((r) => r.familyId == 'f1');
      final n = nudgesFor(s).firstWhere((n) => n.title == r.title);
      expect(n.daily, isTrue);
      expect(n.at.isAfter(s.now), isTrue);
      r.taken.add(dayKey(s.now));
      final later = nudgesFor(s).firstWhere((n) => n.title == r.title);
      expect(dayKey(later.at), dayKey(addDays(s.now, 1)));
      expect(later.at.hour * 60 + later.at.minute, r.minutes);
    });

    test('a visit rings the evening before and an hour before', () async {
      final s = fresh()..enterFamily('f1');
      s.rings = true;
      List<DateTime> mine(Booking b) => [
        for (final n in laterOn(s))
          if (n.route == '/f/booking/${b.id}') n.at,
      ];
      final b = await bookFirst(s, 'd1', from: 4);
      expect(mine(b), isEmpty, reason: 'not confirmed yet');
      s.accept(b);
      DateTime eve(int n) =>
          DateTime(b.start.year, b.start.month, b.start.day - n, 18);
      DateTime before(int h) => b.start.subtract(Duration(hours: h));
      expect(mine(b), [eve(1), before(1)]);
      NudgeTimes(s)
        ..turnVisit(48)
        ..turnVisit(1)
        ..turnVisit(3);
      expect(mine(b), [eve(2), eve(1), before(3)]);
      s.cancel(b, byFamily: true);
      expect(mine(b), isEmpty);
    });

    test('a locked phone gives nothing away', () async {
      final s = fresh()..enterFamily('f3');
      s.rings = true;
      for (final n in nudgesFor(s)) {
        expect(
          '${n.title} ${n.body}'.toLowerCase(),
          isNot(matches('period|cycle|fertile|nisha')),
        );
      }
      expect(nudgesFor(s), isNotEmpty);

      s.enterFamily('f1');
      final b = await bookFirst(s, 'd1', from: 2);
      s
        ..accept(b)
        ..enterProvider('d1');
      final p = nudgesFor(s);
      expect(p, isNotEmpty);
      expect('$p', isNot(contains('Kavya')));
    });

    test('never more than a phone will hold, daily ones first', () {
      final s = fresh()..enterFamily('f1');
      s.rings = true;
      for (var i = 0; i < 70; i++) {
        s.reminders.add(Reminder('z$i', 'f1', 'm1', 'Thing $i', 600 + i));
      }
      final all = nudgesFor(s);
      expect(all.length, mostNudges);
      expect(all.every((n) => n.daily), isTrue);
      expect(all.every((n) => n.at.isAfter(s.now)), isTrue);
    });
  });

  test('put away, it stays away until it comes round again', () {
    final c = Clock();
    final s = Store(clock: c.call)..start();
    s.enterFamily('f1');
    final n = of(dueNow(s), Nudging.memories).first;
    putAway(s, n);
    expect(dueNow(s).map((x) => x.key), isNot(contains(n.key)));
    bringNudge(s, n);
    expect(dueNow(s).map((x) => x.key), contains(n.key));
    putAway(s, n);
    c.t = addDays(c.t, 31);
    expect(
      of(dueNow(s, s.family.member(n.memberId!)), Nudging.memories),
      isNotEmpty,
    );
  });

  group('on screen', () {
    setUpAll(fonts);
    Future<void> settle(WidgetTester t) async {
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
    }

    Future<void> show(WidgetTester t, Store s, String at) async {
      t.view
        ..physicalSize = const Size(390, 2600)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
      await settle(t);
    }

    Future<void> tap(WidgetTester t, Finder f) async {
      await t.ensureVisible(f);
      await t.pump();
      await t.tap(f);
      await settle(t);
    }

    Future<void> end(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    }

    testWidgets('the bell counts them until Alerts is opened', (t) async {
      final s = fresh()..enterFamily('f1');
      expect(newNudges(s), greaterThan(0));
      await show(t, s, '/f/alerts');
      expect(find.text('Reminders for now'), findsOneWidget);
      expect(find.byType(NudgeRow), findsNWidgets(dueNow(s).length));
      expect(newNudges(s), 0);
      expect(dueNow(s), isNotEmpty, reason: 'seen is not done');
      await end(t);
    });

    testWidgets('a reminder opens on the person it is about', (t) async {
      final s = fresh()..enterFamily('f1');
      final kid = s.family.children.first;
      expect(s.memberId, isNot(kid.id));
      final n = of(dueNow(s, kid), Nudging.memories).single;
      await show(t, s, '/f/alerts');
      await tap(t, find.text(n.title));
      expect(s.memberId, kid.id);
      expect(find.byType(MemoryPage), findsOneWidget);
      await end(t);
    });

    testWidgets('not now takes it off the Overview, and undo brings it back', (
      t,
    ) async {
      final s = fresh()..enterFamily('f1');
      final kid = s.family.children.first;
      s.memberId = kid.id;
      final n = of(dueNow(s, kid), Nudging.memories).single;
      await show(t, s, '/f/today');
      await tap(t, find.byTooltip('Not now: ${n.title}'));
      expect(find.byTooltip('Not now: ${n.title}'), findsNothing);
      await tap(t, find.text('Undo'));
      expect(find.byTooltip('Not now: ${n.title}'), findsOneWidget);
      await end(t);
    });

    testWidgets('each person has a page of switches', (t) async {
      final s = fresh()..enterFamily('f1');
      final kid = s.family.children.first;
      await show(t, s, '/f/settings/alerts');
      expect(find.text('Everything on'), findsNWidgets(2));
      await tap(t, find.text(kid.name));
      expect(find.byType(PersonNudges), findsOneWidget);
      await tap(t, find.widgetWithText(SwitchListTile, 'Vaccines'));
      expect(nudgeOn(s, kid, Nudging.vaccines), isFalse);
      await tap(t, find.text('Turn all off'));
      expect(kindsFor(s, kid).any((k) => nudgeOn(s, kid, k)), isFalse);
      await tap(t, find.text('Turn all on'));
      expect(nudgeLine(s, kid), 'Everything on');
      await end(t);
    });

    testWidgets('the times are changed with a tap', (t) async {
      final s = fresh()..enterFamily('f1');
      await show(t, s, '/f/settings/alerts');
      await tap(t, find.widgetWithText(Pick, '1 week before'));
      await tap(t, find.widgetWithText(Pick, 'Every 2 weeks').last);
      await tap(t, find.widgetWithText(Pick, '2 days before'));
      final w = NudgeTimes(s);
      expect((w.before, w.memory), (7, 'two'));
      expect(w.visit, {24, 1, 48});
      await end(t);
    });
  });
}
