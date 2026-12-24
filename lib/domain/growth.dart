import 'dart:math' as math;

import 'fenton.dart';
import 'models.dart';
import 'who_lms.dart';

/// WHO 2006 growth standards, birth to 5 years.
abstract final class Growth {
  static const lines = <int, double>{
    3: -1.88079,
    15: -1.03643,
    50: 0,
    85: 1.03643,
    97: 1.88079,
  };

  static double months(DateTime dob, DateTime at) =>
      daysBetween(dob, at) / 30.4375;

  /// The age to read a growth chart at. A baby born early is read by the due
  /// date until 2 years, so this is below zero before the due date.
  static double ageOf(Member m, DateTime at) {
    final real = months(m.dob!, at), w = m.pretermWeeks;
    return w == null || real >= 24
        ? real
        : real - (280 - w * 7 - m.pretermDays) / 30.4375;
  }

  // ---- Babies born early ----------------------------------------------------

  /// Weeks since the mother's last period: what a Fenton chart is read by.
  static double? weeksOf(Member m, DateTime at) => m.pretermWeeks == null
      ? null
      : m.pretermWeeks! + (m.pretermDays + daysBetween(m.dob!, at)) / 7;

  /// Whether the Fenton chart covers this child on this day.
  static bool onFenton(Member m, DateTime at) => switch (weeksOf(m, at)) {
    final w? => w >= 22 && w <= 50,
    _ => false,
  };

  static const fentonMarks = [3, 10, 50, 90, 97];

  /// The five Fenton lines at [w] weeks, lowest first.
  static List<double>? fenton(String kind, Sex sex, double w) {
    if (sex == Sex.unset) return null;
    final t = fentonLines['$kind.${sex == Sex.boy ? 'boys' : 'girls'}'];
    if (t == null || w < t.first[0] || w > t.last[0]) return null;
    final i = math.min((w - t.first[0]).floor(), t.length - 2);
    final f = w - t[i][0];
    return [for (var k = 1; k < 6; k++) t[i][k] + (t[i + 1][k] - t[i][k]) * f];
  }

  /// Where a measurement falls, on the chart that suits the child that day:
  /// Fenton for an early baby up to 50 weeks, WHO for everyone else.
  static ({String text, bool alert, String chart})? read(
    String kind,
    Member m,
    DateTime at,
    double value, {
    bool? early,
  }) {
    if (early ?? onFenton(m, at)) {
      final v = fenton(kind, m.sex, weeksOf(m, at) ?? 0);
      if (v == null) return null;
      final far = value < v[0] || value > v[4];
      return (
        text: value < v[0]
            ? inWords(-3)
            : value > v[4]
            ? inWords(3)
            : value < v[1]
            ? inWords(-1.5)
            : value > v[3]
            ? inWords(1.5)
            : inWords(0),
        alert: far,
        chart: 'Fenton',
      );
    }
    final s = z(kind, m.sex, ageOf(m, at), value);
    return s == null
        ? null
        : (text: inWords(s), alert: s.abs() > 1.88079, chart: 'WHO');
  }

  /// The line a value sits nearest to, for a table: "3rd", "below 3rd".
  static String rank(String kind, Member m, DateTime at, double value) {
    if (onFenton(m, at)) {
      final v = fenton(kind, m.sex, weeksOf(m, at)!);
      if (v == null) return '';
      if (value < v[0]) return 'below 3rd';
      if (value > v[4]) return 'above 97th';
      const names = ['3rd', '10th', '50th', '90th', '97th'];
      final i = v.lastIndexWhere((x) => value >= x);
      return i == 4 ? '97th' : '${names[i]} to ${names[i + 1]}';
    }
    final s = z(kind, m.sex, ageOf(m, at), value);
    if (s == null) return '';
    final p = percentile(s);
    if (p < 3) return 'below 3rd';
    if (p > 97) return 'above 97th';
    return ordinal(p.round());
  }

