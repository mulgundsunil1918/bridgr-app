import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/growth.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import 'paper.dart';

/// 4.6000000000000005 is 4.6.
String tidy(double v) {
  final t = v.toStringAsFixed(2);
  return t.endsWith('0') ? t.substring(0, t.length - 1) : t;
}

String chartName(bool fenton) => fenton
    ? 'Fenton 2025 growth chart for babies born early, to 50 weeks'
    : 'WHO Child Growth Standards, birth to 5 years';
const whoSource = 'Lines: WHO Child Growth Standards, 2006.';
const fentonSource =
    'Lines: Fenton TR, Elmrayed S, Alshaikh BN. Fenton Third-Generation Growth Charts of Preterm Infants, 2025 (University of Calgary).';

/// How the dots of a child born early are placed.
String earlyNote(Member m, bool fenton) => m.pretermWeeks == null
    ? ''
    : fenton
    ? ' Weeks are counted from the last period before the pregnancy, so ${m.name} starts at ${m.pretermWeeks} weeks${m.pretermDays == 0 ? '' : ' and ${count(m.pretermDays, 'day')}'}.'
    : ' ${m.name} was born early, so until 2 years the dots are placed by age from the due date.';

/// One chart: the lines, the usual band, and the child's own dots.
class GrowthPainter extends CustomPainter {
  GrowthPainter(
    this.kind,
    this.m,
    this.pts,
    this.now,
    this.c, {
    this.fenton = false,
  });
  final String kind;
  final Member m;
  final List<Measure> pts;
  final DateTime now;
  final Palette c;
  final bool fenton;

