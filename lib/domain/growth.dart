import 'dart:math' as math;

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
    return w == null || real >= 24 ? real : real - (40 - w) * 7 / 30.4375;
  }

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
