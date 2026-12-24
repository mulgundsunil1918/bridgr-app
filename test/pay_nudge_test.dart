// Paying a provider directly, and what the phone rings for.
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/nudge.dart';
import 'package:bridgr/domain/store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

void main() {
  group('paying a provider directly', () {
    late Clock clock;
    late Store s;
    late Booking b;
    setUp(() async {
      clock = Clock();
      s = Store(clock: clock.call)..start();
      s.enterFamily('f1');
      b = await bookFirst(s, 'd1', pay: PayWith.atVisit, from: 2);
    });

    test('opens only after the provider says yes', () {
      expect(s.canPay(b), isFalse);
      s.sayPaid(b);
      expect(b.told, isFalse);
      s.accept(b);
      expect(s.canPay(b), isTrue);
    });

    test('is not paid until the provider has seen the money', () {
      s
        ..accept(b)
        ..sayPaid(b);
      expect([b.told, b.paid], [true, false]);
      expect(s.canPay(b), isFalse, reason: 'must not invite paying twice');
      s.noMoney(b);
      expect(s.canPay(b), isTrue);
      s
        ..sayPaid(b)
        ..gotMoney(b);
      expect(b.paid, isTrue);
      s.noMoney(b);
      expect(b.paid, isTrue, reason: 'cannot be taken back');
    });

    test('cancelled in time, the provider owes it back', () {
      s
        ..accept(b)
        ..sayPaid(b)
        ..cancel(b, byFamily: true);
      expect([b.owed, b.refunded], [true, false]);
      s.sentBack(b);
      expect([b.owed, b.refunded], [false, true]);
    });

    test('cancelled late by the family, nothing is owed', () {
      s
        ..accept(b)
        ..sayPaid(b)
        ..gotMoney(b);
      clock.t = b.start.subtract(const Duration(hours: 1));
      s.cancel(b, byFamily: true);
      expect(b.owed, isFalse);
    });

    test('cancelled late by the provider, it is still owed', () {
      s
        ..accept(b)
        ..sayPaid(b)
        ..gotMoney(b);
      clock.t = b.start.subtract(const Duration(hours: 1));
      s.cancel(b, byFamily: false);
      expect(b.owed, isTrue);
    });

    test('a visit nobody paid for owes nothing', () {
      s
        ..accept(b)
        ..cancel(b, byFamily: false);
      expect([b.owed, b.refunded], [false, false]);
    });
  });

  group('phone reminders', () {
    test('nothing rings until it is switched on', () {
      expect(nudgesFor(fresh()..enterFamily('f1')), isEmpty);
    });

    test('a daily reminder ticked today rings tomorrow', () {
      final s = fresh()..enterFamily('f1');
      s.nudging = {Nudging.daily};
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
      s.nudging = {Nudging.visits};
      List<Nudge> mine(Booking b) =>
          nudgesFor(s).where((n) => n.route == '/f/booking/${b.id}').toList();
      final b = await bookFirst(s, 'd1', from: 2);
      expect(mine(b), isEmpty, reason: 'not confirmed yet');
      s.accept(b);
      expect(mine(b).map((n) => n.at), [
        DateTime(b.start.year, b.start.month, b.start.day - 1, 18),
        b.start.subtract(const Duration(hours: 1)),
      ]);
      s.cancel(b, byFamily: true);
      expect(mine(b), isEmpty);
    });

    test('vaccines and checks stop once they are done', () {
      final s = fresh()..enterFamily('f1');
      s.nudging = {Nudging.plan};
      final kid = s.family.children.first;
      final i = s
          .planFor(kid)
          .firstWhere((i) => i.doneOn == null && i.from.isAfter(s.now));
      bool any() => nudgesFor(s).any((n) => n.title.contains(i.title));
      expect(any(), isTrue);
      s.setDone(kid, i.id, s.now);
      expect(any(), isFalse);
    });

    test('a locked phone gives nothing away', () async {
      final s = fresh()..enterFamily('f3');
      s.nudging = {Nudging.period};
      final n = nudgesFor(s).single;
      expect(
        '${n.title} ${n.body}'.toLowerCase(),
        isNot(matches('period|cycle|fertile|nisha')),
      );

      s.enterFamily('f1');
      final b = await bookFirst(s, 'd1', from: 2);
      s
        ..accept(b)
        ..enterProvider('d1')
        ..nudging = {Nudging.visits};
      final p = nudgesFor(s);
      expect(p, isNotEmpty);
      expect('$p', isNot(contains('Kavya')));
    });

    test('never more than a phone will hold, daily ones first', () {
      final s = fresh()..enterFamily('f1');
      s.nudging = {...Nudging.values};
      for (var i = 0; i < 70; i++) {
        s.reminders.add(Reminder('z$i', 'f1', 'm1', 'Thing $i', 600 + i));
      }
      final all = nudgesFor(s);
      expect(all.length, mostNudges);
      expect(all.every((n) => n.daily), isTrue);
      expect(all.every((n) => n.at.isAfter(s.now)), isTrue);
    });

    test('the choice survives closing the app', () {
      final s = fresh()..nudging = {Nudging.daily, Nudging.period};
      final t = fresh()..fromJson(s.toJson());
      expect(t.nudging, s.nudging);
    });
  });
}