  @override
  void paint(Canvas canvas, Size size) {
    const l = 34.0, r = 38.0, t = 8.0, b = 26.0;
    final double from, to, every;
    final String Function(double) name;
    final List<int> marks;

    /// The lines at one age, lowest first.
    final List<double>? Function(double) lines;
    final double? Function(DateTime) place;
    if (fenton) {
      final first = kind == 'length' ? 24.0 : 22.0;
      from = math.max(first, math.min(36, m.pretermWeeks ?? 36) - 2.0);
      to = 50;
      every = to - from > 18 ? 4 : 2;
      name = (x) => '${x.round()}';
      marks = Growth.fentonMarks;
      lines = (x) => Growth.fenton(kind, m.sex, x);
      place = (d) => Growth.weeksOf(m, d);
    } else {
      final age = Growth.months(m.dob!, now);
      from = 0;
      to = [
        6.0,
        12.0,
        24.0,
        36.0,
        60.0,
      ].firstWhere((x) => x >= age + 1, orElse: () => 60);
      every = to <= 6
          ? 1
          : (to <= 12 ? 2 : (to <= 24 ? 4 : (to <= 36 ? 6 : 12)));
      name = (x) => to > 36
          ? '${x ~/ 12} y'
          : (x == 0
                ? (m.pretermWeeks == null ? 'birth' : 'due date')
                : '${x.round()} m');
      marks = Growth.lines.keys.toList();
      lines = (x) => [
        for (final z in Growth.lines.values) ?Growth.valueAt(kind, m.sex, x, z),
      ];
      place = (d) => Growth.ageOf(m, d);
    }
    final start = lines(from), stop = lines(to);
    if (start == null || stop == null || start.isEmpty || stop.isEmpty) return;
    final seen = [
      for (final p in pts)
        if (place(p.at) case final a? when a >= from && a <= to) (a, p.value),
    ];
    final edge = (stop.last - stop.first) * .1;
    var lo = start.first - edge * .4, hi = stop.last + edge;
    for (final p in seen) {
      lo = math.min(lo, p.$2);
      hi = math.max(hi, p.$2);
    }
    final step = [
      .5,
      1.0,
      2.0,
      5.0,
      10.0,
      20.0,
    ].firstWhere((x) => (hi - lo) / x <= 7, orElse: () => 20);
    lo = math.max(0, (lo / step).floor() * step);
    hi = (hi / step).ceil() * step;
    double x(double a) => l + (size.width - l - r) * (a - from) / (to - from);
    double y(double v) =>
        t + (size.height - t - b) * (1 - (v - lo) / (hi - lo));
    void text(
      String s,
      Offset at, {
      Color? color,
      bool end = false,
      bool mid = false,
    }) {
      final p = TextPainter(
        text: TextSpan(
          text: s,
          style: T.label.copyWith(
            fontSize: T.least,
            fontWeight: FontWeight.w400,
            color: color ?? c.faint,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      p.paint(
        canvas,
        at.translate(end ? -p.width : (mid ? -p.width / 2 : 0), -p.height / 2),
      );
    }

    for (var v = lo; v <= hi + .001; v += step) {
      canvas.drawLine(
        Offset(l, y(v)),
        Offset(size.width - r, y(v)),
        Paint()..color = c.line,
      );
      text(v.toStringAsFixed(step < 1 ? 1 : 0), Offset(l - 7, y(v)), end: true);
    }
    for (var a = from; a <= to; a += every) {
      text(name(a), Offset(x(a), size.height - 9), mid: true);
    }

    const n = 60;
    final rows = [
      for (var i = 0; i <= n; i++)
        (x(from + (to - from) * i / n), lines(from + (to - from) * i / n)!),
    ];
    final band = Path()..moveTo(rows.first.$1, y(rows.first.$2.last));
    for (final e in rows) {
      band.lineTo(e.$1, y(e.$2.last));
    }
    for (final e in rows.reversed) {
      band.lineTo(e.$1, y(e.$2.first));
    }
    canvas.drawPath(band..close(), Paint()..color = c.child.tint);
    // Numbers of lines that end close together are nudged apart.
    final tags = [for (final v in stop) y(v)];
    for (var i = 1; i < tags.length; i++) {
      tags[i] = math.min(tags[i], tags[i - 1] - 11);
    }
    for (final (i, k) in marks.indexed) {
      final p = Path()..moveTo(rows.first.$1, y(rows.first.$2[i]));
      for (final e in rows) {
        p.lineTo(e.$1, y(e.$2[i]));
      }
      canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = k == 50 ? 2 : 1
          ..color = c.child.mark.withValues(alpha: k == 50 ? 1 : .55),
      );
      text('$k', Offset(size.width - r + 6, tags[i]), color: c.child.deep);
    }
    final mine = [for (final p in seen) Offset(x(p.$1), y(p.$2))];
    if (mine.length > 1) {
      canvas.drawPath(
        Path()..addPolygon(mine, false),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..color = c.ink,
      );
    }
    for (final o in mine) {
      canvas.drawCircle(o, 6, Paint()..color = c.ground);
      canvas.drawCircle(o, 4.5, Paint()..color = c.ink);
    }
  }

  @override
  bool shouldRepaint(GrowthPainter o) => true;
}

// ---- On paper ---------------------------------------------------------------

const _what = [
  ('weight', 'Weight', 'kg'),
  ('length', 'Height', 'cm'),
  ('head', 'Head size', 'cm'),
];

/// Every chart that has a dot on it, then every measurement in a table.
List<List<Widget>> growthPages(Store s, Member m) {
  final now = s.now, c = Palette.day;
  final all =
      s.measures
          .where((x) => x.memberId == m.id && _what.any((w) => w.$1 == x.kind))
          .toList()
        ..sort((a, b) => a.at.compareTo(b.at));
  final charts = <Widget>[];
  for (final fenton in [true, false]) {
    if (m.sex == Sex.unset) break;
    for (final (kind, label, unit) in _what) {
      final pts = all.where((x) => x.kind == kind).toList();
      final on = pts.any((x) {
        if (fenton) return Growth.onFenton(m, x.at);
        final a = Growth.ageOf(m, x.at);
        return a >= 0 && a <= 60;
      });
      if (!on) continue;
      charts.add(
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$label ($unit), ${m.sex == Sex.boy ? 'boys' : 'girls'}',
                style: T.head.copyWith(color: c.ink),
              ),
              Text(
                '${chartName(fenton)}. ${fenton ? 'Along the bottom: weeks since the last period' : 'Along the bottom: age${m.pretermWeeks == null ? '' : ' from the due date'}'}.',
                style: T.small.copyWith(color: c.soft),
              ),
              gap(8),
              SizedBox(
                height: 318,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: GrowthPainter(kind, m, pts, now, c, fenton: fenton),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  final days = <DateTime, Map<String, Measure>>{};
  for (final x in all) {
    (days[day(x.at)] ??= {})[x.kind] = x;
  }
  final born = m.pretermWeeks != null;
  TableRow line(List<String> cells, {bool head = false}) => TableRow(
    decoration: BoxDecoration(
      color: head ? c.child.tint : null,
      border: Border(bottom: BorderSide(color: c.line)),
    ),
    children: [
      for (final x in cells)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text(
            x,
            style: (head ? T.label : T.small).copyWith(
              fontSize: 14,
              height: 1.25,
              color: c.ink,
            ),
          ),
        ),
    ],
  );
  String cell(Map<String, Measure> d, String kind, String unit) {
    final x = d[kind];
    if (x == null) return '';
    final at = Growth.rank(kind, m, x.at, x.value);
    return '${tidy(x.value)} $unit${at.isEmpty ? '' : '\n$at'}';
  }

  final rows = [
    for (final e in days.entries)
      line([
        When.full(e.key),
        '${daysBetween(m.dob!, e.key) == 0 ? 'At birth' : ageInWords(m.dob!, e.key)}${born && Growth.onFenton(m, e.key) ? '\n${Growth.weeksOf(m, e.key)!.floor()} weeks from the last period' : ''}',
        for (final (kind, _, unit) in _what) cell(e.value, kind, unit),
      ]),
  ];
  // An early baby's rows run to four lines.
  final fit = born ? 10 : 14;
  final tables = [
    for (var i = 0; i < rows.length; i += fit)
      [
        gap(16),
        Text(
          i == 0 ? 'All measurements' : 'All measurements, continued',
          style: T.head.copyWith(color: c.ink),
        ),
        if (i == 0)
          Text(
            'The second line in each box says where it falls among 100 children: 50th is the middle.',
            style: T.small.copyWith(color: c.soft),
          ),
        gap(8),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(1.15),
            1: FlexColumnWidth(1.35),
          },
          children: [
            line(['Date', 'Age', for (final w in _what) w.$2], head: true),
            ...rows.skip(i).take(fit),
          ],
        ),
      ],
  ];

  final pages = [
    for (var i = 0; i < charts.length; i += 2) charts.skip(i).take(2).toList(),
    ...tables,
  ];
  final facts = [
    if (m.sex != Sex.unset) m.sex == Sex.boy ? 'Boy' : 'Girl',
    'born ${When.full(m.dob!)}',
    if (born)
      'at ${m.pretermWeeks} weeks${m.pretermDays == 0 ? '' : ' ${count(m.pretermDays, 'day')}'}',
    '${ageInWords(m.dob!, now)} old today',
  ].join(', ');
  return [
    for (final (i, p) in pages.indexed)
      [
        PaperHead('${m.name}’s growth', facts),
        Text(
          'Made on ${When.full(now)}. Page ${i + 1} of ${pages.length}',
          style: T.small.copyWith(color: c.soft),
        ),
        ...p,
        gap(16),
        Text(
          [whoSource, if (born) fentonSource].join(' '),
          style: T.small.copyWith(fontSize: T.least, color: c.faint),
        ),
      ],
  ];
}

Future<void> saveGrowthPdf(BuildContext context, Member m) => savePages(
  context,
  '${m.name}, growth charts, ${When.full(context.act.now)}',
  growthPages(context.act, m),
);
