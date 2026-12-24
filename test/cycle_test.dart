import 'package:bridgr/domain/cycle.dart';
import 'package:bridgr/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 3, 9);
  Cycle every(List<int> gaps, {int since = 10, int bleed = 5}) {
    var d = addDays(day(now), -since);
    final starts = [d];
    for (final g in gaps.reversed) {
      starts.add(d = addDays(d, -g));
    }
    return Cycle([for (final x in starts) (x, bleed)], now);
  }

  test('a steady 28-day cycle', () {
    final c = every([28, 28, 28, 28]);
    expect(c.today, 11);
    expect(c.toNext, 18);
    expect(daysBetween(c.last!, c.ovulation()), 14);
    // The five days before ovulation, and the day itself.
    final (a, b) = c.fertile();
    expect(daysBetween(a, b), 5);
    expect(b, c.ovulation());
    expect(c.kindOf(c.last!), DayKind.period);
    expect(c.kindOf(addDays(c.last!, 5)), DayKind.plain);
    expect(c.kindOf(a), DayKind.fertile);
    expect(c.kindOf(addDays(a, -1)), DayKind.plain);
    expect(c.kindOf(b), DayKind.peak);
    expect(c.kindOf(addDays(b, 1)), DayKind.plain);
    expect(c.kindOf(c.next), DayKind.expected);
    expect(c.kindOf(addDays(c.next, 14)), DayKind.peak);
    expect(c.steady, isTrue);
    expect(c.flags, isEmpty);
  });

  test('changing cycles widen the fertile days', () {
    final c = every([26, 34, 29]);
    final (a, b) = c.fertile();
    expect(daysBetween(c.last!, a), 26 - 19);
    expect(daysBetween(c.last!, b), 34 - 14);
    expect(c.steady, isFalse, reason: '34 is outside 26 to 32');
  });

  test('the calendar method needs three cycles of her own', () {
    expect(every([28, 28]).steady, isFalse);
    expect(every([26, 32, 29]).steady, isTrue);
    expect(every([25, 28, 28]).steady, isFalse);
    final c = every([28, 28, 28]);
    expect([7, 8, 19, 20].map(c.riskyDay), [false, true, true, false]);
  });

  test('late, and very late', () {
    final c = every([28, 28, 28], since: 33);
    expect(c.late, 5);
    expect(
      c.kindOf(day(now)),
      DayKind.plain,
      reason: 'nothing is predicted as fertile',
    );
    final long = every([28, 28, 28], since: 100);
    expect(long.stale, isTrue);
    expect(long.flags.single, contains('three months'));
  });

  test('a missed entry or a pregnancy is not one long cycle', () {
    final c = every([28, 280, 28, 29]);
    expect(c.lengths, [28, 28, 29]);
    expect(c.length, 28);
  });

  test('flags follow the usual ranges', () {
    expect(every([21, 21, 21]).flags.single, contains('more often'));
    expect(
      every([42, 42, 42], since: 5).flags.single,
      contains('further apart'),
    );
    expect(every([24, 38, 30]).flags.single, contains('changes a lot'));
    expect(every([28, 28], bleed: 9).flags.single, contains('8 days'));
    expect(every([24, 24, 24]).flags, isEmpty);
    expect(every([38, 38, 38]).flags, isEmpty);
  });

  test('works from what she says until her own dates are in', () {
    final m = Member(id: 'a', name: 'A', role: MemberRole.mother);
    final c = Cycle.of(
      [
        Measure('a', 'cycle', now, 31, 1),
        Measure('a', 'period', addDays(day(now), -3), 0),
        Measure('b', 'period', day(now), 4),
      ],
      m,
      now,
    );
    expect((c.length, c.guess, c.goal, c.today), (31, true, CycleGoal.baby, 4));
    expect(c.bleeding, isTrue);
    expect(Cycle.of([], m, now).known, isFalse);
  });

  test('due dates agree however they are worked out', () {
    final lmp = DateTime(2026, 5, 9), due = addDays(lmp, 280);
    expect(Sums.dueFromPeriod(lmp), due);
    expect(Sums.dueFromPeriod(lmp, 32), addDays(due, 4));
    expect(Sums.dueFromScan(addDays(lmp, 12 * 7 + 3), 12, 3), due);
    // Transfer of a day-5 embryo is 19 days after the period would have begun.
    expect(Sums.dueFromTransfer(addDays(lmp, 19), 5), due);
    expect(Sums.dueFromTransfer(addDays(lmp, 17), 3), due);
  });

  test('weight, early babies and height', () {
    expect(Sums.bmi(60, 160), closeTo(23.44, .01));
    expect([17.0, 18.5, 24.9, 25.0, 30.0].map((b) => Sums.gain(b).$1), [
      12.5,
      11.5,
      11.5,
      7,
      5,
    ]);
    expect(Sums.gainBy(22, 40), (11.5, 16.0));
    expect(Sums.gainBy(22, 13), (.5, 2.0));
    final born = DateTime(2026, 7, 1);
    expect(Sums.correctedDays(born, 32, 0, addDays(born, 70)), 14);
    expect(Sums.adultHeight(Sex.boy, 160, 175), 174);
    expect(Sums.adultHeight(Sex.girl, 160, 175), 161);
  });
}
