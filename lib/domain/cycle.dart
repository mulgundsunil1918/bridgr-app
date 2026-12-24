import 'models.dart';

/// What a woman wants the calendar for. Stored as a number, so keep the order.
enum CycleGoal { track, baby, avoid }

enum DayKind { period, expected, fertile, peak, plain }

/// Period dates turned into plain answers. Kept with the family's private
/// data: a provider never receives it, even when records are shared.
///
/// Sources: normal cycle 24 to 38 days, bleeding up to 8 days (FIGO, 2018).
/// Fertile window: the five days before ovulation and the day itself (Wilcox,
/// NEJM 1995 and BMJ 2000). Quieter days: Standard Days Method, days 8 to 19,
/// only for cycles of 26 to 32 days (CDC, US SPR 2024).
class Cycle {
  Cycle(
    Iterable<(DateTime, int)> periods,
    DateTime at, {
    this.usual,
    this.goal = CycleGoal.track,
  }) : now = day(at) {
    final byDay = {for (final (d, n) in periods) day(d): n};
    starts = byDay.keys.toList()..sort();
    bleeds = [for (final d in starts) byDay[d]!];
    // A gap this long is a missed entry, a pregnancy or a break, not a cycle.
    lengths = [
      for (var i = 1; i < starts.length; i++)
        if (daysBetween(starts[i - 1], starts[i]) case final n
            when n >= 15 && n <= 90)
          n,
    ];
    if (lengths.length > 12) lengths = lengths.sublist(lengths.length - 12);
  }

  factory Cycle.of(Iterable<Measure> all, Member m, DateTime now) {
    final mine = all.where((x) => x.memberId == m.id);
    final set = mine.where((x) => x.kind == 'cycle').toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    return Cycle(
      [
        for (final x in mine)
          if (x.kind == 'period') (x.at, x.value.round()),
      ],
      now,
      usual: set.lastOrNull?.value.round(),
      goal: CycleGoal.values[(set.lastOrNull?.value2 ?? 0).round().clamp(0, 2)],
    );
  }

  final DateTime now;
  final int? usual;
  final CycleGoal goal;
  late final List<DateTime> starts;

  /// Days of bleeding for each start. Zero means not finished or not known.
  late final List<int> bleeds;
  late List<int> lengths;

  DateTime? get last => starts.lastOrNull;
  bool get known => last != null;

  /// True while predictions rest on what she told us, not on her own dates.
  bool get guess => lengths.isEmpty;
  int get length {
    if (lengths.isEmpty) return usual ?? 28;
    final r = lengths.length > 6
        ? lengths.sublist(lengths.length - 6)
        : lengths;
    return (r.fold(0, (a, b) => a + b) / r.length).round();
  }

  int get bleed {
    final r = bleeds.where((n) => n > 0).toList();
    return r.isEmpty ? 5 : (r.fold(0, (a, b) => a + b) / r.length).round();
  }

  int get shortest =>
      lengths.isEmpty ? length : lengths.reduce((a, b) => a < b ? a : b);
  int get longest =>
      lengths.isEmpty ? length : lengths.reduce((a, b) => a > b ? a : b);

  /// Day 1 is the first day of bleeding.
  int get today => known ? daysBetween(last!, now) + 1 : 0;
  DateTime get next => addDays(last!, length);
  int get toNext => daysBetween(now, next);
  int get late => toNext < 0 ? -toNext : 0;

  /// Still bleeding, as far as we know.
  bool get bleeding =>
      known &&
      (bleeds.last > 0 ? today <= bleeds.last : today <= bleed && today <= 10);

  /// After this long, last month's rhythm says nothing about this one.
  bool get stale => known && today > 90;

  DateTime ovulation([int cycle = 0]) =>
      addDays(last!, length * (cycle + 1) - 14);

  /// Widened when her cycles differ, because ovulation moves with them.
  (DateTime, DateTime) fertile([int cycle = 0]) => (
    addDays(last!, length * cycle + shortest - 19),
    addDays(last!, length * cycle + longest - 14),
  );

  /// The first fertile days that are not over yet.
  (DateTime, DateTime) get fertileNext {
    for (var c = 0; ; c++) {
      final f = fertile(c);
      if (c > 5 || !f.$2.isBefore(now)) return f;
    }
  }