  static String ordinal(int n) =>
      '$n${n % 100 ~/ 10 == 1 ? 'th' : switch (n % 10) {
              1 => 'st',
              2 => 'nd',
              3 => 'rd',
              _ => 'th',
            }}';

  static List<double>? _lms(String kind, Sex sex, double m) {
    if (sex == Sex.unset || m < 0 || m > 60) return null;
    final t = whoLms['$kind.${sex == Sex.boy ? 'boys' : 'girls'}'];
    if (t == null) return null;
    final i = math.min(m.floor(), 59);
    final f = m - i;
    return [for (var k = 0; k < 3; k++) t[i][k] + (t[i + 1][k] - t[i][k]) * f];
  }

  static double? valueAt(String kind, Sex sex, double m, double z) {
    final p = _lms(kind, sex, m);
    if (p == null) return null;
    final [l, med, s] = p;
    return l.abs() < 1e-6
        ? med * math.exp(s * z)
        : med * math.pow(1 + l * s * z, 1 / l);
  }

  static double? z(String kind, Sex sex, double m, double value) {
    final p = _lms(kind, sex, m);
    if (p == null || value <= 0) return null;
    final [l, med, s] = p;
    return l.abs() < 1e-6
        ? math.log(value / med) / s
        : (math.pow(value / med, l) - 1) / (l * s);
  }

  /// What a fall in weight means, or null when there is none. [kg] is one
  /// child's weights, oldest first. A loss of 10% or more is for a doctor the
  /// same day; most newborns lose a little and regain it by two weeks.
  static ({String short, String long, bool alert})? fall(
    DateTime dob,
    List<Measure> kg,
  ) {
    if (kg.length < 2) return null;
    final last = kg.last, age = daysBetween(dob, last.at);
    final before = kg.sublist(0, kg.length - 1);
    // In the first two weeks compare with the heaviest so far, so that several
    // small falls add up. Later, compare with the time before.
    final from = age <= 14
        ? before.map((x) => x.value).reduce(math.max)
        : before.last.value;
    final part = (from - last.value) / from * 100;
    final pct = part.round();
    if (part >= 9.95) {
      return (
        short: 'Lost weight. See a doctor today',
        long:
            'Weight is down $pct% from $from kg. That is a big drop. Weigh again if you can, and see a doctor today. Go now if your baby is very sleepy, feeds poorly or has few wet nappies.',
        alert: true,
      );
    }
    if (age <= 14) {
      if (part <= 0) return null;
      return part >= 7
          ? (
              short: 'Lost weight. Call your doctor',
              long:
                  'Weight is down $pct% from $from kg. Call your doctor today to have feeding checked and your baby weighed again.',
              alert: true,
            )
          : (
              short: 'A small early drop',
              long:
                  'Weight is a little down from $from kg. Most newborns lose some in the first days and are back to birth weight by 2 weeks. Feed often and weigh again in a day or two.',
              alert: false,
            );
    }
    final birth = before.where((x) => daysBetween(dob, x.at) <= 1).firstOrNull;
    if (age <= 60 && birth != null && last.value < birth.value) {
      return (
        short: 'Below birth weight. Call your doctor',
        long:
            'Your baby is still below the birth weight of ${birth.value} kg. Most babies are back to it by 2 weeks. Call your doctor today.',
        alert: true,
      );
    }
    if (part <= 0) return null;
    return age > 365 && part < 3
        ? (
            short: 'A little lower than last time',
            long:
                'Weight is a little lower than last time, $from kg. Clothes, meals and different scales can do this. Weigh again in a week or two.',
            alert: false,
          )
        : (
            short: 'Lost weight. Show your doctor',
            long:
                'Weight is lower than last time, $from kg. Children should not lose weight. Weigh again, and show this to your doctor.',
            alert: true,
          );
  }

  static double percentile(double z) {
    // Abramowitz & Stegun 7.1.26; error below 1.5e-7.
    final x = z.abs() / math.sqrt2;
    final t = 1 / (1 + .3275911 * x);
    final erf =
        1 -
        (((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t -
                        .284496736) *
                    t +
                .254829592) *
            t *
            math.exp(-x * x);
    final p = .5 * (1 + (z < 0 ? -erf : erf));
    return p * 100;
  }

  /// Plain words first. Outside the 3rd-97th lines the advice is to show a
  /// paediatrician, never a diagnosis.
  static String inWords(double z) {
    if (z < -1.88079) {
      return 'Below the lowest line. Please show this to your paediatrician.';
    }
    if (z > 1.88079) {
      return 'Above the highest line. Please show this to your paediatrician.';
    }
    if (z < -1.03643) return 'In the lower part of the usual range.';
    if (z > 1.03643) return 'In the upper part of the usual range.';
    return 'In the middle of the usual range.';
  }
}