  bool get fertileNow =>
      known &&
      !stale &&
      late == 0 &&
      !now.isBefore(fertileNext.$1) &&
      !now.isAfter(fertileNext.$2);

  DayKind kindOf(DateTime d) {
    if (!known) return DayKind.plain;
    d = day(d);
    for (final (i, s) in starts.indexed) {
      final n = daysBetween(s, d);
      final len = bleeds[i] > 0 ? bleeds[i] : bleed;
      if (n >= 0 && n < len) {
        return d.isAfter(now) ? DayKind.expected : DayKind.period;
      }
    }
    if (d.isBefore(last!) || stale) return DayKind.plain;
    for (var c = 0; c < 4; c++) {
      if (c > 0 || late > 0) {
        final n = daysBetween(
          addDays(last!, length * (c + (late > 0 ? 1 : 0))),
          d,
        );
        if (n >= 0 && n < bleed && !d.isBefore(now)) return DayKind.expected;
      }
      if (late > 0) continue;
      if (daysBetween(ovulation(c), d) == 0) return DayKind.peak;
      final (a, b) = fertile(c);
      if (!d.isBefore(a) && !d.isAfter(b)) return DayKind.fertile;
    }
    return DayKind.plain;
  }

  /// The calendar way of avoiding pregnancy only suits steady cycles of 26 to
  /// 32 days, so it is offered only once her own dates show that.
  bool get steady =>
      lengths.length >= 3 && lengths.every((n) => n >= 26 && n <= 32);
  static const unsafeFrom = 8, unsafeTo = 19;
  bool riskyDay(int n) => n >= unsafeFrom && n <= unsafeTo;

  /// Reasons to talk to a doctor, in plain words.
  List<String> get flags => [
    if (stale)
      'No period for about three months. If you are not pregnant or breastfeeding, please see a doctor.',
    if (lengths.length >= 2 && !stale && length < 24)
      'Your periods come more often than usual. Most come 24 to 38 days apart.',
    if (lengths.length >= 2 && !stale && length > 38)
      'Your periods come further apart than usual. Most come 24 to 38 days apart.',
    if (lengths.length >= 3 && longest - shortest >= 10)
      'The gap between your periods changes a lot from month to month.',
    if (bleeds.any((n) => n > 8))
      'You have bled for more than 8 days. That is longer than usual.',
  ];
}

/// Small sums behind the calculators.
abstract final class Sums {
  /// 280 days from the last period, moved by the length of the cycle.
  static DateTime dueFromPeriod(DateTime first, [int cycle = 28]) =>
      addDays(first, 280 + cycle - 28);
  static DateTime dueFromScan(DateTime scan, int weeks, int days) =>
      addDays(scan, 280 - weeks * 7 - days);

  /// ACOG Committee Opinion 700: 266 days less the age of the embryo.
  static DateTime dueFromTransfer(DateTime on, int embryoDays) =>
      addDays(on, 266 - embryoDays);

  static double bmi(double kg, double cm) => kg / (cm * cm / 10000);

  /// Kilograms over the whole pregnancy, one baby (IOM, 2009).
  static (double, double) gain(double bmi) => bmi < 18.5
      ? (12.5, 18)
      : (bmi < 25 ? (11.5, 16) : (bmi < 30 ? (7, 11.5) : (5, 9)));

  /// The part of that expected by a given week: half to 2 kg in the first 13
  /// weeks, then steadily.
  static (double, double) gainBy(double bmi, int week) {
    final (lo, hi) = gain(bmi);
    final w = week.clamp(0, 40);
    if (w <= 13) return (.5 * w / 13, 2.0 * w / 13);
    final f = (w - 13) / 27;
    return (.5 + (lo - .5) * f, 2 + (hi - 2) * f);
  }

  /// Days old, counted from the due date, for a baby born early.
  static int correctedDays(DateTime dob, int weeks, int days, DateTime now) =>
      daysBetween(dob, now) - (280 - weeks * 7 - days);

  /// Middle of the parents' heights. Most children end up within 8.5 cm.
  static double adultHeight(Sex sex, double mother, double father) =>
      (mother + father + (sex == Sex.boy ? 13 : -13)) / 2;
}

/// A woman whose days turn around her own cycle: not pregnant, and past the
/// first three months after a birth.
bool cyclic(Member m, DateTime now) =>
    !m.isChild &&
    !m.isPregnant &&
    (m.birthDate == null || daysBetween(m.birthDate!, now) > 84);
